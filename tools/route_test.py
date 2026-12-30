"""Play the opening or selected pier routes using real inputs and the public Web save."""
import argparse, time, os, json, io, threading, functools, http.server
from datetime import datetime, timedelta, timezone
from pathlib import Path
from PIL import Image, ImageStat
from playwright.sync_api import sync_playwright

SITE = "http://127.0.0.1:8060"
SAVE_KEY = "delivered.coast.v1"
# Stop, brake tick, strip rank, flight, successful landing and early miss (ms).
PIER = [
    (49, 156, 0, 2910, 3840, 2550),
    (61, 97, 0, 1200, 4020, 2050),
    (86, 125, 8, 1930, 5570, 2050),
    (98, 99, 8, 3640, 4790, 2550),
    (99, 75, 8, 3310, 6100, 2050),
    (100, 64, 8, 2720, 5640, 2050),
]


class Local(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


def sample(data, region):
    gray = Image.open(io.BytesIO(data)).convert("L")
    area = tuple(round(n*gray.width/1280) for n in region)
    return ImageStat.Stat(gray.crop(area)).mean[0]


def card_visible(image):
    # A cloud can cross a single white sample while the parcel is in the air.
    scale = image.width / 1280
    return all(min(image.getpixel((round(x*scale), round(y*scale)))) > 230
               for x, y in [(323,45), (47,107), (586,300)])


def wait_for_receipt(page, *, complete=True, timeout=9, advance=None):
    """Wait for the actual card and coral button, including slow landings."""
    # Playwright's paused clock does not advance when the host sleeps.
    # Keep stepping physics while the last loose part and the UI settle.
    wait = advance or page.wait_for_timeout
    deadline = time.monotonic() + timeout
    while time.monotonic() < deadline:
        shot = page.screenshot()
        image = Image.open(io.BytesIO(shot)).convert("RGB")
        scale = image.width / 1280
        red, green, blue = image.getpixel((round(46*scale), round(632*scale)))
        action = red > 200 and green < 105 and blue < 95
        if card_visible(image) and action == complete:
            if complete:
                # Let the 300 ms entrance finish before sending input.
                wait(325)
                return page.screenshot()
            return shot
        wait(100)
    raise AssertionError("Missing complete receipt" if complete else "Missed the reveal")


def tap_at(page, device, x, y):
    """Use a complete, single input, with no delay before release."""
    if device=="keyboard":
        page.keyboard.press("Space")
    elif device=="touch":
        page.touchscreen.tap(x,y)
    else:
        page.mouse.click(x,y)


def tap(page, device, primary=False):
    x, y = (97,394) if primary else (330,208)
    tap_at(page, device, x, y)


def start_van(page, device, advance):
    tap_at(page, device, 93, 169)
    advance(17)  # Consume Start before counting the approach.


def check_parked(shot):
    # The left edge of Start van stays red in both desktop and touch layouts.
    image = Image.open(io.BytesIO(shot)).convert("RGB")
    r, g, b = image.getpixel((26,169))
    assert r>185 and g<115 and b<100, "Missing Start button"


def wait_for_game(page):
    page.wait_for_function('document.querySelector("#message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)


def read_save(page):
    return page.evaluate("key => JSON.parse(localStorage.getItem(key))", SAVE_KEY)


def start(browser, device, profile=None):
    # Seed only the new browser context. Reload must use the game's own writes.
    state = None
    if profile is not None:
        state = {"cookies": [], "origins": [{"origin": SITE, "localStorage": [
            {"name": SAVE_KEY, "value": json.dumps(profile)}]}]}
    page = browser.new_page(viewport={"width":800,"height":450}, has_touch=device=="touch",
                            storage_state=state)
    errors = []
    page.on("console", lambda m:errors.append(m.text) if m.type=="error" else None)
    page.on("pageerror", lambda e:errors.append(str(e)))
    origin = datetime.now(timezone.utc)
    page.clock.install(time=origin)
    page.goto(SITE + "/", wait_until="domcontentloaded")
    wait_for_game(page)
    page.clock.pause_at(origin+timedelta(minutes=3))
    def advance(ms):
        # At most six physics ticks per render, within Godot's frame limit.
        while ms>0:
            page.clock.fast_forward(min(100,ms))
            ms-=100
    return page, errors, advance


def route(browser, device, destination, special_orders):
    # Drive ticks at the bright spot, starting at the first moving frame.
    centers = [127,71,104,43,89,154,129]
    if special_orders:
        centers = [150,170,112,143,132,145,151]
    page, errors, advance = start(browser, device)

    # Wait longer than a full approach. A field tap must leave the van parked.
    advance(5000)
    tap(page, "touch" if device=="touch" else "mouse")
    advance(100)
    check_parked(page.screenshot(path=str(destination/(device+"-idle.png"))))
    start_van(page, device, advance)
    advance(9500)
    crash = wait_for_receipt(page, advance=advance)
    assert sample(crash,(71,597,109,605))<174, "Unbraked approach must fail"
    records = []
    for address, tick in enumerate(centers,1):
        delay = round(tick*1000/60)
        tap(page,device,primary=True)
        advance(250)
        check_parked(page.screenshot())
        start_van(page, device, advance)
        advance(delay)
        tap(page,device)
        advance(3000)
        tap(page,device)  # Finish the receipt animation.
        advance(100)
        name = "%s-%02d.png"%(device,address)
        shot = page.screenshot(path=str(destination/name))
        # Only Next level has the white cargo tile. Retry is solid here.
        accepted = sample(shot,(71,597,109,605))>174 and 107<sample(shot,(349,610,362,646))<142
        entry = dict(frame=name, accepted=accepted, brake_at_ms=delay, target_tick=tick)
        records.append(entry)
        print(json.dumps(entry), flush=True)
        assert accepted, (device,address,"Expected Next",errors)
    page.clock.resume()
    saved = None
    if not special_orders and not errors:
        # Reload on the result screen. A deferred filesystem sync used to
        # discard this final win when the tab closed immediately.
        snapshot = read_save(page)
        fresh = page.locator("html[data-fresh]").count() > 0
        if fresh:
            assert snapshot is None, (device, "Playtest wrote a save")
        else:
            assert snapshot is not None, (device, "Missing Coast progress")
            saved = sorted(snapshot["marks"])
            assert saved == sorted(["01", "27", "42", "35", "05", "36", "07"]), (device, saved)
            assert snapshot["marks"]["07"][0] == 3, (device, "Green centre missed")
        page.reload(wait_until="domcontentloaded")
        wait_for_game(page)
        page.wait_for_timeout(1500)
        assert read_save(page)==snapshot, device
        check_parked(page.screenshot(path=str(destination/(device+"-resume.png"))))
        page.mouse.click(758,35)
        page.wait_for_timeout(350)
        page.mouse.click(400,331)
        page.wait_for_timeout(550)
        page.screenshot(path=str(destination/(device+"-progress.png")))
    page.close()
    return dict(device=device, attempts=records, errors=errors, saved=saved,
                completed=sum(int(r["accepted"]) for r in records))


def aim_at_green(page, advance, parked, tick):
    # The 800x450 close-up shows the live, sub-tick wheel position. The
    # renderer can start at different fractions of a tick after a reload.
    strip = Image.open(io.BytesIO(parked)).convert("RGB")
    green = [x for x in range(strip.width) if strip.getpixel((x, 405)) == (33, 244, 134)]
    assert green, "Missing green brake zone"
    center = (green[0] + green[-1]) / 2
    advance(round((tick - 3) * 1000 / 60))
    for _ in range(7):
        shot = page.screenshot()
        image = Image.open(io.BytesIO(shot)).convert("RGB")
        dot = [x for x in range(image.width) if min(image.getpixel((x, 414))) > 240]
        if dot:
            position = (dot[0] + dot[-1]) / 2
            if abs(position - center) <= len(green) * .38:
                return shot
            assert position < center, ("Drove past green", position, center)
        advance(16)
    raise AssertionError("Wheel marker never reached green")


def pier_route(browser, destination, stop, tick, rank, flight, landing, miss):
    # From stop 49 onward all earlier IDs are 01..stop-1, in map order or not.
    marks = {f"{i:02}": [3, 0, 0, 0] for i in range(1, stop)}
    page, errors, advance = start(browser, "keyboard", {"marks": marks, "strip": rank})

    def snap(name):
        return page.screenshot(path=str(destination / f"{stop:02}-{name}.png"))

    def check_miss(name, settled):
        advance(settled)
        assert not card_visible(Image.open(io.BytesIO(snap(name))).convert("RGB")), (stop, name, "Covered landing")
        # Allow the card to fade in, but catch a second hold after rest.
        advance(850)
        assert card_visible(Image.open(io.BytesIO(page.screenshot())).convert("RGB")), (stop, name, "Idle after landing")
        advance(4000)
        wait_for_receipt(page, advance=advance)

    advance(300)
    parked = snap("start")
    check_parked(parked)
    start_van(page, "keyboard", advance)
    tap(page, "keyboard")  # Miss early, then retry from a parked van.
    check_miss("miss", miss)
    if stop == 100:
        # Brake beyond the old right edge. The castle must reach the street
        # before the receipt, even with the camera at the far end of the pier.
        tap(page, "keyboard")
        advance(100)
        start_van(page, "keyboard", advance)
        advance(7000)
        tap(page, "keyboard")
        check_miss("late-miss", 1900)
    assert read_save(page)["marks"] == marks, (stop, "Miss changed the scores")
    tap(page, "keyboard")
    advance(100)
    check_parked(page.screenshot())
    start_van(page, "keyboard", advance)
    aim = aim_at_green(page, advance, parked, tick)
    (destination / f"{stop:02}-aim.png").write_bytes(aim)
    tap(page, "keyboard")
    advance(flight)
    snap("flight")
    advance(landing - flight)
    snap("landing")
    tap(page, "keyboard")
    advance(120)
    snap("receipt")

    snapshot = read_save(page)
    scores = snapshot["marks"].copy()
    result = scores.pop(f"{stop:02}", None)
    assert result and result[0] == 3, (stop, result, errors)
    assert scores == marks and snapshot["strip"] == rank, (stop, "Progress changed")
    page.clock.resume()
    page.reload(wait_until="domcontentloaded")
    wait_for_game(page)
    page.wait_for_timeout(1500)
    assert read_save(page) == snapshot, (stop, "Save changed on reload")
    check_parked(snap("resume"))
    page.close()
    assert not errors, (stop, errors)
    return dict(stop=stop, target_tick=tick, rank=rank, stars=result[0],
                saved=len(snapshot["marks"]), reloaded=True, errors=errors)


if __name__=="__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("web", type=Path)
    parser.add_argument("out", type=Path)
    mode = parser.add_mutually_exclusive_group()
    mode.add_argument("--special-orders", action="store_true", help="Use the B export")
    mode.add_argument("--pier", action="store_true", help="Check late routes on a normal export")
    args = parser.parse_args()
    web = args.web.resolve()
    out = args.out.resolve()
    out.mkdir(exist_ok=True,parents=True)
    with http.server.ThreadingHTTPServer(("127.0.0.1",8060),functools.partial(Local,directory=web)) as server:
        threading.Thread(target=server.serve_forever,daemon=True).start()
        try:
            with sync_playwright() as pw:
                browser=pw.chromium.launch(executable_path=os.getenv("CHROMIUM","/usr/bin/chromium"),
                    args=["--enable-unsafe-swiftshader","--disable-dev-shm-usage"])
                reports=[]
                if args.pier:
                    for case in PIER:
                        reports.append(pier_route(browser, out, *case))
                        print(json.dumps(reports[-1]), flush=True)
                        (out/"pier.json").write_text(json.dumps(reports,indent=2)+"\n")
                else:
                    for device in ["keyboard","mouse","touch"]:
                        reports.append(route(browser, device, out, args.special_orders))
                        (out/"routes.json").write_text(json.dumps(reports,indent=2)+"\n")
                    assert all(not r["errors"] and r["completed"]==7 for r in reports)
                    print("All three input methods reached Next #08. Check the final screenshots.")
                browser.close()
        finally:
            server.shutdown()
