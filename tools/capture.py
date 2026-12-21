"""Build a separate regression copy and photograph real simulation output via WebGL."""
import tempfile, pathlib, os, sys, shutil, json, subprocess, threading, functools, http.server
from playwright.sync_api import sync_playwright
from pathlib import Path
src=Path.cwd()
dest=Path(sys.argv[1]).resolve()
dest.mkdir(parents=True,exist_ok=True)
stage=Path(tempfile.mkdtemp(prefix='snap-',dir=dest.parent))
work=stage/'source'
shutil.copytree(src,work,ignore=shutil.ignore_patterns('.git','.godot','__pycache__','*.log','*.zip'))
def patch(path,old,new):
    p=work/path
    assert old in p.read_text()
    p.write_text(p.read_text().replace(old,new))
patch('project.godot','res://main/Main.tscn','res://tests/Capture.tscn')
patch('export_presets.cfg','tests/*,','')
cases=json.load(open('reports/regression_cases.json'))['cases']
def shot(name,id,reason):
    c=next(c for c in cases if c['level']==id and c['reason']==reason and c['middle'])
    return [name,id,c['tick'],c['hash']]
seq=[['ready'],['flight'],shot('delivery','01','perfect'),['trick_start'],
     shot('trick_fish','01','F01'),['trick_wedding'],shot('fish','01','F01'),['receipt'],['photo_options']]
for k in range(2,21):
    if k==5:seq.append(['coffee'])
    id='F%02d'%k
    level=next(c['level'] for c in cases if c['reason']==id)
    seq.append(shot(id,level,id))
    if k in (4,5,6,15,16):seq.append(['card_'+id])
seq+=[shot('fridge','16','perfect'),['map'],['album'],['garage'],['challenge'],['code'],['duel']]
(work/'tests/capture_list.gd').write_text('extends RefCounted\nconst CASES='+json.dumps(seq)+'\n')
if len(sys.argv)>2 and sys.argv[2]=='--replace':
    from PIL import Image,ImageDraw
    paths=['van/truck_body','cargo/cake/tier_top','cargo/fridge/door','room/shutter_left','ui/button_primary']
    for i,name in enumerate(paths):
        path=work/'art'/(name+'.png')
        im=Image.open(path)
        v=Image.new('RGBA',im.size,(243,32,119,255))
        v.putalpha(im.getchannel('A'))
        if i==0:v=v.resize((2*im.width,2*im.height))
        v.save(path)
    def digest():
        import hashlib
        return [hashlib.sha256((work/'art'/(name+'.png')).read_bytes()).hexdigest() for name in paths]
    custom=digest()
    subprocess.run([sys.executable,'tools/graphics.py'],cwd=work,check=True)
    assert custom==digest()
    assert subprocess.run([sys.executable,'tools/graphics.py','--restore','van/truck_body'],cwd=work).returncode!=0
    seq=[seq[0],seq[-7]]
    (work/'tests/capture_list.gd').write_text('extends RefCounted\nconst CASES='+json.dumps(seq)+'\n')
web=stage/'web';web.mkdir()
for op in [['--import'],['--export-release','Web',str(web/'index.html')]]:
    run=subprocess.run(['godot','--headless',*op],cwd=work,stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,timeout=240)
    (stage/(op[0]+'.log')).write_text(run.stdout)
    assert not run.returncode and 'ERROR:' not in run.stdout,(stage,run.stdout[-600:])
if len(sys.argv)>2:
    for name in paths:
        path=Path('art',name+'.png.import')
        assert (src/path).read_bytes()==(work/path).read_bytes()
    print('Custom files protected. Five UIDs preserved.')
    subprocess.run(['godot','--headless','--script','tests/campaign_run.gd'],cwd=work,check=True)
class Local(http.server.SimpleHTTPRequestHandler):
    def log_message(self,*a):pass
server=http.server.ThreadingHTTPServer(('127.0.0.1',0),functools.partial(Local,directory=web))
threading.Thread(target=server.serve_forever,daemon=True).start()
with sync_playwright() as pw:
    b=pw.chromium.launch(executable_path=os.getenv('CHROMIUM','/usr/bin/chromium'),args=['--enable-unsafe-swiftshader'])
    page=b.new_page(viewport={'width':1280,'height':720})
    messages=[]
    def record(msg):
        if msg.type!='warning':
            print(msg.text[:240],flush=True);messages.append(msg.text)
    page.on('console',record)
    page.goto('http://127.0.0.1:%s/'%server.server_port)
    for row in seq:
        for i in range(180):
            if 'QA_FRAME '+row[0] in messages:break
            page.wait_for_timeout(140)
        else:raise RuntimeError(row)
        page.wait_for_timeout(150)
        page.screenshot(path=str(dest/(row[0]+'.png')))
        page.keyboard.press('Enter')
    page.wait_for_timeout(600)
    b.close()
    assert not any('ERROR:' in m or 'DIFF ' in m for m in messages)
    assert 'QA_FINISHED %d checks=true'%len(seq) in messages
server.shutdown()
print('Captured',len(seq),'in',dest)
