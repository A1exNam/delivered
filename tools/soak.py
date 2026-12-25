"""Local Chromium endurance run. Start a loopback server first."""
import json, os, time, sys, statistics, math
from pathlib import Path
from playwright.sync_api import sync_playwright
from route_test import hold_brake, wait_for_receipt
out=Path(sys.argv[1])
out.mkdir(exist_ok=True,parents=True)
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv('CHROMIUM','/usr/bin/chromium'), args=['--enable-unsafe-swiftshader','--disable-dev-shm-usage'])
    page=browser.new_page(viewport={'width':800,'height':450})
    errors=[]
    page.on('console',lambda msg:errors.append(msg.text) if msg.type=='error' else None)
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto('http://127.0.0.1:8060/')
    page.wait_for_function('document.querySelector("#message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)
    page.wait_for_timeout(1400)
    page.evaluate('''() => {window.framesElapsed=[]; let prev=performance.now(); function collect(){const t=performance.now();framesElapsed.push(t-prev);prev=t;requestAnimationFrame(collect)}requestAnimationFrame(collect)}''')
    cdp=page.context.new_cdp_session(page)
    cdp.send('Performance.enable')
    session=browser.new_browser_cdp_session()
    def sample():
        procs=session.send('SystemInfo.getProcessInfo')['processInfo']
        kb=0
        for proc in procs:
            if proc['type']=='renderer':
                try:
                    kb+=int(Path('/proc/%d/status'%proc['id']).read_text().split('VmRSS:')[1].split()[0])
                except Exception:pass
        perf={a['name']:a['value'] for a in cdp.send('Performance.getMetrics')['metrics']}
        raw=page.evaluate('framesElapsed.splice(0)')
        return [round(time.monotonic()-start),loops,kb,perf['Nodes'],int(perf['JSHeapUsedSize']),len(raw),round(statistics.median(raw),1),round(sorted(raw)[int(.95*(len(raw)-1))],1),len(errors)]
    def wait(n):page.wait_for_timeout(n)
    def click(x,y,delay=680):
        page.mouse.click(x*.625,y*.625)
        wait(delay)
    def key(k="Escape",delay=650):
        page.keyboard.press(k);wait(delay)
    start=time.monotonic()
    loops=0
    click(1215,57)
    click(640,530)
    while time.monotonic()-start<1200:
        # Keep the same six approaches as the campaign progresses. Selecting
        # an order from Levels includes one second of reading time.
        for delay,held in [(1900,600),(960,200),(2100,980),(1450,560),(1870,610),(350,110)]:
            click(178,244,1000+delay)
            hold_brake(page,"mouse",held)
            wait_for_receipt(page,timeout=14)
            click(1215,57)
            click(640,500)
        click(475,580,1400)
        key()
        click(782,580)
        click(560,210)
        click(640,634,2900)
        for player in range(2):
            for attempt in range(3):
                hold_brake(page,"mouse",600)
                wait_for_receipt(page,timeout=14)
                click(139,635,1900 if attempt<2 else 680)
            if player==0:click(640,520,2900)
        key()
        key()
        loops+=1
        page.screenshot(path=str(out/('map-%d.png'%loops)))
        print(json.dumps(sample()),flush=True)
        if "--once" in sys.argv[2:]:break
    print(json.dumps({'seconds':time.monotonic()-start,'errors':errors[:10]}),flush=True)
    browser.close()
