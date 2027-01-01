import numpy as np,subprocess,re,glob,wave,functools
from scipy.signal import lfilter,butter,fftconvolve,resample_poly
import tinysoundfont as T,pyloudnorm as pyln
sr=48000;D=20.0;N=int(sr*D);TAIL=sr*3;OFF=0;rng=np.random.default_rng(5)
B={k:np.zeros((2,N+TAIL)) for k in('dr','bass','gtr','mal','pad','fx')}
def add(bus,x,t,v=1,p=0):
    i=int((t+OFF)*sr)
    if x.ndim==1:x=np.stack([x*np.cos((p+1)*np.pi/4),x*np.sin((p+1)*np.pi/4)])*1.41
    n=min(x.shape[1],N+TAIL-i)
    if n>0:B[bus][:,i:i+n]+=x[:,:n]*v
S={'C':0,'Cs':1,'D':2,'Ds':3,'E':4,'F':5,'Fs':6,'G':7,'Gs':8,'A':9,'As':10,'B':11}
def m(n):a=re.match(r'([A-G]s?)(\d)',n);return S[a[1]]+12*(int(a[2])+1)
def load(p):
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',p,'-ac','1','-ar',str(sr),'-f','f32le','-'],capture_output=True).stdout,np.float32).astype(float)
    k=np.argmax(np.abs(x)>.04*np.abs(x).max());x=x[max(0,k-60):];return x/np.abs(x).max()
SM={k:{m(re.search(r'([A-G]s?\d)\.mp3',f)[1]):f for f in glob.glob(f'node_modules/tonejs-instrument-{k}-mp3/*.mp3')} for k in('guitar-acoustic','guitar-nylon','xylophone','contrabass','bass-electric')}
del SM['guitar-nylon'][m('D5')]
load=functools.lru_cache(None)(load)
def note(inst,n,d,rel=.12):
    n=m(n) if isinstance(n,str) else n;b=min(SM[inst],key=lambda q:abs(q-n));x=load(SM[inst][b]);r=2**((n-b-(.155 if inst=='xylophone' else 0))/12)
    k=min(int((d+rel)*sr),int(len(x)/r)-2);x=np.interp(np.arange(k)*r,np.arange(len(x)),x)
    q=min(k,int(rel*sr));x[-q:]*=np.linspace(1,0,q)**2;return x
# drums: recorded kit from the sound font
sy=T.Synth(samplerate=sr);sf=sy.sfload('/usr/share/sounds/sf2/TimGM6mb.sf2')
@functools.lru_cache(None)
def dr(k,vel=110,d=1.0,kit=0):
    s=T.Synth(samplerate=sr);f=s.sfload('/usr/share/sounds/sf2/TimGM6mb.sf2');s.program_select(9,f,128,kit,True);s.noteon(9,k,vel)
    x=np.frombuffer(s.generate(int(sr*d)),np.float32).reshape(-1,2).T.astype(float);return x/max(1e-9,np.abs(x).max())
def filt(x,f,kind,o=2):b,a=butter(o,np.array(f)/(sr/2),kind);return lfilter(b,a,x)
def nz(d):return rng.standard_normal(int(sr*d))
def kick():
    q=np.arange(int(sr*.32))/sr;x=np.sin(2*np.pi*(48*q+ (150-48)/38*(1-np.exp(-38*q))))*np.exp(-q*11);x[:int(sr*.004)]+=nz(.004)*.25;return x
KICK=kick()
def clap():
    x=np.zeros(int(sr*.3));
    for o in(0,.009,.019,.028):
        e=nz(.27)*np.exp(-np.arange(int(sr*.27))/sr*(130 if o<.028 else 22));i=int(o*sr);x[i:i+len(e)]+=e[:len(x)-i]
    x=filt(x,[900,4200],'band');return x/np.abs(x).max()
CLAPS=[clap() for _ in range(6)]
def snap():
    q=np.arange(int(sr*.12))/sr;x=filt(nz(.12),[1600,3400],'band')*np.exp(-q*60)+np.sin(2*np.pi*2300*q)*np.exp(-q*80)*.5;return x/np.abs(x).max()
def shk():
    q=np.arange(int(sr*.07))/sr;x=filt(nz(.07),6500,'high')*np.minimum(1,q/.012)*np.exp(-q*50);return x/np.abs(x).max()
SH=[shk() for _ in range(8)]
CH={'C':['G4','C4','E4','C5'],'Am':['A4','C4','E4','A4'],'F':['A4','C4','F4','A4'],'G':['G4','D4','G4','B4'],'Em':['G4','E4','G4','B4'],'Dm':['A4','D4','F4','A4']}
def strum(c,t,v=1,d=.16,up=False,bus='gtr',inst='guitar-acoustic',sp=.011):
    ns=CH[c][::-1] if up else CH[c]
    for i,n in enumerate(ns):
        x=note(inst,n,d,.09);x=filt(x,180,'high');add(bus,x,t+i*sp+rng.uniform(0,.002),.20*v*rng.uniform(.85,1.05),-.3+.1*i)
def bass(n,t,d=.3,v=1):x=note('bass-electric',n,d,.09);x=filt(x,1500,'low');x*=np.exp(-np.arange(len(x))/sr*1.6);add('bass',x,t,.62*v)
def xy(n,t,v=1,p=.25):
    n=m(n) if isinstance(n,str) else n
    add('mal',note('xylophone',n,.8,.3),t,.30*v,p);add('mal',note('guitar-nylon',n-12,.22,.12),t,.17*v,-.3)
def k(t,v=1):add('dr',KICK,t,.75*v)
def c(t,v=1):add('dr',CLAPS[rng.integers(6)],t+rng.uniform(0,.004),.36*v,.05);add('dr',dr(39 if v>.5 else 37,100),t,.05*v)
def groove(t0,beats,full=1):
    for i in range(int(beats*4)):
        t=t0+i*.125;p=i%16
        add('dr',SH[i%8],t+(.012 if i%2 else 0),(.11 if i%4==2 else .05)*full,.35)
        if p in(0,6,8,11):k(t,1 if p in(0,8) else .7)
        if p in(4,12):c(t,1)
        if p==14 and full>=1:add('dr',snap(),t,.10,-.4)
root={'C':'C2','Am':'A1','F':'F1','G':'G1','Em':'E2','Dm':'D2'};fif={'C':'G2','Am':'E2','F':'C2','G':'D2','Em':'B1','Dm':'A1'}
def up8(n):return m(n)+12
def bar(t0,cs,beats=4):  # cs: chord per half bar
    h=int(beats/2)
    for j in range(h):
        ch=cs[j%len(cs)];t=t0+j
        strum(ch,t,1,.2);strum(ch,t+.25,.75,.09,True);strum(ch,t+.5,.9,.12);strum(ch,t+.75,.9,.14,True)
        if j%2:strum(ch,t+.625,.5,.07)
        r=m(root[ch])+(12 if m(root[ch])<33 else 0);bass(r,t,.3);bass(m(fif[ch])+(12 if m(fif[ch])<33 else 0),t+.5,.18,.85);bass(r+12 if r<45 else r,t+.75,.16,.8)
def tune(t0,s):  # eighths, "." = rest
    for i,n in enumerate(s.split()):
        if n!='.':xy(n,t0+i*.25,1 if i%2==0 else .85)
# ---------- score ----------
def buzz(t,d=.32):
    q=np.arange(int(sr*d))/sr;x=np.sign(np.sin(2*np.pi*158*q))*.5+np.sin(2*np.pi*158*q)+.6*filt(nz(d),[300,2400],'band')*(.5+.5*np.sign(np.sin(2*np.pi*158*q)));x=filt(x,[110,2600],'band')*np.minimum(1,q/.012)*np.minimum(1,(d-q)/.03);x/=np.abs(x).max();add('fx',x,t,.27)
def ding(t):
    for i,f in enumerate((1318.5,1760)):
        q=np.arange(int(sr*.5))/sr;add('fx',np.sin(2*np.pi*f*q)*np.exp(-q*11)*np.minimum(1,q/.003),t+i*.07,.05,.2)
def whoosh(t,d=.5,v=1,lo=350,hi=3800,p0=-.6,p1=.6):  # peak at t
    n=int(sr*d);q=np.arange(n)/n;x=nz(d);o=np.zeros(n);u=q**1.0;env=np.where(q<.62,(q/.62)**2.2,((1-q)/.38)**1.6)
    for f in np.geomspace(lo,hi,9):
        cen=lo*(hi/lo)**np.where(q<.62,q/.62,1-(q-.62)/.38*.6);o+=filt(x,[f*.8,min(f*1.25,22000)],'band',1)*np.exp(-(np.log(cen/f)/.38)**2)
    o*=env;o/=np.abs(o).max();pn=np.linspace(p0,p1,n);add('fx',np.stack([o*np.cos((pn+1)*np.pi/4),o*np.sin((pn+1)*np.pi/4)])*1.41,t-d*.62,.34*v)
def splash(t,v=1,p=0):
    q=np.arange(int(sr*.9))/sr;x=filt(nz(.9),[500,7000],'band')*np.minimum(1,q/.004)*(np.exp(-q*9)+.25*np.exp(-q*3.5));x/=np.abs(x).max();add('fx',x,t,.30*v,p)
    z=np.arange(int(sr*.16))/sr;add('fx',np.sin(2*np.pi*(95*z+3*np.exp(-z*30)))*np.exp(-z*22),t,.4*v)
    for i in range(7):
        f=rng.uniform(420,1300);z=np.arange(int(sr*.07))/sr;add('fx',np.sin(2*np.pi*(f*z+f*2.6*z*z))*np.exp(-z*45)*np.minimum(1,z/.004),t+.07+rng.uniform(0,.42),.09*v,rng.uniform(-.6,.6))
def pop(t,f=420,v=1,p=0):q=np.arange(int(sr*.09))/sr;add('fx',np.sin(2*np.pi*(f*q+f*5*q*q))*np.exp(-q*38)*np.minimum(1,q/.002),t,.34*v,p)
def chime(t,ns=('E6','G6','C7'),v=1):
    for i,n in enumerate(ns):add('mal',note('xylophone',n,1,.4),t+i*.06,.26*v,-.2+.2*i)
def tick(t,v=1,f=1900):q=np.arange(int(sr*.03))/sr;add('fx',(np.sin(2*np.pi*f*q)+.5*filt(nz(.03),3000,'high'))*np.exp(-q*220),t,.2*v)
def boom(t,v=1):q=np.arange(int(sr*1.1))/sr;add('fx',np.sin(2*np.pi*(41*q+2.6*(1-np.exp(-q*24))))*np.exp(-q*3.6),t,.75*v)
def reel(t,d,v=1):
    x=t
    while x<t+d:tick(x,.35*v,2600);x+=.034
def stab(t,ch,bn,v=1.25):strum(ch,t,v,.28);k(t,1.15);c(t,1);bass(bn,t,.35,1.1)
def chomp(t):
    q=np.arange(int(sr*.2))/sr;x=filt(nz(.2),[700,5000],'band')*(np.exp(-q*50)+.7*np.exp(-((q-.055)/.006)**2)*1.);x/=np.abs(x).max();add('fx',x,t,.6);boom(t,1)
def pad(ns,t,d,v=1):
    q=np.arange(int(sr*d))/sr;e=np.minimum(1,q/.5)*np.minimum(1,(d-q)/.5)
    for i,n in enumerate(ns):
        f=440*2**((m(n)-69)/12)
        for de,p in((-.0025,-.6),(.0025,.6)):
            x=sum(np.sin(2*np.pi*f*(1+de)*h*q+i+h)/h**2 for h in(1,2,3));add('pad',x*e,t,.038*v,p)
def rank(u):
    kk=(lambda z:4*z**3 if z<.5 else 1-(-2*z+2)**3/2)(min(1,u/1.2));return max(1,round(128+(1-128)*kk**.62))
def stretch(t,d=.3):q=np.arange(int(sr*d))/sr;add('fx',np.sin(2*np.pi*(190*q+430*q*q/d))*np.minimum(1,q/.02)*np.minimum(1,(d-q)/.03),t,.12)
def cricketless():pass
def body(x,t,v,p=0):x=x/np.abs(x).max();add('fx',x,t,v,p)
def low(n,t,d=.16,v=1):bass(n,t,d,v)
def gasp(t,v=.13):q=np.arange(int(sr*.22))/sr;body(filt(nz(.22),[700,2600],'band')*np.sin(np.pi*q/.22)**2,t,v)
def chirp(t,v=.09,p=-.6):
    for i,(f0,f1) in enumerate(((2500,3200),(2700,3400),(2500,3300))):
        q=np.arange(int(sr*.06))/sr;add('fx',np.sin(2*np.pi*(f0*q+(f1-f0)/.12*q*q))*np.sin(np.pi*q/.06),t+i*.085,v,p+.2*i)
def croak(t,f=62,d=.17,v=.42):
    q=np.arange(int(sr*d))/sr;x=np.sum([np.sin(2*np.pi*(f*7+f*.9*h)*q)/(1+h*.35) for h in range(8)],0)*(.5+.5*np.sign(np.sin(2*np.pi*f*q)))*np.sin(np.pi*q/d)**.6;body(filt(x,[250,2400],'band'),t,v)
def ribbit(t,v=1):croak(t,58,.13,.34*v);croak(t+.15,74,.17,.42*v)
def crunch(t,v=1):
    q=np.arange(int(sr*.13))/sr;body(filt(nz(.13),[900,6500],'band')*(np.exp(-q*70)+.6*np.exp(-((q-.035)/.005)**2)+.4*np.exp(-((q-.06)/.004)**2)),t,.55*v);add('dr',dr(37,120,.3),t,.3*v)
def slap(t):
    q=np.arange(int(sr*.35))/sr;x=filt(nz(.35),[900,7500],'band')*(np.exp(-q*70)+.25*np.exp(-q*14));add('fx',x/np.abs(x).max(),t,.75);add('dr',dr(39,127),t,.3);boom(t,.8)
OFF=0
# 0-3 getting dressed
groove(0,6);bar(0,['C','F','G'],6);tune(0,'E6 G6 C7 G6 A6 . F6 A6 . D6 G6 B6');add('dr',dr(49,105,2),0,.13)
for i in range(6):
    if i:whoosh(i*.5,.16,.38,900,5200,-.4+.13*i,.4-.13*i)
    pop(.01+i*.5,(430,480,540,640,500,700)[i],.75,(-.3,.3)[i%2])
c(2.75,.5);c(2.875,.8)
# 3-6 one feeling a beat
def f_star(t):chime(t,('G6','C7','E7','G7'),1);stab(t,'C','C2')
strum('C',3,1.2,.25);k(3,1);bass('C2',3,.2);xy('E6',3);xy('G6',3.25,.8);c(3.25,.5)
f_star(3.5);c(3.75,.6)
k(4,1);bass('A1',4,.4)
for i,n in enumerate(('E6','Ds6','D6','Cs6')):xy(n,4+i*.125,.85)
boom(4.5,.7);k(4.5,1);
for i in range(5):tick(4.55+i*.08,.7,1500+250*i);pop(4.55+i*.08,700+90*i,.3,(-.5,.5)[i%2])
bass('Fs1',4.5,.4)
splash(5.0,1.0);k(5,.9);bass('F1',5,.3);pop(5.05,180,1.2)
k(5.5,1.1);bass('Fs1',5.5,.4,1.1)
for i in range(6):x=np.sign(np.sin(2*np.pi*(210+70*((i*3)%4))*np.arange(int(sr*.06))/sr));add('fx',filt(x,3000,'low'),5.5+i*.075,.10,(-.3,.3)[i%2])
# 6-9 the creatures
groove(6,6);bar(6,['F','G','C'],6);tune(6,'A6 C7 A6 G6 B6 D7 . . . E6 G6 C7')
for i in range(6):whoosh(6+i*.25+.02,.14,.42,900,5600,(-.7,.7)[i%2],0);pop(6.02+i*.25,380+60*i,.6)
add('dr',dr(49,110,2),7.5,.15);boom(7.5,.35)
for i in range(18):pop(7.5+i*.028,420+45*i,.22,-.7+.08*i)
# 9-12 a shy friend: small and tiptoeing
splash(9.02,.5);stretch(9.1,.3)
for i in range(12):
    t=9+i*.25;low(('C2','G2','F2','G2')[i%4],t,.13,.8)
    if i%2:add('gtr',filt(note('guitar-nylon',('E4','G4','A4','G4')[(i//2)%4],.14,.06),180,'high'),t,.42,-.25)
    add('dr',SH[i%8],t+.125,.10,.3)
    if i%4==0:k(t,.45)
tune(9.5,'E6 . G6 . . C6 E6 .');chime(10.5,('G5','C6'),.6);pop(9.72,240,.8);xy('A6',11.5,.6);xy('G6',11.75,.6)
for i in range(3):pop(10.2+i*.35,900+120*i,.22,(-.3,.3)[i%2])
# 12-15 another one? it builds, then stops
splash(12.02,.7);pad(['A3','C4','E4','A4'],12,1.6);pad(['F3','A3','C4','F4'],13.4,1.5);chime(12.85,('E6','A6','C7'),.8);tune(12.5,'A5 . C6 E6 . D6 C6 .')
for i in range(8):low('A1' if i<4 else 'F1',12+i*.25,.15,.6+.04*i);add('dr',SH[i%8],12+i*.25+.125,.08,.3)
for i in range(8):add('dr',dr(38,50+8*i,.3),14+i*.0833,.03+.012*i)
whoosh(14.86,.8,.8,250,3800,.5,-.2)
# 15 the cut
slap(15.0);
for i,n in enumerate(('E5','Ds5')):xy(n,15.5+i*.25,.7)
OFF=-12
# 28-32  the sign-off
groove(28,3);bar(28,['C'],2);bar(29,['F'],2);add('dr',dr(49,110,2),28,.13);pop(28,300,.8);splash(28.02,.6)
tune(28,'G6 . E6 G6 A6 . G6 .');pop(28.5,430,.6);pop(28.8,560,.8);splash(28.78,.35);splash(29.93,.5)
strum('G',29.5,1,.14);strum('G',29.75,1.1,.14,True);bass('G2',29.5,.2);bass('B2',29.75,.2);c(29.75,.5);c(29.875,.8);xy('B6',29.75,.7)
strum('C',30,1.5,1.4,sp=.018);k(30,1.15);c(30,1);bass('C2',30,1.2,1.1);xy('C7',30,1);xy('G6',30,.6);add('dr',dr(49,80,2),30,.08);chime(30.5,('G6','C7'),.55);add('mal',note('xylophone','C7',1,.4),30.75,.0)
# ---------- mix ----------
def rev(x,d,wet):
    n=int(sr*d);ir=rng.standard_normal((2,n))*np.exp(-np.arange(n)/sr*(6.9/d));ir=filt(filt(ir,350,'high'),6500,'low');ir/=np.sqrt((ir**2).sum(1,keepdims=True));return x+wet*np.stack([fftconvolve(x[i],ir[i])[:x.shape[1]] for i in(0,1)])
B['gtr']=rev(B['gtr'],.7,.16);B['mal']=rev(B['mal'],1.1,.22);B['dr']=rev(B['dr'],.45,.10);B['pad']=rev(B['pad'],1.8,.4);B['fx']=rev(B['fx'],.8,.14)
G=dict(dr=.95,bass=1.0,gtr=1.15,mal=1.15,pad=1.0,fx=1.0)
for b in B:print(b,'peak %.2f rms %.3f'%(np.abs(B[b]*G[b]).max(),(B[b][:,:N]*G[b]).std()))
o=sum(B[b]*G[b] for b in B)[:,:N];o=filt(o,32,'high')
f=int(.9*sr);o[:,-f:]*=np.linspace(1,0,f)**1.6
me=pyln.Meter(sr)
def limit(x,ceil):  # smooth look-ahead limiter on 4x peaks
    pk=np.abs(resample_poly(x,4,1,axis=1)).max(0).reshape(-1,4).max(1);w=int(.004*sr)
    from scipy.ndimage import maximum_filter1d
    g=np.minimum(1,ceil/np.maximum(maximum_filter1d(pk,2*w+1),1e-9));a=np.exp(-1/(.07*sr));r=np.empty_like(g);y=1.
    for i,v in enumerate(g):y=min(v,1-(1-y)*a);r[i]=y
    return x*np.convolve(np.pad(r,w,mode='edge'),np.ones(2*w+1)/(2*w+1),'valid')
g=10**((-14-me.integrated_loudness(o.T))/20)
for _ in range(3):
    y=limit(np.tanh(o*g*.8)/.8,10**(-1.6/20));l=me.integrated_loudness(y.T);g*=10**((-14-l)/20)
y=limit(np.tanh(o*g*.8)/.8,10**(-1.6/20))
print('LUFS %.1f truepeak %.2f dB'%(me.integrated_loudness(y.T),20*np.log10(np.abs(resample_poly(y,4,1,axis=1)).max())))
w=wave.open('ad4.wav','wb');w.setnchannels(2);w.setsampwidth(2);w.setframerate(sr);w.writeframes((np.clip(y.T,-1,1)*32767).astype('<i2').tobytes())
np.savez('stems4.npz',**{b:B[b][:,:N].astype('f4')*G[b] for b in B})
