"""Checked local release. Run from the project root, writing to a new directory."""
import argparse
import csv
import hashlib
import json
import os
from pathlib import Path
import subprocess
import sys
import zipfile

from windows import fingerprint


def verify_hints():
    """Use only the accepted physics fingerprint and the audited intervals."""
    baseline = json.loads(Path("reports/regression_cases.json").read_text(encoding="utf-8"))
    digest = fingerprint()
    if baseline["fingerprint"] != digest or not baseline["cases"]:
        raise SystemExit("Physics or level data changed. Re-run both sweeps and review the new windows.")
    expected = {}
    photos = {}
    with Path("reports/level_windows.csv").open(encoding="utf-8") as data:
        for row in csv.DictReader(data):
            if row["rule_version"] != baseline["version"]:
                raise SystemExit("Mismatched rules in level_windows.csv")
            if row["range_type"] == "photo":
                photos.setdefault(row["event_id"], []).append([int(row["from_tick"]), int(row["to_tick"])])
            if row["range_type"] not in ("delivered", "perfect"):
                continue
            pair = expected.setdefault(row["level_id"], [[], []])
            group = pair[int(row["range_type"] == "perfect")]
            group.append([int(row["from_tick"]), int(row["to_tick"])])
    if len(expected) != 60 or not all(a and b for a,b in expected.values()):
        raise SystemExit("Incomplete accepted windows")
    hints = Path("content/hints.gd").read_text(encoding="utf-8")
    if len(photos) != 20 or ('const PHOTO_WINDOWS := ' + json.dumps(photos) + '\n') not in hints:
        raise SystemExit("Trick shot hints differ from the accepted photo windows.")
    if ('const SOURCE := "' + digest + '"') not in hints or json.loads(hints.split("const WINDOWS := ")[1]) != expected:
        raise SystemExit("Hints differ from the accepted windows. Run tools/windows.py after reviewing both sweeps.")
    print("Validated 60 deliveries and 20 special events.", digest, flush=True)


def verify_fonts(pck):
    # A preload can survive in the source while a preset silently filters
    # the font out of the export. Check the remap and the imported data.
    for font in ("Kalam-Bold", "LilitaOne-Regular", "Outfit-Black", "Outfit-ExtraBold", "Outfit-SemiBold"):
        remap = Path(f"text/fonts/{font}.ttf.import")
        path = next(line for line in remap.read_text().splitlines() if line.startswith("path="))
        data = Path(json.loads(path[5:]).removeprefix("res://"))
        if remap.as_posix().encode() not in pck or data.read_bytes() not in pck:
            raise SystemExit(f"Missing {font} in the Web pack")
    for family in ("Kalam", "Lilita", "Outfit"):
        if Path(f"text/fonts/{family}-OFL.txt").read_bytes() not in pck:
            raise SystemExit(f"Missing {family} license in the Web pack")


def build(dest, special_orders=False, fresh=False):
    if dest.is_relative_to(Path.cwd()) or (dest.exists() and any(dest.iterdir())):
        raise SystemExit("Use a new empty directory outside this Godot project.")
    dest.mkdir(exist_ok=True, parents=True)
    godot = os.getenv("GODOT", "godot")
    def run(name, args, marker=""):
        print("Running", *args, flush=True)
        result = subprocess.run(args, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=300)
        (dest / (name+".log")).write_text(result.stdout, encoding="utf-8")
        if result.returncode or marker not in result.stdout or any(bad in result.stdout for bad in ("ERROR:", "WARNING:", "Aspect changed:")):
            print(result.stdout[-2000:])
            raise SystemExit(name+" failed. Check the log.")
        return result.stdout
    run("version", [godot, "--version"], "4.8.stable")
    run("art", [sys.executable, "tools/graphics.py", "--check"])
    base = [godot, "--headless", "--path", "."]
    run("import", base+["--import"])
    run("start", base+["--quit-after","3"])
    run("scene", base+["res://main/Main.tscn","--quit-after","3"])
    print(run("suites", base+["--script","res://tests/run_all.gd"], "PASS 7 suites"))
    run("reference", base+["--script","res://tests/level_sweep.gd","--","--level=01","--tick=150"], "Sweep attempts=1 failures=0")
    web = dest/"web"
    web.mkdir()
    verify_hints()
    preset = "Web Orders" if special_orders else "Web"
    export = run("export", base+["--export-release",preset,str(web/"index.html")])
    if fresh:
        # Both the ZIP and the optional single-file HTML use this entry point.
        index = web/"index.html"
        shell = index.read_text(encoding="utf-8")
        if shell.count('<html lang="en">') != 1 or 'hasAttribute("data-fresh")' not in shell:
            raise SystemExit("Web shell lacks playtest support")
        index.write_text(shell.replace('<html lang="en">', '<html lang="en" data-fresh>'), encoding="utf-8")
    paths = sorted(web.iterdir())
    required = {"index.html","index.js","index.pck","index.wasm"}
    sizes = {p.name:p.stat().st_size for p in paths}
    if not required.issubset(sizes) or not all(p.is_file() and p.name.startswith("index.") and p.stat().st_size for p in paths):
        raise SystemExit("Incomplete Web output")
    pck = (web/"index.pck").read_bytes()
    verify_fonts(pck)
    for prefix in ("tests/", "docs/", "reports/", "tools/", "addons/"):
        if "res://"+prefix in export or ("res://"+prefix).encode() in pck:
            raise SystemExit("Development data leaked into release: "+prefix)
    if sum(sizes.values())>50_000_000 or len(paths)>1500:
        raise SystemExit("Exceeds the package limit")
    archive = dest/"DELIVERED-web.zip"
    with zipfile.ZipFile(archive,"x",compression=zipfile.ZIP_DEFLATED,compresslevel=9) as z:
        for p in paths:
            record=zipfile.ZipInfo(p.name)
            record.external_attr=0o100644<<16
            z.writestr(record,p.read_bytes(),zipfile.ZIP_DEFLATED,9)
    with zipfile.ZipFile(archive) as z:
        if z.testzip() or set(z.namelist())!=set(sizes):
            raise SystemExit("Invalid archive")
    totals=dict(files=sizes, count=len(paths), total=sum(sizes.values()), zipped=archive.stat().st_size,
                sha256=hashlib.sha256(archive.read_bytes()).hexdigest())
    (dest/"sizes.json").write_text(json.dumps(totals,indent=2)+"\n")
    print(totals)


if __name__=="__main__":
    parser=argparse.ArgumentParser()
    parser.add_argument("destination",nargs="?",type=Path,help="New directory for Web output, ZIP and logs")
    parser.add_argument("--special-orders",action="store_true",help="Export the experimental campaign for orders 03, 05 and 07")
    parser.add_argument("--fresh",action="store_true",help="Start each playtest at level 1 and leave stored progress untouched")
    args=parser.parse_args()
    verify_hints()
    if args.destination is not None:
        build(args.destination.resolve(), args.special_orders, args.fresh)
