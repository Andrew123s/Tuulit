"""Original soundtrack, synthesised from scratch and timed to motion.html (120 BPM, F major)."""
import numpy as np, sys
from scipy.signal import butter, sosfilt, fftconvolve
from scipy.io import wavfile
sr=48000; D=23.0; N=int(sr*D); rng=np.random.default_rng(7)
dry=np.zeros((N+sr*3,2)); wet=np.zeros_like(dry)
f=lambda m:440*2**((m-69)/12)
tt=lambda d:np.arange(int(sr*d))/sr
def filt(x,lo=None,hi=None):
    if lo: x=sosfilt(butter(2,lo,'highpass',fs=sr,output='sos'),x)
    if hi: x=sosfilt(butter(2,hi,'lowpass',fs=sr,output='sos'),x)
    return x
def put(x,t,g=1,pan=0,rv=.2):
    i=int(t*sr); x=x*np.minimum(1,np.arange(len(x))/60)*np.minimum(1,np.arange(len(x))[::-1]/240)
    st=np.stack([x*np.sqrt((1-pan)/2),x*np.sqrt((1+pan)/2)],1)*g*1.3; e=min(len(dry),i+len(x)); dry[i:e]+=st[:e-i]; wet[i:e]+=st[:e-i]*rv
def mar(m,d=.7): t=tt(d); w=2*np.pi*f(m)*t; return np.sin(w)*np.exp(-6*t)+.35*np.sin(3.93*w)*np.exp(-18*t)+.12*np.sin(9.5*w)*np.exp(-45*t)
def chord(ns,d=.35,hi=2600):
    t=tt(d); x=sum(((f(n)*k*t)%1)*2-1 for n in ns for k in(.997,1.004)); return filt(x,180,hi)*np.exp(-7*t)/len(ns)/2
def pad(ns,d):
    t=tt(d); x=sum(np.sin(2*np.pi*f(n)*k*t)+.3*np.sin(4*np.pi*f(n)*k*t) for n in ns for k in(.998,1.003)); return x/len(ns)/2*np.minimum(1,t/.15)*np.minimum(1,(d-t)/.3)
def bass(m,d=.3): t=tt(d); return np.tanh(1.8*(np.sin(2*np.pi*f(m)*t)+.35*np.sin(4*np.pi*f(m)*t)))*np.exp(-4*t)
def kick(): t=tt(.35); return np.sin(2*np.pi*(48*t+110/28*(1-np.exp(-28*t))))*np.exp(-9*t)
def clap():
    t=tt(.22); n=filt(rng.standard_normal(len(t)),900,6500); return n*(np.exp(-26*t)+.7*(np.exp(-300*((t-.012)%.012))*(t<.036)))
def hat(): t=tt(.06); return filt(rng.standard_normal(len(t)),7500)*np.exp(-70*t)
def whoosh(d,up=True):
    t=tt(d); n=rng.standard_normal(len(t)); p=t/d; e=p**2.2 if up else (1-p)**2*np.minimum(1,p*12)
    a,b=filt(n,300,1200),filt(n,1800,7000); k=p if up else 1-p; return (a*(1-k)+b*k)*e
def bloop(a,b,d=.16): t=tt(d); fr=a+(b-a)*(t/d)**.6; return np.sin(2*np.pi*np.cumsum(fr)/sr)*np.exp(-9*t/d*.5)
def slide(a,b,d): t=tt(d); fr=a*(b/a)**(t/d); return np.sin(2*np.pi*np.cumsum(fr)/sr+.6*np.sin(2*np.pi*9*t))*np.minimum(1,t/.04)
CH=[[65,69,72],[62,65,69],[58,62,65],[60,64,67]]; RT=[41,38,34,36]; bar=lambda t:int(t//2)%4
# 1 drop → full stop
put(slide(1500,420,.48),.02,.16,rv=.5); put(bloop(300,900,.14),.5,.7); put(kick(),.5,.9)
for i,m in enumerate([77,74,72,69,67,65]): put(mar(m),.53+i*.055,.3,.6-i*.2,.4)
put(bloop(500,1000,.12),1,.3); put(bloop(250,700,.12),1.25,.5); put(kick(),1.25,.6); put(whoosh(.42),1.6,.5)
# 2 moods: one stab per expression, sad → happy
for t,c in[(2,[57,62,65]),(2.5,[58,61,65]),(3,[60,65,67]),(3.5,[60,65,69,72])]: put(chord(c,.45),t,.75); put(bloop(350,520+260*(t-2),.12),t+.06,.35,.3); put(kick(),t,.8)
for i in range(16): put(hat(),2+i*.125,.12+.1*(i%2),.3)
for t in(2.5,3.5): put(clap(),t,.28)
put(whoosh(.4),3.62,.5)
# 3 cramps: squeeze, squeeze, let go
put(kick(),4,.9); put(pad([38,41,44],1.5),4,.35)
for t0,d,g in[(4.5,.26,.5),(4.9,.4,.8)]:
    t=tt(d); p=t/d; x=np.sign(np.sin(2*np.pi*np.cumsum(60+50*p+25*np.sin(2*np.pi*31*t))/sr))*np.sin(np.pi*p)**.6; put(filt(x,60,900),t0,.32*g); put(whoosh(d),t0,.5*g)
put(kick(),4.62,.9); put(kick(),5.1,1); put(clap(),5.1,.25); put(whoosh(.55,False),5.5,.5,rv=.6); put(slide(700,240,.45),5.55,.1,rv=.6)
# 4 cycle ring: one note per day, same easing as the picture
io=lambda p:8*p**4 if p<.5 else 1-((-2*p+2)**4)/2
pen=[53,55,57,60,62]; g=np.linspace(6.05,7.5,4000); v=np.array([io((x-6.05)/1.45) for x in g])*28
for i in range(28):
    t=g[min(3999,np.searchsorted(v,i+.3))]; put(mar(pen[i%5]+12*(i//5)-(12 if i>24 else 0),.5),t,.16+.1*(i%7==0),np.sin(i/28*2*np.pi)*.8,.5)
put(pad(CH[0],2),6,.18); put(whoosh(.4),8.12,.4)
for t in(7.5,8): put(kick(),t,.8); put(chord(CH[0],.3),t,.5)
# 5 mascot pop, then the groove
put(bloop(220,1100,.18),8.6,.8); put(whoosh(.5,False),8.62,.4)
for i,m in enumerate([65,69,72,77,81]): put(mar(m),8.64+i*.045,.28,-.6+i*.3,.5)
def groove(a,b,full=True):
    n=int(round((b-a)/.25))
    for i in range(n):
        t=a+i*.25; k=i%8; c=CH[bar(t)]
        if k%2==0: put(kick(),t,.8)
        if k in(2,6): put(clap(),t,.34)
        put(hat(),t,.1); put(hat(),t+.125,.2,.3)
        if k in(1,3,4,7): put(chord(c,.28,3000),t,.5,-.25)
        if k in(0,3,5,6): put(bass(RT[bar(t)]+(12 if k==5 else 0)),t,.5,rv=0)
        if full: put(mar([c[0],c[2],c[1]+12,c[2],c[0]+12,c[2],c[1]+12,c[0]+12][k]+12,.4),t,.2,.4*(-1)**i,.35)
groove(9,16.25)
for i in range(6): put(bloop(350+i*70,700+i*90,.1),9.25+i*.06,.22,-.5+i*.2)
put(whoosh(.45),10.1,.5); put(slide(260,900,.3),10.46,.2); put(bloop(300,800,.15),10.62,.5)
for t in(12,13.5,15): put(whoosh(.35),t-.2,.5); put(bloop(400,1000,.14),t+.16,.45)
put(whoosh(.35),16.28,.6)
# 6 promise: quiet
put(pad([41,53,60,65,69],2.1),16.6,.4,rv=.5)
for t,m in[(16.6,65),(17,67),(17.12,69),(17.55,72)]: put(mar(m,1),t,.5,rv=.6); put(kick(),t,.4)
put(bloop(300,900,.14),17.85,.6); put(whoosh(.42),18.1,.6)
# 7 end card
put(bloop(220,1100,.18),18.55,.6); groove(18.5,22); put(slide(1500,420,.3),19.2,.12,rv=.5); put(bloop(300,900,.14),19.52,.6)
for t0,ns in[(20,[77,81,84]),(20.5,[72,77])]:
    for i,m in enumerate(ns): put(mar(m),t0+i*.05,.4,rv=.5)
put(kick(),22,.9); put(chord(CH[0]+[77],.8),22,.6,rv=.7); put(bass(29,.9),22,.6)
for i,m in enumerate([65,69,72,77]): put(mar(m,1),22+i*.04,.4,rv=.6)
t=tt(1.3); ir=np.stack([filt(rng.standard_normal(len(t)),300,6000)*np.exp(-5*t) for _ in'LR'],1); ir/=np.sqrt((ir**2).sum(0))
x=dry+np.stack([fftconvolve(wet[:,k],ir[:,k])[:len(dry)] for k in(0,1)],1)*.9
x=x[:N]; x=np.tanh(x/np.percentile(abs(x),99.7)*.85); x[-int(.35*sr):]*=np.linspace(1,0,int(.35*sr))[:,None]
wavfile.write(sys.argv[1],sr,(x/abs(x).max()*.89*32767).astype(np.int16))
