// Shared drawing kit: palette, springs, letter-by-letter type, mascot (same artwork as the launch film).
const W=1080;let H=1920,c;
const K={ink:'#2b2320',cream:'#fff8f0',coral:'#e2725b',deep:'#b5482f',ban:'#f7c948',lil:'#9c88c9',lild:'#6f5aa8',lils:'#d9cef0',tan:'#f2cfa8',rose:'#f9d9dc',peach:'#ffc9ae',soft:'#fff0c2'};
const cl=(x,a=0,b=1)=>Math.max(a,Math.min(b,x)),L=(a,b,p)=>a+(b-a)*p,P=(t,a,b)=>cl((t-a)/(b-a)),TAU=Math.PI*2,S=Math.sin,Cc=Math.cos;
const out=p=>1-(1-p)**4,inn=p=>p**3,io=p=>p<.5?8*p**4:1-((-2*p+2)**4)/2;
const spr=(t,f=13,d=6.5)=>t<=0?0:1-Math.exp(-d*t)*Cc(f*t);           // springy 0→1
const kick=(t,t0,d=9)=>t<t0?0:Math.exp(-d*(t-t0))*S((t-t0)*22);        // decaying wobble after a hit
const beat=t=>Math.exp(-7*((t%.5)));
const G=(x,y,r,sx,sy,f)=>{c.save();c.translate(x,y);c.rotate(r);c.scale(sx,sy);f();c.restore()};
const circ=(x,y,r,f)=>{if(r<=0)return;c.beginPath();c.arc(x,y,r,0,TAU);c.fillStyle=f;c.fill()};
const bg=f=>{c.fillStyle=f;c.fillRect(0,0,W,H)};
const clipC=(x,y,r,f)=>{if(r<=0)return;c.save();c.beginPath();c.arc(x,y,r,0,TAU);c.clip();f();c.restore()};
function drop(x,y,r,k,f,rot=0,sx=1,sy=1){G(x,y,rot,sx,sy,()=>{const top=-r*(1+1.35*k),h=.5523*r;c.beginPath();c.moveTo(0,top);c.bezierCurveTo(h*(1-.75*k),top+r*.55*k,r,-h*(1+.5*k),r,0);c.bezierCurveTo(r,h,h,r,0,r);c.bezierCurveTo(-h,r,-r,h,-r,0);c.bezierCurveTo(-r,-h*(1+.5*k),-h*(1-.75*k),top+r*.55*k,0,top);c.fillStyle=f;c.fill()})}
const font=(s,w=700,f='Fraunces')=>{c.font=`${w} ${s}px ${f}`;c.letterSpacing=(f=='Fraunces'?-.042:-.012)*s+'px'};
function wid(s,z,w,f){font(z,w,f);return c.measureText(s).width}
// Text drawn letter by letter so every letter can move on its own.
function word(s,x,y,z,fill,fn,al='c',w=700,f='Fraunces'){font(z,w,f);const tw=c.measureText(s).width,x0=al=='c'?x-tw/2:x;
 for(let i=0;i<s.length;i++){if(s[i]==' ')continue;const lx=c.measureText(s.slice(0,i+1)).width-c.measureText(s[i]).width,lw=c.measureText(s[i]).width;const o=fn?fn(i,s.length,x0+lx+lw/2):{};if(o.a===0||o.sx===0)continue;
  G(x0+lx+lw/2+(o.dx||0),y+(o.dy||0),o.r||0,o.sx??1,o.sy??1,()=>{c.globalAlpha=o.a??1;c.fillStyle=fill;font(z,w,f);c.fillText(s[i],-lw/2,0)})}return{x0,x1:x0+tw}}
const pop=(t,t0,st=.05,rev)=>(i,n)=>{const p=t-t0-(rev?n-1-i:i)*st,s=spr(p);return{sx:L(.5,1,cl(s,0,1.3))*(p>0),sy:s,r:(1-cl(p*3))*.25*(i%2?1:-1)}};
function rays(x,y,col,rot,r=1900){c.fillStyle=col;for(let i=0;i<28;i++){const a=i/28*TAU+rot;c.beginPath();c.moveTo(x,y);c.lineTo(x+Cc(a-.056)*r,y+S(a-.056)*r);c.lineTo(x+Cc(a+.056)*r,y+S(a+.056)*r);c.fill()}}
function face(x,y,r,m,rot=0,fa=1){circ(x,y,r,K.ban);if(fa<=0)return;G(x,y,rot,r/100,r/100,()=>{c.globalAlpha=fa;c.fillStyle=c.strokeStyle=K.ink;c.lineCap='round';for(const s of[-1,1]){c.beginPath();c.arc(s*34,-14,9.5,0,TAU);c.fill();if(m<-.3){c.lineWidth=8;c.beginPath();c.moveTo(s*50,-36);c.lineTo(s*24,-46);c.stroke()}}
 c.lineWidth=10;c.beginPath();const w=26+10*Math.abs(m);c.moveTo(-w,30-m*8);c.quadraticCurveTo(0,30+m*34,w,30-m*8);c.stroke();if(m>.5){c.globalAlpha=fa*.5*(m-.5)*2;circ(-58,14,13,K.coral);circ(58,14,13,K.coral)}})}
function heart(x,y,r,f,rot=0){G(x,y,rot,r/20,r/20,()=>{c.beginPath();c.moveTo(0,17);c.bezierCurveTo(-30,-3,-17,-25,0,-10);c.bezierCurveTo(17,-25,30,-3,0,17);c.fillStyle=f;c.fill()})}
function spark(x,y,r,f,rot=0){G(x,y,rot,r,r,()=>{c.beginPath();c.moveTo(0,-1);for(const[a,b]of[[1,0],[0,1],[-1,0],[0,-1]])c.quadraticCurveTo((a||0)*.14+(b?-a:0),(b||0)*.14,a,b);c.closePath();c.fillStyle=f;c.fill()})}
// Mascot paths → phone-peel paths (same commands, so they can be blended number by number)
const num=/-?\d*\.?\d+/g,mix=(a,b,p)=>{const y=b.match(num);let i=0;return a.replace(/(-?\d*\.?\d+)/g,v=>{const r=L(+v,+y[i++],p);return' '+r.toFixed(3)})};
const PB=['M49 65c-1 22 13 38 37 41l4 -7c-17 -6 -24 -18 -24 -34z','M43 64c-1 25 17 42 43 45l4 -9c-13 -6 -15 -19 -14 -36z'],PL=['M57 64c-14 0 -22 14 -17 32 7 1 9 -13 18 -22z','M60 63c-19 -1 -27 14 -22 34 8 1 11 -14 23 -25z'],PR=['M62 64c12 -6 25 0 26 16 -7 1 -9 -8 -23 -8z','M58 63c16 -7 33 -1 34 18 -8 1 -13 -9 -30 -9z'];
const BL='M54 63C40 55 28 63 26 86c7 0 12-12 26-15z',BR='M66 63c12-9 24-6 27 7-7 0-12-4-25 1z',FR='M51 66C47 44 50 22 62 13c6-4 10 0 8 9-2 14-4 30-4 44z';
const pt=(d,f,sw,r=0)=>{c.save();if(r){c.translate(59,66);c.rotate(r);c.translate(-59,-66)}const p=new Path2D(d);c.fillStyle=f;c.fill(p);c.strokeStyle=K.ink;c.lineWidth=sw;c.lineJoin=c.lineCap='round';c.stroke(p);c.restore()};
// part: 'back' (rear peel + fruit) or 'front' (body + front peel). o: open 0..1, m: 0 mascot..1 phone peel, fr: fruit height, w: wobble
function banana(x,y,s,rot,part,o){const{open=1,m=0,fr=1,w=0,bl=0}=o,sw=L(2.6,1.15,m),q=1-open;G(x,y,rot,s,s,()=>{c.translate(-60,-66);
 if(part!='front'){pt(BL,K.tan,sw,q*1.9+w*.7);pt(BR,K.tan,sw,-q*1.9-w*.7);
  if(fr>.02){c.save();c.translate(59,66);c.rotate(w*.4);c.scale(L(.7,1,fr),fr);c.translate(-59,-66);pt(FR,'#fffbf3',sw);circ(66.5,13.5,3,K.ink);c.strokeStyle=K.ink;c.lineCap='round';c.lineWidth=2;c.beginPath();
   if(bl){c.moveTo(54.6,37);c.lineTo(59.4,37);c.moveTo(62,36);c.lineTo(66.8,36)}else{c.moveTo(54.6,38);c.quadraticCurveTo(57,35,59.4,38);c.moveTo(62,37);c.quadraticCurveTo(64.4,34,66.8,37)}c.stroke();
   const mp=new Path2D('M56.5 42q4.5 5 9 0z');c.fillStyle=K.coral;c.fill(mp);c.stroke(mp);c.globalAlpha=.4;circ(53.5,41.5,3,'#f49a8c');circ(68,40.5,3,'#f49a8c');c.restore()}}
 if(part!='back'){pt(mix(PB[0],PB[1],m),K.ban,sw);pt('M86 99l5 1.5-2 7-5-1.5z',K.ink,sw);pt(mix(PL[0],PL[1],m),K.ban,sw,q*2.2+w);pt(mix(PR[0],PR[1],m),K.ban,sw,-q*2-w)}})}
function pill(x,y,s,z,fill,col,k,icon,stroke){const w=wid(s,z,800,'Jakarta')+z*(icon?3.6:2.3),h=z*(icon?3:2.3);G(x,y,0,k,k,()=>{c.beginPath();c.roundRect(-w/2,-h/2,w,h,h/2);if(fill){c.fillStyle=fill;c.fill()}if(stroke){c.lineWidth=5;c.strokeStyle=stroke;c.stroke()}
 c.fillStyle=col;font(z,800,'Jakarta');c.textBaseline='middle';c.fillText(s,-w/2+z*(icon?2.45:1.15),z*.05);c.textBaseline='alphabetic';
 if(icon){const ix=-w/2+z*1.38;circ(ix,0,z*.9,K.ban);c.strokeStyle=K.ink;c.lineWidth=z*.15;c.lineCap=c.lineJoin='round';const u=z*.045,d=icon*6;c.beginPath();c.moveTo(ix,(-9+d)*u);c.lineTo(ix,(3+d*.5)*u);c.moveTo(ix-6*u,(-2+d*.5)*u);c.lineTo(ix,(4+d*.5)*u);c.lineTo(ix+6*u,(-2+d*.5)*u);c.moveTo(ix-8*u,10*u);c.lineTo(ix+8*u,10*u);c.stroke()}})}
const R=i=>{const x=S(i*127.1+3.7)*43758.5453;return x-Math.floor(x)};

const img={};const loadAll=async()=>{await Promise.all([document.fonts.load('700 100px Fraunces'),document.fonts.load('800 40px Jakarta'),document.fonts.load('600 40px Jakarta')]);for(const n of['today','log','care','play','game','calendar']){const i=new Image();i.src='../../../../website/public/screens/'+n+'.webp';await i.decode();img[n]=i}};
