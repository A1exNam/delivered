"""Off-platform checks, loopback HTTP, no service calls or in-game telemetry."""
import os, sys, json, shutil, time, statistics, threading, functools, http.server, tempfile, math
from pathlib import Path
from playwright.sync_api import sync_playwright
from PIL import Image,ImageStat
from route_test import tap as tap_field, wait_for_receipt
web=Path(sys.argv[1]).resolve()
dest=Path(sys.argv[2]).resolve()
dest.mkdir(parents=True,exist_ok=True)
stage=Path(tempfile.mkdtemp(prefix='webtest-',dir=dest.parent))
shutil.copytree(web,stage/'games'/'delivered')
(stage/'index.html').write_text('<html><head><link rel="icon" href="data:,"></head><body style="margin:0;background:#555"><iframe style="border:0;width:100%;height:100%" src="./games/delivered/index.html"></iframe></body></html>')
class Local(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a):
        if "404" in str(a):print("server",self.path,a,flush=True)
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(Local,directory=stage))
threading.Thread(target=server.serve_forever,daemon=True).start()
url='http://127.0.0.1:%s/'%server.server_port
errors=[];external=[];records=[];results={}
def frames(label):
    times=frame.evaluate('window.bench.splice(0)')
    if not times:return
    stats=[len(times),round(statistics.median(times),2),round(sorted(times)[math.floor(.95*(len(times)-1))],2)]
    results[label]=stats
    print(label,stats,flush=True)
def snap(name):
    page.wait_for_timeout(480)
    path=dest/(name+'.png')
    page.screenshot(path=str(path),timeout=20000,scale='css')
    im=Image.open(path)
    assert ImageStat.Stat(im.convert('L')).stddev[0]>11,name
    print(name,im.size,flush=True)
def tap(x,y,delay=750):
    page.touchscreen.tap(x*width/1280,y*height/720)
    page.wait_for_timeout(delay)
def storage():
    return frame.evaluate('''async()=>[Object.keys(localStorage),Object.keys(sessionStorage),document.cookie,(await indexedDB.databases()).map(x=>x.name)]''')
with sync_playwright() as pw:
    b=pw.chromium.launch(executable_path=os.getenv('CHROMIUM','/usr/bin/chromium'),args=['--enable-unsafe-swiftshader','--disable-dev-shm-usage'])
    results['chromium']=b.version
    for dpr in [1,2]:
        width,height=800,450
        page=b.new_page(viewport={'width':width,'height':height},device_scale_factor=dpr,has_touch=True)
        page.on('console',lambda msg:errors.append(msg.text) if msg.type=='error' else None)
        page.on('pageerror',lambda e:errors.append(str(e)))
        page.on('request',lambda r:external.append(r.url) if not r.url.startswith((url,'blob:','data:')) else None)
        page.on('response',lambda r:records.append((r.url.split('/')[-1],r.status,r.headers.get('content-type'))))
        if dpr==2:
            page.add_init_script('''for(const k of ['indexedDB','localStorage','sessionStorage']) Object.defineProperty(window,k,{get:()=>{throw new Error('Storage disabled')}})''')
        page.add_init_script('''window.bench=[];window.audioStates=[];window.taps=[];window.peak=0;
        const connect=AudioNode.prototype.connect;
        AudioNode.prototype.connect=function(destination,...args){
            const r=connect.call(this,destination,...args);
            if(destination instanceof AudioDestinationNode) {
                const meter=this.context.createAnalyser();
                meter.fftSize=2048;
                connect.call(this,meter);
                window.taps.push([meter,new Float32Array(meter.fftSize)]);
            }
            return r;
        };
        function meterRead(){
            for(const [meter,data] of window.taps){
                meter.getFloatTimeDomainData(data);
                for(const v of data)peak=Math.max(peak,Math.abs(v));
            }
            requestAnimationFrame(meterRead);
        }requestAnimationFrame(meterRead);

        const Audio=window.AudioContext; window.AudioContext=class extends Audio{constructor(opts){super(opts);window.audioStates.push(this)}};
        let prev=performance.now(); function collect(){const t=performance.now();bench.push(t-prev);prev=t;requestAnimationFrame(collect)}requestAnimationFrame(collect)''')
        cdp=page.context.new_cdp_session(page)
        transferred={}
        names={}
        cdp.on("Network.responseReceived", lambda e:names.update({e["requestId"]:e["response"]["url"]}))
        cdp.on("Network.loadingFinished",lambda e:transferred.update({e["requestId"]:e["encodedDataLength"]}))
        cdp.send('Network.enable')
        cdp.send('Network.setCacheDisabled',{'cacheDisabled':True})
        if dpr==1:
            cdp.send('Network.emulateNetworkConditions',{'offline':False,'latency':35,'downloadThroughput':12500000,'uploadThroughput':2500000})
        start=time.monotonic()
        page.goto(url,timeout=90000,wait_until='domcontentloaded')
        frame=page.frames[-1]
        frame.wait_for_function('document.getElementById("message")?.textContent==="" && !document.querySelector("progress") && !!document.querySelector("#canvas")',timeout=90000)
        results['loaded_dpr%d'%dpr]=round(time.monotonic()-start,3)
        print('loaded',dpr,results['loaded_dpr%d'%dpr],flush=True)
        # Web must rasterize text at the backing resolution. A CSS-sized
        # buffer stretched by the browser looks blurry on dense displays.
        frame.wait_for_function("""() => {
            const c = document.getElementById("canvas")
            return c.clientWidth > 0 && c.width === Math.round(c.clientWidth * devicePixelRatio)
                && c.height === Math.round(c.clientHeight * devicePixelRatio)
        }""", timeout=15000)
        results["canvas_dpr%d"%dpr]=frame.locator("#canvas").evaluate("c => [c.width,c.height]")
        assert results["canvas_dpr%d"%dpr]==[width*dpr,height*dpr]
        if dpr==1:results['before']=storage()
        frame.evaluate('bench.length=0')
        for w,h in [(800,450),(821,462),(907,510),(1077,606),(1216,684),(1280,720),(1366,768),(667,375)]:
            page.set_viewport_size({'width':w,'height':h})
            snap('ready_%d_%d'%(w,dpr))
        page.set_viewport_size({'width':800,'height':450})
        page.wait_for_timeout(800)
        results["before_peak_%d"%dpr]=frame.evaluate("peak")
        # Automatic driving can already have ended while measuring resizes.
        # Enter the map via Pause and select the cake for a fresh approach.
        tap(1215,57)
        tap(640,500)
        snap('routes_%d'%dpr)
        frame.evaluate('bench.length=0')
        tap(179,239,3383)
        frames('drive_%d'%dpr)
        tap_field(page,'touch')
        wait_for_receipt(page)
        frames('landing_%d'%dpr)
        snap('result_%d'%dpr)
        results["after_peak_%d"%dpr]=frame.evaluate("peak")
        results['audio_%d'%dpr]=frame.evaluate('audioStates.map(x=>[x.state,x.sampleRate])')
        if dpr==1:
            tap(1199,57)
            tap(640,500)
            tap(475,580)
            snap('garage')
            frame.evaluate('bench.length=0')
            page.wait_for_timeout(3000)
            frames('garage')
            results['after']=storage()
            results['transfer']=frame.evaluate('performance.getEntriesByType("resource").map(e=>[e.name.split("/").pop(),e.transferSize])')
            results["cdp_bytes"]={name.split("/")[-1]:transferred.get(key,0) for key,name in names.items() if "/games/delivered/" in name}
            tap(74,70)
            tap(172,580)
            page.wait_for_timeout(700)
            page.set_viewport_size({'width':450,'height':800})
            snap('portrait')
            page.set_viewport_size({'width':800,'height':450})
            snap('returned')
            page.reload(wait_until='domcontentloaded')
            frame=page.frames[-1]
            frame.wait_for_function('document.getElementById("message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)
            page.wait_for_timeout(1200)
            tap(1215,57)
            tap(640,500)
            snap('saved')
            tap(179,239,250)
            page.set_viewport_size({'width':1000,'height':450})
            page.wait_for_timeout(650)
            page.touchscreen.tap(22,200)
            snap('letterbox')
            page.set_viewport_size({'width':800,'height':450})
            page.wait_for_timeout(800)
            frame.locator('#canvas').focus()
            page.keyboard.down('Space')
            page.wait_for_timeout(700)
            snap('held')
            page.evaluate("document.body.tabIndex=0; document.body.focus()")
            page.keyboard.up('Space')
            page.wait_for_timeout(750)
            snap('blurred')
            # Keep keyboard focus outside the iframe for 30 real seconds.
            page.wait_for_timeout(30000)
            frame.locator('#canvas').focus()
            snap('refocused')
            results['scroll']=frame.evaluate('[scrollX,scrollY]')
            tap(640,200)
            snap('resume')
            tap_field(page,'keyboard')
            snap('second_press')
        page.close()
    b.close()
server.shutdown()
results.update(errors=errors,external=external,requests=records)
(dest/'browser.json').write_text(json.dumps(results,indent=2)+'\n')
print(json.dumps(results,ensure_ascii=False),flush=True)
assert results['before'][1:]==results['after'][1:]
assert results['before'][0]==[] and results['after'][0]==['delivered.coast.v1']
assert not external and not errors and all(s==200 for n,s,t in records)
assert any(n.endswith('.wasm') and t=='application/wasm' for n,s,t in records)
for dpr in [1,2]:
    assert results["before_peak_%d"%dpr]==0
    assert results["after_peak_%d"%dpr]>0
    assert any(state=="running" for state,rate in results["audio_%d"%dpr])
