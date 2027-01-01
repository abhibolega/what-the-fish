s=open('/home/claude/ad7/ad.js').read();head=s[:s.index("const SC={")]
new=r'''
const num=n=>Math.round(n).toLocaleString('en-US'),ME=okLook({}),PPL=[['You',ME],['Aiko',okLook(LK[1])],['Mateo',okLook(LK[2])],['Zara',okLook(OUT[5])],['Lucas',okLook(OUT[3])],['Amara',okLook(LK[3])]],PTS=[26400,21350,18920,12640,8310,4775],MED=['#ffc93d','#d3d8e2','#eaa36b'];
function face(L,x,y,r,mood){c.save();c.beginPath();c.arc(x,y,r,0,7);c.fillStyle='#fff';c.fill();c.beginPath();c.arc(x,y,r-4,0,7);const G=c.createLinearGradient(0,y-r,0,y+r);G.addColorStop(0,'#9be4ea');G.addColorStop(1,'#38b3cb');c.fillStyle=G;c.fill();c.clip();c.translate(x,y);c.scale(r/27,r/27);c.translate(0,57);const K=h=>h;pMane(c,L,1,K);pTop(c,L,1,K);pHead(c,L,1,K,0,0,{...CALM,...mood});pHat(c,L,1,K);c.restore()}
// the leaderboard as it is in the game. pos: where each of the six stands, 0 = top
function board(y,pos,mine,o={}){const X=70,WW=940,RH=126,HH=132+6*RH+24;c.save();c.shadowColor='#04243a88';c.shadowBlur=40;c.shadowOffsetY=14;const G=c.createLinearGradient(0,y,0,y+HH);G.addColorStop(0,'#f4fcfd');G.addColorStop(1,'#d6f1f5');c.fillStyle=G;c.beginPath();c.moveTo(X,y+30);for(let x=0;x<=WW;x+=10)c.lineTo(X+x,y+Math.cos(x/WW*Math.PI*14)*13);c.lineTo(X+WW,y+HH-50);c.quadraticCurveTo(X+WW,y+HH,X+WW-50,y+HH);c.lineTo(X+50,y+HH);c.quadraticCurveTo(X,y+HH,X,y+HH-50);c.fill();c.restore();
 font(66);c.fillStyle=C.ink;c.textAlign='center';c.fillText('Leaderboard',540,y+96);
 const row=i=>{const p=pos[i],Y=y+132+p*RH+RH/2,me=!i,rk=Math.round(p);c.save();if(me){c.translate(540,Y);const k=o.big||1;c.scale(k,k);c.rotate(o.rot||0);c.translate(-540,-Y);c.shadowColor='#04243a55';c.shadowBlur=o.lift?34:0;c.fillStyle='#fff';c.beginPath();c.roundRect(X+22,Y-58,WW-44,116,34);c.fill();c.shadowColor='transparent';c.strokeStyle=C.ink;c.lineWidth=6;c.stroke()}
  c.fillStyle=MED[rk]||'#cfe5ea';c.beginPath();c.arc(X+86,Y,37,0,7);c.fill();font(44);c.fillStyle=C.ink;c.textAlign='center';c.fillText(String(rk+1),X+86,Y+15);face(PPL[i][1],X+190,Y,46,me?o.mood:{mc:.6});c.textAlign='left';font(58);c.fillStyle=C.ink;c.fillText(PPL[i][0],X+258,Y+19);c.textAlign='right';font(60);c.fillStyle=me&&o.red?C.coral:C.ink;c.fillText(num(me?mine:PTS[i]),X+WW-60,Y+20);c.restore()};for(let i=5;i>=0;i--)row(i)}
const sea0=()=>{clean('ocean',{gs:FULL,sea:1,seat:2,score:812,n:8});SKY_TEST={a:26,ha:-34};skyKey=''},backSea=()=>{gameDraw(1.55,195,346);c.drawImage(cv,0,0,CW,CH);c.fillStyle='#06334a40';c.fillRect(0,0,CW,CH)};
const crown=(x,y,z,r)=>{c.save();c.translate(x,y);c.rotate(r);c.scale(z,z);c.fillStyle='#ffc22e';c.strokeStyle='#b9770c';c.lineWidth=3;c.lineJoin='round';c.beginPath();c.moveTo(-30,14);c.lineTo(-34,-20);c.lineTo(-15,-4);c.lineTo(0,-30);c.lineTo(15,-4);c.lineTo(34,-20);c.lineTo(30,14);c.closePath();c.fill();c.stroke();for(const[a,b,d]of[[-34,-22,'#ff6b4a'],[0,-32,'#4fc3dc'],[34,-22,'#ff6b4a']]){c.fillStyle=d;c.beginPath();c.arc(a,b,5.5,0,7);c.fill()}c.restore()};
const HOLD=9; // words that are there from the first frame
const SC={
rank:{d:1.875,init:sea0,draw(t){backSea();const b=Math.sin(Math.min(1,t/.5)*Math.PI)*.03;board(600,[0,1,2,3,4,5],26400,{big:1.03+b+.008*Math.sin(t*6),lift:1,mood:{eyes:'happy',mc:1,mo:.7}});crown(222,672+Math.abs(Math.sin(t*5.026))*-14,1.05,-.22+Math.sin(t*5)*.05);
  soft(()=>{fl0('How to lose',360,fit('How to lose',900,180),C.white,HOLD+t);fl0('first place',520,fit('first place',900,190),C.sun,HOLD+t)});pill('in 15 seconds',1588,t-.3,66,C.white,C.ink);washOut(t,1.875)}},
shop:{d:2.5,draw(t){const buy=t-1.25,z=1.06,sc=CW/430*z;c.save();c.setTransform(sc,0,0,sc,-CW*.055,320);c.fillStyle='#d9a86c';c.fillRect(-60,-500,600,1400);SHOP.inside(c,t+1);SHOP.otter(c,306,362,2.1,t+1,{wave:cl((buy)/.2,0,1),joy:cl(buy/.25,0,1),lx:-.6,tilt:-.05});SHOP.counter(c,t+1);
  // the cat waits on the counter, then goes home with him
  const j=cl((buy-.12)/.55,0,1),cx=mix(238,178,j),cy=mix(393,566,j*j)-Math.sin(j*Math.PI)*70,w=cl(t/.6,0,1),e=1-Math.pow(1-w,2);
  SHOP.walker(c,mix(8,92,e),560,2.7,e*84/(8.7*2.7),w<1?1-w*w:0,ME);catAt(cx,cy,1.72,'masala',{bell:'bell_gold'},{tail:Math.sin(t*6)*3,tilt:Math.sin(t*3)*.06,lx:j>0?-1.4:Math.sin(t*2.4)*1.6,m:j>.9||t>.5&&t<1.2?'grin':'smile',shut:t>.62&&t<.74?-1:0});c.restore();
  soft(()=>{fl0('Step one:',330,150,C.white,t-.08,{st:.012});fl0('buy a cat.',500,fit('buy a cat.',900,205),C.sun,t-.24,{st:.012})});
  // the points, going
  const v=buy<0?26400:mix(26400,1400,ex(buy/.62)),bad=buy>0&&buy<.7,k=bk((t-.42)/.3);if(t>.42){c.save();c.translate(540+(bad?Math.sin(t*95)*9:0),700);c.scale(k*(bad?1.08:1),k*(bad?1.08:1));c.shadowColor='#3a200a77';c.shadowBlur=34;c.shadowOffsetY=10;c.fillStyle=buy>0?'#ffe4dc':'#f4fcfd';c.beginPath();c.roundRect(-330,-92,660,184,60);c.fill();c.shadowColor='transparent';font(122);c.textAlign='center';c.fillStyle=buy>0?C.coral:C.ink;c.fillText(num(v),0,24);font(40);c.letterSpacing='0px';c.fillStyle=C.ink;c.fillText('your points',0,72);c.restore()}
  tag('−25,000',845,905,0,C.coral,C.white,0,0);if(buy>0){const q=bk(buy/.25);c.save();c.translate(800,860);c.rotate(.1);c.scale(q,q);font(92);const w9=c.measureText('−25,000').width+70;c.fillStyle=C.coral;c.beginPath();c.roundRect(-w9/2,-66,w9,132,66);c.fill();c.fillStyle='#fff';c.textAlign='center';c.fillText('−25,000',0,31);c.restore()}washIn(t)}},
fall:{d:1.875,init:sea0,draw(t){backSea();const S=.16,p=cl((t-S)/.95,0,1)*5,f=Math.floor(p),u=p-f,m=p>=5?5:f+io(u),pos=[m];for(let i=1;i<6;i++)pos[i]=i-cl(m-(i-1),0,1);const dn=p>0&&p<5,q=t-1.12,sh=q>0&&q<.3?Math.sin(q*80)*9*(1-q/.3):0;c.save();c.translate(0,sh);board(600,pos,1400,{big:1.04,rot:dn?Math.sin(t*34)*.022:0,lift:1,red:1,mood:q>.05?{eyes:'happy',mc:1,mo:.8}:{ey:1.35,mo:1,mc:-.4,an:-1,br:1.2}});
  // it doesn't mind at all
  {const k=bk((t-.98)/.3);if(t>.98){c.save();c.beginPath();c.rect(0,0,CW,606);c.clip();c.translate(845,606+(1-k)*330);catAt(0,0,3.7,'masala',{bell:'bell_gold'},{shadow:false,m:'grin',shut:1,tilt:Math.sin(t*5)*.06,tail:Math.sin(t*6)*3});c.restore()}}c.restore();
  soft(()=>{if(t<1.0)fl0('Watch it drop.',430,fit('Watch it drop.',900,190),C.white,t+.05,{st:.01});else fl0('Worth it.',440,175,C.sun,t-1.0,{st:.012,x:60,al:'left'})});washOut(t,1.875)}},
cat:{d:1.875,init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:1400,n:7});CAT={on:'masala',names:{},wear:{bell:'bell_gold'},fed:Date.now()/1000};SKY_TEST={a:22,ha:-34};skyKey='';this.i=SP.findIndex(s=>s.n=='Clownfish');set('ready')},
 tick(t){if(mode!='ready'){bite=cast=null;set('ready')}for(const f of fish)f.z=Math.max(.0,Math.min(f.z,.42));kt.next=1e9;kt.st=1;kt.sp=this.i;kt.t=clk([[0,.0],[1.1,POUNCE.back],[1.875,POUNCE.back+.62]],t);score=t>1.1?1400+SP[this.i].p:1400},
 draw(t){const z=2.35;gameDraw(z,mix(186,182,t/2),693.4-346.7/z);c.drawImage(cv,0,0,CW,CH);two7('Now it fishes','for you.',t,.06,.34,330,500,175,200);pill('(when it feels like it)',650,t-1.0,54,C.white,C.ink);
  const u=t-1.12;if(u>0)tag('+'+SP[this.i].p,790,1110-ex(u/.5)*60,96,C.sun,C.ink,.08,bk(u/.24));washIn(t);washOut(t,1.875)}},
mer:{d:3.125,A:[[0,1.9],[.55,2.75],[.94,3.74]],B:[[.94,.9],[1.62,2.75],[2.2,4.05]],D:[[2.2,8.47],[2.55,8.86],[3.125,9.65]],init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:1410,n:6});SKY_TEST={a:24,ha:-34};skyKey='';giftK2='syrup';hiN=byN=-1},
 tick(t){const u=t<.94?clk(this.A,t):t<2.2?3.74:clk(this.D,t);OUTT(SWAM,u)},
 draw(t){const deep=t>=.94&&t<2.2,z=t<1?1.9:1.95;if(deep){swimDeep(c,CW,CH,clk(this.B,t),ME,1)}else{const o=outT;gameDraw(z,t<1?mix(212,226,io(t/.9)):216,693.4-346.7/z);c.drawImage(cv,0,0,CW,CH)}
  two7('Make friends','with a mermaid.',t,.1,.32,330,480,170,165);if(t>2.2){const u=t-2.2;c.fillStyle=`rgba(255,255,255,${.75*(1-cl(u/.16,0,1))})`;c.fillRect(0,0,CW,CH)}
  pill('A gift! Shark antidote?',640,t-2.42,62,C.white,C.ink);washIn(t)}},
shark:{d:1.25,K:[[0,GW.leap+.22],[.30,GW.bite+.02],[.68,GW.shut],[1.25,GW.shut+.34]],init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:1410,n:6});SKY_TEST={a:24,ha:-34};skyKey=''},tick(t){OUTT(sp('Great white shark'),clk(this.K,t))},
 draw(t){const z=1.62,q=t>.68?Math.max(0,1-(t-.68)/.25)*18:0;gameDraw(z,mix(168,196,io(t/1.1))+Math.sin(t*90)*q*.2,693.4-346.7/z+Math.cos(t*77)*q*.2);c.drawImage(cv,0,0,CW,CH);two7('Ohh.','That’s why.',t,.0,.3,350,520,215,190);washOut(t,1.25,.17)}},
end:{d:2.5,draw(t){const G=c.createLinearGradient(0,0,0,CH);G.addColorStop(0,'#5fd0e0');G.addColorStop(1,'#1b98b6');c.fillStyle=G;c.fillRect(0,0,CW,CH);bubbles(t+3,10,.28);
  const w=(y,a,o,col,p)=>{c.fillStyle=col;c.beginPath();c.moveTo(0,CH);for(let x=0;x<=CW;x+=12)c.lineTo(x,y+Math.sin(x*.0092+t*p+o)*a);c.lineTo(CW,CH);c.fill()};
  const k=bk((t+.06)/.36);c.save();c.translate(540,470+Math.sin(t*1.6)*6);c.scale(k,k);c.drawImage(LOGO,-440,-190,880,380);c.restore();
  soft(()=>fl0('First place is open.',790,fit('First place is open.',900,110),C.white,t-.2,{st:.009,amp:3}));
  const p=bk((t-.42)/.28);if(t>.42){c.save();c.translate(540,940);const pu=1+.02*Math.sin(t*7);c.scale(p*pu,p*pu);c.shadowColor='#04304a55';c.shadowBlur=30;c.shadowOffsetY=10;c.fillStyle=C.sun;c.beginPath();c.roundRect(-455,-76,910,152,76);c.fill();c.shadowColor='transparent';const u='abhibolega.github.io/fish';font(fit(u,800,74));c.fillStyle=C.ink;c.textAlign='center';c.fillText(u,0,22);c.restore()}
  pill('Free. No download.',1090,t-.66,56,C.white,C.ink);
  // the fin, in his hat
  {const X=mix(1230,470,cl((t-.3)/2.4,0,1)),Y=1652;c.save();c.translate(X,Y);c.scale(-3,3);const P=pen(c,h=>h);c.save();c.beginPath();c.rect(-80,-120,160,120);c.clip();P.shape('#54687a','M',-22,3,'Q',-13,-26,-15,-42,'Q',8,-27,20,3);c.translate(-13,-36);c.rotate(-.22);c.scale(.85,.85);c.translate(0,65);pHat(c,ME,1,h=>h);c.restore();c.restore()}
  const up=bk((t-.2)/.4);c.save();c.translate(575,1850+(1-up)*460+Math.sin(t*2.2)*8);c.scale(7.1,7.1);if(t>.2)mia(c,t,{e:{...CALM,eyes:t%1.8>1.35?'happy':'',mc:1,mo:.5,br:.5},arms:[[-15,-34],[23+Math.sin(t*12)*4,-72]],bend:[[-20,-40],[20,-55]],tilt:Math.sin(t*2.4)*.05});c.restore();
  w(1645,20,0,'#148fae',1.3);{const q=bk((t-.32)/.4),x=215,y=1690+(1-q)*320+Math.sin(t*2.2)*9;if(t>.32){c.save();c.translate(x,y);c.rotate(Math.sin(t*1.9)*.05);c.fillStyle='#e5432d';c.beginPath();c.ellipse(0,0,142,52,0,0,7);c.fill();c.fillStyle='#fff';for(let i=0;i<4;i++){c.save();c.beginPath();c.ellipse(0,0,142,52,0,0,7);c.clip();c.fillRect(-120+i*68,-60,32,120);c.restore()}c.fillStyle='#8f2a1c';c.beginPath();c.ellipse(0,-8,84,24,0,0,7);c.fill();catAt(0,4,4.4,'masala',{bell:'bell_gold'},{shadow:false,m:'grin',lx:1.6,shut:t%1.7<.12?-1:0,tail:Math.sin(t*4)*3});c.restore()}}
  w(1740,22,2,'#0d7796',1.6);w(1830,18,4,C.deep,1.2);washIn(t,.24)}}
};
const ORD=['rank','shop','fall','cat','mer','shark','end'];window.META=ORD.map(k=>[k,SC[k].d]);
window.openScene=n=>{seed=101+ORD.indexOf(n)*97;T=5;window.DRIFT_T=100;const s=SC[n];s.init&&s.init()};
window.sim=(n,i)=>{const s=SC[n],t=i/FPS;seaQ=2.4;seaMs=0;for(let k=0;k<2;k++)if(s.init){s.tick&&s.tick(t);if(i){step(1/60);drive(1/60)}}s.tick&&s.tick(t);if(!s.init)T+=1/30};
window.frame=(n,i,q)=>{const s=SC[n],t=i/FPS;T9=t+ORD.indexOf(n)*1.7;sim(n,i);c.setTransform(1,0,0,1,0,0);c.globalAlpha=1;s.draw(t);return q?film.toDataURL('image/jpeg',q):0};
window.LOGO=LOGO;
'''
open('/home/claude/ad10/ad.js','w').write(head+new)
