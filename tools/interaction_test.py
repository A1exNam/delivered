"""Local-only release checks. Instrument browser rendering without modifying the Web package."""
import json, os, sys, threading, functools, http.server
from pathlib import Path
from playwright.sync_api import sync_playwright


class Local(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *args):
        pass


# Offline instrumentation only. Probe the spot where the dark button gives way to the road.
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
            click(472,264,410)
            click(621,316,3000)
            snap("initial")
            for attempt in range(4):
                click(156,630,2470 if attempt==3 else 410)
                click(652,333,3000)
                snap("retry%d"%attempt)
            click(156,634,1050)
            snap("next")
            delays=page.evaluate("delays")
            page.reload(wait_until="domcontentloaded")
            page.wait_for_function('document.querySelector("#message")?.textContent==="" && !document.querySelector("progress")',timeout=90000)
            wait(1200)
            click(112,60)
            click(899,578)
            click(565,505)
            page.keyboard.type("2m5z",delay=120)
            page.keyboard.press("Enter")
            wait(470)
            snap("invalid")
            click(543,637)
            # Copy a known test string within this disposable browser profile.
            page.evaluate("""() => {let input=document.createElement("textarea");input.id="test-code";
                document.body.appendChild(input);input.value="b2-uq";input.focus();input.select()}""")
            page.keyboard.press("Control+c")
            wait(250)
            page.evaluate("""() => {document.querySelector("#test-code").remove();document.getElementById("canvas").focus()}""")
            wait(350)
            page.keyboard.press("Control+v")
            wait(550)
            snap("paste")
            page.keyboard.press("Enter")
            wait(550)
            snap("locked")
            click(543,637)
            page.keyboard.type("2m5x",delay=120)
            page.keyboard.press("Enter")
            wait(900)
            snap("challenge")
            browser.close()
    finally:
        server.shutdown()
(out/"interaction.json").write_text(json.dumps(dict(restart_ms_and_pixel=delays,errors=errors),indent=2)+"\n")
assert not errors,errors
assert len(delays)==5,delays
print("Inspect invalid, paste, locked, challenge and result images.")
