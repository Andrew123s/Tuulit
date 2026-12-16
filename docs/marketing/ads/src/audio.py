"""Original one-minute soundtrack, synthesised from scratch and timed to ad.html (120 BPM, F major, up to G for the party).
Instruments come from the launch film's audio.py. Usage: python audio.py out.wav"""
import sys
from pathlib import Path
src = (Path(__file__).parent / '../../launch/src/audio.py').read_text(encoding='utf-8').split('# 1 drop')[0]
exec(src.replace('D=23.0', 'D=60.0'))
UP = 0  # key change
def scratch(d=.32):
    t = tt(d); w = np.abs(np.sin(2*np.pi*5.5*t)); n = filt(rng.standard_normal(len(t)), 500, 4200)
    return n*w*np.exp(-3*t) + .4*np.sin(2*np.pi*np.cumsum(300+900*w)/sr)*w*np.exp(-4*t)
def key(): t = tt(.03); return filt(rng.standard_normal(len(t)), 1800, 6000)*np.exp(-160*t)
def crunch(): t = tt(.13); return filt(rng.standard_normal(len(t)), 900, 5000)*(rng.random(len(t)) > .75)*np.exp(-22*t)
def wah(m, d):  # cartoon "wah"
    t = tt(d); p = t/d; x = sum(np.sin(2*np.pi*f(m)*k*t + .25*np.sin(2*np.pi*6*t)*p)/k for k in range(1, 8)); return filt(x, 150, 1400)*np.sin(np.pi*p)**.5*.5
def lead(m, d=.22):
    t = tt(d); w = f(m)*t; return filt(np.sign(np.sin(2*np.pi*w))*.5 + ((w*1.004) % 1)*2-1, 250, 4200)*np.minimum(1, t/.008)*np.exp(-5*t)
def snare_roll(a, b):
    t, k = a, 0
    while t < b: put(clap(), t, .08+.3*(t-a)/(b-a)); t += .25 if t < (a+b)/2 else .125
def riser(a, b): d = b-a; put(whoosh(d), a, .5); put(slide(220, 1300, d), a, .06, rv=.5)
HOOK = [(0, 77), (.5, 76), (.75, 74), (1.25, 72), (1.75, 74), (2, 77), (2.5, 79), (2.75, 81), (3.25, 79), (3.75, 77)]
def groove(a, b, full=True, drums=1., hook=False, four=False):
    for i in range(int(round((b-a)/.25))):
        t = a+i*.25; k = int(round(t/.25)) % 8; ch = CH[bar(t)]; u = UP
        if k % 2 == 0: put(kick(), t, .8*drums)
        if k in (2, 6): put(clap(), t, .36*drums)
        put(hat(), t, .1*drums); put(hat(), t+.125, .2*drums, .3)
        if four and k % 2: put(hat(), t, .3, -.2)
        if k in (1, 3, 4, 7): put(chord([n+u for n in ch], .28, 3200), t, .5, -.25)
        if k in (0, 3, 5, 6): put(bass(RT[bar(t)]+u+(12 if k == 5 else 0)), t, .5, rv=0)
        if full: put(mar([ch[0], ch[2], ch[1]+12, ch[2], ch[0]+12, ch[2], ch[1]+12, ch[0]+12][k]+12+u, .4), t, .17, .4*(-1)**i, .35)
    if hook:
        t0 = a
        while t0 < b:
            for dt, m in HOOK:
                if t0+dt < b: put(lead(m+UP), t0+dt, .15, .15, .4); put(mar(m+12+UP), t0+dt, .16, -.15, .4)
            t0 += 4
# 0 strut, then the surprise
groove(0, 3, hook=True); put(scratch(), 3, .7); put(slide(1500, 380, .48), 3.02, .18, rv=.5)
put(kick(), 3.5, 1); put(bloop(200, 900, .2), 3.5, .8); put(clap(), 3.5, .3)
for i, n in enumerate([65, 69, 72, 77]): put(mar(n+12), 3.56+i*.05, .4, rv=.5)
put(chord([65, 69, 72, 75], .8), 3.56, .6)
for t in (4.25, 4.5, 4.75, 5): put(bloop(350, 750, .1), t, .3); put(bass(41), t, .3)
put(whoosh(.45), 5.15, .5)
# 5.5 the 2 a.m. searches: half-time, music box, typing
for b, ch in ((5.5, 1), (7.5, 2), (9.5, 0), (11.5, 3)): put(pad([n-12 for n in CH[ch]]+[CH[ch][0]], 2.1), b, .3, rv=.6)
for i in range(14): t = 6+i*.5; put(mar([89, 84, 81, 84][i % 4] if i % 8 < 4 else [86, 82, 77, 82][i % 4], .9), t, .13, .5*(-1)**i, .7)
for i in range(7): put(kick(), 6+i, .5); put(clap(), 6.5+i, .14); put(hat(), 6.25+i, .12); put(hat(), 6.75+i, .12)
for t0, n in ((6, 26), (7.5, 22), (9, 27), (10.5, 32)):
    put(bloop(400, 900, .1), t0-.05, .4)
    for j in range(n): put(key(), t0+j*.85/n, .5*(.7+.3*rng.random()), rng.random()*.6-.3)
for i, m in enumerate((63, 62, 61)): put(wah(m, .2 if i < 2 else .45), 8.45+i*.16, .16)
for t in (9.95, 10.12, 10.28): put(crunch(), t, .6)
put(bloop(500, 1500, .12), 11.5, .4); riser(12, 13); snare_roll(12, 13)
# 13 meet Tuulit
put(bloop(220, 1100, .18), 13.05, .9); put(whoosh(.5, False), 13.05, .4); put(kick(), 13, 1)
for i, m in enumerate((65, 69, 72, 77, 81)): put(mar(m), 13.08+i*.045, .32, -.6+i*.3, .5)
groove(13.5, 17, full=False, hook=True)
for i in range(6): put(bloop(350+i*70, 700+i*90, .1), 14+i*.06, .22, -.5+i*.2)
# 17 see it, log it
groove(17, 25, hook=True)
for t in (16.75, 20.6, 24.75): put(whoosh(.4), t, .5)
for t in (17.9, 19): put(bloop(300, 900, .14), t, .4)
for i, t in enumerate((22, 22.5, 23, 23.5, 24)): put(mar([72, 74, 77, 79, 84][i]+12), t, .4, rv=.5); put(bloop(350+90*i, 700+150*i, .1), t, .35)
# 25 cramps, then breathe
put(kick(), 25, .9); put(pad([38, 41, 44], 1.6), 25, .35)
for t0, d, g in ((25.35, .3, .6), (25.8, .5, .9)):
    t = tt(d); p = t/d; x = np.sign(np.sin(2*np.pi*np.cumsum(60+50*p+25*np.sin(2*np.pi*31*t))/sr))*np.sin(np.pi*p)**.6; put(filt(x, 60, 900), t0, .3*g); put(whoosh(d), t0, .5*g)
put(kick(), 25.55, .9); put(kick(), 26.1, 1); put(whoosh(.6, False), 26.5, .5, rv=.6)
for i in range(2):
    t0 = 27+i*1.5 if i == 0 else 28.5
    n = filt(rng.standard_normal(int(sr*1.4)), 400, 2200)*np.sin(np.pi*np.linspace(0, 1, int(sr*1.4)))**2; put(n, t0, .13 if i == 0 else .09, rv=.4)
put(pad([53, 60, 65, 69, 72], 1.7), 26.7, .42, rv=.7); put(pad([46, 58, 62, 65, 70], 1.6), 28.4, .42, rv=.7)
for i, m in enumerate((77, 81, 84, 81, 77, 82)): put(mar(m, 1), 26.9+i*.5, .2, .4*(-1)**i, .7)
put(whoosh(.35), 29.65, .5)
# 30 bananas
groove(30, 34, hook=True)
for i, t in enumerate((31.5, 32, 32.5, 33, 33.5)): put(bloop(500, 1200, .1), t, .45); [put(mar(m+i*2-i//3), t+j*.06, .34, rv=.5) for j, m in enumerate((84, 89))]
# 34 rough day, then a friend
put(pad([50, 57, 62, 65], 2.1), 34, .4, rv=.6); put(pad([46, 58, 62, 65], 1.6), 36, .4, rv=.6)
for i, m in enumerate((77, 74, 72, 69, 70, 74)): put(mar(m, 1.1), 34.25+i*.5, .22, .3*(-1)**i, .7)
put(bloop(300, 700, .12), 35.6, .5); put(slide(500, 1500, .9), 36, .09, rv=.6)
for i, m in enumerate((84, 89)): put(mar(m, 1), 36.95+i*.12, .5, rv=.6)
put(bloop(400, 1000, .12), 37.2, .5); groove(37.5, 39, full=False, drums=.7)
for i in range(4): put(hat(), 38.25+i*.25, .5); put(bloop(200, 260, .05), 38.25+i*.25, .3)
put(pad([53, 60, 65, 69, 72, 77], 2), 39.15, .5, rv=.7); put(kick(), 39.2, .8)
for i, m in enumerate((65, 69, 72, 77, 81, 84)): put(mar(m+5 if i > 3 else m, 1), 39.2+i*.07, .34, -.5+i*.2, .6)
riser(40, 41); snare_roll(40, 41)
# 41 party, one tone up
UP = 2; put(kick(), 41, 1); put(whoosh(.7, False), 41, .5)
groove(41, 49, hook=True, four=True)
for t in range(41, 49): put(clap(), t+.5, .3, -.4); put(clap(), t+.52, .22, .4)
for t in (43, 45, 47): put(whoosh(.35), t-.3, .5); put(bloop(300, 1000, .16), t, .5)
for i in range(8): put(chord([n+14 for n in CH[bar(47+i*.25)]], .2, 5000), 47+i*.25, .35, .4*(-1)**i)
# 49 the promise
put(whoosh(.5, False), 49, .5); put(pad([43, 55, 62, 67, 71], 3.2), 49.1, .4, rv=.6)
for t, m in ((49.3, 67), (50, 69), (50.9, 74)): put(mar(m, 1), t, .5, rv=.6); put(kick(), t, .45)
put(bloop(300, 900, .14), 51.35, .6); riser(51.5, 52.5)
# 52.5 end card
put(bloop(220, 1100, .18), 52.5, .7); put(kick(), 52.5, 1); groove(52.5, 59, hook=True, four=True)
put(slide(1500, 420, .3), 53.2, .12, rv=.5); put(bloop(300, 900, .14), 53.5, .6)
for i, m in enumerate((79, 83, 86)): put(mar(m), 54+i*.05, .42, rv=.5)
put(bloop(400, 1000, .12), 56, .5)
for i, m in enumerate((84, 91)): put(mar(m), 56+i*.1, .4, rv=.5)
put(kick(), 59, 1); put(chord([67, 71, 74, 79], .9), 59, .7, rv=.7); put(bass(31, .9), 59, .6)
for i, m in enumerate((67, 71, 74, 79, 83)): put(mar(m, 1), 59+i*.04, .4, rv=.6)
t = tt(1.3); ir = np.stack([filt(rng.standard_normal(len(t)), 300, 6000)*np.exp(-5*t) for _ in 'LR'], 1); ir /= np.sqrt((ir**2).sum(0))
g = np.ones(len(dry)); g[int(5.5*sr):int(12.8*sr)] = 1.5; dry *= g[:, None]; wet *= g[:, None]  # lift the quiet night scene
x = dry+np.stack([fftconvolve(wet[:, k], ir[:, k])[:len(dry)] for k in (0, 1)], 1)*.9
x = x[:N]; x = np.tanh(x/np.percentile(abs(x), 99.7)*.85); x[-int(.3*sr):] *= np.linspace(1, 0, int(.3*sr))[:, None]
wavfile.write(sys.argv[1], sr, (x/abs(x).max()*.89*32767).astype(np.int16))
for a in range(0, 60, 4): print(a, round(float(20*np.log10(np.sqrt((x[a*sr:(a+4)*sr]**2).mean()))), 1), end=' | ')
