"""Play five orders (seven with --special-orders) with real inputs. No Godot debug API, only HTTP and screenshots."""
import time, os, sys, json, io, threading, functools, http.server
from pathlib import Path
from PIL import Image, ImageStat
from playwright.sync_api import sync_playwright


class Local(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def sample(data, region):
    gray = Image.open(io.BytesIO(data)).convert("L")
    area = tuple(round(n*gray.width/1280) for n in region)
    return ImageStat.Stat(gray.crop(area)).mean[0]


def route(browser, device, destination, delays):
    page = browser.new_page(viewport={"width":800,"height":450}, has_touch=device=="touch")
    errors = []
    page.on("console", lambda m:errors.append(m.text) if m.type=="error" else None)
    page.on("pageerror", lambda e:errors.append(str(e)))
    page.goto("http://127.0.0.1:8060/", wait_until="domcontentloaded")
    page.wait_for_function('document.querySelector("#message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)
    page.wait_for_timeout(1450)
    def press(primary=False):
        x,y = (97,394) if primary else (330,208)
        if device=="keyboard":
            page.keyboard.press("Space")
        elif device=="touch":
            page.touchscreen.tap(x,y)
        else:
            page.mouse.click(x,y)
    records = []
    for address,delay in enumerate(delays,1):
        for trial in range(3):
            start = time.monotonic()
            press(address>1 or trial>0)
            bound = None
            if address>1 or trial>0:
                page.wait_for_timeout(75)
                for _ in range(4):
                    shot = page.screenshot()
                    # The coral primary button is gone, so the new attempt is visible.
                    if sample(shot, (42,604,80,659))<108:
                        bound=round((time.monotonic()-start)*1000)
                        break
            page.wait_for_timeout(max(0,delay-(time.monotonic()-start)*1000))
            press()
            page.wait_for_timeout(3590)
            name = "%s-%02d-%d.png"%(device,address,trial)
            shot = page.screenshot(path=str(destination/name))
            # Only Next level has the white cargo tile. Retry is solid here.
            accepted = sample(shot,(71,597,109,605))>174 and 107<sample(shot,(349,610,362,646))<142
            entry = dict(frame=name, accepted=accepted, next_seen_by_ms=bound)
            records.append(entry)
            print(json.dumps(entry), flush=True)
            if accepted:
                break
        if not accepted:
            break
    saved = None
    if len(delays)==5 and not errors:
        def read_save():
            return page.evaluate("JSON.parse(localStorage.getItem('delivered.coast.v1'))")
        # Reload on the result screen. A deferred filesystem sync used to
        # discard this final win when the tab closed immediately.
        snapshot = read_save()
        saved = sorted(snapshot["marks"])
        assert saved == sorted(["01", "27", "42", "35", "05"]), (device, saved)
        page.reload(wait_until="domcontentloaded")
        page.wait_for_function('document.querySelector("#message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)
        page.wait_for_timeout(1500)
        assert read_save()==snapshot, device
        page.screenshot(path=str(destination/(device+"-resume.png")))
        page.mouse.click(69,35)
        page.wait_for_timeout(550)
        page.screenshot(path=str(destination/(device+"-progress.png")))
    page.close()
    return dict(device=device, attempts=records, errors=errors, saved=saved,
                completed=sum(int(r["accepted"]) for r in records))


if __name__=="__main__":
    delays = [1690,1200,2430,1550,2390]
    if "--special-orders" in sys.argv[3:]:
        delays = [2460,2700,1800,2400,2220,2470,3060]
    web = Path(sys.argv[1]).resolve()
    out = Path(sys.argv[2]).resolve()
    out.mkdir(exist_ok=True,parents=True)
    with http.server.ThreadingHTTPServer(("127.0.0.1",8060),functools.partial(Local,directory=web)) as server:
        threading.Thread(target=server.serve_forever,daemon=True).start()
        try:
            with sync_playwright() as pw:
                browser=pw.chromium.launch(executable_path=os.getenv("CHROMIUM","/usr/bin/chromium"),
                    args=["--enable-unsafe-swiftshader","--disable-dev-shm-usage"])
                reports=[]
                for device in ["keyboard","mouse","touch"]:
                    reports.append(route(browser, device, out, delays))
                    (out/"routes.json").write_text(json.dumps(reports,indent=2)+"\n")
                browser.close()
        finally:
            server.shutdown()
    assert all(not r["errors"] and r["completed"]==len(delays) for r in reports)
    print(f"All three input methods reached Next level #{len(delays)+1:02d}. Check the final screenshots.")
