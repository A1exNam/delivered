"""Local Chromium endurance run. Start a loopback server first."""
import json, os, time, sys, statistics, math
from pathlib import Path
from playwright.sync_api import sync_playwright
out=Path(sys.argv[1])
out.mkdir(exist_ok=True,parents=True)
with sync_playwright() as p:
    browser=p.chromium.launch(executable_path=os.getenv('CHROMIUM','/usr/bin/chromium'), args=['--enable-unsafe-swiftshader','--disable-dev-shm-usage'])
    page=browser.new_page(viewport={'width':800,'height':450})
    errors=[]
    page.on('console',lambda msg:errors.append(msg.text) if msg.type=='error' else None)
    page.on('pageerror',lambda e:errors.append(str(e)))
    page.goto('http://127.0.0.1:8060/')
    page.wait_for_timeout(4700)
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
    while time.monotonic()-start<1200:
        click(115,66)
        for level in [7,35,38,42,49,50]:
            for i in range((level-1)//10):click(1215,149,550)
            click(178+(level-1)%5*231,244+((level-1)%10//5)*193)
            click(625,278,2490)
            click(625,278,6300)
            click(495,337)
            click(358,650)
            key()
            key()
            click(561,632)
            for i in range((level-1)//10):click(63,151,550)
        click(427,576,1400)
        key()
        click(893,578)
        click(560,210)
        click(640,634)
        for player in range(2):
            for attempt in range(3):
                if attempt==0:click(713,255,1580)
                click(553,285,5200)
                click(139,635,1560)
            if player==0:click(640,520)
        key()
        key()
        loops+=1
        page.screenshot(path=str(out/('map-%d.png'%loops)))
        print(json.dumps(sample()),flush=True)
        click(173,582)
        if time.monotonic()-start<1200:wait(3000)
    print(json.dumps({'seconds':time.monotonic()-start,'errors':errors[:10]}),flush=True)
    browser.close()
