"""Compile immutable v1 level, cargo, reaction and challenge catalogs."""
import json, csv, hashlib
from pathlib import Path
orders, photos=json.loads(Path('tools/orders.json').read_text())
alphabet='23456789ABCDEFGHJKLMNPQRSTUVWXYZ'
def code(i):
    n=(137*i+611)%32768
    a,b,c=n>>10,n>>5&31,n&31
    return ''.join(alphabet[j] for j in (a,b,c,(7*a+11*b+13*c+5)%32))
def q(v):return json.dumps(v,ensure_ascii=False)
def save(file,typ,data,cargo=''):
    p=Path('content',file+'.tres');p.parent.mkdir(parents=True,exist_ok=True)
    s='[gd_resource type="Resource" script_class="%s" format=3]\n\n'%typ
    s+='[ext_resource type="Script" path="res://data/%s_spec.gd" id="1"]\n'%typ[:-4].lower()
    if cargo:s+='[ext_resource type="Resource" path="res://content/cargo/%s.tres" id="2"]\n'%cargo
    s+='\n[resource]\nscript = ExtResource("1")\n'
    if cargo:s+='cargo = ExtResource("2")\n'
    p.write_text(s+''.join('%s = %s\n'%(k,q(v)) for k,v in data.items()))
profiles={
'CA':['Wedding Cake',112,100,1,1,1,10,3,0,150,'tier_top',6,'icing',['tier_bottom','tier_middle','tier_top']],
'CF':['100 Coffees',126,68,1.01,.99,1,8,100,0,150,'tray',9,'paper',['tray','cup_row','cup']],
'TV':['Big Screen',124,76,1.02,1,1,12,2,.65,150,'body',12,'glass',['body','stand']],
'FR':['Refrigerator',76,128,.97,1.03,1,9,2,1.1,153,'body',28,'metal',['body','door']],
'AQ':['Empty Aquarium',110,80,.99,1.01,1,8,2,0,150,'base',11,'glass',['base','spring']],
'PN':['Grand Piano',136,96,.96,1.04,1,10,4,0,150,'body',44,'wood',['body','lid','leg','leg']],
'SO':['Sofa',152,76,1.01,1,1,12,3,.9,148,'body',22,'fabric',['body','cushion','cushion']],
'BA':['Balloon Bouquet',96,128,.93,.87,.82,13,3,0,150,'weight',1,'rubber',['weight','bunch','bunch','bunch']],
'PZ':['50 Pizzas',110,106,1.02,1,1,10,50,0,150,'box',8,'paper',['bundle']*5],
'EG':['Giant Egg',70,92,1,.99,1,18,1,0,150,'capsule',6,'shell',['whole','chick']],
'DU':['Rubber Duck',104,90,1,.98,.98,15,2,0,150,'body',2,'rubber',['body','crown']],
'PO':['Inflatable Pool',96,62,1,1.01,1,12,2,0,150,'valve',4,'rubber',['valve','left','right']]}
for c,v in profiles.items():save('cargo/'+c,'CargoSpec',dict(id=c,**dict(zip('title w h kx ky kg angle_limit units spin neutral core mass material parts'.split(),v))))
routes=['Wedding Run','Morning Rush','Dinner & TV','Moving In','Handle With Care','Pool Party','Heavy Notes','Up in the Air','In Transit','The Penthouse']
districts=['Happy Suburbs','Downtown','Rich Hills','Construction Site','Absolute Chaos']
rewards=['Heart decal','Double horn','Pizza decal','Window stamp','Racing stripe','Squeaky horn','Music stamp','Balloon decal','Checkered wrap','Wing stamp','Corner frame','Perforated frame','Double frame','Ribbon frame']
hints=['Give the fish a taste.','Find the other couple.','Bounce off the awning.','One tier on every plate.','Lose just one cup.','Catch the last cup.','Share exactly ten downstairs.','Crack the screen and deliver.','Leave the door outside.','Cover the lamp upside down.','Ride the lift into the room.','Park on the umbrella.','Hatch before the nest.','Keep the crown downstairs.','Inflate against the arch.','Play three different notes.','Land with one bunch.','Catch a bus moving away.','Send the last cup late.','Perfect. No detours.']
daily='03 07 F03 13 16 R01 21 24 27 F05 29 31 R05 35 36 F11 40 42 45 R09 47 F08 49 50 05 F14 19 30 43 F20'.split()
# Room arrays contain address, center, opening, surface, top, start and end relative to the portal.
lower={1:[['2B',490,170,'tank',483,14,240]],2:[['3A',422,160,'balcony',480,0,235]],5:[['3B',365,145,'plate2',421,-65,110],['2B',518,145,'plate3',568,-174,20]],8:[['3C',460,160,'net',512,0,220]],10:[['2B',460,156,'cloth',514,8,224]],12:[['3P',431,178,'balcony',495,-89,180]],13:[['2T',473,168,'antenna',518,12,224]],21:[['2S',477,162,'umbrella',511,-61,169]],27:[['2D',479,166,'water',529,-21,230]],32:[['2G',461,164,'canopy',499,-50,199]],40:[['3S',454,190,'net',518,0,220]],42:[['S2',503,160,'bench',550,0,205]],50:[['3B',372,142,'balcony',416,0,224],['2B',523,144,'tank',508,14,240]],51:[['3B',253,180,'cloth',320,14,210]]}
def fx(kind,x,y,width=0,*values):return [kind,x,y,width,*values]
f={
2:[fx('lip',942,260,38)],3:[fx('awning',824,393,174,-7,.78,0)],
5:[fx('split',916,263,58),fx('split2',951,286,38)],
7:[fx('rail',938,327,42)],8:[fx('fan',609,95,181,0,-360,256)],
10:[fx('awning',816,411,164,-4,.78,0)],12:[fx('slice',922,287,58)],
13:[fx('antenna',937,461,45)],15:[fx('awning',801,405,168,-5,.78,0)],
17:[fx('hinge',948,136,32)],18:[fx('lift',878,404,188,94,2.3,.4),fx('sign',830,552,160)],
19:[fx('flip',920,343,60)],20:[fx('lift',880,421,196,115,2.4,1.5)],
21:[fx('awning',811,413,152,-4,.71,0)],22:[fx('lip',938,333,42)],
24:[fx('fan',605,116,188,-90,-310,250),fx('edge',902,320,74),fx('net',828,514,140)],
27:[fx('pad',807,403,115,0,.82,70)],29:[fx('pin',953,314,26)],
30:[fx('pad',730,400,115,1,.82,40),fx('pad',900,338,115,-4,.82,95)],
32:[fx('awning',815,400,160,-3,.72,0),fx('canopy',909,487,75)],
33:[fx('arm',820,113,145,80,2.8,.7)],34:[fx('lift',874,414,191,122,2.4,2.2)],
35:[fx('pad',685,409,115,0,.82,32),fx('awning',860,376,147,-5,.76,63)],
37:[fx('pin',905,160,29),fx('fan',610,92,180,115,185,276)],
38:[fx('arm',788,123,128,67,2.9,1.6),fx('needles',788,160,128,67,2.9,1.6)],
39:[fx('fan',601,95,126,110,-290,248),fx('fan',746,95,130,-160,150,248)],
40:[fx('lift',877,412,191,114,2.4,.9),fx('arm',810,122,121,70,3,1.1)],
43:[fx('net',814,180,76)],45:[fx('fan',625,110,153,-135,220,280)],
47:[fx('awning',803,405,178,-4,.78,45),fx('arm',813,115,133,75,2.6,1.5)],
48:[fx('lift',874,414,188,112,2.4,.6),fx('fan',602,104,161,80,-270,249)],
49:[fx('awning',802,414,168,-4,.78,40),fx('rail',931,298,49)],
50:[fx('awning',832,411,143,-4,.78,0)],
55:[fx('awning',818,560,144,7,.35,0),fx('awning',947,554,116,-7,.35,0)],
57:[fx('awning',832,520,149,-5,.42,0)],
58:[fx('lift',875,453,188,74,2.2,1.4),fx('fan',612,242,160,110,190,234)],
59:[fx('bus',776,460,151,64,3.2,1.5)],60:[fx('awning',836,427,160,-4,.65,0)]}
bus={41:[954,48,3.3,.4],42:[943,57,2.8,1.6],43:[945,60,3.1,2.4],44:[946,58,2.7,.3],45:[942,55,3.2,1.4]}
sh={14:[76,2.8,.6,True],15:[56,2.5,1.3,False],34:[36,3.2,.5,True],44:[49,2.5,2.2,True],46:[39,2.8,1.1,False],54:[44,3.1,1.2,True]}
tr={4:[45,2.6,.8],10:[47,2.4,2.1],25:[45,2.3,1.9],49:[44,2.25,2],50:[38,2.5,.4],52:[38,2.7,.5]}
reply={s:'R%02d'%j for j,s in enumerate([1,10,13,18,21,27,32,38,42,50],1)}
reaction="Fish didn’t order dessert.|Another wedding?|We caught a slice!|Table for two?|Three tiers. One address.|Counting again…|That one was mine.|Three lids up!|To go, then.|Office coffee!|Pizza parade!|The neighbors tipped.|We lost the signal.|Still works.|Pizza on every channel.|One loose magnet.|Open-plan kitchen.|Keep the magnets.|Lovely lampshade.|Going down!|Outdoor seating.|What a bridge.|Just a little crack.|It checked in itself.|Beat the waiter!|Mind the crown.|He lives here now.|Feet up!|We have a balcony?|Ten out of ten!|Perfect pitch.|There goes the canopy.|Right on cue.|Going up!|One more time!|Ceiling delivery.|There goes another one.|Tied up again.|Which way?|Free cushion!|Coffee for everyone!|Wait for us!|Have a seat.|Great sound.|The full parade!|Room for one more?|Hold that note.|Door to door.|Last one in!|Now do the rings.".split('|')
tune=json.loads(Path('tools/tuning.json').read_text())
book={};resources={}
for j,(i,title,c,goal,y,h,tx,tol,letter) in enumerate(orders,1):
    r=(j-1)//5 if j<=50 else j-51
    x,*b=bus.get(j,[980])
    open_=j in [4,5,21,26,30,31,41,45,50]
    surface='water' if c=='DU' else 'nest' if c=='EG' else 'net' if j==51 else 'cloth'
    params=dict(x=x,y=y,h=h,tx=tx,tolerance=tol,floor_y=y+h/2-24,surface=surface,open=open_,slide=1 if open_ else .64,bus=b,tray=tr.get(j,[]),shutter=sh.get(j,[]),belt={9:72,20:65,53:65}.get(j,0),timer={28:.96,29:.82,46:.87,56:1.15}.get(j,.88),fixtures=f.get(j,[]),backstop=225 if b else 254)
    params.update(tune.get(i,{}))
    rooms=[[goal,params['y'],params['h'],params['surface'],params['floor_y'],12,params['backstop']-12]]+lower.get(j,[])
    data=dict(id=i,order=j,route=r,district=r//2,title=title,goal=goal,rooms=rooms,reply=reply.get(j,''),letter=letter,reaction=reaction[j-1] if j<=50 else letter,hint='Land upright on the marked spot.',difficulty=r+1,**params)
    save('levels/'+i,'LevelSpec',data,c)
    book[i]=data|dict(cargo=c)
    resources[i]=code(j-1)
special={'F%02d'%k:[a,b,hints[k-1]] for k,(a,b) in enumerate(photos,1)}
for j,i in enumerate(special,60):resources[i]=code(j)
Path('content/book.gd').write_text('class_name Book\nextends RefCounted\n\nconst LEVELS := {\n'+''.join('\t"%s": preload("res://content/levels/%s.tres"),\n'%(i,i) for i in book)+'}\n'+''.join('const %s := %s\n'%(a,q(z)) for a,z in dict(ROUTES=routes,DISTRICTS=districts,REWARDS=rewards,SPECIAL=special,CODES=resources,DAILY=daily,ALPHABET=alphabet).items()))
# Document the same scoring predicates used by sim/outcome_resolver.gd.
intact={
'CA':'3 яруса без разрыва швов',
'CF':'100 стаканов на месте, включая пойманные',
'TV':'Целый экран и стойка','FR':'Корпус с дверью, угол двери ≤10°',
'AQ':'Обе части без повреждения','PN':'4 части, обе ножки целы',
'SO':'Диван и 2 подушки в целевой комнате','BA':'Все 3 связки',
'PZ':'Все 50 коробок на месте','EG':'Целая скорлупа',
'DU':'Утка с короной','PO':'Полное раскрытие, оба борта целы'}
extra={'PN':'крышка закрыта','SO':'обе подушки на диване',
       'PZ':'стопка целая, сдвиг ≤10 px','BA':'есть зазор до потолка'}
causes={'R01':'Ярус в аквариуме 2B','R02':'Потерян кофе или занят чужой этаж',
'R03':'Касание антенны','R04':'Отделённая дверь осталась снаружи, касание вывески',
'R05':'Диван остановился на зонте','R06':'Утка с короной в нижнем бассейне',
'R07':'Касание навеса','R08':'Контакт с иглами и лопнувшая связка',
'R09':'Контакт со скамьёй','R10':'Ярус в аквариуме 2B'}
def stamp_rules(z):
    cargo=z['cargo']
    a='Ядро в покое на опоре '+z['goal']
    if z['open']:a+=', перекрытие ≥55% ширины'
    b=intact[cargo]+', без повреждения'
    c='Цель ±%s px, угол ≤%s°'%(z['tolerance'],profiles[cargo][6])
    if z['tray']:c+=', остановка на тележке'
    if cargo in extra:c+=', '+extra[cargo]
    return (a,b,c,causes.get(z['reply'],''))

with open('docs/LEVELS.csv','w') as stream:
    writer=csv.writer(stream,lineterminator='\n')
    writer.writerow([*data,'cargo','angle_limit','code','special','special_code','stamp_1','stamp_2','stamp_3','reply_trigger'])
    for i,z in book.items():
        key=next((k for k,item in special.items() if item[1]==i),None)
        ids=[k for k,item in special.items() if item[1]==i]
        writer.writerow([*[q(a) if type(a)==list else a for a in z.values()],profiles[z['cargo']][6],resources[i],' / '.join(k+' '+special[k][0] for k in ids),' / '.join(resources[k] for k in ids),*stamp_rules(z)])
assert len(book)==60 and len(set(resources.values()))==80 and all(k in resources for k in daily)
print('60 levels / 12 profiles / 20 photos / 80 codes')
