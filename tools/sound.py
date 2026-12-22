"""Render original coastal score and cues to mono PCM. Requires NumPy."""
from pathlib import Path
import math
import wave

import numpy as np

RATE = 22050
TAU = math.tau
rng = np.random.default_rng(64)


def clock(seconds):
    return np.arange(round(seconds*RATE))/RATE


def emit(key, signal, loop=False):
    if loop:
        # Smooth the brush transient at the downbeat without fading the bed.
        signal[:48] += (signal[-1]-signal[0])*np.linspace(1,0,48)**2
    else:
        signal[:40] *= np.linspace(0, 1, 40)
        signal[-128:] *= np.linspace(1, 0, 128)
    signal = np.tanh(signal)
    data = (signal * (27700 / max(abs(signal)))).round().astype("<i2")
    with wave.open("audio/"+key+".wav", "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", ""))
        file.writeframes(data.tobytes())


def add(bus, when, note):
    start = round(when*RATE)
    end = min(start+len(note), len(bus))
    bus[start:end] += note[:end-start]
    if start+len(note)>end:
        bus[:start+len(note)-end] += note[end-start:]


def tone(midi, duration, kind="bell"):
    f = 440*2**((midi-69)/12)
    t = clock(duration)
    p = TAU*f*t
    if kind == "bass":
        voice = np.sin(p+.48*np.exp(-55*t))+.29*np.sin(2*p)+.19*np.sin(3*p)
    elif kind == "pluck":
        voice = (np.sin(p)+.56*np.sin(p*2.001)+.28*np.sin(p*3.01)
                 +.21*np.sin(p*4.009)+.14*np.sin(p*6.01))*np.exp(-t*3)
    elif kind == "wood":
        voice = np.sin(p)+np.exp(-t*29)*(.65*np.sin(4.09*p)+.27*np.sin(5.2*p))
    else:
        voice = np.sin(p)+.32*np.sin(p*2.002)+.26*np.sin(3.013*p)*np.exp(-10*t)
    env = np.minimum(1, t*210)*np.minimum(1, (duration-t)*100)*np.exp(-t*3.5/duration)
    return voice*env


def air(t, width=7):
    return np.convolve(rng.normal(size=t.shape), np.ones(width)/math.sqrt(width), "same")


def postcard():
    # Sixteen bars of swung offbeats. Bass anchors, fingerpicked chord
    # inversions and a call and response between marimba and steel keys.
    track = clock(32)*0
    chords = [(41, [57,60,64,67]), (38,[57,60,62,65]), (43,[58,62,65,69]),
              (36,[58,60,64,69]), (41,[57,60,64,67]), (45,[55,61,64,69]),
              (38,[57,60,62,65]), (36,[55,58,64,67]), (34,[57,62,65,69]),
              (33,[55,60,64,67]), (43,[58,62,65,69]), (36,[58,60,64,69]),
              (38,[57,60,62,65]), (43,[59,62,65,69]), (43,[58,62,65,69]), (36,[58,60,64,67])]
    tune = [[0,72,76,0,79,0,77,76], [74,0,72,0,0,0,69,0],
            [0,70,74,0,77,0,76,74], [72,0,0,69,0,67,0,0],
            [0,72,76,0,79,81,0,84], [0,82,0,81,0,76,73,0],
            [74,77,0,81,79,0,76,0], [72,0,0,0,0,0,0,0],
            [77,0,0,74,0,70,69,0], [0,67,0,72,0,0,76,0],
            [74,0,0,70,0,67,65,0], [0,64,0,67,72,0,0,0],
            [0,69,74,0,77,0,81,0], [0,79,0,77,0,74,71,0],
            [70,0,0,74,0,77,76,0], [72,0,67,0,64,0,0,0]]
    for bar,(root,chord) in enumerate(chords):
        start=2*bar
        for offset,midi,vol in [(0,root,.39),(.78,root+7,.19),(1,root,.34),(1.53,root+12,.2)]:
            add(track,start+offset,vol*tone(midi,.53 if offset%1==0 else .35,"bass"))
        for beat in range(8):
            at = start+beat*.25+.035*(beat%2)
            if beat in (1,4,7) or (beat==3 and bar%4==3):
                for i,midi in enumerate(chord):
                    add(track,at+i*.008,.10*tone(midi,.28,"pluck"))
            if tune[bar][beat]:
                midi=tune[bar][beat]
                add(track,at,.21*tone(midi,.49,"wood"))
                add(track,at+.004,.07*tone(midi-12,.44,"bell"))
                add(track,at+.367,.041*tone(midi,.38,"wood"))
            # Brush, shaker, rim and a very short rounded kick.
            t=clock(.15)
            noise=air(t,2)
            add(track,at,.036*(np.diff(noise,prepend=0))*np.exp(-t*(53 if beat%2 else 95)))
            if beat in (0,4):
                add(track,at,.3*np.sin(TAU*57*t-7*np.exp(-40*t))*np.exp(-19*t))
            if beat in (2,6):
                add(track,at,.094*air(t,5)*np.exp(-36*t)+.13*np.sin(1900*t)*np.exp(-49*t))
    track+=np.roll(track,1747)*.1+np.roll(track,2461)*.072
    emit("music",track,True)


def chime(key, notes, gap, duration=.47, kind="bell"):
    mix=clock((len(notes)-1)*gap+duration)*0
    for i,midi in enumerate(notes):
        add(mix,i*gap,tone(midi,duration,kind)*(.56+.09*i))
    emit(key,mix)


def effects():
    for i in range(3):
        chime("piano_"+str(i+1),[[60,65],[64,69],[67,72]][i],.013,.63,"pluck")
        chime("stamp_"+str(i+1),[[65,72],[65,69,77],[65,69,72,76,81]][i],.082,.48)
    chime("rare",[81,84,89],.053,.37)
    chime("start",[48,53,60],.059,.22,"pluck")
    chime("ui_confirm",[69,77],.036,.135,"wood")
    chime("ui_back",[69,65],.04,.15,"wood")
    chime("cup_fall",[69,65,60],.079,.27,"wood")
    chime("glass",[81,88,93,88],.026,.34)
    chime("metal",[46,66,77],.004,.28,"pluck")
    chime("cup_roll",[74,69,74,69],.044,.16,"wood")
    for k,f in [("drive_loop",76),("idle_loop",58)]:
        t=clock(.5)
        p=TAU*t*f+.17*np.sin(TAU*t*4)
        emit(k,(.54*np.sin(p)+.31*np.sin(2*p)+.17*np.sin(4*p))*(.72+.24*np.sin(p*.5))+.041*air(t,17),True)
    for k,f,shift,dur in [("duck",590,-300,.18),("spring",298,396,.43),("tire_stop",640,-430,.18),
                          ("release",260,550,.22),("horn",345,23,.32),("horn_double",345,50,.43),
                          ("horn_squeak",725,-440,.24),("string_pop",675,-480,.11),("icing",385,-245,.19)]:
        t=clock(dur)
        u=t/dur
        pitch=f+u*shift
        if k=="spring":pitch += 166*np.sin(31*t)*np.exp(-6*t)
        if k=="duck":pitch += 91*np.sin(34*t)
        ph=TAU*np.cumsum(pitch)/RATE
        voice=.6*np.sin(ph)+.23*np.sin(2*ph)+.14*np.sin(3*ph)
        if k=="tire_stop":voice=voice*.25+.19*air(t,7)
        if k=="horn_double":u=np.mod(u,.5)*2
        emit(k,voice*np.exp(-2*u)*np.minimum(1,55*u))
    for k in ["wood","fabric","hiss","water","whoosh","door","egg_crack","camera"]:
        t=clock(.34)
        noise=air(t,5 if k in ("hiss","egg_crack") else 26)
        if k=="whoosh":env=np.sin(np.pi*t/.34)**2
        else:env=np.exp(-t*(9 if k in ("water","hiss") else 33))
        sound=noise*.22
        if k in ("wood","door","fabric"):sound+=np.sin(810*t)*.42
        if k=="water":
            for j in range(7):
                st=clock(.067)
                sound[j*684:j*684+len(st)]+=.19*np.sin(TAU*st*(360+150*j+3900*st))*np.exp(-21*st)
        emit(k,sound*env)


if __name__=="__main__":
    postcard()
    effects()
