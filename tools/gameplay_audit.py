"""Audit every legal brake time. Optional portal CSVs are read locally, never downloaded."""
import argparse
import csv
import gzip
import json
import math
import sqlite3
from collections import Counter
from itertools import combinations, groupby
from pathlib import Path
from statistics import median, quantiles

ROOT = Path(__file__).resolve().parents[1]
TICKS = range(199)


def intervals(ns):
    groups = groupby(enumerate(sorted(ns)), key=lambda a: a[1] - a[0])
    return ", ".join(f"{ticks[0]}–{ticks[-1]}" for _, items in groups
                     if (ticks := [n for i, n in items]))


def segments(windows):
    # Extend each constant run until no tick could cover one more level.
    start, common = 1, set(TICKS)
    for i, w in enumerate(windows, start=1):
        if not common & w:
            yield (start, i - 1, intervals(common))
            start, common = i, set(TICKS)
        common &= w
    yield (start, len(windows), intervals(common))


def coverage(windows):
    covered = [{i + 1 for i, w in enumerate(windows) if n in w} for n in TICKS]
    best = max(map(len, covered))
    pair = max(combinations(TICKS, 2), key=lambda p: len(covered[p[0]] | covered[p[1]]))
    first = [next((i for i, w in enumerate(windows) if n not in w), len(windows)) for n in TICKS]
    print("best single", best, [n for n in TICKS if len(covered[n]) == best],
          "best pair", pair, len(covered[pair[0]] | covered[pair[1]]))
    print("longest prefix", max(first), [n for n in TICKS if first[n] == max(first)])
    print("constant runs", list(segments(windows)))
    print("adjacent intersections", sum(bool(a & b) for a, b in zip(windows, windows[1:])),
          "median successful ticks", median(map(len, windows)))
    for k in (5, 10, 28):
        print("common", k, intervals(set.intersection(*windows[:k])))


def order_stamps(shot):
    """Apply the campaign B rubric to a physical sweep row, without running Godot."""
    address, _, stamps, _, _, events = shot[:6]
    if not stamps:
        return 0
    if address == "03":
        return stamps if "F03" in events else 0
    if address == "05":
        top_units = shot[10][0][8]
        return 3 if "F04" in events else (2 if top_units < 3 else 1)
    if address == "07":
        return 3 if "F06" in events else min(2, stamps)
    return stamps


def analyze(path):
    with (gzip.open if path.suffix == ".gz" else open)(path, "rt", encoding="utf-8") as source:
        rows = [json.loads(line) for line in source]
    with (ROOT / "docs/LEVELS.csv").open(encoding="utf-8") as source:
        levels = list(csv.DictReader(source))
    book = {(r[0], r[1]): r for r in rows}
    assert len(rows) == len(book) == 12000
    assert all((l["id"], n) in book for l in levels for n in range(-1, 199))
    data = []
    for level in levels[:50]:
        i = level["id"]
        shots = [book[i, n] for n in TICKS]
        data.append(dict(id=i, title=level["title"], cargo=level["cargo"],
                         stars="".join(str(s[2]) for s in shots),
                         orders="".join(str(order_stamps(s)) for s in shots),
                         paths="".join(s[4][0] for s in shots),
                         events={n: s[5][0] for n, s in enumerate(shots) if s[5]}))
    for goal in (1, 2, 3):
        print("\nStamps >=", goal)
        windows = [{n for n in TICKS if int(d["stars"][n]) >= goal} for d in data]
        coverage(windows)
        print("at 150", sum(150 in w for w in windows),
              "missed", [i+1 for i, w in enumerate(windows) if 150 not in w])
        if goal == 1:
            for j in (3, 6, 12):
                odds = [len(w.intersection(range(150-j, 151+j))) / (2*j+1) for w in windows]
                print("uniform ±", j, "expected successes", round(sum(odds), 3),
                      "first ten all", round(math.prod(odds[:10]), 4),
                      "first 28 all", round(math.prod(odds[:28]), 4))
    direct = [any(star != "0" and path == "d" for star, path in zip(d["stars"], d["paths"]))
              for d in data]
    alternatives = [d["id"] for d in data if any(star != "0" and path != "d"
                    for star, path in zip(d["stars"], d["paths"]))]
    print("has direct", sum(direct), "has alternate", len(alternatives), alternatives)
    fixed = [book[d["id"], 150] for d in data]
    print("150", Counter(s[2] for s in fixed), Counter(s[4] for s in fixed),
          Counter(f for s in fixed for f in s[5]))
    for k in (5, 10, 28, 50):
        flight = sum(s[9] for s in fixed[:k])
        print(k, "drive", k*2.5, "flight", round(flight, 3), "total", round(flight+k*2.5, 3))
    for ix in (0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 17, 19, 34, 41, 47, 48, 49):
        d = data[ix]
        print(d["id"], Counter(d["stars"]), "perfect", intervals(n for n in TICKS if d["stars"][n] == "3"))
    for f in sorted({f for d in data for f in d["events"].values()}):
        d = next(d for d in data if f in d["events"].values())
        ticks = [n for n, event in d["events"].items() if event == f]
        print(d["id"], f, intervals(ticks), Counter(d["stars"][n] for n in ticks))
    print("Campaign B, changed results per order")
    for row in data:
        if row["stars"] != row["orders"]:
            print(row["id"], sum(x != y for x, y in zip(row["stars"], row["orders"])),
                  "B", Counter(row["orders"]))
    coverage([{n for n in TICKS if d["orders"][n] != "0"} for d in data])
    return data


def describe(values):
    q1, med, q3 = quantiles(values, n=4, method="inclusive")
    print(len(values), "quartiles", (q1, med, q3),
          "top 10 share %", round(sum(sorted(values)[-10:]) / sum(values) * 100, 2))


def read_csv(path, **opts):
    with path.open(newline="", encoding=opts.pop("encoding", "utf-8-sig")) as stream:
        return list(csv.DictReader(stream, **opts))


def poki(folder, database):
    weeks = []
    for week in range(40, 52):
        rows = read_csv(folder / f"2026-W{week}/master.csv")
        keyed = {r["Game URL"]: r for r in rows}
        assert len(keyed) == len(rows)
        weeks.append(keyed)
    print("Poki snapshots", [len(w) for w in weeks])
    if database:
        conn = sqlite3.connect(database.resolve().as_uri()+"?mode=ro&immutable=1", uri=True)
        for w in (weeks[0], weeks[-1]):
            date = next(iter(w.values()))["Snapshot Date"]
            ratings = dict(conn.execute("SELECT url, rating_count FROM games JOIN snapshots "
                                        "USING(slug) WHERE snapshot_date=?", (date,)))
            diff = [abs(ratings[u]/int(w[u]["Total Votes"])-1) for u in ratings.keys() & w.keys()
                    if ratings[u] is not None and w[u]["Total Votes"].isdigit() and int(w[u]["Total Votes"])]
            print(date, "matched", len(diff), "within 1%", sum(x < .01 for x in diff))
        conn.close()
    common = set.intersection(*(set(w) for w in weeks))
    panel = {u: [int(w[u]["Total Votes"]) for w in weeks] for u in common
             if all(w[u]["Total Votes"].isdigit() for w in weeks)}
    clean = {u: v[-1]-v[0] for u, v in panel.items() if v == sorted(v)}
    print("common / numeric / monotonic", len(common), len(panel), len(clean))
    describe(list(clean.values()))
    print("all W51")
    describe([int(r["Total Votes"]) for r in weeks[-1].values()])
    for genre in ("Skill Games", "Arcade Games", "Puzzle Games"):
        print(genre, "in clean panel")
        describe([v for u, v in clean.items() if weeks[-1][u]["Genre"] == genre])
    for u, r in weeks[-1].items():
        if r["Game Title"] in {"Drive Mad", "Stickman Hook", "Blumgi Ball", "Blumgi Rocket",
                               "Dunkbrush", "Poor Bunny", "Bottle Flip", "Dunkers"}:
            print(r["Game Title"], r["Rating"], r["Total Votes"], clean.get(u))


def itch(path):
    # Single-byte source. All fields used to filter and count are ASCII.
    rows = read_csv(path, encoding="latin1", delimiter=";")
    assert len(rows) == len({r["Link"] for r in rows})
    html = [r for r in rows if "HTML5" in r["Platforms"].split(", ")]
    for name, group in [("entire file", rows), ("HTML5", html),
                        ("HTML5 excluding Tool", [r for r in html if r["Genre"] != "Tool"])]:
        print("itch.io", name)
        describe([int(r["RatingNumber"]) for r in group])
    for tag in ("physics", "one-button", "arcade"):
        part = [r for r in html if tag in [t.strip().lower() for t in r["Tags"].split(",")]]
        print(tag, len(part), "median", median(int(r["RatingNumber"]) for r in part) if part else None)


def cats(path):
    rows = read_csv(path)
    assert len(rows) == len({r["userid"] for r in rows})
    for day in ("retention_1", "retention_7"):
        rates = []
        variance = 0
        for version in ("gate_30", "gate_40"):
            group = [r for r in rows if r["version"] == version]
            count = sum(r[day] == "True" for r in group)
            p = count / len(group)
            print(day, version, count, len(group), round(100*p, 3))
            rates.append(p)
            variance += p*(1-p)/len(group)
        gap = rates[1] - rates[0]
        print("pp gate_40 - gate_30, approx 95% CI",
              [round(100*(gap+z*math.sqrt(variance)), 3) for z in (0, -1.96, 1.96)])


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--sweep", type=Path, default=ROOT / "reports/sweep/forward.jsonl.gz")
    parser.add_argument("--poki-weekly", type=Path)
    parser.add_argument("--poki-db", type=Path)
    parser.add_argument("--itch", type=Path)
    parser.add_argument("--cats", type=Path)
    parser.add_argument("--html", type=Path)
    args = parser.parse_args()
    levels = analyze(args.sweep)
    if args.poki_weekly:
        poki(args.poki_weekly, args.poki_db)
    if args.itch:
        itch(args.itch)
    if args.cats:
        cats(args.cats)
    if args.html:
        layout = (ROOT / "tools/timing.html").read_text(encoding="utf-8")
        args.html.write_text(layout.replace("/*LEVELS*/[]", json.dumps(levels, ensure_ascii=False)
                                            .replace("<", "\\u003c")), encoding="utf-8")
