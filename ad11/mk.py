o=open('/home/claude/ad10/mk.py').read();a=open('/home/claude/ad10/ad.js').read();head=a[:a.index("const SC={")]
end=o[o.index("end:{d:2.5"):o.index("const ORD=")]
new=r'''
const NIGHT9=()=>{SKY_TEST={a:-16,ha:-34};skyKey=''};
const STEPS=[100,300,600];
const HO=tot=>{const n=Date.now()/1000;HOUR={a:n-60,b:n+3000,off:0,all:{steps:STEPS,total:tot,coming:9,names:[]}}};
const SEATS=[0,1,3,4,5],WHO=['Meera','Arjun','You','Zoya','Kabir','Tara'];
const SC={
alone:{d:2.5,init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:812,n:6});NIGHT9();HOUR=null},draw(t){const z=mix(1.75,1.62,t/2.5);gameDraw(z,mix(175,180,t/2.5),693.4-346.7/z);c.drawImage(cv,0,0,CW,CH);two7('Fishing alone?','Peaceful.',t+HOLD,HOLD-9,1.15+HOLD,330,500,185,200)}},
crowd:{d:2.5,init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:812,n:9});NIGHT9();HOUR=null;this.n=0;crew(SEATS,WHO);this.all=[...views];views.clear()},
 tick(t){const want=Math.min(5,Math.floor((t-.1)/.25)+1);while(this.n<want&&this.n<5){const[k,v]=this.all[[2,1,3,0,4][this.n]];v.off=this.n*.7;views.set(k,v);splash(seatX(v.seat)+.1,.2,10);this.n++}},
 draw(t){const k=io(t/1.3),z=mix(1.62,1.0,k);gameDraw(z,mix(180,195,k),693.4-346.7/z);c.drawImage(cv,0,0,CW,CH);two7('All of us at once?','Chaos.',t,.0,1.2,330,500,170,215)}},
lamps:{d:4.375,init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:812,n:9,crew:SEATS,names:WHO});NIGHT9();HO(74);hourSeen=0;riseT=99;this.lit=0},
 tot(t){return Math.round(t<.9?mix(74,100,t/.9):t<1.9?mix(100,300,t-.9):mix(300,600,cl((t-1.9)/1.0,0,1)))},
 tick(t){const n=this.tot(t);HO(n);const l=hourLit(HOUR.all);if(l>this.lit){this.lit=l;riseT=0}riseT+=.05;if(mode=='ready'&&t>.4&&!cast)doCast(.7,0)},
 draw(t){gameDraw(1,195,346.7);c.drawImage(cv,0,0,CW,CH);const n=this.tot(t),i=STEPS.findIndex(x=>x>n),to=i<0?0:STEPS[i],fr=i>0?STEPS[i-1]:0,y=610,p=to?(n-fr)/(to-fr):1;
  soft(()=>{fl0('Every catch counts.',815,fit('Every catch counts.',940,150),C.white,t-.05,{st:.01});if(t>.95)fl0('Lanterns go up.',965,fit('Lanterns go up.',900,165),C.sun,t-1.0,{st:.01})});
  const k=bk((t-.2)/.3);if(t>.2){c.save();c.translate(540,y);c.scale(k,k);c.fillStyle='#07405fe6';c.beginPath();c.roundRect(-400,-82,800,164,54);c.fill();c.strokeStyle='#ffffff66';c.lineWidth=4;c.stroke();font(66);c.textAlign='center';c.fillStyle=C.white;c.fillText(to?n+' of '+to+' together':n+' together!',0,4);c.fillStyle='#ffffff3d';c.beginPath();c.roundRect(-340,32,680,26,13);c.fill();c.fillStyle='#ffc93d';c.beginPath();c.roundRect(-340,32,Math.max(26,680*p),26,13);c.fill();c.restore()}washOut(t,4.375)}},
shark:{d:1.25,K:[[0,GW.leap+.22],[.30,GW.bite+.02],[.68,GW.shut],[1.25,GW.shut+.34]],init(){clean('ocean',{gs:FULL,sea:1,seat:2,score:1410,n:6});NIGHT9();HOUR=null},tick(t){OUTT(sp('Great white shark'),clk(this.K,t))},
 draw(t){const z=1.62,q=t>.68?Math.max(0,1-(t-.68)/.25)*18:0;gameDraw(z,mix(168,196,io(t/1.1))+Math.sin(t*90)*q*.2,693.4-346.7/z+Math.cos(t*77)*q*.2);c.drawImage(cv,0,0,CW,CH);two7('He’s coming','too.',t+.15,.0,.3,350,520,180,215);washIn(t,.22);washOut(t,1.25,.17)}},
'''
e=end
def R(x,y):
    global e
    assert x in e,x[:60];e=e.replace(x,y)
R("end:{d:2.5,","end:{d:4.375,")
R("soft(()=>fl0('First place is open.',790,fit('First place is open.',900,110),C.white,t-.2,{st:.009,amp:3}));","soft(()=>{fl0('Ocean hour',800,150,C.white,t-.2,{st:.009,amp:3});fl0('Saturday, 9 pm',965,fit('Saturday, 9 pm',900,165),C.sun,t-.45,{st:.01,amp:3})});")
R("t-.42)/.28","t-.95)/.28")
R("if(t>.42){c.save();c.translate(540,940)","if(t>.95){c.save();c.translate(540,1095)")
R("pill('Free. No download.',1090,t-.66,56","pill('Free. No download.',1232,t-1.25,56")
R("c.fillStyle=C.sun;c.beginPath();c.roundRect(-455","c.fillStyle=C.white;c.beginPath();c.roundRect(-455")
t=o[o.index("window.META="):];t=t[:t.index("'''")]
open('/home/claude/ad11/ad.js','w').write(head+new+e+"const ORD=['alone','crowd','lamps','shark','end'];"+t)
