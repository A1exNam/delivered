"""Offline mono synthesis, 22050 Hz. No third-party samples."""
import math, wave, random, struct
from pathlib import Path
R=22050
random.seed(64)
clips='start idle_loop drive_loop tire_stop release whoosh wood glass metal fabric spring icing cup_roll cup_fall water duck hiss string_pop egg_crack door piano_1 piano_2 piano_3 camera stamp_1 stamp_2 stamp_3 rare ui_confirm ui_back horn horn_double horn_squeak music'.split()
pitch=[330,84,108,730,523,270,172,1370,538,122,330,204,290,206,474,740,490,617,687,189,523.25,659.25,784,1042,392,523,659,880,640,440,350,450,814,220]
Path('audio').mkdir(exist_ok=True)
with open('audio/clips.gd','w') as gd:
    gd.write('extends RefCounted\n\nconst SOUNDS := {\n')
    for key,f in zip(clips,pitch):
        loop=key in ('music','drive_loop','idle_loop')
        duration=8 if key=='music' else .5 if loop else .48 if key.startswith(('piano','stamp','horn','rare')) else .29 if key in ['tire_stop','whoosh','hiss','cup_roll','water'] else .15
        buf=bytearray()
        for i in range(int(duration*R)):
            t=i/R
            u=t/duration
            noise=random.uniform(-1,1)
            tau=math.tau
            s=math.sin
            env=min(1,t*280,(duration-t)*130)*math.exp(-4*u)
            phase=tau*t*f
            a=.68*s(phase)+.2*s(phase*2)+.09*s(phase*3)
            if key=='music':
                beat=int(t*4)
                j=t%.25
                tone=[60,64,67,71,69,67,62,64,65,69,72,76,74,71,67,64][beat//2]
                note=440*2**((tone-69)/12)
                a=(s(tau*note*j)+.2*s(tau*2*note*j))*math.exp(-j*14)*(.5 if beat%2==0 else .09)
                a+=.35*s(tau*(130.81,110,87.31,98)[beat//8]*j)*math.exp(-j*10) if beat%4==0 else noise*.03
                env=min(1,j*100,(.25-j)*100)
            elif loop:
                a=.53*s(phase)+.25*s(phase*2)+noise*.08;env=1
            elif key in ('tire_stop','release','spring','duck','cup_fall','horn_squeak','string_pop','ui_back','start','icing'):
                a=.7*s(phase*(1+.18*s(u*4)))+.16*s(phase*2.01)
            elif key in ('hiss','whoosh','fabric','water','egg_crack','camera','door','rare','wood'):
                a=.6*noise+.23*s(phase*(1+u*.14))
                if key=='camera':env*=.2 if .08<u<.46 else 1
            elif key=='horn_double':env=env if u<.27 else 0 if u<.37 else math.exp(-7*(u-.37))
            elif key=='cup_roll':a*=abs(s(30*u))
            elif key.startswith('stamp'):
                a=.5*s(phase)+.34*s(phase*1.5)+.1*noise
            buf.extend(struct.pack('<h',int(a*env*23800)))
        with wave.open('audio/'+key+'.wav','wb') as out:
            out.setparams((1,2,R,0,'NONE',''));out.writeframes(buf)
        gd.write('\t"%s": preload("res://audio/%s.wav"),\n'%(key,key))
    gd.write('}\n')
