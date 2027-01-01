const FPS=30,CW=1080,CH=1920,film=document.createElement('canvas');film.width=CW;film.height=CH;const c=film.getContext('2d');
let seed=7;Math.random=()=>{seed=(seed*16807)%2147483647;return seed/2147483647};window.setTimeout=()=>0;tone=noise=buzz=()=>{};tip=()=>{};
const C={ink:'#062c3f',deep:'#0a5a78',aqua:'#1fa9c4',sky:'#bfeef0',sun:'#ffb31f',coral:'#ff6b4a',cream:'#f6f1e6',white:'#ffffff'};
const LOGO=new Image(),cl=clamp,mix=lerp,io=t=>{t=cl(t,0,1);return t<.5?4*t*t*t:1-Math.pow(-2*t+2,3)/2},ex=t=>t>=1?1:1-Math.pow(2,-10*Math.max(0,t)),bk=t=>{t=cl(t,0,1);const s=1.9;return 1+(s+1)*Math.pow(t-1,3)+s*Math.pow(t-1,2)};
/* ---- the game, drawn at any size ---- */
let gs={w:390,h:842,q:2,sat:50};
resize=()=>{W=gs.w;H=gs.h;SAT=gs.sat;cv.width=Math.round(W*gs.q);cv.height=Math.round(H*gs.q);const B=Math.min(4,gs.q*1.5);back=document.createElement('canvas');back.width=W*B;back.height=H*B;const x=back.getContext('2d');x.scale(B,B);if(party){shown=decks();paintParty(x,shown)}else paint(x)};
const dpr={};function gameDraw(z=1,cx=gs.w/2,cy=gs.h/2){const q=gs.q;g.setTransform(q*z,0,0,q*z,q*(gs.w/2-cx*z),q*(gs.h/2-cy*z));draw();g.setTransform(q,0,0,q,0,0)}
const NM=['Meera','Neha','You','Ravi','Sam','Kabir','Tara','Omkar','Isha','Dev','Anu','Joy','Zoya','Arjun','Lila','Vik'],TL=[['ready',.35],['fly',.65],['water',1.1],['bite',.5],['reel',.55],['show',.9]];
function crew(seats,names=NM){views.clear();seats.forEach(s=>views.set('p'+s,{peer:'p'+s,seat:s,name:names[s]=='You'?'Raj':names[s],s:Math.floor(rnd(20,240)),mode:'ready',tm:0,x:0,z:.5,cz:rnd(.35,.85),ci:0,off:rnd(0,4),dx:rnd(-.3,.3),r:1,g:[],pop:null,rod:newRod(),lk:okLook({...OUT[(s*5+3)%8],tc:['#e84f7d','#2f7fe0','#5fae3c','#ffb31f','#8d6bff','#ff6b4a','#1fa9c4','#f6f1e6'][(s*3)%8],ht:(s*7+1)%5,kc:['#e5432d','#ecc474','#062c3f','#5fd35f'][s%4]})}))}
function drive(dt){for(const v of views.values()){if(v.lock)continue;v.off+=dt;let t=v.off%4.05,m;for(const [n,d] of TL){m=n;if(t<d)break;t-=d}
 if(v.mode!=m){v.mode=m;const [x,z]=asSeen(v.seat,seatX(v.seat)+v.dx,v.cz);if(m=='fly'){v.x=x;v.z=z;v.ci=-1;v.cx=seatX(v.seat)+v.dx}if(m=='water'||m=='reel')splash(x,z,8);if(m=='reel'){const a=(party?['Tilapia','Rohu','Catla','Murrel','Golden mahseer']:['Bangda','Hilsa','Rawas','Surmai','Tuna'])[Math.floor(rnd(0,4.99))];v.ci=SP.findIndex(s=>s.n==a)}if(m=='show'){v.s+=SP[v.ci].p;v.pop={t:0,i:v.ci}}}
 v.tm=t;if(v.pop&&(v.pop.t+=dt)>1.2)v.pop=null}}
const sp=n=>SP.find(s=>s.n==n);
function clean(w,o={}){gs=o.gs||gs;party=!!o.party;sea=!!o.sea;R=shared()?{id:1,g:1,left:200,t:0}:null;rid=shared()?1:0;seat=o.seat??0;skin=0;world=w;views.clear();if(o.crew)crew(o.crew,o.names);fish=[];rings=[];drops=[];bub=[];msgs=[];bite=caught=cast=outK=null;tilt=0;left=252;score=o.score||0;bend=0;spot.clear();soot.clear();ink=null;frogT=9;quake=0;slow=0;outT=0;skyKey='';shipArt=null;resize();fish=Array.from({length:o.n||9},()=>spawn(1)).filter(f=>f.sp.k!='whale');fish.forEach(f=>{f.age=2;f.life=undefined});set('ready');for(let i=0;i<70;i++){step(1/30);drive(1/30)}}
const PH={w:390,h:842,q:2,sat:50},FULL={w:390,h:693.4,q:1080/390,sat:0};
/* ---- type and shapes ---- */
function font(z){c.font=`800 ${z}px "Baloo 2"`;c.letterSpacing=(-z*.022)+'px'}
function fit(s,w,max){font(100);return Math.min(max,100*w/c.measureText(s).width)}
// a line of type that slides up out of its own baseline
function line(s,x,y,z,col,t,{al='left',dur=.28}={}){if(t<=0)return;const k=ex(t/dur);c.save();font(z);const w=c.measureText(s).width,x0=al=='left'?x:al=='center'?x-w/2:x-w;c.beginPath();c.rect(x0-40,y-z*.86,w+80,z*1.12);c.clip();c.fillStyle=col;c.textAlign='left';c.fillText(s,x0,y+(1-k)*z*1.05);c.restore()}
const bg=col=>{c.fillStyle=col;c.fillRect(0,0,CW,CH)};
// a small label that says it plainly
function pill(s,y,t,z=74,fill=C.ink,ink=C.white){const k=bk(t/.24);if(t<=0)return;c.save();font(z);const w=c.measureText(s).width+92;c.translate(540,y);c.scale(k,k);c.fillStyle=fill;c.beginPath();c.roundRect(-w/2,-z*.82,w,z*1.64,z*.82);c.fill();c.fillStyle=ink;c.textAlign='center';c.fillText(s,0,z*.32);c.restore()}
const film2=(z,cx=195,cy=693.4-346.7/z)=>{gameDraw(z,cx,cy);c.drawImage(cv,0,0,CW,CH)},over=f=>{c.save();c.shadowColor='#04243a99';c.shadowBlur=36;f();c.restore()};
const two=(a,b,t,t0,t1,y=0)=>over(()=>{line(a,540,430+y,fit(a,930,190),C.white,t-t0,{al:'center'});line(b,540,640+y,fit(b,930,220),C.sun,t-t1,{al:'center'})});
// piecewise clock: [film time, scene time]
const clk=(K,t)=>{for(let i=1;i<K.length;i++)if(t<=K[i][0])return mix(K[i-1][1],K[i][1],(t-K[i-1][0])/(K[i][0]-K[i-1][0]));return K[K.length-1][1]};
function pic(s,x,y,L,rot,t,flip=1){c.save();c.translate(x,y);c.rotate(rot);c.scale(flip,1);sprite(c,s,L,t);c.restore()}
function tag(s,x,y,r,col,ink,rot,k){if(k<=0)return;c.save();c.translate(x,y);c.rotate(rot);c.scale(k,k);c.fillStyle=col;c.beginPath();c.arc(0,0,r,0,7);c.fill();font(r*.86);c.textAlign='center';c.fillStyle=ink;c.fillText(s,-r*.02,r*.27);c.restore()}
/* ---- the 3D phone ---- */
const scr=document.createElement('canvas');scr.width=780;scr.height=1684;const sx=scr.getContext('2d'),PX=makePhone(CW,CH,scr),acc=document.createElement('canvas');acc.width=CW;acc.height=CH;const ax2=acc.getContext('2d'),shs=document.createElement('canvas');shs.width=CW/8;shs.height=CH/8;const sh=shs.getContext('2d');
function kf(K,t){if(t<=K[0][0])return K[0].slice(1);for(let i=1;i<K.length;i++)if(t<=K[i][0]){const a=K[i-1],b=K[i],e=b[7]||io,k=e((t-a[0])/(b[0]-a[0]));return a.slice(1,7).map((v,j)=>mix(v,b[j+1],k))}return K[K.length-1].slice(1,7)}
// pose list: time, rx, ry, rz, x, y, size
function phone(K,t,wob=()=>[0,0,0,0,0,0]){
 const at=u=>{const p=kf(K,u),w=wob(u);return{rx:p[0]+w[0],ry:p[1]+w[1],rz:p[2]+w[2],x:p[3]+w[3],y:p[4]+w[4],s:p[5]}};
 const a=at(t),b=at(t-1/60),fast=Math.abs(a.rx-b.rx)+Math.abs(a.ry-b.ry)+Math.abs(a.rz-b.rz)+(Math.abs(a.x-b.x)+Math.abs(a.y-b.y)+Math.abs(a.s-b.s))*.12,n=fast>3?6:fast>1?3:1;
 ax2.globalCompositeOperation='source-over';ax2.clearRect(0,0,CW,CH);ax2.globalCompositeOperation='lighter';ax2.globalAlpha=1/n;for(let i=n-1;i>=0;i--){PX.render({...at(t-i/n/60*1.1),fresh:i==n-1});ax2.drawImage(PX.canvas,0,0)}ax2.globalAlpha=1;
 sh.globalCompositeOperation='source-over';sh.clearRect(0,0,CW/8,CH/8);sh.filter='blur(5px)';sh.drawImage(PX.canvas,0,0,CW/8,CH/8);sh.filter='none';sh.globalCompositeOperation='source-in';sh.fillStyle='#04202e';sh.fillRect(0,0,CW/8,CH/8);
 c.globalAlpha=.30;c.imageSmoothingQuality='high';c.drawImage(shs,34,64,CW,CH);c.globalAlpha=1;c.drawImage(acc,0,0);return a}
// what is on the phone's screen
function screenGame(){gameDraw();sx.drawImage(cv,0,0,780,1684);sx.save();sx.scale(2,2);const pill=(x,w,a,b)=>{sx.fillStyle='#e9f7f8';sx.beginPath();sx.roundRect(x,58,w,54,16);sx.fill();sx.fillStyle=C.ink;sx.textAlign='center';sx.font='800 '+(a.length>3?22:25)+'px "Baloo 2"';sx.fillText(a,x+w/2,83);sx.font='800 13px "Baloo 2"';sx.fillText(b,x+w/2,102)};pill(14,76,String(score),'points');pill(306,70,'4:12','left');sx.restore()}
function lock(t,off=0){const G=sx.createLinearGradient(0,0,500,1684);G.addColorStop(0,'#58657a');G.addColorStop(1,'#a9adb8');sx.fillStyle=G;sx.fillRect(0,0,780,1684);sx.fillStyle='#ffffffd8';sx.textAlign='center';sx.font='800 40px "Baloo 2"';sx.fillText('Monday',390,250);sx.font='800 200px "Baloo 2"';sx.fillText('3:07',390,430);
 const N=[['Calendar','Meeting moved to 6:30 pm','#e2604f'],['Mail','47 unread messages','#4d7fd6'],['Work chat','“Quick call?”','#6a9a62']];
 N.forEach((n,i)=>{const k=bk((t-.12-i*.45)/.24);if(t<.12+i*.45)return;const y=1240-0;let pos=0;for(let j=i+1;j<3;j++)pos+=ex((t-.12-j*.45)/.2);const yy=y-pos*196-off*(1500+i*260);sx.save();sx.translate(390,yy);sx.scale(k,k);sx.fillStyle='#f3f4f6ee';sx.beginPath();sx.roundRect(-345,-84,690,172,44);sx.fill();sx.fillStyle=n[2];sx.beginPath();sx.roundRect(-312,-48,98,98,26);sx.fill();sx.fillStyle='#1a2430';sx.textAlign='left';sx.font='800 38px "Baloo 2"';sx.fillText(n[0],-186,-6);sx.font='800 40px "Baloo 2"';sx.fillStyle='#4a5563';sx.fillText(n[1],-186,46);sx.restore()})}
const buzzAt=[.12,.57,1.02],bz=t=>{let v=0;for(const b of buzzAt){const u=t-b;if(u>0&&u<.2)v+=Math.sin(u*190)*(1-u/.2)}return v};
/* ---- shared play on the phone, one take across three shots ---- */
const take={t:0,init(){clean('pond',{gs:PH,score:120,n:9});SKY_TEST={a:34,ha:-24};skyKey='';fish.forEach((f,i)=>{f.x=[.75,-.8,.9,-.35,.6,-.95,.2,-.6,0][i];f.z=[.9,.85,.45,.95,.25,.4,.98,.2,.7][i];f.d=i%2?1:-1});this.f=fish[8];this.f.sp=sp('Golden mahseer');this.f.x=.5;this.f.z=.6;this.t=0;this.n=0}, // the dinner to be
 go(T0,dt){this.t=T0;const f=this.f;if(fish.includes(f)&&mode!='bite'&&mode!='reel'){f.x=.52+.02*Math.sin(T0*2);f.z=.60;f.age=2}
  if(T0>=.55&&!cast)doCast(.6,-16);if(mode=='water'){const u=T0-2;tilt=u<0?0:u<.5?-.5:u<1.75?.62:.2;if(u>1.55){L.x=mix(L.x,f.x,.12);L.z=mix(L.z,f.z,.12)}L.sx=L.sx}else tilt=0;
  for(const o of fish)if(o!==f&&Math.hypot(o.x-L.x,o.z-L.z)<.32){o.x+=(o.x<L.x?-1:1)*.03;o.z=cl(o.z+(o.z<L.z?-.02:.02),.05,1)}
  if(mode=='show'){score=170;caught=null;set('ready')}
  if(mode=='bite'&&bite){bite.t=Math.max(bite.t,.5);if(T0>=4.72)doPull()}}};
// eight people, four sensible, four less so
const OUT=[{g:'f',sk:'#c68a5e',hf:0,hc:'#1d1a1f',tp:2,tc:'#e84f7d',bt:0,bc:'#23404a',ht:4},{g:'m',sk:'#8a5636',hm:0,fh:4,tp:1,tc:'#ffffff',bt:0,bc:'#23404a',ht:4},{g:'f',sk:'#8a5636',hf:3,tp:0,tc:'#1fa9c4',bt:3,bc:'#7a3fa0',ht:4},{g:'m',sk:'#dca77c',hm:1,fh:2,tp:3,tc:'#2f7fe0',bt:1,bc:'#3a3f4a',ht:1,kc:'#062c3f'},
 {g:'m',sk:'#9a6240',hm:3,fh:4,hc:'#ff5fa2',tp:0,tc:'#8d6bff',bt:3,bc:'#ffb31f',ht:4},{g:'f',sk:'#dca77c',hf:1,hc:'#5fd35f',tp:3,tc:'#ff6b4a',bt:2,bc:'#f6f1e6',ht:2,kc:'#ffb31f'},{g:'m',sk:'#c68a5e',hm:2,hc:'#2f7fe0',fh:2,tp:2,tc:'#5fae3c',bt:1,bc:'#e84f7d',ht:3,kc:'#e5432d'},{g:'m',sk:'#8a5636',hm:1,hc:'#ff6b4a',fh:3,tp:1,tc:'#ff5fa2',bt:2,bc:'#8d6bff',ht:0,kc:'#ecc474'}];
const SC={
s1:{d:2,init(){},draw(t){bg(C.cream);lock(t);line('This is not',84,400,172,C.ink,t+.2);line('a phone.',84,560,172,C.ink,t+.06);
 phone([[0,-6,-14,3,150,470,600],[2,-4,-8,2,140,440,622]],t,u=>{const v=bz(u);return[0,0,v*1.6,v*9,0,0]})}},
s2:{d:2,init(){take.init()},draw(t){bg(C.aqua);if(t<.72)lock(5,Math.pow(cl((t-.40)/.3,0,1),1.6));if(t>=.62){const k=cl((t-.62)/.18,0,1);score=0;gameDraw();sx.globalAlpha=k;sx.drawImage(cv,0,0,780,1684);sx.globalAlpha=1}
 const K=[[0,30,-22,-10,190,520,640],[.32,44,-24,-16,210,560,650],[.5,-46,-18,8,110,380,640],[.95,-24,-20,2,150,430,630],[2,-20,-16,0,150,420,636]];
 // rings where the float lands
 const lx=285,ly=905,hit=1.0;for(let i=0;i<3;i++){const u=(t-hit-i*.16)/.9;if(u>0&&u<1){c.strokeStyle='#ffffff';c.globalAlpha=(1-u)*.8;c.lineWidth=9*(1-u)+2;c.beginPath();c.ellipse(lx,ly,34+u*170,13+u*60,0,0,7);c.stroke();c.globalAlpha=1}}
 line('It’s a',84,400,172,C.white,t-.42);line('fishing rod.',84,560,fit('fishing rod.',912,172),C.white,t-.5);
 phone(K,t);const [tx,ty]=PX.at(0,1.0,0);const k=ex((t-.42)/.5)*.0+cl((t-.42)/(hit-.42),0,1);
 if(t>.42){const e=1-Math.pow(1-k,1.7),bx=mix(tx,lx,e),by=mix(ty,ly,e)-Math.sin(k*Math.PI)*230+(k==1?Math.sin(t*9)*5:0),s=mix(4.4,2.5,k);c.strokeStyle='#fffdf4';c.lineWidth=7;c.lineCap='round';c.beginPath();c.moveTo(tx,ty);c.quadraticCurveTo((tx+bx)/2+40,Math.min(ty,by)-(k<1?60:-90),bx,by-26*s*.5);c.stroke();
  c.fillStyle='#fff';c.beginPath();c.ellipse(bx,by,11*s,15*s,0,0,7);c.fill();c.fillStyle=C.coral;c.beginPath();c.ellipse(bx,by,11*s,15*s,0,Math.PI,0);c.fill()}}},
s3:{d:1.5,play:0,draw(t){bg(C.sun);line('Flick.',70,620,fit('Flick.',940,440),C.ink,t+.1);screenGame();phone([[0,16,16,-3,0,330,660],[.36,40,16,-6,20,390,680],[.54,-40,8,3,-10,250,670],[.95,-10,12,0,0,310,672],[2,-6,16,-1,0,310,690]],t);pill('to cast',1500,t-.22,96)}},
s4:{d:1,play:2.1,draw(t){bg(C.coral);line('Tilt.',540,620,fit('Tilt.',860,470),C.cream,t+.1,{al:'center'});screenGame();phone([[0,-6,0,0,0,310,690],[.3,-6,10,17,-70,320,690],[.46,-6,9,16,-64,320,690],[.86,-6,-14,-19,75,320,690],[1,-6,-13,-18,72,319,692]],t);pill('to steer',1500,t-.16,96)}},
s5:{d:1.5,play:4.25,init(){this.dr=[]},draw(t){bg(C.deep);line('Pull.',540,620,fit('Pull.',900,470),C.sun,t+.1,{al:'center'});screenGame();const bitey=u=>u>.02&&u<.47?[Math.sin(u*88)*1.2,0,Math.sin(u*76)*1.5,Math.sin(u*90)*8,0,0]:[0,0,0,0,0,0];
 phone([[0,-10,-10,-8,40,316,690],[.41,-18,-8,-4,20,300,690],[.59,42,-10,2,0,430,730],[1.0,20,-12,0,0,400,716],[1.75,16,-10,0,0,396,720]],t,bitey);
 if(t<.62)pill('when it bites',1500,t-.06,96,C.sun,C.ink);const T1=.5;if(t>T1){const u=(t-T1)/.5,k=1-Math.pow(1-cl(u,0,1),3),[px,py]=PX.at(.2,.05,.06),X1=mix(px,540,k),Y1=mix(py,980,k)-Math.sin(k*Math.PI)*260,L=mix(90,900,bk(u*.92)),f=sp('Golden mahseer');
  if(!this.dr.length)for(let i=0;i<46;i++)this.dr.push([px,py,rnd(-900,900),rnd(-1900,-300),rnd(7,24)]);
  for(const d of this.dr){const v=t-T1,x=d[0]+d[2]*v,y=d[1]+d[3]*v+2300*v*v;c.fillStyle=v<.25?'#dff8fb':'#a9e4ee';c.globalAlpha=cl(1.3-v,0,1);c.beginPath();c.ellipse(x,y,d[4]*.8,d[4]*1.1,Math.atan2(d[3]+4600*v,d[2])+1.57,0,7);c.fill()}c.globalAlpha=1;
  pic(f,X1,Y1,L,mix(-1.25,-.2,k)+Math.sin(t*16)*.035,t);tag('+50',850,1340,142,C.sun,C.ink,-.16,bk((t-T1-.24)/.22))}}},
s6a:{d:1,draw(t){bg(C.sky);line('Dinner.',540,560,fit('Dinner.',920,300),C.ink,t+.06,{al:'center'});const k=ex(t/.35);pic(sp('Tuna'),540-(1-k)*900,1100,900,-.06+Math.sin(t*9)*.03,t*1.1);tag('+35',850,1400,132,C.sun,C.ink,.12,bk((t-.2)/.22))}},
s6b:{d:1,draw(t){bg(C.sun);line('Not dinner.',540,560,fit('Not dinner.',920,300),C.ink,t+.06,{al:'center'});const k=bk(t/.3);pic(sp('Spider crab'),540,1130,1000*k,Math.sin(t*20)*.05,t*1.3);tag('−40',860,1500,132,C.ink,C.cream,-.12,bk((t-.2)/.22))}},
s6d:{d:1,draw(t){bg(C.cream);line('No idea.',540,560,fit('No idea.',920,300),C.ink,t+.06,{al:'center'});const k=ex(t/.4);pic(sp('Sea cucumber'),540,1130+(1-k)*900,900,0,0);tag('0',860,1430,132,'#8a5a6e',C.cream,-.1,bk((t-.32)/.22))}},
s6c:{d:2,init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:155,n:8});SKY_TEST={a:42,ha:10};skyKey='';this.on=0;fish.forEach((f,i)=>{f.x=i%2?.8:-.8})},tick(t){if(t>.5&&!this.on){this.on=1;outK=sp('Shark');outT=15;set('out')}},
 draw(t){const z=2.35+.10*t+(t>.5?.12*ex((t-.5)/.4):0),hw=195/z,sk=t>.98&&t<1.28?Math.sin(t*120)*3*(1.28-t)/.3:0;gameDraw(z,195+sk,693.4-346.7/z);c.drawImage(cv,0,0,CW,CH);line('You’re',84,470,250,C.white,t-1.0);line('dinner.',84,690,fit('dinner.',912,250),C.white,t-1.08)}},
s11:{d:3,init(){clean('pond',{gs:FULL,score:170,n:7});SKY_TEST={a:9,ha:-58};skyKey='';fish.forEach((f,i)=>{f.x=i%2?.85:-.85;f.z=.5+.07*i});outK=sp('Octopus');outT=5;set('out')},
 tv:t=>t<.4?.04+t*1.02:t<2?mix(2.3,4.05,(t-.4)/1.6):4.05+(t-2)*.89,tick(t){const v=this.tv(t);if(v<4.96){mode='out';outK=sp('Octopus');outT=5-v}else if(mode=='out'){outK=null;set('ready')}},
 draw(t){const hit=t-2,z=2.12+.06*t+(hit>0?.10*ex(hit/.3):0),j=hit>0&&hit<.3?Math.sin(t*130)*2.4*(1-hit/.3):0;gameDraw(z,195+j+6,693.4-346.7/z);c.drawImage(cv,0,0,CW,CH);c.save();c.shadowColor='#04243a99';c.shadowBlur=36;line('Some catches',540,470,fit('Some catches',930,190),C.white,t-.3,{al:'center'});line('catch you.',540,680,fit('catch you.',900,236),C.sun,t-.62,{al:'center'});c.restore()}},
s12:{d:4,init(){clean('ocean',{gs:FULL,score:170,n:7});SKY_TEST={a:42,ha:14};skyKey='';fish.forEach((f,i)=>{f.x=i%2?.85:-.85;f.z=.5+.07*i});outK=sp('Whale');outT=6;set('out')},
 tv:t=>t<2?.18+t*1.41:3+(t-2)*1.12,tick(t){const v=this.tv(t);mode='out';outK=sp('Whale');outT=6-v;score=t>.62?370:170},
 draw(t){const hit=t-2,z=1.52+.035*t+(hit>0?.10*ex(hit/.25):0),a=hit>0&&hit<.45?(1-hit/.45):0,j=Math.sin(t*140)*7*a,jy=Math.cos(t*121)*8*a;gameDraw(z,195+j,693.4-346.7/z-4-Math.abs(jy));c.drawImage(cv,0,0,CW,CH);c.save();c.shadowColor='#04243a99';c.shadowBlur=36;
  if(hit<.06)line('Land a whale.',540,480,fit('Land a whale.',950,190),C.white,t-.12,{al:'center'});else line('Carefully.',540,560,fit('Carefully.',930,250),C.sun,hit-.42,{al:'center'});c.restore();tag('+200',880,760,138,C.sun,C.ink,.14,hit<.02?bk((t-.62)/.25):1-ex((hit-.02)/.1))}},
s13:{d:2,init(){clean('pond',{gs:FULL,score:370,n:8});cast={z:.42,x:.1};L.x=.12;L.z=.4;set('water');let n=1;for(;;n++)if(dice(n,72)>=.4&&dice(n,73)>.5)break;this.dt=n*95+dice(n,71)*22+30},tick(t){L.z=.4;L.x=.12;for(const f of fish)if(Math.hypot(f.x-L.x,f.z-L.z)<.3)f.x+=(f.x<L.x?-1:1)*.04;window.DRIFT_T=this.dt+t;const k=cl((t-.25)/1.6,0,1);SKY_TEST={a:mix(30,-15,Math.pow(k,.75)),ha:mix(-14,104,k)};skyKey=''},
 draw(t){const z=1.03-.014*t;gameDraw(z,195,346.7/z);c.drawImage(cv,0,0,CW,CH);c.save();c.shadowColor='#04243acc';c.shadowBlur=40;line('One quiet',540,900,220,C.white,t-.08,{al:'center'});line('pond.',540,1105,250,C.sun,t-.2,{al:'center'});c.restore()}},
s14:{d:3,init(){SC.s6c.init();mode='out';outK=sp('Shark');outT=BACK.len;tMode=9},tick(t){const v=Math.min(BACK.len,clk([[0,.1],[2.5,3],[3,3.6]],t));if(v<BACK.len-.01){mode='out';outK=sp('Shark');outT=BACK.len-v}else if(mode=='out'){outK=null;set('ready')}},
 draw(t){film2(2.45-.05*t);two('Climb out.','Fish again.',t,.12,1.5)}},
s15:{d:4,init(){clean('pond',{gs:FULL,score:120,n:7});SKY_TEST={a:34,ha:-24};skyKey='';fish.forEach((f,i)=>{f.x=i%2?.85:-.85;f.z=.6+.05*i});this.b=0},
 tick(t){if(!this.b){this.b=1;bird=newBird(sp('Catla'),1);caught=null;set('snatch')}const v=clk([[0,0],[1.35,KF.come],[2,KF.grab],[3.7,KF.gone-.03],[4,KF.gone+.2]],t);if(v<KF.gone){if(bird){bird.t=v-1/60;mode='snatch'}}},
 draw(t){film2(1.72+.05*t+(t>2?.08*ex((t-2)/.3):0),197);two('Nice catch.','Not yours.',t,.12,2.15)}},
s16:{d:4,init(){clean('pond',{gs:FULL,score:120,n:7});SKY_TEST={a:42,ha:10};skyKey='';fish.forEach((f,i)=>{f.x=i%2?.85:-.85;f.z=.6+.05*i});frogT=0;tMode=9},
 tick(t){const v=clk([[0,0],[.25,.02],[.5,FROG.hop],[1,FROG.croak],[2,FROG.reach],[2.35,FROG.grab],[3,FROG.off],[3.5,FROG.in],[4,FROG.end+.3]],t);frogT=v-1/60},
 draw(t){film2(1.72+.04*t,197);two('Free hat.','No, thanks.',t,.5,2.4,-50)}},
s17:{d:4,init(){clean('pond',{gs:FULL,score:120,n:7});SKY_TEST={a:14,ha:-58};skyKey='';fish.forEach((f,i)=>{f.x=i%2?.85:-.85;f.z=.6+.05*i});rodMe=newRod();rodMe.gn=0;set('gnaw');this.c=0},
 tick(t){if(mode=='gnaw'){rodMe.gn=clk([[0,0],[.5,.5],[.75,.82],[1,1.14],[1.25,1.46],[2,2],[2.5,2.6],[3,3]],t)-1/60}else if(t>2.8&&!this.c){this.c=1;tMode=9;doCast(.7)}},
 draw(t){film2(1.72+.06*t,197);two('Good rod.','Half a rod.',t,.1,1.3)}},
s18:{d:4,draw(t){const n=Math.min(7,Math.floor(t*2)),u=t-n*.5,BGS=[C.sun,C.aqua,C.cream,C.coral,C.sky,C.deep,C.sun,C.aqua],dark=[C.ink,C.white,C.ink,C.cream,C.ink,C.white,C.ink,C.white][n];bg(BGS[n]);
  const k=bk(u/.2),sq=1+.10*(1-k);c.fillStyle='#062c3f22';c.beginPath();c.ellipse(540,1690,330,62,0,0,7);c.fill();c.save();c.translate(540,1690+(n==7?0:0));c.scale(12.6/Math.sqrt(sq)*(.94+.06*k),12.6*sq*(.94+.06*k));person(c,okLook(OUT[n]),1,{t:t*1.5,shadow:false});c.restore();
  line(n<4?'Look like you.':'Or don’t.',540,430,fit(n<4?'Look like you.':'Or don’t.',930,230),dark,n<4?t-.04:t-1.98,{al:'center'})}},
s7:{d:3,init(){clean('pond',{gs:{...FULL,sat:40},party:1,seat:1,score:60,crew:[0,2,3,4,5,6,7,8,9,10,11,12,13,14,15],n:20});SKY_TEST={a:24,ha:-30};resize();fish.forEach(f=>f.life=undefined);cast={z:.4,x:0};L.x=0;L.z=.26;set('water')},tick(t){L.z=.28},
 draw(t){const k=io(t/1.05),z=mix(2.5,1.0,k);gameDraw(z,mix(150,195,k),mix(693.4-346.7/2.5,346.7,k)>693.4-346.7/z?693.4-346.7/z:mix(693.4-346.7/2.5,346.7,k));c.drawImage(cv,0,0,CW,CH);const a=ex((t-.5)/.3)*.62;if(t>.5){const G=c.createRadialGradient(540,980,60,540,980,520);G.addColorStop(0,'#03303fe6');G.addColorStop(.55,'#03303fb0');G.addColorStop(1,'#03303f00');c.fillStyle=G;c.globalAlpha=a*1.5>1?1:a*1.5;c.fillRect(0,460,CW,1040);c.globalAlpha=1}line('Bring 15',540,965,206,C.white,t-.5,{al:'center'});line('friends.',540,1145,206,C.sun,t-.6,{al:'center'});pill('5 minutes. Most points wins.',1290,t-.85,58,C.sun,C.ink)}},
s8:{d:3,init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:812,crew:[0,1,3,4,5],names:['Lucas','Aiko','','Zara','Mateo','Amara'],n:12});for(const v of views.values()){v.cz=rnd(.02,.24);v.dx*=.5}fish.forEach((f,i)=>{f.z=i%3?f.z*.3:.85});cast={z:.2,x:0};L.x=.05;L.z=.16;set('water')},tick(t){L.z=.15;for(const f of fish)if(Math.hypot(f.x-L.x,f.z-L.z)<.3){f.x+=(f.x<L.x?-1:1)*.04;f.z=cl(f.z,.05,.3)}else if(Math.abs(f.z-.5)<.18)f.z=f.z<.5?.3:.7;const k=cl((t-.1)/1.6,0,1);SKY_TEST={a:mix(-13,26,k),ha:mix(-100,-22,k)}},
 draw(t){const z=1+.02*t;gameDraw(z,195,693.4-346.7/z);c.drawImage(cv,0,0,CW,CH);c.save();c.shadowColor='#04243acc';c.shadowBlur=40;line('Or fish with',540,800,162,C.white,t-.06,{al:'center'});line('the whole world.',540,965,fit('the whole world.',950,162),C.white,t-.16,{al:'center'});c.restore();pill('Open ocean. No timer.',1110,t-.5,58,C.sun,C.ink)}},
s9:{d:2,draw(t){const top=t>=1.25;bg(top?C.sun:C.ink);const k=io(t/1.2),n=Math.max(1,Math.round(mix(128,1,Math.pow(k,.62)))),ink=top?C.ink:C.white;line('Every catch',84,420,150,ink,t+.05);line('counts.',84,565,150,top?C.ink:C.sun,t-.06);
  const s='#'+n,z=n>99?455:n>9?540:760,b=top?mix(1.22,1,ex((t-1.25)/.3)):1;c.save();c.translate(540,1240);c.scale(b,b);font(z);c.textAlign='center';c.fillStyle=ink;c.fillText(s,0,z*.3);c.restore()}},
s10:{d:4,init(){},draw(t){bg(C.aqua);
  // the sea along the bottom
  const w=(y,a,o,col,p)=>{c.fillStyle=col;c.beginPath();c.moveTo(0,CH);for(let x=0;x<=CW;x+=12)c.lineTo(x,y+Math.sin(x*.0092+t*p+o)*a);c.lineTo(CW,CH);c.fill()};const r=(1-ex(t/.6))*500;w(1470+r,26,0,'#148fae',1.7);
  if(t>.75&&t<1.95){const u=(t-.75)/1.2,x=mix(170,910,u),y=1700-Math.sin(u*Math.PI)*235;pic(sp('Golden mahseer'),x,y,340,mix(-.8,.8,u),t*1.4)}
  w(1560+r,30,2,'#0d7796',2.1);w(1680+r,24,4,C.deep,1.5);
  const k=bk(t/.38);c.save();c.translate(540,640+Math.sin(t*1.6)*5);c.scale(k*(1+.008*t),k*(1+.008*t));c.drawImage(LOGO,-470,-203,940,406.8);c.restore();
  line('Free on your phone.',540,1010,fit('Free on your phone.',860,120),C.white,t-.5,{al:'center'});
  {const q=ex((t-.62)/.4);if(t>.62){c.save();c.globalAlpha=q;font(56);c.letterSpacing='0px';c.textAlign='center';c.fillStyle='#fff';c.fillText('No download. Just open the link.',540,1090);c.restore()}}const b=bk((t-.8)/.32);if(t>.8){c.save();c.translate(540,1205);c.scale(b,b);c.fillStyle=C.sun;c.beginPath();c.roundRect(-475,-66,950,132,66);c.fill();const u='abhibolega.github.io/what-the-fish';font(fit(u,850,60));c.fillStyle=C.ink;c.textAlign='center';c.fillText(u,0,18);c.restore()}
  if(t>1.1){c.globalAlpha=ex((t-1.1)/.5)*.92;font(40);c.letterSpacing='0px';c.textAlign='center';c.fillStyle='#fff';c.fillText('made with curiosity by abhibolega',540,1345);c.globalAlpha=1}}}};
Object.assign(SC,{
a1:{d:3,draw(t){const P=[{sk:'#9a6240',ht:7,kc:'#f08a1c',fh:4,tp:2,tc:'#1fa9c4',bt:4,bc:'#f1ede2'},{g:'f',sk:'#c68a5e',hf:3,ht:4,tp:6,tc:'#c2203f',bc:'#2f7a4a'},{sk:'#8a5636',hm:5,ht:4,fh:2,tp:4,tc:'#d8322b',bt:2,bc:'#f6f1e6'},{g:'f',sk:'#dca77c',hf:5,hc:'#6b2f1f',ht:4,tp:5,tc:'#7a3fd8',bt:5,bc:'#ffcf6a'},{sk:'#dca77c',hm:0,ht:6,kc:'#8f2338',fh:1,tp:3,tc:'#2f4a7a',bt:0},{g:'f',sk:'#5b3a24',hf:6,ht:4,tp:0,tc:'#ff5fa2',bt:1,bc:'#2f7fe0'}],
  n=Math.min(5,Math.floor(t*2)),u=t-n*.5,BG=[C.sky,C.sun,C.aqua,C.cream,C.sun,C.deep],ink=[C.ink,C.ink,C.white,C.ink,C.ink,C.white][n];bg(BG[n]);const k=bk(u/.2);c.fillStyle='#062c3f22';c.beginPath();c.ellipse(540,1720,330,62,0,0,7);c.fill();
  const sq=1+.10*(1-k);c.save();c.translate(540,1720);c.scale(12.4/Math.sqrt(sq)*(.94+.06*k),12.4*sq*(.94+.06*k));person(c,okLook(P[n]),1,{t:t*1.5,shadow:false});c.restore();
  if(n<3)line('Get dressed.',540,400,fit('Get dressed.',940,240),ink,t+.12,{al:'center'});else{line('You’re going',540,330,fit('You’re going',880,170),ink,t-1.46,{al:'center'});line('fishing.',540,520,fit('fishing.',900,240),n==5?C.sun:C.ink,t-1.56,{al:'center'})}}},
a2:{d:3,n:-1,init(){clean('ocean',{gs:FULL,score:120,n:5});myLook=okLook({sk:'#9a6240',ht:4,hm:0,fh:0,tp:0,tc:'#ffab1f'})},tick(t){const n=Math.min(5,Math.floor(t*2));if(n!=this.n){this.n=n;caught=bite=outK=null;soot.clear();fl.t=99;set('ready');tMode=9;
   if(n==1)feel('good',60);if(n==2)feel('bad',-40);if(n==3){outK=sp('Shark');outT=9;set('out')}if(n==4)soot.set('me',T);if(n==5){feel('swear')}}if(n==3)tMode=6;if(n==2)fl.t=Math.max(fl.t,.8);bird=null;if(n!=3&&mode!='ready')set('ready');mug(1/60)},
 draw(t){const n=Math.min(5,Math.floor(t*2)),u=t-n*.5;bg([C.cream,C.sun,C.sky,C.coral,C.aqua,C.ink][n]);const ink=[C.ink,C.ink,C.ink,C.cream,C.white,C.white][n],k=.93+.07*bk(u/.18),z=(n==5?5.8:9)*k,X0=n==5?720:540,m=$('mug');c.imageSmoothingQuality='high';c.drawImage(m,X0-131*z,1220-80*z,176*z,124*z);
  line('Now with',540,350,190,ink,t+.02,{al:'center'});line('feelings.',540,560,fit('feelings.',900,240),n==1||n==0||n==2?C.ink:C.sun,t-.1,{al:'center'})}},
a3:{d:3,draw(t){const S=['Mandarinfish','Alligator gar','Blue-ringed octopus','Hammerhead shark','Starfish','Great white shark'],BG=[C.sun,C.sky,C.ink,C.aqua,C.cream,C.coral];
  if(t<1.5){const n=Math.min(5,Math.floor(t*4)),u=t-n*.25,s=sp(S[n]);bg(BG[n]);const r=reach(s),L=Math.min(470/r[0],520/r[1]);pic(s,540+(1-ex(u/.12))*(n%2?-340:340),960,L*(.96+.04*bk(u/.2)),Math.sin(t*9)*.03,t*1.3);return}
  bg(C.deep);const v=t-1.5,A=SP.slice(76),q=[...A.keys()].sort((a,b)=>(a*17)%36-(b*17)%36);A.forEach((s,i)=>{const j=q.indexOf(i),k=bk((v-j*.014)/.2);if(k<=0)return;const X=108+(i%6)*173,Y=700+Math.floor(i/6)*196+Math.sin(t*3+i)*6,r=reach(s);pic(s,X,Y,Math.min(76/r[0],74/r[1])*k,Math.sin(t*4+i*1.3)*.07,t+i)});
  line('36 new',540,330,fit('36 new',760,260),C.sun,v+.03,{al:'center'});line('creatures.',540,540,fit('creatures.',900,200),C.white,v-.06,{al:'center'})}},
a4:{d:3,init(){clean('ocean',{gs:FULL,score:120,n:6});SKY_TEST={a:34,ha:-24};skyKey='';myLook=okLook({sk:'#9a6240',ht:0,tp:0,tc:'#ffab1f',fh:2});fish.forEach((f,i)=>{f.x=i%2?.9:-.9});shyN=0;speak=()=>{};outK=HELLO;outT=HI.len;set('out')},
 tick(t){const v=clk([[0,.12],[.7,.95],[3,3.7]],t);mode='out';outK=HELLO;outT=HI.len-v},draw(t){film2(1.95+.05*t,212);two('New friend.','Very shy.',t,.1,1.5);const u=bk((t-.78)/.26);if(t>.78){c.save();c.translate(690,1150);c.scale(u,u);c.translate(-690,-1150);for(const [m,f] of[[9,C.ink],[0,'#fff']]){c.fillStyle=f;c.beginPath();c.roundRect(300-m,890-m,640+m*2,170+m*2,70);c.fill();c.beginPath();c.moveTo(655-m,1050);c.lineTo(725+m,1050);c.lineTo(694,1128+m*1.8);c.fill()}font(88);c.textAlign='center';c.fillStyle='#3f5a16';c.fillText('I don’t bite.',620,1006);c.restore()}}},
a5:{d:3,init(){clean('ocean',{gs:FULL,score:120,n:6});SKY_TEST={a:9,ha:-58};skyKey='';myLook=okLook({sk:'#9a6240',ht:0,tp:0,tc:'#ffab1f',fh:2});fish.forEach((f,i)=>{f.x=i%2?.9:-.9});outK=SLAPPED;outT=SL.len;set('out')},
 tick(t){const v=clk([[0,.1],[.8,.85],[2.4,1.48],[3,1.7]],t);mode='out';outK=SLAPPED;outT=SL.len-v},draw(t){const e=t>2.4?(t-2.4)/.6:0;film2(1.95+.05*t+.55*e*e,mix(207,205,e));over(()=>{line('Another',540,430,190,C.white,t-.5,{al:'center'});line('friend?',540,650,240,C.sun,t-.62,{al:'center'})})}},
a6:{d:1,draw(t){bg(C.ink);const j=t<.25?Math.sin(t*150)*22*(1-t/.25):0;c.save();c.translate(j,0);const z=fit('Nope.',900,420)*(1+.10*(1-ex(t/.18)));font(z);c.textAlign='center';c.fillStyle=C.coral;c.fillText('Nope.',540,1040);c.restore()}}
});
const ORD=['a1','a2','a3','a4','a5','a6','s10'];window.META=ORD.map(k=>[k,SC[k].d]);
window.openScene=n=>{seed=101+ORD.indexOf(n)*97;T=5;window.DRIFT_T=100;const s=SC[n];if('play' in s){take.init();for(let i=0;i<Math.round(s.play*60);i++){take.go(i/60);step(1/60)}}s.init&&s.init()};
window.sim=(n,i)=>{const s=SC[n],t=i/FPS;seaQ=2.4;seaMs=0;for(let k=0;k<2;k++){if('play' in s){take.go(s.play+t+k/60);if(i||k)step(1/60)}else{s.tick&&s.tick(t);if(i){step(1/60);drive(1/60)}}}};
window.frame=(n,i,q)=>{const s=SC[n],t=i/FPS;sim(n,i);c.setTransform(1,0,0,1,0,0);c.globalAlpha=1;s.draw(t);return q?film.toDataURL('image/jpeg',q):0};
window.LOGO=LOGO;
