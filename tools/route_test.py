"""Play through the four coffees with real inputs, screenshots and the public Web save."""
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


def wait_for_receipt(page, *, complete=True, timeout=9):
    """Wait for the actual card and coral button, including slow landings."""
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        shot = page.screenshot()
        image = Image.open(io.BytesIO(shot)).convert("RGB")
        scale = image.width / 1280
        card = image.getpixel((round(323*scale), round(45*scale)))
        red, green, blue = image.getpixel((round(46*scale), round(632*scale)))
        action = red > 200 and green < 105 and blue < 95
        if min(card) > 230 and action == complete:
            if complete:
                # Let the 300 ms entrance finish before sending input.
                page.wait_for_timeout(325)
                return page.screenshot()
            return shot
        page.wait_for_timeout(100)
    raise AssertionError("Missing complete receipt" if complete else "Missed the reveal")


def route(browser, device, destination, special_orders):
    # Midpoints of the seven launch windows, in real time at 60 ticks/s.
    delays = [2500,1580,2240,1360,2210,2400,2530]
    if special_orders:
        delays = [2460,2700,1800,2400,2220,2470,2530]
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
            page.wait_for_timeout(2500)
            wait_for_receipt(page)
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
    if not special_orders and not errors:
        def read_save():
            return page.evaluate("JSON.parse(localStorage.getItem('delivered.coast.v1'))")
        # Reload on the result screen. A deferred filesystem sync used to
        # discard this final win when the tab closed immediately.
        snapshot = read_save()
        fresh = page.locator("html[data-fresh]").count() > 0
        if fresh:
            assert snapshot is None, (device, "Playtest wrote a save")
        else:
            assert snapshot is not None, (device, "Missing Coast progress")
            saved = sorted(snapshot["marks"])
            assert saved == sorted(["01", "27", "42", "35", "05", "36", "07"]), (device, saved)
            assert snapshot["marks"]["07"][0] == 3, (device, "Missing saucer delivery")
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
    special_orders = "--special-orders" in sys.argv[3:]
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
                    reports.append(route(browser, device, out, special_orders))
                    (out/"routes.json").write_text(json.dumps(reports,indent=2)+"\n")
                browser.close()
        finally:
            server.shutdown()
    assert all(not r["errors"] and r["completed"]==7 for r in reports)
    print("All three input methods reached Next #08. Check the final screenshots.")
