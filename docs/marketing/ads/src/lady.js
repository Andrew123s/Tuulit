// The cast. Rubber-hose limbs and the mascot's ink line, so people and banana share one world.
const lp=(a,b,p)=>a.map((v,i)=>L(v,b[i],p));
const q2=(a,e,b,t)=>{const u=lp(a,e,t),v=lp(e,b,t);return[u,lp(u,v,t)]};
function curve(a,e,b,w,col,cap='round'){c.lineCap=cap;c.lineJoin='round';c.beginPath();c.moveTo(...a);c.quadraticCurveTo(...e,...b);c.lineWidth=w;c.strokeStyle=col;c.stroke()}
function bend(a,b,len,s){const dx=b[0]-a[0],dy=b[1]-a[1],d=Math.hypot(dx,dy)||1,h=Math.sqrt(Math.max(0,len*len-d*d))*.62;let nx=-dy/d,ny=dx/d;if(nx*s+ny*.45<0){nx=-nx;ny=-ny}return[(a[0]+b[0])/2+nx*h,(a[1]+b[1])/2+ny*h]}
function limb(a,b,len,s,w,skin,cl0,upto,O=6){const e=bend(a,b,len,s);curve(a,e,b,w+2*O,K.ink);curve(a,e,b,w,skin);
 if(cl0){const[u,m]=q2(a,e,b,upto),[u2,m2]=q2(a,e,b,upto-.035);curve(a,u,m,w+10+2*O,K.ink,'butt');circ(...a,(w+10)/2+O,K.ink);curve(a,u2,m2,w+10,cl0,'butt');circ(...a,(w+10)/2,cl0)}return e}
const shape=(f,fill,lw=6)=>{c.beginPath();f();if(fill){c.fillStyle=fill;c.fill()}if(lw){c.lineWidth=lw;c.lineJoin=c.lineCap='round';c.strokeStyle=K.ink;c.stroke()}};
const REST=[-84,6,84,6,-34,244,34,244,0,0,0];
// A face on a head of radius ~60. m: -1 sad .. 1 happy. o: shock, cry, shut, look
function ladyFace(m,o,skin){const sh=o.shock||0,shut=o.shut||m>.93&&!sh;c.lineCap='round';
 c.globalAlpha=.45;c.fillStyle=K.coral;for(const s of[-1,1]){c.beginPath();c.ellipse(s*35,17,11,7,0,0,TAU);c.fill()}c.globalAlpha=1;
 for(const s of[-1,1]){const x=s*22;c.strokeStyle=K.ink;
  if(shut){c.lineWidth=5.5;c.beginPath();m<.2?(c.moveTo(x-11,-4),c.quadraticCurveTo(x,6,x+11,-4)):(c.moveTo(x-11,0),c.quadraticCurveTo(x,-13,x+11,0));c.stroke()}
  else{const ry=13+sh*6,rx=11+sh*4;c.beginPath();c.ellipse(x,-3,rx,ry,0,0,TAU);c.fillStyle='#fff';c.fill();c.lineWidth=3;c.stroke();const lx=(o.look||[0,0]);circ(x+lx[0]*4,-2+lx[1]*4,7.5-sh*2.5,K.ink);circ(x+lx[0]*4+2.5,-5+lx[1]*4,2.4,'#fff');
   c.lineWidth=5.5;c.beginPath();c.ellipse(x,-3,rx+1,ry+1,0,Math.PI*1.08,Math.PI*1.92);c.stroke()}
  c.lineWidth=4;c.beginPath();c.moveTo(x+s*11,shut?-3:-9);c.lineTo(x+s*18,shut?-8:-16);c.stroke();
  c.lineWidth=5;c.beginPath();const by=-27-sh*9-Math.max(0,m)*3;c.moveTo(x-s*10,by-Math.max(0,-m)*7+(o.cross?11:0));c.quadraticCurveTo(x,by-7-(o.cross?2:0),x+s*12,by+Math.max(0,-m)*6);c.stroke()}
 c.lineWidth=4;c.beginPath();c.moveTo(-3,11);c.quadraticCurveTo(2,16,6,11);c.stroke();
 if(sh>.3){c.beginPath();c.ellipse(0,35,10*sh,13*sh,0,0,TAU);c.fillStyle='#7c2c20';c.fill();c.lineWidth=4;c.stroke()}
 else if(o.munch){c.beginPath();c.ellipse(0,32,9,4+4*Math.abs(S(o.munch*18)),0,0,TAU);c.fillStyle='#7c2c20';c.fill();c.lineWidth=4;c.stroke()}
 else if(m>.45){const w=15+6*m;shape(()=>{c.moveTo(-w,25);c.quadraticCurveTo(0,29,w,25);c.quadraticCurveTo(w*.75,49,0,49);c.quadraticCurveTo(-w*.75,49,-w,25)},'#7c2c20',0);c.save();c.clip();c.fillStyle='#fff';c.fillRect(-30,20,60,12);circ(0,52,12,'#f08a7a');c.restore();shape(()=>{c.moveTo(-w,25);c.quadraticCurveTo(0,29,w,25);c.quadraticCurveTo(w*.75,49,0,49);c.quadraticCurveTo(-w*.75,49,-w,25)},null,4.5)}
 else{c.lineWidth=5.5;c.strokeStyle=K.ink;c.beginPath();c.moveTo(-13,32-m*4);c.quadraticCurveTo(0,32+m*15,13,32-m*4);c.stroke()}
 if(o.cry)for(const s of[-1,1]){const q=(o.cry*1.6+(s>0?.5:0))%1;drop(s*27,14+q*42,6*(1-q*.3),1,'#8fc3ee')}}
const scal=(n,rx,ry,r,cx,cy,f,a0=0,a1=TAU)=>{for(let i=0;i<n;i++){const a=a0+(a1-a0)*i/(n-1||1);f(cx+Cc(a)*rx,cy+S(a)*ry,r)}};
const HAIR={
 afro:{back(h,sw){for(const k of[6,0])scal(13,64,60,32+k,sw*.4,-34,(x,y,r)=>circ(x,y,r,k?K.ink:h));circ(sw*.4,-30,70,h)},front(h){cap(h,-30);for(const[x,y]of[[-50,-70],[-18,-92],[22,-90],[54,-66],[70,-30],[-70,-30]]){c.beginPath();c.arc(x,y,9,.4,2.6);c.lineWidth=4;c.strokeStyle='#6b4a3c';c.stroke()}}},
 long:{back(h,sw){shape(()=>{c.moveTo(-62,-20);c.bezierCurveTo(-84,50,-70+sw*.5,100,-82+sw,150);c.quadraticCurveTo(-40+sw,176,-8+sw*.6,150);c.lineTo(8+sw*.6,150);c.quadraticCurveTo(44+sw,176,82+sw,150);c.bezierCurveTo(70+sw*.5,100,84,50,62,-20);c.bezierCurveTo(60,-100,-60,-100,-62,-20)},h)},front(h){shape(()=>{c.moveTo(-61,8);c.bezierCurveTo(-74,-92,74,-92,61,8);c.bezierCurveTo(52,-18,26,-34,4,-52);c.bezierCurveTo(-20,-30,-50,-20,-61,8)},h)}},
 bun:{back(h,sw){G(sw*.3,-92,0,1,1,()=>{circ(0,0,35,K.ink);circ(0,0,29,h);c.beginPath();c.arc(0,2,15,3.4,5.6);c.lineWidth=4;c.strokeStyle='#e0946b';c.stroke()})},front(h){cap(h,-24);for(const s of[-1,1]){c.beginPath();c.moveTo(s*57,-8);c.quadraticCurveTo(s*70,20,s*58,40);c.lineWidth=9;c.lineCap='round';c.strokeStyle=K.ink;c.stroke();c.lineWidth=4;c.strokeStyle=h;c.stroke()}}},
 braids:{back(h,sw){for(const s of[-1,1])for(let j=0;j<2;j++)for(let i=0;i<9;i++){const y=-10+i*21,x=s*(60+j*17+i*1.5)+sw*i/8;circ(x,y,15,K.ink)}for(const s of[-1,1])for(let j=0;j<2;j++)for(let i=0;i<9;i++){const y=-10+i*21,x=s*(60+j*17+i*1.5)+sw*i/8;circ(x,y,10,i==8?K.ban:h)}},front(h){cap(h,-26);c.strokeStyle='#6b4a3c';c.lineWidth=3.5;for(const x of[-34,-12,12,34]){c.beginPath();c.moveTo(x*.75,-35);c.quadraticCurveTo(x*.9,-46,x*.7,-56);c.stroke()}}},
 hijab:{back(){},front(h,sw){shape(()=>{c.moveTo(0,-80);c.bezierCurveTo(78,-80,76,0,68,40);c.bezierCurveTo(66,70,92,84,78+sw*.3,116);c.quadraticCurveTo(0,150,-78+sw*.3,116);c.bezierCurveTo(-92,84,-66,70,-68,40);c.bezierCurveTo(-76,0,-78,-80,0,-80);c.moveTo(48,2);c.ellipse(0,2,48,55,0,0,TAU,true)},h);c.beginPath();c.moveTo(-50,66);c.quadraticCurveTo(0,104,64,72);c.moveTo(-58,94);c.quadraticCurveTo(0,124,50,106);c.lineWidth=4;c.stroke()}},
 curly:{back(h,sw){for(const k of[6,0])for(const s of[-1,1])for(let i=0;i<5;i++)circ(s*(52+(i%2)*12)+sw*i*.15,-40+i*24,25+k,k?K.ink:h)},front(h){for(const k of[5,0])for(const[x,y]of[[-46,-40],[-22,-58],[6,-62],[34,-54],[52,-34]])circ(x,y,21+k,k?K.ink:h)}}};
function cap(h,hl){shape(()=>{c.moveTo(-59,2);c.bezierCurveTo(-70,-88,70,-88,59,2);c.bezierCurveTo(50,hl,24,hl-12,0,hl-12);c.bezierCurveTo(-24,hl-12,-50,hl,-59,2)},h)}
const CAST={
 maya:{skin:'#8a5638',hair:'afro',hc:'#3a2721',top:K.coral,bot:'#fffaf2',shoe:K.ban},
 lena:{skin:'#f6cfae',hair:'bun',hc:'#c96f43',top:K.lil,bot:'#5c77b8',shoe:K.coral},
 ines:{skin:'#dba274',hair:'long',hc:'#4b2a22',top:K.ban,bot:K.lild,shoe:'#fffaf2',skirt:1},
 amira:{skin:'#e3b184',hair:'hijab',hc:'#5f9c92',top:'#fff3df',bot:K.coral,shoe:K.ink,long:1},
 zuri:{skin:'#6d4030',hair:'braids',hc:'#33221d',top:'#5f9c92',bot:K.ban,shoe:'#fffaf2'},
 rosa:{skin:'#c58555',hair:'curly',hc:'#5a3022',top:'#f3a3b1',bot:'#41639c',shoe:K.ban,big:1.14}};
// p: pose array (see REST). o: m mood, sw hair sway, held(x,y,side), half (no legs)
function lady(who,x,y,s,p=REST,o={}){const k=CAST[who],g=k.big||1;p=p.slice();G(x,y,0,s,s,()=>{c.translate(p[8],0);
 const hip=[[-29*g,6],[29*g,6]],ft=[[p[4]-p[8],p[5]],[p[6]-p[8],p[7]]];
 const torsoT=()=>{c.rotate(p[9])},headT=()=>{c.translate(0,-172);c.rotate(p[10]);c.translate(0,-62)};
 c.save();torsoT();headT();HAIR[k.hair].back(k.hc,o.sw||0);c.restore();
 if(!o.half){for(const i of[0,1]){const sd=i?1:-1;const f=ft[i];if(k.skirt)limb(hip[i],f,244,sd,27,k.skin);else{curve(hip[i],bend(hip[i],f,244,sd),f,36,K.ink);curve(hip[i],bend(hip[i],f,244,sd),f,24,k.skin)}G(f[0],f[1]+4,0,1,1,()=>shape(()=>{c.moveTo(-sd*20,12);c.lineTo(-sd*20,-12);c.quadraticCurveTo(0,-22,sd*12,-12);c.bezierCurveTo(sd*30,-8,sd*44,-2,sd*44,12);c.closePath()},k.shoe));if(!k.skirt){const e=bend(hip[i],f,244,sd),[u,m]=q2(hip[i],e,f,.9),[u2,m2]=q2(hip[i],e,f,.875),w=44*g;curve(hip[i],u,m,w+12,K.ink,'butt');curve(hip[i],u2,m2,w,k.bot,'butt')}}
  if(k.skirt)shape(()=>{c.moveTo(-46*g,-34);c.bezierCurveTo(-60,20,-92+(o.sw||0)*.5,70,-98+(o.sw||0),104);c.quadraticCurveTo((o.sw||0),128,98+(o.sw||0),104);c.bezierCurveTo(92+(o.sw||0)*.5,70,60,20,46*g,-34);c.closePath()},k.bot);
  else{shape(()=>{c.moveTo(-50*g,-30);c.quadraticCurveTo(-62*g,0,-55*g,26);c.lineTo(-4,40);c.lineTo(4,40);c.lineTo(55*g,26);c.quadraticCurveTo(62*g,0,50*g,-30);c.closePath()},k.bot,0);c.lineWidth=6;c.strokeStyle=K.ink;c.beginPath();c.moveTo(-50*g,-30);c.quadraticCurveTo(-62*g,0,-58*g,18);c.moveTo(50*g,-30);c.quadraticCurveTo(62*g,0,58*g,18);c.moveTo(0,20);c.lineTo(0,46);c.stroke()}}
 c.save();torsoT();
 curve([0,-140],[0,-160],[0,-188],44,K.ink);curve([0,-140],[0,-160],[0,-188],32,k.skin);
 shape(()=>{c.moveTo(-24,-158);c.quadraticCurveTo(0,-138,24,-158);c.bezierCurveTo(60*g,-156,64*g,-136,60*g,-112);c.bezierCurveTo(56*g,-84,42*g,-70,50*g,-24);c.quadraticCurveTo(0,-8,-50*g,-24);c.bezierCurveTo(-42*g,-70,-56*g,-84,-60*g,-112);c.bezierCurveTo(-64*g,-136,-60*g,-156,-24,-158)},k.top);
 if(o.chest)o.chest();
 c.save();headT();if(k.hair!='hijab')for(const sd of[-1,1]){circ(sd*56,6,13,K.ink);circ(sd*56,6,8,k.skin);circ(sd*59,26,8,K.ink);circ(sd*59,26,5,K.ban)}
 shape(()=>{c.moveTo(0,-60);c.bezierCurveTo(52,-60,60,-20,55,12);c.bezierCurveTo(50,48,22,62,0,62);c.bezierCurveTo(-22,62,-50,48,-55,12);c.bezierCurveTo(-60,-20,-52,-60,0,-60)},k.skin);
 ladyFace(o.m??1,o,k.skin);HAIR[k.hair].front(k.hc,o.sw||0);c.restore();
 for(const i of[0,1]){const sd=i?1:-1,a=[sd*50*g,-128],h=[p[i*2],p[i*2+1]];if(o.only!=null&&o.only!=i)continue;o.under&&o.under(...h,sd);limb(a,h,158,sd,25,k.skin,k.top,k.long?.9:.36);circ(...h,21,K.ink);circ(...h,15,k.skin);const e=bend(a,h,158,sd),[,m]=q2(a,e,h,.88);if(!k.long)circ(...m,12.4,k.skin);o.held&&o.held(...h,sd)}
 c.restore()})}
// Pose to pose on every beat, with a snappy spring.
function dance(list,t,per=.5){const n=list.length,i=Math.floor(t/per),f=t-i*per;return lp(list[((i-1)%n+n)%n],list[(i%n+n)%n],spr(f,13,9))}
const walk=(t,a=1)=>{const p=t*TAU,u=S(p),v=Cc(p);return[-70-u*34,-8-Math.abs(u)*18,70-u*34,-8-Math.abs(u)*18,-26+u*52*a,244-Math.max(0,v)*52*a,26-u*52*a,244-Math.max(0,-v)*52*a,v*7,u*.04,-u*.06]};
const D={up:[[-92,-292,60,-22,-60,244,44,244,12,.07,.12],[-70,-310,78,-60,-44,244,60,220,-14,-.07,-.12],[-60,-22,92,-292,-44,244,60,244,-12,-.07,-.12],[-78,-60,70,-310,-60,220,44,244,14,.07,.12]],
 both:[[-110,-280,110,-280,-50,244,50,244,0,0,0],[-60,-316,60,-316,-50,244,50,214,-16,-.05,.1],[-110,-280,110,-280,-50,244,50,244,0,0,0],[-60,-316,60,-316,-50,214,50,244,16,.05,-.1]],
 disco:[[-58,-18,120,-268,-70,244,40,244,14,.1,.1],[-58,-18,-30,-60,-46,244,64,232,-12,-.08,-.14],[-58,-18,120,-268,-70,244,40,244,14,.1,.1],[-58,-18,20,-30,-46,244,64,232,-12,-.08,-.14]],
 roll:[[-34,-96,40,-70,-54,244,40,244,16,.08,-.1],[-50,-60,30,-104,-40,244,54,226,-16,-.08,.1],[-34,-96,40,-70,-54,244,40,244,16,.08,-.1],[-120,-160,120,-160,-60,244,60,244,0,0,0]],
 twirl:[[-128,-150,128,-150,-40,244,40,224,10,.05,.12],[-118,-40,118,-210,-60,244,40,244,-12,-.08,-.1],[-128,-150,128,-150,-40,224,40,244,-10,-.05,-.12],[-118,-210,118,-40,-40,244,60,244,12,.08,.1]]};
// The period itself, as a cheeky visitor.
function dropGuy(x,y,r,t,o={}){const wv=S(t*14)*.35;G(x,y,o.rot||0,r/100*(o.sx||1),r/100*(o.sy||1),()=>{for(const s of[-1,1]){const up=o.wave!==0&&s>0,h=up?[150,-70+wv*50]:[s*(o.sign?134:128),o.sign?112:40];curve([s*84,10],[s*130,up?10:50],h,16,K.ink);circ(...h,13,K.ink)}for(const s of[-1,1])curve([s*32,86],[s*34,120],[s*44,138],14,K.ink);
 drop(0,0,107,.95,K.ink);drop(0,2,100,.93,o.col||K.coral);for(const s of[-1,1]){circ(s*32,-8,17,'#fff');circ(s*32+3,-6,9,K.ink);circ(s*32+6,-10,3,'#fff')}shape(()=>{c.moveTo(-28,28);c.quadraticCurveTo(0,32,28,28);c.quadraticCurveTo(18,62,0,62);c.quadraticCurveTo(-18,62,-28,28)},'#7c2c20',5);c.globalAlpha=.5;circ(-60,24,11,'#fff0c2');circ(60,24,11,'#fff0c2')})}
function phone(x,y,w,rot,a,bb,p=0,sx=1){const h=w*1138/540,b=w*.035;G(x,y,rot,sx,1,()=>{c.beginPath();c.roundRect(-w/2-b,-h/2-b,w+2*b,h+2*b,w*.15);c.fillStyle=K.ink;c.fill();c.beginPath();c.roundRect(-w/2,-h/2,w,h,w*.115);c.clip();c.drawImage(img[a],-w/2,-h/2-p*h,w,h);if(bb&&p>0)c.drawImage(img[bb],-w/2,h/2-p*h,w,h)})}
function bottle(x,y,s,r=0){G(x,y,r,s,s,()=>{shape(()=>c.roundRect(-13,-72,26,26,6),'#8c3a28');shape(()=>c.roundRect(-44,-50,88,108,26),K.coral);heart(0,4,20,K.cream)})}
