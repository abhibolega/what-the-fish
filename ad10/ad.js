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
function clean(w,o={}){gs=o.gs||gs;party=!!o.party;sea=!!o.sea;wave=null;heists.length=0;soaked.clear();CAT=null;U={u:'you',h:'',name:'You',st:{}};WX_TEST={s:1,w:'clear',t:0};walk=null;R=shared()?{id:1,g:1,left:200,t:0}:null;rid=shared()?1:0;seat=o.seat??0;skin=0;world=w;views.clear();if(o.crew)crew(o.crew,o.names);fish=[];rings=[];drops=[];bub=[];msgs=[];bite=caught=cast=outK=null;tilt=0;left=252;score=o.score||0;bend=0;spot.clear();soot.clear();ink=null;frogT=9;quake=0;slow=0;outT=0;skyKey='';shipArt=null;resize();fish=Array.from({length:o.n||9},()=>spawn(1)).filter(f=>f.sp.k!='whale');fish.forEach(f=>{f.age=2;f.life=undefined});set('ready');for(let i=0;i<70;i++){step(1/30);drive(1/30)}}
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

const QR=["111111100010110101010011001111111", "100000100110011100101001001000001", "101110100000110100100010101011101", "101110100100011011101011101011101", "101110100100111000111101001011101", "100000101110100110110010101000001", "111111101010101010101010101111111", "000000000100001111000100100000000", "100101101101011010000100110100000", "000110010000110001001000111100011", "100111100011011010110000001110111", "110011000110010010100110010011011", "100001100110001110101101011001011", "100011011110001100101010001010111", "001101111101011111110001011110110", "100100011001100011001100101010010", "110010111100011101001111101011010", "010100001011011011100101110101000", "010011110001111001001000100000111", "110011011110000110011111010100010", "010001111001010101010100110000000", "010000001100111101010100001100011", "111001111101111010011010111100101", "011100001111101100111110001001001", "100010101101101011001101111110001", "000000001101101001010111100011001", "111111100111011011101000101011110", "100000101011111011110110100010010", "101110100000000100111110111111010", "101110101010100110111100101010100", "101110100001010111100100100010101", "100000100101011001011101100000000", "111111101011101110110100111011010"];
/* ---- 30 seconds, 12 bars of 2.5 s ---- */
const h1=n=>{const v=Math.sin(n*127.1+31.7)*43758.5453;return v-Math.floor(v)};
// words that float: every letter comes up from below and then bobs a little, like a float
function fl0(s,y,z,col,t,{x=540,al='center',st=.022,amp=5}={}){if(t<=0)return;c.save();font(z);c.textAlign='left';const w=c.measureText(s).width,x0=al=='center'?x-w/2:x;c.fillStyle=col;for(let i=0;i<s.length;i++){const u=t-i*st;if(u<=0||s[i]==' ')continue;const k=bk(u/.42),a=cl(u/.16,0,1);c.globalAlpha=a;const X=x0+c.measureText(s.slice(0,i+1)).width-c.measureText(s[i]).width;c.fillText(s[i],X,y+(1-k)*90+Math.sin(T9*2.3+i*.55)*amp)}c.restore()}
let T9=0;const soft=f=>over(f),out1=(t,a)=>cl((a-t)/.18,0,1);
function bubbles(t,n,a=.5,col='#ffffff'){for(let i=0;i<n;i++){const r=5+h1(i)*17,sp=120+h1(i+50)*170,y=CH+40-((t*sp+h1(i+90)*2100)%2100),x=h1(i+20)*CW+Math.sin(t*1.4+i)*16;c.globalAlpha=a*(.35+.65*h1(i+7));c.strokeStyle=col;c.lineWidth=3.2;c.beginPath();c.arc(x,y,r,0,7);c.stroke();c.fillStyle=col;c.beginPath();c.arc(x-r*.35,y-r*.35,r*.2,0,7);c.fill()}c.globalAlpha=1}
// under water: light from above, slow shafts, bubbles
function under(t,A,B,n=20,sh=.10){const G=c.createLinearGradient(0,0,0,CH);G.addColorStop(0,A);G.addColorStop(1,B);c.fillStyle=G;c.fillRect(0,0,CW,CH);for(let i=0;i<6;i++){const x=90+i*195+Math.sin(t*.5+i*1.9)*60,w=60+40*h1(i+3);const L=c.createLinearGradient(0,-50,0,1300);L.addColorStop(0,`rgba(255,255,255,${sh*(1+.5*Math.sin(t*.9+i*2))})`);L.addColorStop(1,'rgba(255,255,255,0)');c.fillStyle=L;c.beginPath();c.moveTo(x-w*.5,-40);c.lineTo(x+w*.5,-40);c.lineTo(x+w*1.9-170,1300);c.lineTo(x-w*1.9-170,1300);c.fill()}bubbles(t,n)}
// one wave washes the old scene away and carries on up, uncovering the next
const crest=(x,t,o=0)=>Math.sin(x*.0075+t*7+o)*34+Math.sin(x*.017-t*5+o)*13;
function washG(){const G=c.createLinearGradient(0,0,0,CH);G.addColorStop(0,'#2bb4cd');G.addColorStop(1,'#0c6f91');return G}
function washOut(t,d,W0=.30){const u=(t-(d-W0))/W0;if(u<=0)return;const y=mix(CH+90,-110,u*u*(1.6-.6*u));for(const [o,col] of[[-62,'#ffffff55'],[-26,'#d9f7fbcc'],[0,0]]){c.fillStyle=col||washG();c.beginPath();c.moveTo(0,CH+9);for(let x=0;x<=CW;x+=15)c.lineTo(x,y+o+crest(x,t,o*.02));c.lineTo(CW,CH+9);c.fill()}}
function washIn(t,W0=.34){const u=t/W0;if(u>=1)return;const y=mix(CH+130,-120,1-Math.pow(1-u,1.7));for(const [o,col] of[[62,'#ffffff55'],[26,'#d9f7fbcc'],[0,0]]){c.fillStyle=col||washG();c.beginPath();c.moveTo(0,-9);for(let x=0;x<=CW;x+=15)c.lineTo(x,y+o+crest(x,t,o*.02));c.lineTo(CW,-9);c.fill()}}
const sayHi=(who,i,t)=>{if(who=='me')emMine=t>0&&t<EMT?{i,t,n:1}:null;else{const v=views.get('p'+who);if(v)v.emo=t>0&&t<EMT?{i,t}:null}};
function chatRow(s,x,y,t,o={}){const k=bk(t/.3);if(t<=0)return;c.save();font(62);c.letterSpacing='0px';const w=c.measureText(s).width+84;c.translate(o.r?x:x,y);c.scale(k,k);const X=o.r?-w:0;c.fillStyle=o.col||'#fff';c.beginPath();c.roundRect(X,-62,w,118,46);c.fill();c.beginPath();if(o.r){c.moveTo(-70,40);c.lineTo(-18,88);c.lineTo(-24,30)}else{c.moveTo(70,40);c.lineTo(18,88);c.lineTo(24,30)}c.fill();c.fillStyle=C.ink;c.textAlign='left';c.fillText(s,X+42,20);c.restore()}
/* one long take of the phone: title, flick, tilt, bite, pull */
const PULL=5.625,tk={init(){clean('pond',{gs:FULL,score:120,n:9});SKY_TEST={a:24,ha:-40};skyKey='';safe=99;KF.odds=0;fish.forEach((f,i)=>{f.x=[.75,-.8,.9,-.35,.6,-.95,.2,-.6,0][i];f.z=[.9,.85,.12,.95,.2,.4,.98,.15,.7][i];f.d=i%2?1:-1});this.f=fish[8];this.f.sp=sp('Golden mahseer');this.f.x=.42;this.f.z=.5;this.done=0},
 go(t){const f=this.f;if(fish.includes(f)&&mode!='bite'&&mode!='reel'){f.x=.40+.02*Math.sin(t*2);f.z=.50;f.age=2}
  if(t>=1.25&&!this.done){doCast(.52,-10);this.done=1}
  if(mode=='water'){tilt=t<2.6?0:t<3.35?-.5:t<4.4?.62:.1;L.z=mix(L.z,.5,.03);if(t>3.5&&t<4.5)L.x=mix(L.x,f.x-.24,.05);if(t>=4.5)L.x=mix(L.x,f.x,.2)}else tilt=0;
  if(t<4.7&&(mode=='bite'||bite)){bite=null;set('water');if(!fish.includes(f))fish.push(f)}
  if(t>=4.7&&t<PULL&&mode=='water'){if(!fish.includes(f))fish.push(f);f.x=L.x;f.z=L.z;bite={f,k:0,t:.5,n:0};set('bite');splash(L.x,L.z,8)}
  for(const o of fish)if(o!==f&&Math.hypot(o.x-L.x,o.z-L.z)<.30&&mode=='water'){o.x+=(o.x<L.x?-1:1)*.03;o.z=cl(o.z+(o.z<L.z?-.02:.02),.05,1)}
  if(mode=='bite'&&bite){bite.t=Math.min(Math.max(bite.t,.3),.5);tMode=Math.min(tMode,.5);if(t>=PULL){caught=f;const i=fish.indexOf(f);if(i>=0)fish.splice(i,1);bite=null;set('reel');splash(L.x,L.z,16)}}if(mode=='show'){tMode=Math.min(tMode,1);score=170}}};
const LK=[{sk:'#c68a5e',ht:7,kc:'#f08a1c',fh:4,tp:2,tc:'#1fa9c4',bt:4,bc:'#f1ede2'},{g:'f',sk:'#8a5636',hf:3,ht:4,tp:6,tc:'#c2203f',bc:'#2f7a4a'},{sk:'#dca77c',hm:3,fh:4,hc:'#ff5fa2',tp:0,tc:'#8d6bff',bt:3,bc:'#ffb31f',ht:4},{g:'f',sk:'#5b3a24',hf:6,ht:4,tp:0,tc:'#ff5fa2',bt:1,bc:'#2f7fe0'}];
const spread=()=>fish.forEach((f,i)=>{f.x=i%2?.85:-.85;f.z=.5+.07*i});
const EY=[];for(let i=0;i<40&&EY.length<15;i++){const r=20+h1(i+200)*26,x=110+h1(i+300)*860,y=800+h1(i+400)*560;if(EY.every(e=>Math.hypot((e.x-x)*.62,e.y-y)>r+e.r+52))EY.push({x,y,r,g:r*(1.05+h1(i+500)*.5),c:['#fff3c4','#d5fff1','#ffe0d2','#e8f3ff'][i%4]})}
function eyes(e,t,open,lx,ly){for(const s of[-1,1]){c.save();c.translate(e.x+s*e.g,e.y);c.scale(1,Math.max(.04,open));c.fillStyle=e.c;c.beginPath();c.arc(0,0,e.r,0,7);c.fill();if(open>.25){c.fillStyle='#04121c';c.beginPath();c.arc(lx*e.r*.4,ly*e.r*.4,e.r*.5,0,7);c.fill();c.fillStyle='#fff';c.beginPath();c.arc(lx*e.r*.4-e.r*.18,ly*e.r*.4-e.r*.2,e.r*.14,0,7);c.fill()}c.restore()}}

const OUTT=(k,u)=>{outK=k;outT=(k.joy||k.out)-u;if(mode!='out')mode='out'},two7=(a,b,t,t0,t1,ya=330,yb=490,za=170,zb=190,cb=C.sun)=>soft(()=>{fl0(a,ya,fit(a,930,za),C.white,t-t0,{st:.014});if(b)fl0(b,yb,fit(b,930,zb),cb,t-t1,{st:.014})});
const catAt=(x,y,z,k,w,o={},bk2)=>{c.save();c.translate(x,y);c.scale(z,z);catFront(c,CATK[k],w||{},o);c.restore()};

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
