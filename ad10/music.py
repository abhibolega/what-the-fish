src=open('/home/claude/ad/music4.py').read()
head=src[:src.index('# ---------- score ----------')].replace('D=20.0','D=15.0');sfx=src[src.index('# ---------- score ----------'):src.index('OFF=0\n# 0-3')]
exec(head);exec(sfx)
import tinysoundfont as T
B.update({k:np.zeros((2,N+TAIL)) for k in('amb','wind','drop')})
BT=.625;SW=.565
def at(bar,b):  # bar from 1, beat from 0; off-eighths lean back a little
    f=b%1;i=b-f
    if abs(f-.5)<1e-6:f=SW
    elif abs(f-.75)<1e-6:f=.79
    elif abs(f-.25)<1e-6:f=.29
    return (bar-1)*2.5+(i+f)*BT
def M(n):
    if isinstance(n,int):return n
    if n[1]=='b':return m(n[0]+n[2:])-1
    return m(n)
@functools.lru_cache(None)
def gm(n,prog,d,vel=100,rel=.6):
    s=T.Synth(samplerate=sr);f=s.sfload('/usr/share/sounds/sf2/TimGM6mb.sf2');s.program_select(0,f,0,prog);s.noteon(0,n,vel);a=np.frombuffer(s.generate(int(sr*d)),np.float32).reshape(-1,2).copy();s.noteoff(0,n);b=np.frombuffer(s.generate(int(sr*rel)),np.float32).reshape(-1,2).copy()
    x=np.concatenate([a,b]).T.astype(float);q=int(.03*sr);x[:,-q:]*=np.linspace(1,0,q);return x
REF={}
def play(bus,n,prog,t,d,v,p=0,vel=95,rel=.6):
    n=M(n)
    if prog not in REF:REF[prog]=np.abs(gm(72 if prog in(11,12,108,8,78) else 55,prog,.5,95)).max()
    x=gm(n,prog,round(d,3),vel,rel)/REF[prog]*v;add(bus,np.stack([x[0]*np.cos((p+1)*np.pi/4),x[1]*np.sin((p+1)*np.pi/4)])*1.41,t)
def lead(n,t,v=1,p=.12):
    j=rng.uniform(-.004,.006);t=max(t,.006);play('mal',n,12,t+j,.35,.20*v,p,int(78+22*min(v,1)));play('mal',n,108,t+j,.9,.15*v,-p,int(75+20*min(v,1)),1.0)
def drop(n,t,v=1,p=0):  # a water drop tuned to the tune
    f=440*2**((M(n)-69)/12);q=np.arange(int(sr*.34))/sr;fr=f*(1+.5*np.exp(-((q-.0)/.012))*-1+.0);ph=2*np.pi*np.cumsum(fr)/sr;x=np.sin(ph)*np.exp(-q*17)*np.minimum(1,q/.002)+.25*np.sin(2*ph)*np.exp(-q*40);add('drop',x,t,.17*v,p)
def fag(ns,v=1):  # bassoon with an opinion
    for n,t,d in ns:play('wind',n,70,t,d,.24*v,-.18,92,.12)
def cents(x,n):
    x=x if x.ndim==1 else x.mean(0);x=x[int(.05*sr):int(.05*sr)+16384];X=np.abs(np.fft.rfft(x*np.hanning(len(x)),1<<19));f0=440*2**((n-69)/12);out=[]
    for h in(1,2,.5):
        a,b=[int(f0*h*2**(c/1200)*(1<<19)/sr) for c in(-70,70)];i=a+X[a:b].argmax();out.append((h,round(1200*np.log2(i*sr/(1<<19)/(f0*h))),round(20*np.log10(X[a:b].max()/X.max()))))
    return out
def ub(n,t,d=.34,v=1):
    k=M(n);k=k+12 if k<33 else k;y=note('contrabass',k,.6);o=max(cents(y,k)[:2],key=lambda a:a[2]);x=note('contrabass',k,d,.10);r=2**(-o[1]/1200);x=np.interp(np.arange(int(len(x)/r)-1)*r,np.arange(len(x)),x);x=filt(x,1300,'low');add('bass',x*np.exp(-np.arange(len(x))/sr*1.3),t+rng.uniform(0,.004),.62*v)
V={'F':['F3','A3','C4','E4'],'Dm':['F3','A3','C4','D4'],'Bb':['F3','Bb3','D4','A4'],'C':['E3','Bb3','D4','G4'],'Gm':['F3','Bb3','D4','G4'],'Am':['E3','G3','C4','A4'],'F6':['F3','A3','D4','C5']}
def comp(ch,t,v=1,d=.22,up=False):
    for i,n in enumerate(V[ch][::-1] if up else V[ch]):add('gtr',filt(note('guitar-nylon',M(n),d,.10),150,'high'),t+i*.012+rng.uniform(0,.002),.26*v*rng.uniform(.88,1.04),-.34+.06*i)
R={'F':('F2','C2'),'Dm':('D2','A1'),'Bb':('Bb1','F2'),'C':('C2','G1'),'Gm':('G1','D2'),'Am':('A1','E2'),'F6':('F2','C2')}
def groove2(bar,chs,full=1,beats=4):
    for b in range(beats):
        ch=chs[min(len(chs)-1,int(b/4*len(chs)))]
        # softly lilting guitar, bass on one and the pick-up to three
        if b%2==0:comp(ch,at(bar,b),.85*full);ub(R[ch][0],at(bar,b),.42)
        else:comp(ch,at(bar,b)+.0,.55*full,.12);ub(R[ch][1],at(bar,b+.5),.2,.75)
        comp(ch,at(bar,b+.5),.6*full,.14,True)
        for e in(0,.5):add('dr',SH[(b*2+int(e*2))%8],at(bar,b+e),(.045 if e==0 else .085)*full,.35)
        if full>.6:
            if b in(0,2):add('dr',filt(KICK,900,'low'),at(bar,b),.42 if b==0 else .34)
            if b==2:add('dr',filt(KICK,900,'low'),at(bar,2.75)-.0,.18)
            if b in(1,3):add('dr',snap(),at(bar,b),.17,-.25);add('dr',snap(),at(bar,b)+.011,.08,.4)
def tune2(bar,s,v=1):  # one word per half beat
    for i,n in enumerate(s.split()):
        if n!='.':lead(n,at(bar,i*.5),v*(1 if i%2==0 else .82))
def padc(ns,t,d,v=1):
    for i,n in enumerate(ns):
        f=440*2**((M(n)-69)/12);q=np.arange(int(sr*d))/sr;e=np.minimum(1,q/.7)*np.minimum(1,(d-q)/.8)
        for de,p in((-.002,-.6),(.0022,.6)):add('pad',sum(np.sin(2*np.pi*f*(1+de)*h*q+i+h)/h**2.4 for h in(1,2,3))*e*(1+.12*np.sin(2*np.pi*.8*q+i)),t,.030*v,p)
def wave_(t,v=1):  # a small wave breaking, in time with the wash between scenes; it peaks on the bar line
    whoosh(t,1.25,.36*v,260,2600,-.5,.5)
    for i in range(6):pop(t+.05+rng.uniform(0,.45),rng.uniform(480,1200),.11*v,rng.uniform(-.7,.7))
def bub(t,n=6,d=.6,v=1):
    for i in range(n):pop(t+i*d/n+rng.uniform(0,.04),rng.uniform(420,1250),.13*v,rng.uniform(-.6,.6))
for nm,f_ in(('bass',lambda n:note('contrabass',n,.6)),('nylon',lambda n:note('guitar-nylon',n,.6))):
    for n in((31,34,36,38,41,45) if nm=='bass' else (52,53,57,58,60,62,64,67,69,72)):print(nm,n,cents(f_(n),n))
for pr,ns in((12,(72,81)),(108,(72,81)),(11,(77,84)),(70,(41,48)),(45,(62,72))):
    for n in ns:print('gm',pr,n,cents(gm(n,pr,.5,95),n))
# the sea itself, all the way through
q=np.arange(N)/sr
for ch in(0,1):
    z=rng.standard_normal(N);low_=filt(z,[180,900],'band');hi=filt(rng.standard_normal(N),[1500,5200],'band');s1=.5+.5*np.sin(2*np.pi*q/5-1.2+ch*.35);B['amb'][ch,:N]+=low_*.028*(.45+s1)+hi*.011*(.15+s1**2.2)

def meow(t,f=620,v=1,p=0,d=.34,up=0):
    q=np.arange(int(sr*d))/sr;u=q/d;fr=f*(1+.42*np.sin(np.pi*np.minimum(1,u*1.25))**1.3*(1-.35*u)+up*u);ph=2*np.pi*np.cumsum(fr)/sr
    x=sum(np.sin(h*ph)*a for h,a in((1,1),(2,.62),(3,.42),(4,.2),(5,.1)));ff=900+1500*np.sin(np.pi*u)**1.2
    y=np.zeros_like(x)
    for c0 in(900,1500,2300):y+=filt(x,[c0*.75,c0*1.3],'band')*np.exp(-((ff-c0)/620)**2)
    y*=np.minimum(1,q/.03)*np.minimum(1,(d-q)/.10);y/=np.abs(y).max();add('fx',y,t,.24*v,p)
def arf(t,v=1):
    for i,d0 in enumerate((0,.17)):croak(t+d0,96+14*i,.13,.40*v)
def click(t):tick(t,1.6,3200);tick(t+.055,1.2,1500);whoosh(t+.12,.22,.25,2500,8000,0,.2)
def squeak(t,v=1,p=.3):
    for i in range(5):
        q=np.arange(int(sr*.05))/sr;f0=(1900,2600,2100,2900,2400)[i];add('fx',np.sin(2*np.pi*(f0*q+5200*q*q))*np.sin(np.pi*q/.05),t+i*.052,.075*v,p)
def groove3(bar,chs,full=1,bs=range(4)):  # lighter on its feet: chop on the offbeat, claps on two and four
    for b in bs:
        ch=chs[min(len(chs)-1,int(b/4*len(chs)))]
        ub(R[ch][0],at(bar,b),.30,.95*full if b%2==0 else .7*full)
        if b in(1,3):ub(R[ch][1],at(bar,b+.5),.16,.7*full)
        comp(ch,at(bar,b+.5),.85*full,.12,True);comp(ch,at(bar,b+.75),.38*full,.08)
        if b in(0,2):comp(ch,at(bar,b),.5*full,.16)
        for e in(0,.25,.5,.75):add('dr',SH[(b*2+int(e*4))%8],at(bar,b+e),(.03,.02,.085,.035)[int(e*4)]*full,.35)
        if full>.6:
            if b in(0,2):add('dr',filt(KICK,900,'low'),at(bar,b),.46)
            if b==1:add('dr',filt(KICK,900,'low'),at(bar,1.75),.22)
            if b in(1,3):
                for z,(d0,p) in enumerate(((0,-.3),(.012,.35),(.021,.05))):add('dr',snap(),at(bar,b)+d0,.17-.04*z,p)
def glide(t,a,b,d,p0,p1):
    q=np.arange(int(sr*d))/sr;f=a*(b/a)**(q/d);x=np.sin(2*np.pi*np.cumsum(f)/sr)*np.sin(np.pi*q/d)**.8;pn=np.linspace(p0,p1,len(q));add('fx',np.stack([x*np.cos((pn+1)*np.pi/4),x*np.sin((pn+1)*np.pi/4)])*1.41,t,.055)

# 0: on top of the world
groove3(1,['F'],1,range(0,3));tune2(1,'F6 . A5 C6 F6 .',1.05);crash=dr(49,80,1.6);add('dr',crash,0,.08)
for i,n in enumerate(('C6','F6','A6')):play('mal',n,11,.02+i*.05,1.0,.12,-.3+.3*i,95,1.0)
pop(.32,520,.7,.2);bub(.5,4,1,.5)
# 1.875: the shop
wave_(1.875,.8);groove3(1,['C'],.9,range(3,4));groove3(2,['Bb','C'],1,range(0,3));tune2(2,'D6 . C6 .',.9)
tick(2.0,1.2,2400);tick(2.09,1.0,2900);pop(2.3,420,.6,.4);meow(2.5,640,1.0,.1,.34)
# 3.125: paid
play('mal','E6',9,3.125,.9,.20,.2,110,.9);play('mal','B6',9,3.165,1.1,.20,.3,110,.9);tick(3.13,1.6,3600);add('dr',snap(),3.125,.2)
for i in range(14):tick(3.17+i*.04,.7,3400-i*150)
glide(3.15,880,180,.62,.5,-.3);pop(3.95,300,.9,-.3);meow(4.05,760,.8,-.3,.28)
# 4.375: down it goes, one place at a time
boom(4.375,.5)
for i,n in enumerate(('F5','D5','C5','A4','F4')):
    t=4.375+.16+i*.19+.10;fag([(('F3','D3','C3','A2','F2')[i],t,.10)],1.25);lead(n,t,1.0,.3-.15*i);add('dr',snap(),t,.10);whoosh(t-.1,.16,.28,1800-250*i,600,.2,-.2)
boom(5.49,1.0);fag([('F2',5.50,.28)],1.3)
meow(5.40,700,1.0,.4,.40);comp('F6',at(3,1),1,.5);ub('F2',at(3,1),.4,1);lead('C6',at(3,1),.9);lead('F6',at(3,1.5),1.0)
# 6.25: the cat at work
wave_(6.25,.7);groove3(3,['Dm','Dm','Gm','C'],1,range(2,4));groove3(4,['F'],1,range(0,1))
whoosh(6.72,.3,.4,500,3000,-.3,-.1);splash(6.85,.55,-.3)
for i,n in enumerate(('A5','C6','F6')):play('mal',n,11,7.37+i*.06,1.0,.15,-.2+.2*i,95,1.0)
drop('F6',7.36,1,-.2);pop(7.37,620,.9,0);pop(7.27,430,.5,.2);meow(7.62,520,.8,-.3,.36)
# 8.125: the mermaid
wave_(8.125,.8);groove3(4,['Bb'],.75,range(1,2))
for i,n in enumerate(('F5','A5','C6','E6')):play('mal',n,46,8.2+i*.09,.9,.17,-.3+.2*i,95,1.0)
whoosh(8.72,.4,.55,500,3000,.1,.5);splash(8.92,1.0,.4);bub(9.0,12,1.2,.9)
padc(['F3','A3','C4','E4'],8.95,1.9,1.5)
for i,n in enumerate(('C5','E5','G5','A5','C6','E6','G6')):play('mal',n,46,9.06+i*.104,1.0,.15,-.6+.2*i,92,1.2)
for i,n in enumerate(('F6','A6','C7')):play('mal',n,11,9.82+i*.07,1.2,.13,-.2+.2*i,95,1.0)
splash(10.32,.9,.2);whoosh(10.28,.35,.5,400,4200,.3,-.1);groove3(5,['F6'],1,range(1,2));lead('A5',10.64,1);lead('C6',10.80,1);lead('F6',10.95,1);pop(10.76,540,.8,.1)
# 11.25: the shark
boom(11.25,.9);splash(11.25,1.2,-.5);whoosh(11.2,.5,.9,110,1600,-.6,.1);ub('D2',11.25,.5,1)
for i in range(4):fag([(('D2','Eb2')[i%2],11.27+i*.105,.08)],1.5)
glide(11.32,700,1250,.24,.1,.2)
boom(11.93,1.9);add('dr',dr(35,125,.5),11.93,.5);add('dr',filt(snap(),700,'high'),11.93,.32);add('dr',snap(),11.95,.25);pop(12.12,240,1,.1)
# 12.5: home
wave_(12.5,1.0);add('dr',dr(49,85,2),12.5,.09);groove3(6,['F6','F6','Bb','C'],1,range(0,3));tune2(6,'F6 . C6 A5 C6 .',1.05)
pop(12.55,340,.8);pop(12.95,480,.8);drop('F6',12.95,.9);pop(13.18,600,.6);meow(13.05,640,.8,-.5,.3)
comp('F6',at(6,3),1.2,1.2);ub('F2',at(6,3),.8,1);lead('F6',at(6,3),1.1);lead('A5',at(6,3)+.02,.7);lead('C6',at(6,3)+.04,.6);splash(13.9,.3,.5)
def rev(x,d,wet):
    n=int(sr*d);ir=rng.standard_normal((2,n))*np.exp(-np.arange(n)/sr*(6.9/d));ir=filt(filt(ir,350,'high'),6000,'low');ir/=np.sqrt((ir**2).sum(1,keepdims=True));return x+wet*np.stack([fftconvolve(x[i],ir[i])[:x.shape[1]] for i in(0,1)])
for k_,d,w in(('gtr',1.0,.18),('mal',1.9,.34),('dr',.7,.14),('pad',2.4,.5),('fx',1.2,.2),('drop',2.4,.55),('wind',1.2,.22)):B[k_]=rev(B[k_],d,w)
G=dict(dr=.9,bass=.85,gtr=.68,mal=1.4,pad=1.0,fx=.75,amb=2.8,wind=1.1,drop=1.5)
for b in B:print(b,'peak %.2f rms %.4f'%(np.abs(B[b]*G[b]).max(),(B[b][:,:N]*G[b]).std()))
tail=src[src.index("o=sum(B[b]*G[b]"):].replace("ad4.wav","ad10.wav").replace("stems4","stems").replace("f=int(.9*sr)","f=int(.55*sr)").replace('-14-','-15-')
exec(tail)
