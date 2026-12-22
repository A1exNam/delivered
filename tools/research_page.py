"""Create one offline reading copy of the Markdown audit with its interactive timing chart."""
import argparse
import base64
import html
import re
import subprocess
from pathlib import Path
parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument("map", type=Path, help="Output of gameplay_audit.py --html")
parser.add_argument("destination", type=Path, help="Standalone report, outside the project")
args=parser.parse_args()
root=Path(__file__).resolve().parents[1]
if args.destination.resolve().is_relative_to(root) or args.destination.resolve()==args.map.resolve():
    parser.error("Choose a separate output file outside the project")
doc=root/"docs/GAMEPLAY_AUDIT.md"
content=subprocess.check_output(["pandoc","--from=gfm","--to=html5","--wrap=none",str(doc)],text=True)
content=content.split('</h1>',1)[1]
content=re.sub(r'<p><a href="screenshots/ready.png".*?</p>','<div class="gallery"><a href="screenshots/ready.png">Первый заказ</a><a href="screenshots/awning.png">Кафе</a><a href="screenshots/rooms.png">Три этажа</a><a href="screenshots/delivery.png">Результат</a></div>',content)
content=content.replace('href="../','href="https://github.com/A1exNam/delivered/blob/b00287d/')
def img(rel,alt):
    uri='data:image/png;base64,'+base64.b64encode((doc.parent/rel).read_bytes()).decode()
    return '<img src="'+uri+'" alt="'+html.escape(alt,quote=True)+'">'
def photo(m):
    return '<figure><button class="zoom" title="Увеличить кадр">'+img(m[1],m[2])+'</button><figcaption>'+m[2]+'</figcaption></figure>'
content=re.sub(r'<a href="(screenshots/[^"]+\.png)">([^<]+)</a>',photo,content)
content=content.replace('<table>','<div class="measure"><table>').replace('</table>','</table></div>')
content=re.sub(r'<colgroup>.*?</colgroup>','',content,flags=re.S)
titles=re.findall(r'<h2 id="([^"]+)">([^<]+)</h2>',content)
labels=['Выводы','Повторяемость','Мастерство','Данные площадок','Литература и отзывы','План изменений','Тест с игроками','Воспроизведение']
assert len(titles)==len(labels)
idx=''.join('<a href="#'+slug+'"><span>%02d</span>'%i+labels[i]+'</a>' for i,(slug,title) in enumerate(titles))
timing=html.escape(args.map.read_text(encoding='utf-8'),quote=True)
exp='<section id="compare"><h2>Проверка на одном броске</h2><iframe title="Карта времени торможения" loading="lazy" srcdoc="'+timing+'"></iframe></section>'
content=content.replace('<h2 id="'+titles[1][0]+'">',exp+'<h2 id="'+titles[1][0]+'">')
page='''<!doctype html>
<html lang="ru"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<link rel="icon" href="data:,"><title>DELIVERED! · Исследование игровой петли</title>
<style>
*{box-sizing:border-box}html{scroll-padding-top:18px}body{margin:0;color:#183335;background:#f8f7f2;font:17px/1.65 system-ui,sans-serif}
a{color:#006c61;text-underline-offset:.17em;text-decoration-thickness:1px}a:hover{color:#b44c26}
.wrap{max-width:1260px;width:92%;margin:auto}header{background:#14383b;color:#f7f6ec;padding:24px 0 40px}
.bar{display:flex;align-items:center;justify-content:space-between;margin-bottom:25px;font-size:13px;letter-spacing:.045em;font-weight:700}
.brand{display:inline-block;font-size:21px;font-weight:900;letter-spacing:-.03em;transform:rotate(-4deg);color:#f8b950}
.hero{display:grid;grid-template-columns:1.03fr 1fr;align-items:center;gap:4%}
h1{font-size:clamp(33px,3.95vw,59px);line-height:1.05;letter-spacing:-.045em;margin:0}
.intro{margin-top:.85em;color:#e0eeea;font-size:clamp(16px,1.45vw,19px);line-height:1.5;max-width:54ch}
.go{display:inline-block;padding:10px 19px;background:#f8b950;border-radius:6px;color:#16393c;font-weight:760;text-decoration:none;font-size:16px}
figure{margin:0}figcaption{font-size:13px;font-weight:620;margin-top:.48em;line-height:1.4}header figcaption{color:#d0e7e0}
button.zoom{width:100%;display:block;border:0;padding:0;cursor:zoom-in;background:transparent}
img{display:block;width:100%;border-radius:6px}nav a{display:flex;gap:10px;text-decoration:none;align-items:baseline;color:inherit;line-height:1.4;font-size:14px;font-weight:600;padding:8px 0}nav a span{color:#597575;font-size:11px;font-weight:760}
nav{position:sticky;top:25px;height:max-content}nav strong{display:block;margin-bottom:8px;padding-bottom:9px;border-bottom:2px solid #1d4243;font-size:12px;letter-spacing:.1em}
.body{display:grid;grid-template-columns:205px minmax(0,1fr);gap:6%;margin:38px auto 80px}
article{min-width:0}p,ol,ul{max-width:78ch;margin:0 0 1.1em}li{margin-bottom:.6em}
h2,h3,h4{letter-spacing:-.035em;line-height:1.2;text-wrap:balance}
h2{font-size:clamp(27px,3vw,38px);border-top:2px solid #214344;margin:1.5em 0 .6em;padding-top:.63em}
h3{margin:1.4em 0 .55em;font-size:clamp(22px,2.1vw,28px)}h4{font-size:21px;margin-bottom:.45em}
article>p:first-of-type{font-size:15px;color:#536467}article>h2:first-of-type{margin-top:.7em}
.gallery{display:grid;grid-template-columns:repeat(2,1fr);gap:1.2em}.measure{overflow-x:auto;border-radius:7px;margin:1.3em 0 1.5em;border:1px solid #c8d4d1}
table{width:100%;font-size:15px;line-height:1.45;border-collapse:collapse;font-variant-numeric:tabular-nums;min-width:560px;text-align:left}
th,td{padding:.84em 1em;vertical-align:top}td:first-child{min-width:126px;font-weight:600}th{background:#21484b;color:white;font-size:14px;vertical-align:bottom}
td figure{width:156px;font-weight:500}tbody tr:nth-child(odd){background:#fff}tbody tr:nth-child(even){background:#edf2ee}
pre{padding:1em;background:#153436;color:white;overflow:auto;border-radius:6px;font-size:14px}code{font-size:.9em;overflow-wrap:anywhere}
dialog{width:min(96vw,1300px);padding:10px;border:0;border-radius:8px;background:#faf9f5}dialog::backdrop{background:#0d2326da}
dialog img{max-height:80vh;object-fit:contain}dialog button{display:block;margin:9px 0 0 auto;border-radius:7px;background:#17383b;color:#fff;border:0;padding:10px 16px;font:inherit;cursor:pointer}
iframe{height:min(86vh,880px);width:100%;border:1px solid #b4c2bd;border-radius:8px}
@media(max-width:960px){.body{display:block;margin-top:25px}nav{position:static;display:grid;grid-template-columns:repeat(2,1fr);gap:0 12px;margin-bottom:23px}nav strong{grid-column:1/-1}nav a{font-size:13px;padding:6px 0;gap:5px}}
@media(max-width:740px){body{font-size:16px}.hero{display:block}.hero figure{margin-top:24px}header{padding:17px 0 25px}.bar{font-size:10px;margin-bottom:18px}.brand{font-size:17px}header figcaption{font-size:12px}.gallery{gap:.7em}iframe{height:86vh}.measure{margin-right:-3vw}td,th{padding:10px}.body{margin-bottom:2em}ul,ol{padding-left:1.4em}}
@media print{nav,.go,dialog,iframe,#compare{display:none}.body,.hero,article{display:block}table{min-width:0;font-size:9pt}th{color:black;font-size:9pt}figure,tr{break-inside:avoid}body{font-size:11pt}header,.intro,header figcaption{background:white;color:black}header figure{max-width:60%}pre{white-space:pre-wrap}}
</style>
<header id="start"><div class="wrap"><div class="bar"><b class="brand">DELIVERED!</b><span>ДИЗАЙН ИГРЫ &nbsp; / &nbsp; ДЕКАБРЬ 2026</span></div>
<div class="hero"><div><h1>Почему не хочется бросать ещё раз?</h1>
<p class="intro">В версии A можно пройти 41 уровень подряд, если всегда тормозить через 2,55 с. В версии B сменить ритм придётся уже у кафе на №03.</p>
<a class="go" href="#compare">Сравнить A и B на карте ↓</a></div>
<figure><button class="zoom">'''+img('screenshots/orders-05.png','Три этажа получают по ярусу торта')+'''</button>
<figcaption>№05 · Три этажа. В A этот бросок приносит один штамп, в B — все три.</figcaption></figure>
</div></div></header><main class="wrap body"><nav><strong>В ОТЧЁТЕ</strong>'''+idx+'''<a href="#compare"><span>↗</span>Интерактивная карта</a><a href="#start"><span>↑</span>К началу</a></nav><article>'''+content+'''</article></main>
<dialog><img alt=""><button type="button">Закрыть</button></dialog>
<script>
const dialog=document.querySelector('dialog');
document.querySelectorAll('.zoom').forEach(b=>b.onclick=()=>{
 const dest=dialog.querySelector('img'),src=b.querySelector('img');dest.src=src.src;dest.alt=src.alt;dialog.showModal();
});
dialog.onclick=()=>dialog.close();
</script></html>'''
args.destination.write_text(page, encoding="utf-8")
print("Saved",args.destination)
