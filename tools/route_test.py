"""Play through the four coffees with real inputs, screenshots and the public Web save."""
import time, os, sys, json, io, threading, functools, http.server
from datetime import datetime, timedelta, timezone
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
        # A cloud can cross a single white sample while the parcel is in the air.
        card = [min(image.getpixel((round(x*scale),round(y*scale))))
                for x,y in [(323,45),(47,107),(586,300)]]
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


def hold_brake(page, device, duration_ms=600, advance=None):
    """Press and release on the field. A tap can't exercise sustained touch."""
    wait = advance or page.wait_for_timeout
    if device=="keyboard":
        page.keyboard.down("Space")
        wait(duration_ms)
        page.keyboard.up("Space")
    elif device=="touch":
        session = page.context.new_cdp_session(page)
        try:
            session.send("Input.dispatchTouchEvent",dict(type="touchStart",touchPoints=[dict(x=330,y=208,id=0)]))
            wait(duration_ms)
            session.send("Input.dispatchTouchEvent",dict(type="touchEnd",touchPoints=[]))
        finally:
            session.detach()
    else:
        page.mouse.move(330,208)
        page.mouse.down()
        wait(duration_ms)
        page.mouse.up()


def route(browser, device, destination, special_orders):
    # Issue actual button edges against a controlled browser clock so
    # waiting for a touch acknowledgement cannot extend the hold.
    brake_ms = [1900,1000,1650,750,1600,1800,1920]
    if special_orders:
        brake_ms = [1860,2100,1200,1800,1620,1870,1930]
    page = browser.new_page(viewport={"width":800,"height":450}, has_touch=device=="touch")
    errors = []
    page.on("console", lambda m:errors.append(m.text) if m.type=="error" else None)
    page.on("pageerror", lambda e:errors.append(str(e)))
    origin = datetime.now(timezone.utc)
    page.clock.install(time=origin)
    page.goto("http://127.0.0.1:8060/", wait_until="domcontentloaded")
    page.wait_for_function('document.querySelector("#message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)
    # The first van starts on its own. Let it crash and use Retry as a
    # repeatable time origin independent of loading and shader compilation.
    page.clock.pause_at(origin+timedelta(minutes=3))
    def advance(ms):
        # At most six physics ticks per render, within Godot's frame limit.
        while ms>0:
            page.clock.fast_forward(min(100,ms))
            ms-=100

    advance(9500)
    idle = wait_for_receipt(page)
    (destination/(device+"-idle.png")).write_bytes(idle)
    assert sample(idle,(71,597,109,605))<174, "Idle approach must fail"
    def press(primary=False):
        x,y = (97,394) if primary else (330,208)
        if device=="keyboard":
            page.keyboard.press("Space")
        elif device=="touch":
            page.touchscreen.tap(x,y)
        else:
            page.mouse.click(x,y)
    records = []
    for address, delay in enumerate(brake_ms,1):
        press(primary=True)
        advance(17)  # Consume Retry/Next before counting the approach.
        advance(delay)
        hold_brake(page,device,advance=advance)
        advance(3000)
        press()  # Finish the receipt animation.
        advance(100)
        name = "%s-%02d.png"%(device,address)
        shot = page.screenshot(path=str(destination/name))
        # Only Next level has the white cargo tile. Retry is solid here.
        accepted = sample(shot,(71,597,109,605))>174 and 107<sample(shot,(349,610,362,646))<142
        entry = dict(frame=name, accepted=accepted, brake_at_ms=delay, hold_ms=600)
        records.append(entry)
        print(json.dumps(entry), flush=True)
        assert accepted, (device,address,"Expected Next",errors)
    page.clock.resume()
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
        page.mouse.click(758,35)
        page.wait_for_timeout(350)
        page.mouse.click(400,331)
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
