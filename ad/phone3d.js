import * as THREE from 'three';
import {RoomEnvironment} from 'three/examples/jsm/environments/RoomEnvironment.js';
import {mergeVertices} from 'three/examples/jsm/utils/BufferGeometryUtils.js';
// a plain modern phone: 1 unit = its width
const HW=.5,HH=1.04,TH=.055,RR=.125;
function rr(w,h,r){const s=new THREE.Shape();s.moveTo(-w+r,-h);s.lineTo(w-r,-h);s.absarc(w-r,-h+r,r,-Math.PI/2,0);s.lineTo(w,h-r);s.absarc(w-r,h-r,r,0,Math.PI/2);s.lineTo(-w+r,h);s.absarc(-w+r,h-r,r,Math.PI/2,Math.PI);s.lineTo(-w,-h+r);s.absarc(-w+r,-h+r,r,Math.PI,Math.PI*1.5);return s}
export function make(w,h,screen){
 const cv=document.createElement('canvas');cv.width=w;cv.height=h;
 const r=new THREE.WebGLRenderer({canvas:cv,alpha:true,antialias:true,preserveDrawingBuffer:true});r.setSize(w,h,false);r.setClearColor(0,0);r.toneMapping=THREE.ACESFilmicToneMapping;r.toneMappingExposure=1.05;
 const sc=new THREE.Scene(),pm=new THREE.PMREMGenerator(r);sc.environment=pm.fromScene(new RoomEnvironment(),.03).texture;
 const cam=new THREE.PerspectiveCamera(26,w/h,.1,50);cam.position.z=8.4;
 const L=new THREE.DirectionalLight(0xffffff,1.6);L.position.set(-3,5,6);sc.add(L);
 const P=new THREE.Group();sc.add(P);
 const body=new THREE.ExtrudeGeometry(rr(HW-.018,HH-.018,RR-.018),{depth:TH*2-.036,bevelEnabled:true,bevelThickness:.018,bevelSize:.018,bevelSegments:5,curveSegments:24});body.translate(0,0,-TH+.018);
 P.add(new THREE.Mesh(body,new THREE.MeshPhysicalMaterial({color:0x17303f,metalness:.85,roughness:.28,clearcoat:.5,envMapIntensity:1.25})));
 const flat=(ww,hh,rad,z,mat,back)=>{const g=new THREE.ShapeGeometry(rr(ww,hh,rad),24),p=g.attributes.position,u=g.attributes.uv;for(let i=0;i<p.count;i++)u.setXY(i,(p.getX(i)+ww)/(2*ww),(p.getY(i)+hh)/(2*hh));const m=new THREE.Mesh(g,mat);m.position.z=z;if(back)m.rotation.y=Math.PI;P.add(m);return m};
 flat(HW-.012,HH-.012,RR-.012,TH+.0005,new THREE.MeshBasicMaterial({color:0x05090c}));
 const tx=new THREE.CanvasTexture(screen);tx.colorSpace=THREE.SRGBColorSpace;tx.anisotropy=8;tx.generateMipmaps=true;tx.minFilter=THREE.LinearMipmapLinearFilter;
 flat(HW-.034,HH-.034,RR-.03,TH+.0015,new THREE.MeshBasicMaterial({map:tx,toneMapped:false}));
 const isl=flat(.125,.034,.034,TH+.0025,new THREE.MeshBasicMaterial({color:0x000000}));isl.position.y=HH-.1;
 // glass: a faint sheen only
 flat(HW-.012,HH-.012,RR-.012,TH+.004,new THREE.MeshPhysicalMaterial({color:0x000000,transparent:true,opacity:.09,metalness:1,roughness:.08,envMapIntensity:3.2,blending:THREE.AdditiveBlending,depthWrite:false}));
 // back and its camera
 flat(HW-.02,HH-.02,RR-.02,-TH-.0008,new THREE.MeshPhysicalMaterial({color:0xffab1f,roughness:.42,metalness:.1,clearcoat:.6}),1);
 const bump=new THREE.Mesh(new THREE.ExtrudeGeometry(rr(.19,.19,.07),{depth:.02,bevelEnabled:true,bevelThickness:.012,bevelSize:.012,bevelSegments:3}),new THREE.MeshPhysicalMaterial({color:0xf29a10,roughness:.35,metalness:.2}));bump.rotation.y=Math.PI;bump.position.set(.24,HH-.27,-TH);P.add(bump);
 for(const [x,y] of[[.31,HH-.2],[.17,HH-.34]]){const l=new THREE.Mesh(new THREE.CylinderGeometry(.068,.068,.03,40),new THREE.MeshPhysicalMaterial({color:0x0a1218,roughness:.1,metalness:.6,clearcoat:1}));l.rotation.x=Math.PI/2;l.position.set(x,y,-TH-.04);P.add(l)}
 const btn=(x,y,h)=>{const b=new THREE.Mesh(new THREE.BoxGeometry(.012,h,.035),new THREE.MeshStandardMaterial({color:0x22404f,metalness:.9,roughness:.3}));b.position.set(x,y,0);P.add(b)};btn(HW+.004,.42,.24);btn(-HW-.004,.52,.13);btn(-HW-.004,.34,.13);
 const v=new THREE.Vector3();
 // pose: x,y in screen pixels from the centre, s = phone width in pixels, rx ry rz in degrees
 return{canvas:cv,render(o){const D=Math.PI/180,pp=2*Math.tan(13*D)*8.4/h;P.scale.setScalar(o.s*pp);P.position.set(o.x*pp,-o.y*pp,o.z||0);P.rotation.set(o.rx*D,o.ry*D,o.rz*D,'ZXY');tx.needsUpdate=o.fresh!==false;r.render(sc,cam)},
  at(x,y,z=0){v.set(x*HW,y*HH,z).applyMatrix4(P.matrixWorld).project(cam);return[(v.x+1)/2*w,(1-v.y)/2*h]}}}
