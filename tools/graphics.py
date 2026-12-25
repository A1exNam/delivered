"""Original geometric PNG source. Run from the project root. Existing custom files are immutable."""
import argparse, csv, hashlib, json, math, sys
from pathlib import Path
from PIL import Image, ImageDraw

sizes = {}
def group(name, default, names):
    for item in names.split():
        key, *size = item.split(':')
        sizes[name+'/'+key] = tuple(map(int,size[0].split('x'))) if size else default

group('van',(128,128),'truck_body:512x256 wheel driver driver_blink driver_surprise ramp:320x80 ramp_support suspension brake_light decal_heart decal_pizza decal_balloons wrap_stripe:512x256 wrap_checker:512x256')
parts = {
'cake':'tier_bottom:224x72 tier_middle:172x68 tier_top:120x60 berry icing_drop',
'coffee':'tray:252x136 cup cup_tipped cup_row:240x50 lid spill',
'tv':'body:248x152 stand glass:248x152 crack screen_on',
'fridge':'body:152x256 door:152x256 magnet handle',
'tank':'base:220x160 glass:220x160 crack spring',
'piano':'body:272x144 lid:272x60 leg keys:240x40',
'sofa':'body:304x152 cushion foot',
'balloons':'weight bunch:100x160 string:40x156 knot popped',
'pizza':'box:220x42 bundle:220x44 lid slice',
'egg':'whole:140x184 crack shell_left shell_right chick:128x128',
'duck':'body:208x180 beak crown',
'pool':'folded:192x124 stage_1:226x148 stage_2:260x170 stage_3:294x194 open:328x216 valve puncture'}
for folder, names in parts.items(): group('cargo/'+folder,(96,96),names)
group('world',(160,160),'sky:320x180 cloud_a:440x160 cloud_b:300x126 skyline:960x250 bush_a:360x160 bush_b:280x154 tree:180x340 lamp:98x340 mailbox road:400x216 curb:480x56 lane_mark:180x20')
for district in ['suburbs','downtown','hills','construction','chaos']:
    group('districts/'+district,(340,340),'facade:680x480 roof:680x120 skyline:1600x380 ground_prop landmark')
group('room',(180,144),'wall interior:508x408 window_top:532x36 jamb_left:32x400 jamb_right:32x400 sill:548x40 shutter_left:104x360 shutter_right:104x360 curtain_left:130x400 curtain_right:130x400 address_plate:228x100 table:460x70 tablecloth:460x64 dish:264x76 balcony rail mat stand lamp bowl fish_tank:312x178 fish fish_cream phone antenna umbrella bench')
for who in ['bride','groom','neighbor','chef','waiter','barista','guest','mover','worker','conductor','passenger']:
    group('people/'+who,(160,160),'body calm surprise joy')
group('people',(110,110),'arm_phone arm_catch')
group('mech',(200,90),'awning:376x66 awning_stripe lip cart tray belt belt_arrow fan:168x168 fan_ribbon lift cable beam hinge gate spring pad net nest pin water ripple ring bus_body:680x320 bus_window bus_wheel:128x128')
group('fx',(76,76),'puff skid trail_dot crumb cream splash impact_ray confetti note glint crack drop flag')
group('ui',(112,112),'app core_heart pause resume sound_on sound_off music routes album garage retry next back close arrow_left arrow_right star heart_plate heart_dark pin settings replay speed challenge daily proof hint dot check lock frame button_primary button_secondary panel receipt stamp_1 stamp_2 stamp_3 stamp_window stamp_note stamp_wings frame_corners frame_perforated frame_double frame_ribbon focus pressed hover')
manifest=Path('docs/ART_MANIFEST.csv')
def paint(key,size):
    folder, name = key.rsplit('/',1)
    w,h=size
    scale = 3 if w<600 else 2
    im=Image.new('RGBA',(w*scale,h*scale))
    d=ImageDraw.Draw(im)
    W,H=im.size
    def col(c): return (c,c,c,255) if c>=0 else (0,0,0,0)
    def xy(x,y):return round(W*x/100),round(H*y/100)
    def r(c,x,y,u,v,a=0):
        d.rounded_rectangle([xy(x,y),xy(u,v)],radius=a*min(W,H)/100,fill=col(c))
    def o(c,x,y,rx,ry=None):
        ry=ry if ry is not None else rx*W/H
        d.ellipse([xy(x-rx,y-ry),xy(x+rx,y+ry)],fill=col(c))
    def p(c,*vs): d.polygon([xy(x,y) for x,y in zip(vs[::2],vs[1::2])],fill=col(c))
    def l(c,width,*vs):d.line([xy(x,y) for x,y in zip(vs[::2],vs[1::2])],fill=col(c),width=max(1,int(width*min(W,H)/100)),joint='curve')
    def heart(c,x=50,y=51,a=1):
        pts=[]
        for i in range(90):
            t=math.pi*2*i/90
            pts.extend([x+2.55*a*16*math.sin(t)**3,y-2.5*a*(13*math.cos(t)-5*math.cos(2*t)-2*math.cos(3*t)-math.cos(4*t)+2)])
        p(c,*pts)
    def star(c,x,y,rad,n=5):
        pts=[]
        for i in range(n*2):
            t=math.pi*i/n
            a=rad*(1 if i%2==0 else .5)
            pts.extend([x+math.sin(t)*a,y-math.cos(t)*a])
        p(c,*pts)
    def window(x,y,s,c=245):
        r(c,x,y,x+s,y+s*1.35,1)
        l(176,1,x+s*.5,y,x+s*.5,y+s*1.35)
    if name=='truck_body':
        r(39,2,70,99,89,9)
        r(246,1,7,65,84,12)
        r(203,4,70,65,80,4)
        r(36,1,57,65,68)
        r(246,3,68,64,76)
        p(247,62,20,78,20,83,23,92,55,98,61,99,80,62,80)
        r(246,60,20,80,66,8)
        p(43,65,28,79,28,82,32,89,55,65,55)
        r(44,63,28,73,55,5)
        r(82,64,60,70,63,3)
        r(34,93,66,100,75,3)
        r(180,92,78,100,85,5)
        r(63,5,23,31,27,3)
        r(63,5,32,24,36,3)
        r(63,5,41,17,45,3)
        for x in [18.65,81.35]:o(-1,x,91,11,22)
    elif name in ['wheel','bus_wheel']:
        o(33,50,50,49);o(70,50,50,35);o(240,50,50,28);o(69,50,50,10)
        for a,b in [(68,48),(42,66),(40,35)]:o(148,a,b,4)
    elif name.startswith('driver') or (folder.startswith('people/') and name!='body'):
        who=folder.split('/')[-1]
        hair=44 if who not in ['guest','bride','passenger'] else 96
        if who=='bride':
            p(214,17,28,67,28,88,98,3,98);o(242,25,29,18)
        o(hair,49,47,38,38)
        o(219,50,60,34,32)
        o(219,14,59,7)
        o(219,85,59,7)
        r(hair,17,24,80,42,10)
        if who in ['groom','conductor']:
            r(27,22,1,78,33,6);r(240,22,23,78,28);r(20,7,30,94,38,5)
        if who in ['bride','guest','barista']:
            for x in [25,40,59,78]:o(hair,x,32,13)
            for x in [12,86]:o(240,x,68,5)
            if who=='bride':star(255,73,26,17,6);o(130,73,26,5)
        if who=='chef':
            for x in [27,48,70]:o(255,x,19,17)
            r(249,22,18,77,39,4)
        if who in ['mover','worker','passenger'] or name.startswith('driver'):
            o(37 if who!='worker' else 246,50,29,37,23)
            r(110,12,30,98,41,6);r(252,38,16,58,27,5)
        a=9 if folder=='van' else -5
        for x in [39+a,65+a]:
            if name in ['driver_blink','joy']:l(24,4,x-6,57,x,52,x+6,57)
            else:o(29,x,55,4,6 if 'surprise' not in name else 8)
        if who in ['neighbor','passenger','waiter']:
            for x in [39+a,65+a]:
                o(45,x,55,13);o(250,x,55,9);o(45,x-2,55,4)
        if 'surprise' in name:o(39,49,75,7,9)
        elif name=='joy':r(49,33,69,65,83,7);r(255,34,69,64,74,3)
        else:l(62,3,42+a,72,49+a,75,56+a,71)
        if who=='neighbor':r(95,29,65,65,72,5)
    elif folder.startswith('people/'):
        who=folder.split('/')[-1]
        c=244 if who in ['bride','chef','worker','barista'] else 95
        r(c,9,10,91,100,24);p(253 if c!=244 else 157,31,9,69,9,50,65)
        if who in ['groom','waiter','conductor']:
            p(23,32,10,67,28,67,10,32,28)
        else:
            for y in [37,55,73]:o(38,50,y,3)
    elif name.startswith('arm_'):
        l(229,24,95,84,40,73,19,30);o(229,20,27,16)
    elif name=='ramp':
        p(39,0,79,100,4,100,27,0,100);l(136,7,2,70,99,0)
        for i in (15,35,55,75,95):o(211,i,88-i*.75,1.3)
    elif name=='ramp_support':p(93,1,97,96,5,96,97);p(-1,46,80,77,50,77,80)
    elif name in ('wrap_stripe','wrap_checker'):
        for i in range(10):
            for j in range(2):
                if (i+j)%2==0 or name=='wrap_stripe':r(89,3+6*i,45+j*12,9+6*i,57+j*12)
    elif name=='decal_heart':heart(34)
    elif name=='decal_pizza' or name=='slice':
        p(53,5,12,97,12,47,96);o(227,40,36,10);o(227,63,27,7);o(227,50,58,7)
    elif name=='decal_balloons':
        for x,y in [(25,37),(50,24),(75,37)]:l(35,3,x,y,50,96);o(45,x,y,20)
    elif name.startswith('tier_'):
        r(255,0,0,100,100,9);r(42,0,57,100,83)
        for i in range(6):o(255,(i+.5)*100/6,50,8.35,21)
        for i in range(5):o(91,10+i*20,24,1.7)
    elif name=='berry':
        o(42,50,56,39);star(126,46,20,20);o(244,35,53,6)
    elif name in ['cup','cup_tipped','cup_row','tray']:
        def cup(x,y,a,b):
            p(254,x,y,x+a,y,x+a*.86,y+b,x+.13*a,y+b)
            r(52,x,y+b*.38,x+a,y+b*.7);r(33,x-a*.05,y,x+a*1.05,y+b*.14,2)
        if name in ['cup','cup_tipped']:cup(8,5,84,93)
        elif name=='cup_row':
            for i in range(8):cup(1+i*12.4,1,10.6,98)
        else:
            for j in range(3):
                for i in range(8):cup(i*12+2,1+25*j,10.8,31)
            r(36,0,78,100,99,6);r(248,32,46,68,95,7)
    elif name=='crack':l(42,4,12,4,49,46,27,70,44,96);l(43,4,49,46,72,43,91,23);l(53,3,55,45,82,89)
    elif folder=='cargo/tv':
        if name=='body':r(35,0,1,100,91,8);r(181,6,9,86,83,4);o(255,93,26,3);o(142,93,44,3)
        elif name=='glass':p(218,13,16,45,16,23,77,11,77);p(225,50,16,57,16,35,78,28,78)
        elif name=='stand':r(33,43,0,57,82);r(33,2,69,98,100,8)
        else:r(247,0,0,100,100,9);heart(40)
    elif folder=='cargo/fridge':
        if name=='body':r(41,0,0,100,100,12);r(143,5,5,92,95,9);r(209,4,42,95,46)
        elif name=='door':r(252,0,0,100,100,10);r(54,0,30,100,34);r(191,4,93,95,97,3)
        elif name=='handle':r(50,22,2,78,99,22)
        else:heart(52)
    elif folder=='cargo/tank':
        if name=='base':r(42,0,85,100,99,5);r(54,0,1,100,11,3)
        elif name=='glass':r(69,1,8,98,86);r(232,5,8,94,86);p(255,9,15,37,15,18,73,9,73);p(255,50,15,59,15,36,76,27,76)
        else:l(25,7,20,5,70,23,31,55,70,77,23,94)
    elif folder=='cargo/piano':
        if name=='body':r(38,0,2,100,75,8);r(91,4,15,94,28,4)
        if name=='keys':
            r(253,0,0,100,100)
            for i in range(1,15):r(38,i*6.6-1,0,i*6.6+1,60 if i%4 else 100)
        if name=='lid':p(39,0,78,96,1,99,19,12,100,0,100);l(53,6,72,31,73,97)
        if name=='leg':p(38,12,0,88,0,68,99,38,99)
    elif folder=='cargo/sofa':
        if name=='body':
            r(61,5,1,95,88,17);r(178,3,54,97,87,9)
            for x in [0,83]:r(76,x,34,x+17,88,13)
            for x in [9,84]:r(43,x,86,x+7,99)
        else:r(229 if name=='cushion' else 39,1,1,99,99,20);o(152,50,50,5)
    elif folder=='cargo/balloons':
        if name=='bunch':
            o(43,50,45,48,44);o(237,31,27,9,13);p(41,50,84,61,100,39,100)
        if name=='weight':r(42,1,5,99,99,12);r(234,7,10,93,94,9)
        if name=='string':l(48,9,48,0,23,50,52,100)
        if name=='knot':p(44,7,9,93,91,93,9,7,91)
        if name=='popped':star(86,50,50,46,8)
    elif folder=='cargo/pizza':
        r(42,0,2,100,98,6)
        for y in [6,54]:
            r(246,2,y,98,y+29,4);r(82,12,y,36,y+29,3);r(80,76,y,87,y+29)
    elif folder=='cargo/egg':
        if name=='whole':
            o(255,50,58,48,41);o(255,50,42,42,41);o(181,27,53,7);o(181,36,32,5);o(193,76,73,6)
        elif name=='chick':o(253,45,49,41);o(39,61,36,6);p(43,80,44,100,55,80,59);o(149,29,61,14)
        else:p(246,2,8,32,24,66,4,97,27,74,80,41,96,13,69)
    elif folder=='cargo/duck':
        if name=='body':
            o(245,46,65,45,34);o(246,65,34,29,33);o(28,74,28,5)
            p(246,0,30,33,57,12,81);o(80,40,68,23,15)
        if name=='beak':p(39,0,1,100,37,80,77,1,95)
        if name=='crown':p(29,0,0,27,44,50,0,75,44,100,0,87,100,12,100)
    elif folder=='cargo/pool':
        if name=='valve':o(242,50,50,47);o(47,50,50,22)
        elif name=='puncture':star(43,50,50,50,7)
        else:
            for i,c in enumerate([36,253,75,243]):r(c,0,23*i+1,100,23*i+31,15)
            if name=='folded':r(133,40,1,60,100)
    elif name=='sky': r(219,0,0,100,100)
    elif name in ['cloud_a','cloud_b','bush_a','bush_b','puff','cream','splash','spill']:
        c=246 if name.startswith('cloud') or name in ('cream','puff') else (157 if name.startswith('bush') else 101)
        for x,y,a in [(17,61,14),(39,50,17),(58,58,13),(78,59,11)]:o(c,x,y,a,87-y if x!=39 else 43)
        r(c,2,56,98,88,16)
        if name.startswith('bush'):r(c,0,66,100,100)
    elif name=='skyline':
        for i in range(19):
            x=i*5.55; y=24+((i*19+len(folder)*11)%51)
            r(199-i%2*4,x,y,x+6,101)
            if folder.endswith(('suburbs','hills')): p(199,x-1,y,x+3,y-14,x+7,y)
            else:r(202,x+1,y-7,x+4,y)
            for k in range(2):
                for j in range(2):r(212,x+.8+2.5*j,y+6+13*k,x+2+2.5*j,y+12+13*k)
    elif name=='facade' or name=='wall':
        r(235,0,0,100,100)
        for j in range(10):
            for i in range(3):
                x=(j*31+i*25)%92
                r(221,x,j*11,x+7,j*11+3,1)
    elif name=='roof':
        p(68,1,80,8,0,91,0,99,80);r(43,0,78,100,100,4)
        for i in range(8,92,7):l(94,8,i,1,i-2,77)
    elif name=='road':r(89,0,0,100,100);r(68,0,0,100,8)
    elif name=='curb':
        r(185,0,0,100,100);r(245,0,0,100,31)
        for x in [1,26,51,76]:r(141,x,31,x+.7,100)
    elif name=='lane_mark':r(194,1,5,99,95,9)
    elif name in ['ground_prop','landmark','tree','mailbox']:
        if folder.endswith('construction'):
            l(161,9,25,99,25,9,95,9);l(168,4,25,32,83,9,85,64);r(151,75,64,94,72)
        elif folder.endswith('downtown'):
            r(168,15,18,88,100,4)
            for x in [22,44,66]:
                for y in [25,50,75]:window(x,y,13,212)
        elif folder.endswith('chaos'):
            o(178,50,43,39);o(-1,50,43,36);l(166,4,23,100,50,42,77,100)
            for j in range(8):o(140,50+39*math.cos(.785*j),43+39*math.sin(.785*j),7)
        elif name in ['mailbox','ground_prop']:
            r(97,47,55,55,100);r(98,12,16,83,61,12);r(129,12,32,83,61);r(244,26,29,64,34);l(67,5,71,36,71,4,94,4)
        else:
            r(119,44,50,55,100);o(169,50,37,40,36);o(151,36,53,30,25)
    elif name=='lamp':r(91,45,33,55,99);p(247,27,0,73,0,100,54,0,54);r(111,19,91,81,100,4)
    elif name=='interior':
        r(70,0,0,100,100)
        for i in range(0,100,11):r(75,i,0,i+4,100)
        r(53,0,90,100,100)
    elif name.startswith('shutter'):
        r(255,0,0,100,100,4);r(159,12,4,88,96)
        for i in range(4):r(209,16,6+23*i,84,25+23*i)
    elif name.startswith('curtain'):
        p(134,0,0,98,0,36,68,63,100,0,100);p(105,18,0,48,0,23,68,37,100,11,100)
        r(237,0,63,43,68)
        if name.endswith('right'):im=im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    elif name in ['window_top','jamb_left','jamb_right','sill','lip','balcony','rail','stand','bench']:
        r(252,0,0,100,98,8);r(151,0,67,100,98,6)
        if 'jamb' in name:r(190,0,0,68,100)
        if name=='lip':r(90,0,0,100,100,35);r(245,10,10,77,46,10)
    elif name=='address_plate':r(39,0,0,100,100,22)
    elif name in ['table','tablecloth','tray','cart','mat']:
        r(161,1,3,99,89,8);r(239,0,1,100,47,7)
        for x in range(2,100,7):o(238,x,41,2.4,29)
    elif name in ['fish_tank','bowl']:
        r(233,2,2,98,94,9 if name=='fish_tank' else 38);r(128,5,17,95,89,6 if name=='fish_tank' else 35)
        r(251,0,0,100,9,4);r(196,1,90,99,99,5)
        for i in range(3):o(238,22+6*(i%2),68-i*17,2.8)
        for i in range(4):l(74,5,75+i*3,88,65+i*7,58-i%2*16)
    elif name=='fish':
        p(247,63,49,98,10,91,91);o(251,42,49,36,35);o(31,26,40,6);p(57,53,31,68,54,51,63)
        l(72,3,7,55,21,59,24,54)
    elif name=='fish_cream':
        for x,y,a in [(50,70,42),(54,42,28),(45,19,15)]:o(255,x,y,a,23)
    elif name=='phone':r(25,15,1,85,99,12);r(228,24,9,76,80,5);o(230,50,89,5,5)
    elif name=='antenna':l(144,6,12,4,48,60,87,4);r(84,42,55,55,97)
    elif name in ['umbrella','awning','awning_stripe','pad']:
        if name=='umbrella':o(86,50,76,49,72);r(-1,0,65,100,100);r(66,47,64,53,100)
        else:
            r(44,0,0,100,79,11)
            for i in range(10):
                c=243 if i%2 else 77
                r(c,i*10,1,i*10+10,59);o(c,i*10+5,57,5,35)
    elif name in ['dish','ring','nest','net','water','ripple']:
        o(245,50,48,49,46);o(101,50,41,42,29);o(239 if name=='dish' else 164,50,41,36,19)
        if name in ['nest','net']:
            for i in range(7):l(67,5,i*13,23,i*13+17,78)
    elif name in ['fan','hinge','valve','spring','suspension']:
        o(59,50,50,49,49)
        for i in range(4):o(208,50+25*math.cos(i*1.57),50+25*math.sin(i*1.57),12,12)
        o(251,50,50,8,8)
    elif name in ['belt','lift','gate','beam','bus_body','bus_window']:
        r(48,0,0,100,100,7)
        for i in range(10):p(183,i*10,9,i*10+6,9,i*10+1,90,i*10-5,90)
        if name.startswith('bus'):r(172,2,4,98,80,5);r(249,1,78,99,86);r(64,5,12,94,68,5)
    elif name in ['pin'] and folder=='mech':p(35,50,99,2,1,98,1)
    elif name in ['belt_arrow','fan_ribbon']:l(95,13,3,50,89,50);p(91,100,50,54,0,54,100)
    elif name=='app':r(34,0,0,100,100,18);heart(248)
    elif name in ['panel','button_primary','button_secondary','pressed','hover','receipt','frame','focus'] or name.startswith('frame_'):
        c={'panel':231,'button_primary':34,'button_secondary':255,'pressed':131,'hover':196,'receipt':252}.get(name,39)
        r(c,0,0,100,100,18)
        if name=='focus' or name.startswith('frame'):
            r(-1,5,5,95,95,14)
            if name=='frame_double':r(32,9,9,91,91,12);r(-1,12,12,88,88,10)
            elif name=='frame_corners':r(-1,25,0,75,100);r(-1,0,25,100,75)
            elif name=='frame_perforated':
                for i in range(7,95,10):o(-1,i,2,2);o(-1,i,98,2)
            elif name=='frame_ribbon':p(100,62,1,89,1,99,11,99,38)
    elif name=='core_heart':heart(32)
    elif name.startswith('heart_'):o(251 if name.endswith('plate') else 151,50,50,49)
    elif name.startswith('stamp_') or name=='star':
        o(37,50,50,49);o(249,50,50,42);o(38,50,50,37)
        if name.endswith('1'):l(250,9,27,49,42,64,71,36)
        elif name.endswith('2'):heart(249,50,50,.67)
        elif name.endswith('window'):window(34,26,32)
        elif name.endswith('note'):l(247,7,60,24,60,64);o(244,46,64,12)
        else:star(255,50,49,31,6 if name.endswith('wings') else 5)
    elif name=='pause':
        for x in [23,56]:r(34,x,17,x+20,83,6)
    elif name in ['resume','next','arrow_right','speed']:p(38,22,14,84,50,22,86)
    elif name in ['back','arrow_left']:l(31,10,50,16,16,50,50,84);l(31,10,19,50,89,50)
    elif name=='routes':p(43,9,25,35,13,35,77,9,87);p(70,40,13,62,24,62,87,40,77);p(38,67,24,91,13,91,77,67,87)
    elif name in ['retry','replay']:
        o(37,50,51,36);o(-1,50,51,25);r(-1,1,49,42,65);p(37,2,34,39,34,20,57)
    elif name in ['album','proof','daily','garage','lock']:
        r(41,9,22,91,85,8);r(42,29,12,64,36,5);o(247,49,54,22);o(51,49,54,13)
    elif name in ['note','music','sound_on','sound_off']:
        l(46,8,61,70,61,13,86,27);o(46,42,71,22)
        if name.endswith('off'):l(73,7,12,8,87,94)
    elif name in ['challenge','settings','glint','impact_ray','confetti','flag','hint']:star(56,50,50,49,7)
    elif name in ['close','check']:
        if name=='close':l(41,10,21,21,80,80);l(41,10,21,80,80,21)
        else:l(48,12,13,51,38,76,87,22)
    elif name in ['cable','skid','brake_light']:r(37,0,0,100,100,6)
    else:o(58,50,50,47,47)
    return im.resize(size,Image.Resampling.LANCZOS)

def digest(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

if __name__=='__main__':
    args=argparse.ArgumentParser()
    args.add_argument('--restore', metavar='ID')
    args.add_argument('--check', action='store_true')
    ns=args.parse_args()
    prior={r['id']:r for r in csv.DictReader(manifest.open())} if manifest.exists() else {}
    if ns.restore and ns.restore not in prior: sys.exit('Unknown original.')
    rows=[]
    for key,(w,h) in sizes.items():
        path=Path('art',key+'.png')
        path.parent.mkdir(parents=True,exist_ok=True)
        if key==ns.restore and path.exists() and digest(path)!=prior[key]['placeholder_sha256']:
            sys.exit('Custom source protected.')
        if not ns.check and (not path.exists() or key==ns.restore):
            paint(key,(w,h)).save(path,optimize=True)
        sha=prior.get(key,{}).get('placeholder_sha256') or digest(path)
        im=Image.open(path)
        assert im.mode=='RGBA' and im.getbbox(),key
        if im.width*h!=im.height*w:print('Aspect changed:',key)
        if digest(path)==sha:
            assert im.size==(w,h) and im.getchannel('R').tobytes()==im.getchannel('G').tobytes()==im.getchannel('B').tobytes(),key
        layer=key.split('/')[0]
        motion=key.split('/')[1] if layer in ('cargo','people') else layer
        pivot={'van/ramp':'0.02 0.85','cargo/fridge/door':'0 0.5','cargo/piano/lid':'0 1'}.get(key,'0.5 0.5')
        sockets={'van/truck_body':'axles -74 +74; release +55','van/ramp':'lip 1 0','cargo/fridge/body':'hinge 0 0.5'}.get(key,'center')
        logical={'van/truck_body':(236,118),'van/wheel':(46,46),'world/sky':(1280,720)}.get(key,(w//2,h//2))
        x,y,a,b=paint(key,(w,h)).getbbox() if key not in prior else (0,0,w,h)
        margins=prior.get(key,{}).get('margins',f'{x} {y} {w-a} {h-b}')
        mode='nine' if key.startswith(('ui/button','ui/frame')) or key in ('ui/receipt','ui/panel','ui/focus') else ('stretch' if layer in ['mech','world','districts','room','fx'] else 'fit')
        rows.append(dict(id=key,path='res://'+str(path),width=w,height=h,logical_w=logical[0],logical_h=logical[1],pivot=pivot,margins=margins,sockets=sockets,layer=layer,mode=mode,scene='Interface' if layer=='ui' else 'WorldRoot',purpose=key.split('/')[-1],motion=motion,example=f'{w*2}x{h*2}',placeholder_sha256=sha))
    if not ns.check:
        with manifest.open('w') as f:
            writer=csv.DictWriter(f,fieldnames=rows[0],lineterminator='\n')
            writer.writeheader()
            writer.writerows(rows)
        Path('content').mkdir(exist_ok=True)
        with open('content/art.gd','w') as f:
            f.write('class_name Art\nextends RefCounted\n\nconst ITEMS := {\n')
            for z in rows:
                f.write('\t"%s": [preload("%s"), Vector2(%s, %s), Vector2(%s, %s), Vector2(%s), "%s", "%s", "%s", "%s"],\n' % (z['id'],z['path'],z['width'],z['height'],z['logical_w'],z['logical_h'],z['pivot'].replace(' ', ', '),z['mode'],z['layer'],z['sockets'],z['margins']))
            f.write('}\n')
    else: assert len(prior)==len(rows)
    print(len(rows),'verified PNGs')
