"""Local-only release checks. Instrument browser rendering without modifying the Web package."""
import json, os, sys, threading, functools, http.server
from pathlib import Path
from playwright.sync_api import sync_playwright
from route_test import tap as tap_field, sample, wait_for_receipt


class Local(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


# Offline instrumentation only. Probe the spot where the red button gives way to the road.
probe = """
window.delays=[]; window.elapsed=null;
let gl=null;
const original=HTMLCanvasElement.prototype.getContext;
HTMLCanvasElement.prototype.getContext=function(...args){
    const c=original.apply(this,args);
    if(c && args[0]==='webgl2')gl=c;
    return c;
};
const schedule=window.requestAnimationFrame.bind(window);
const pixel=new Uint8Array(4);
window.requestAnimationFrame=fn=>schedule(t=>{
    fn(t);
    if(elapsed===null || !gl || gl.isContextLost())return;
    const previous=gl.getParameter(gl.READ_FRAMEBUFFER_BINDING);
    gl.bindFramebuffer(gl.READ_FRAMEBUFFER,null);
    gl.readPixels(35,55,1,1,gl.RGBA,gl.UNSIGNED_BYTE,pixel);
    gl.bindFramebuffer(gl.READ_FRAMEBUFFER,previous);
    if(pixel[3] && pixel[0]>65 && pixel[0]<130){
        delays.push([Math.round(performance.now()-elapsed),pixel[0]]);
        elapsed=null;
    }
});
window.addEventListener("pointerup",e=>{
    if(e.clientY>360 && e.clientY<420 && e.clientX<286)elapsed=performance.now();
},true);
"""
web=Path(sys.argv[1]).resolve()
out=Path(sys.argv[2]).resolve()
out.mkdir(parents=True,exist_ok=True)
errors=[]
with http.server.ThreadingHTTPServer(("127.0.0.1",0),functools.partial(Local,directory=web)) as server:
    threading.Thread(target=server.serve_forever,daemon=True).start()
    try:
        with sync_playwright() as pw:
            browser=pw.chromium.launch(executable_path=os.getenv("CHROMIUM","/usr/bin/chromium"),
                args=["--enable-unsafe-swiftshader","--disable-dev-shm-usage"])
            page=browser.new_page(viewport={"width":800,"height":450})
            page.on("console",lambda m:errors.append(m.text) if m.type=="error" else None)
            page.on("pageerror",lambda e:errors.append(str(e)))
            page.add_init_script(probe)
            page.goto("http://127.0.0.1:%s/"%server.server_port,wait_until="domcontentloaded")
            wait=page.wait_for_timeout
            page.wait_for_function('document.querySelector("#message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)
            wait(1100)
            def click(x,y,ms=550):
                page.mouse.click(.625*x,.625*y)
                wait(ms)
            def snap(name):
                page.screenshot(path=str(out/(name+".png")))
                print(name,page.evaluate("delays"),flush=True)
            click(148,270)
            tap_field(page,"mouse")
            opening=wait_for_receipt(page,complete=False)
            (out/"before_skip.png").write_bytes(opening)
            page.keyboard.press("Space")
            # One press must finish the receipt well before the normal
            # reveal ends, without restarting the van underneath it.
            wait_for_receipt(page,timeout=1.1)
            snap("initial")
            # Aim for the centre on the fourth try (127 driving ticks on #01).
            for attempt,delay in enumerate([600,1100,1450,round(127*1000/60)]):
                click(156,630)
                click(148,270,delay)
                tap_field(page,"mouse")
                shot=wait_for_receipt(page)
                assert (sample(shot,(71,597,109,605))>174)==(attempt==3), (attempt,delay)
                snap("retry%d"%attempt)
            click(156,634,1050)
            snap("next")
            delays=page.evaluate("delays")
            page.reload(wait_until="domcontentloaded")
            page.wait_for_function('document.querySelector("#message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)
            wait(1200)
            click(1215,57)
            click(640,500)
            click(782,580)
            click(401,502)
            snap("open_levels")
            click(340,206)
            click(640,633)
            snap("challenge")
            browser.close()
    finally:
        server.shutdown()
(out/"interaction.json").write_text(json.dumps(dict(restart_ms_and_pixel=delays,errors=errors),indent=2)+"\n")
assert not errors,errors
assert len(delays)==5,delays
print("Inspect open_levels, challenge and result images.")
