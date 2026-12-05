import {MAP} from './world.js';

function rect(ctx,x,y,w,h,color){ctx.fillStyle=color;ctx.fillRect(x,y,w,h)}
function rounded(ctx,x,y,w,h,r,color){ctx.fillStyle=color;ctx.beginPath();ctx.roundRect(x,y,w,h,r);ctx.fill()}
function drawCity(ctx,w,h,s,world,camera,time){
  ctx.save();ctx.translate(Math.round(w/2-camera.x),Math.round(h/2-camera.y));
  rect(ctx,0,0,MAP.width,MAP.height,'#282d29');
  const left=camera.x-w/2-200,right=camera.x+w/2+200,top=camera.y-h/2-200,bottom=camera.y+h/2+200;
  const step=MAP.block;
  for(let x=Math.floor(left/step)*step;x<right;x+=step){
    rect(ctx,x,0,MAP.street,MAP.height,'#343638');
    rect(ctx,x+MAP.street,0,3,MAP.height,'#7a765f');rect(ctx,x+MAP.street+5,0,2,MAP.height,'#1e2323');
    for(let y=Math.floor(top/54)*54;y<bottom;y+=54)rect(ctx,x+64,y,3,21,'#b5a26e');
  }
  for(let y=Math.floor(top/step)*step;y<bottom;y+=step){
    rect(ctx,0,y,MAP.width,MAP.street,'#343638');
    rect(ctx,0,y+MAP.street,MAP.width,3,'#7a765f');rect(ctx,0,y+MAP.street+5,MAP.width,2,'#1e2323');
    for(let x=Math.floor(left/54)*54;x<right;x+=54)rect(ctx,x,y+64,21,3,'#b5a26e');
  }
  // Curbs and painted crossings break up the long residential blocks.
  for(let x=Math.floor(left/step)*step;x<right;x+=step)for(let y=Math.floor(top/step)*step;y<bottom;y+=step){
    rect(ctx,x+MAP.street+9,y+MAP.street+10,step-MAP.street-20,step-MAP.street-20,'#3b4038');
    if(((x+y)/step)%3===0){for(let i=0;i<5;i++)rect(ctx,x+MAP.street+17+i*12,y+MAP.street-17,7,12,'#c8bca0')}
  }
  for(const b of world.buildings){
    if(b.x<left-180||b.x>right+100||b.y<top-150||b.y>bottom+100)continue;
    rect(ctx,b.x-8,b.y+b.h-2,b.w+16,18,'#14191acc');
    rect(ctx,b.x-4,b.y-4,b.w+8,b.h+8,'#666355');
    rect(ctx,b.x,b.y,b.w,b.h,b.kind==='shop'?'#776348':'#655c50');
    rect(ctx,b.x+9,b.y+9,b.w-18,b.h-18,b.kind==='shop'?'#8a6845':'#756655');
    rect(ctx,b.x+18,b.y+18,b.w-36,5,'#a68d69');
    for(let wx=b.x+23;wx<b.x+b.w-15;wx+=42){rect(ctx,wx,b.y+39,18,20,'#332e2a');rect(ctx,wx+2,b.y+41,14,16,'#c2844c');rect(ctx,wx+7,b.y+41,2,16,'#45352d')}
    rect(ctx,b.x+b.w/2-11,b.y+b.h-32,22,30,'#39332e');
    if(b.kind==='shop'){rect(ctx,b.x+8,b.y+b.h-11,b.w-16,9,'#c77d43')}
  }
  for(const c of world.cars){
    if(c.x<left-70||c.x>right+70||c.y<top-70||c.y>bottom+70)continue;
    ctx.save();ctx.translate(c.x,c.y);ctx.rotate(c.angle);rounded(ctx,-c.w/2,-c.h/2,c.w,c.h,5,'#131719');
    rounded(ctx,-c.w/2+5,-c.h/2+2,c.w-10,c.h-4,5,'#64737a');rounded(ctx,-c.w/2+13,-c.h/2+4,c.w-26,c.h-8,3,'#29373d');
    rect(ctx,-c.w/2+4,-c.h/2+4,5,4,'#e7bc68');rect(ctx,c.w/2-9,-c.h/2+4,5,4,'#e7bc68');
    ctx.restore();
  }
  for(const t of world.trees){
    if(t.x<left-60||t.x>right+60||t.y<top-60||t.y>bottom+60)continue;
    ctx.fillStyle='#171c18';ctx.beginPath();ctx.arc(t.x+4,t.y+8,t.r+4,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#524638';ctx.fillRect(t.x-4,t.y-5,8,18);
    ctx.fillStyle='#34463b';ctx.beginPath();ctx.arc(t.x,t.y-6,t.r,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#465641';ctx.beginPath();ctx.arc(t.x-7,t.y-12,t.r*.63,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#b77b42';ctx.fillRect(t.x-14,t.y-20,4,4);ctx.fillRect(t.x+8,t.y-5,4,4);
  }
  // Streetlamps add warm pools without covering the playfield.
  for(let x=Math.floor(left/step)*step+MAP.street;x<right;x+=step)for(let y=Math.floor(top/step)*step+MAP.street;y<bottom;y+=step){
    ctx.fillStyle='#e9a64d12';ctx.beginPath();ctx.arc(x+18,y+20,52,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#17191a';ctx.beginPath();ctx.arc(x+18,y+20,5,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#e8ad5b';ctx.beginPath();ctx.arc(x+18,y+20,2,0,Math.PI*2);ctx.fill();
  }
  // Autumn leaves are scattered as small marks in the quiet spaces.
  for(let x=Math.floor(left/105)*105;x<right;x+=105)for(let y=Math.floor(top/95)*95;y<bottom;y+=95){
    const seed=((x*13+y*7)%11+11)%11;if(seed<3){ctx.fillStyle=seed===0?'#a8683d':'#827043';ctx.fillRect(x+seed*3,y+seed*4,4,2)}
  }
  ctx.restore();
}

function drawHealthBar(ctx,x,y,hp,maxHp,width,color){
  const ratio=Math.max(0,Math.min(1,hp/Math.max(1,maxHp)));
  rect(ctx,x-width/2,y,width,5,'#111416e8');
  rect(ctx,x-width/2+1,y+1,(width-2)*ratio,3,color);
  ctx.strokeStyle='#e9e1cd77';ctx.lineWidth=.6;ctx.strokeRect(x-width/2,y,width,5);
}

function drawCandy(ctx){
  ctx.save();ctx.rotate(-.32);ctx.lineJoin='round';
  ctx.fillStyle='#402b2a';ctx.strokeStyle='#251d1b';ctx.lineWidth=1.5;
  ctx.beginPath();ctx.moveTo(-5,-3);ctx.lineTo(-10,-7);ctx.lineTo(-9,-1);ctx.lineTo(-11,4);ctx.lineTo(-4,3);
  ctx.quadraticCurveTo(0,6,5,3);ctx.lineTo(11,5);ctx.lineTo(9,0);ctx.lineTo(10,-6);ctx.lineTo(4,-3);
  ctx.quadraticCurveTo(0,-6,-5,-3);ctx.closePath();ctx.fill();ctx.stroke();
  rounded(ctx,-6,-4,12,8,3,'#ed6684');
  rect(ctx,-4,-3,2,6,'#ffd79a');rect(ctx,1,-3,2,6,'#ffd79a');
  rect(ctx,-4,-3,8,1,'#fff1c8');ctx.restore();
}

function drawFocusCandy(ctx){
  ctx.save();ctx.shadowColor='#61e4cf';ctx.shadowBlur=12;
  ctx.fillStyle='#48bbaa';ctx.beginPath();ctx.moveTo(0,-10);ctx.lineTo(8,-4);ctx.lineTo(7,5);ctx.lineTo(0,10);ctx.lineTo(-7,5);ctx.lineTo(-8,-4);ctx.closePath();ctx.fill();
  ctx.shadowBlur=0;ctx.fillStyle='#e2fff6';ctx.beginPath();ctx.moveTo(0,-6);ctx.lineTo(2,-2);ctx.lineTo(6,0);ctx.lineTo(2,2);ctx.lineTo(0,6);ctx.lineTo(-2,2);ctx.lineTo(-6,0);ctx.lineTo(-2,-2);ctx.closePath();ctx.fill();
  ctx.restore();
}

function drawMedkit(ctx){
  rounded(ctx,-10,-7,20,15,3,'#292923');rounded(ctx,-8,-6,16,12,2,'#eee7d0');
  rounded(ctx,-4,-8,8,3,1,'#aaa28d');rect(ctx,-1,-4,2,8,'#c94f4b');rect(ctx,-4,-1,8,2,'#c94f4b');
  rect(ctx,-7,5,14,1,'#c8bfa8');
}

function drawKnife(ctx){
  ctx.save();ctx.rotate(-.72);ctx.lineCap='round';
  rounded(ctx,-2,0,5,10,2,'#493027');rect(ctx,-1,2,1,5,'#b7824f');
  ctx.fillStyle='#252a2b';ctx.beginPath();ctx.moveTo(-2,1);ctx.lineTo(-3,-6);ctx.lineTo(0,-12);ctx.lineTo(3,-6);ctx.lineTo(3,1);ctx.closePath();ctx.fill();
  ctx.fillStyle='#cbd0c8';ctx.beginPath();ctx.moveTo(0,-11);ctx.lineTo(2,-6);ctx.lineTo(2,0);ctx.lineTo(-1,0);ctx.lineTo(-1,-6);ctx.closePath();ctx.fill();
  ctx.strokeStyle='#f2e5c8';ctx.lineWidth=.8;ctx.beginPath();ctx.moveTo(0,-9);ctx.lineTo(0,-2);ctx.stroke();ctx.restore();
}

function drawPistol(ctx){
  ctx.save();ctx.rotate(-.25);ctx.lineJoin='round';
  rounded(ctx,-9,-4,17,7,2,'#24292a');rounded(ctx,-8,-3,14,4,1,'#58605d');
  rect(ctx,3,-5,7,3,'#202526');rect(ctx,7,-4,2,1,'#aeb5af');
  ctx.fillStyle='#272a28';ctx.beginPath();ctx.moveTo(-5,1);ctx.lineTo(2,1);ctx.lineTo(0,9);ctx.lineTo(-4,9);ctx.closePath();ctx.fill();
  rect(ctx,-4,2,3,5,'#74503a');rect(ctx,-7,-5,3,2,'#aeb5af');ctx.restore();
}

function drawShotgun(ctx){
  ctx.save();ctx.rotate(-.42);ctx.lineCap='round';
  rect(ctx,-12,-2,20,4,'#333735');rect(ctx,-10,-1,17,1,'#9da398');
  rect(ctx,6,-3,7,2,'#252a29');rect(ctx,6,1,7,2,'#252a29');
  ctx.fillStyle='#282a27';ctx.beginPath();ctx.moveTo(-11,-2);ctx.lineTo(-6,-2);ctx.lineTo(-8,5);ctx.lineTo(-12,5);ctx.closePath();ctx.fill();
  rect(ctx,-11,2,3,2,'#875c3c');rect(ctx,-4,2,7,2,'#6e4932');ctx.restore();
}

function drawBazooka(ctx){
  ctx.save();ctx.rotate(-.38);rounded(ctx,-14,-5,27,10,2,'#39453a');rect(ctx,-10,-4,17,2,'#9aa374');
  rect(ctx,9,-7,6,14,'#252a28');rect(ctx,-7,5,4,7,'#74503a');ctx.restore();
}
function drawGrenade(ctx){
  ctx.fillStyle='#586347';ctx.beginPath();ctx.arc(0,1,7,0,Math.PI*2);ctx.fill();
  rounded(ctx,-3,-9,6,4,1,'#a99b72');rect(ctx,-2,-5,4,2,'#353a2c');
  ctx.strokeStyle='#c8bb8e';ctx.lineWidth=1;ctx.beginPath();ctx.moveTo(2,-7);ctx.lineTo(6,-10);ctx.stroke();
}
function drawMachinegun(ctx){
  ctx.save();ctx.rotate(-.36);rounded(ctx,-13,-4,24,8,2,'#252a2b');rect(ctx,-8,-3,19,2,'#78857d');
  rect(ctx,8,-3,9,2,'#171c1d');rect(ctx,11,-1,5,2,'#171c1d');rect(ctx,-8,3,4,7,'#70503a');
  rect(ctx,-4,3,12,2,'#414a45');ctx.restore();
}
function drawFlamethrower(ctx){
  ctx.save();ctx.rotate(-.35);rounded(ctx,-15,-5,28,10,2,'#343a31');
  rounded(ctx,-10,-3,17,6,1,'#9a673b');rect(ctx,7,-2,12,4,'#222828');
  rect(ctx,10,-4,8,2,'#d08342');rect(ctx,-8,5,5,8,'#594332');
  ctx.strokeStyle='#c5ac77';ctx.lineWidth=1;ctx.beginPath();ctx.moveTo(-11,-3);ctx.lineTo(-11,4);ctx.lineTo(3,4);ctx.stroke();ctx.restore();
}
function drawLaserGun(ctx){
  ctx.save();ctx.rotate(-.28);rounded(ctx,-14,-5,27,10,2,'#26383e');
  rect(ctx,-10,-3,18,2,'#67d9e9');rect(ctx,9,-3,9,6,'#14272e');
  rect(ctx,-6,5,5,7,'#46555a');rect(ctx,-11,-7,8,2,'#9aefff');ctx.restore();
}

function drawAmmo(ctx,weaponIndex){
  if(weaponIndex===8){
    rounded(ctx,-8,-8,16,16,3,'#344137');rect(ctx,-4,-5,8,10,'#b56a3b');
    rect(ctx,-3,-10,6,3,'#c7b37d');rect(ctx,1,-6,2,12,'#eed696');return;
  }
  if(weaponIndex===7){
    for(let i=0;i<3;i++){const x=-8+i*8;rounded(ctx,x,-6,6,12,2,'#23454c');rect(ctx,x+1,-4,4,8,'#55d5e6');rect(ctx,x+2,-3,2,6,'#d7ffff')}
    return;
  }
  if(weaponIndex===4){
    for(let i=0;i<2;i++){const x=-5+i*10;rounded(ctx,x,-7,7,14,2,'#42503e');rect(ctx,x+2,-7,3,4,'#d9b36b');rect(ctx,x+2,5,3,2,'#a35d42')}
    return;
  }
  if(weaponIndex===5){for(let i=0;i<3;i++){ctx.save();ctx.translate(-7+i*7,0);drawGrenade(ctx);ctx.restore()}return}
  if(weaponIndex===6){for(let i=0;i<6;i++){ctx.fillStyle=i%2?'#cfae63':'#827044';ctx.fillRect(-9+i*3,-3,2,7)}return}
  if(weaponIndex===3){
    for(let i=0;i<3;i++){
      const x=-7+i*6;
      rounded(ctx,x,-5,5,11,2,'#a54636');rect(ctx,x,-5,5,2,'#ded0ae');
      rect(ctx,x+1,3,3,1,'#d0a85e');rect(ctx,x+1,-2,3,4,'#73362f');
    }
    return;
  }
  for(let i=0;i<4;i++){
    const x=-7+i*4;
    rounded(ctx,x,-4,3,9,1,'#b78d4d');
    ctx.fillStyle='#e4d5ad';ctx.beginPath();ctx.moveTo(x,-4);ctx.lineTo(x+1.5,-7);ctx.lineTo(x+3,-4);ctx.fill();
    rect(ctx,x,3,3,1,'#77603b');
  }
}

function drawDrop(ctx,d){
  ctx.save();ctx.translate(d.x,d.y+Math.sin(d.bob)*4);
  ctx.fillStyle='#0b0d0dcc';ctx.beginPath();ctx.ellipse(0,8,10,4,0,0,Math.PI*2);ctx.fill();
  ctx.fillStyle='#f4d48b22';ctx.beginPath();ctx.arc(0,0,14,0,Math.PI*2);ctx.fill();
  if(d.type==='focusCandy')drawFocusCandy(ctx);
  else if(d.type==='candy')drawCandy(ctx);
  else if(d.type==='medkit')drawMedkit(ctx);
  else if(d.type==='vest')drawVest(ctx);
  else if(d.type==='knife')drawKnife(ctx);
  else if(d.type==='pistol')drawPistol(ctx);
  else if(d.type==='shotgun')drawShotgun(ctx);
  else if(d.type==='bazooka')drawBazooka(ctx);
  else if(d.type==='grenade')drawGrenade(ctx);
  else if(d.type==='machinegun')drawMachinegun(ctx);
  else if(d.type==='flamethrower')drawFlamethrower(ctx);
  else if(d.type==='laser')drawLaserGun(ctx);
  else if(d.type==='ammo')drawAmmo(ctx,d.weaponIndex);
  ctx.restore();
}

function drawVest(ctx){
  ctx.save();ctx.lineJoin='round';ctx.lineCap='round';
  ctx.fillStyle='#52665c';ctx.strokeStyle='#d4bd7b';ctx.lineWidth=1.5;
  ctx.beginPath();ctx.moveTo(-7,-9);ctx.lineTo(-2,-7);ctx.lineTo(0,-9);ctx.lineTo(2,-7);ctx.lineTo(7,-9);ctx.lineTo(9,-3);ctx.lineTo(6,0);ctx.lineTo(5,8);ctx.lineTo(-5,8);ctx.lineTo(-6,0);ctx.lineTo(-9,-3);ctx.closePath();ctx.fill();ctx.stroke();
  ctx.strokeStyle='#d4bd7b';ctx.beginPath();ctx.moveTo(0,-7);ctx.lineTo(0,7);ctx.moveTo(-6,-1);ctx.lineTo(6,-1);ctx.stroke();ctx.restore();
}

function drawPerson(ctx,x,y,kind,faceX,faceY,time,vehicleType=null,hp=1,maxHp=1,rankLabel='',uniform='#384c5d',weaponIndex=null){
  const vehicle=Boolean(vehicleType);
  ctx.save();ctx.translate(x,y);
  ctx.fillStyle='#090b0d99';ctx.beginPath();ctx.ellipse(0,8,vehicle?22:11,6,0,0,Math.PI*2);ctx.fill();
  if(vehicleType==='ufo'){
    ctx.shadowColor='#66d6e8';ctx.shadowBlur=16;ctx.fillStyle='#718b91';ctx.beginPath();ctx.ellipse(0,1,31,12,-.06,0,Math.PI*2);ctx.fill();
    ctx.shadowBlur=0;ctx.fillStyle='#c4d9d6';ctx.beginPath();ctx.ellipse(0,-4,15,10,0,Math.PI,Math.PI*2);ctx.fill();
    ctx.fillStyle='#344a50';ctx.beginPath();ctx.ellipse(0,2,31,7,0,0,Math.PI*2);ctx.fill();
    for(let i=-2;i<=2;i++){ctx.fillStyle=(Math.floor(time/120)+i)%2?'#f2ce79':'#86e9e0';ctx.beginPath();ctx.arc(i*10,5,2.2,0,Math.PI*2);ctx.fill()}
  }else if(vehicleType==='specter'){
    ctx.globalAlpha=.64;ctx.shadowColor='#a882ed';ctx.shadowBlur=14;ctx.fillStyle='#9d8bc1';
    ctx.beginPath();ctx.moveTo(0,-21);ctx.bezierCurveTo(15,-20,17,-3,13,8);ctx.lineTo(18,17);ctx.lineTo(8,13);ctx.lineTo(1,21);ctx.lineTo(-5,13);ctx.lineTo(-16,18);ctx.lineTo(-11,7);ctx.bezierCurveTo(-17,-9,-12,-20,0,-21);ctx.fill();
    ctx.shadowBlur=0;ctx.fillStyle='#f0eaff';ctx.beginPath();ctx.ellipse(-5,-5,2.2,3.2,0,0,Math.PI*2);ctx.ellipse(5,-5,2.2,3.2,0,0,Math.PI*2);ctx.fill();
  }else if(vehicleType==='helicopter'){
    ctx.fillStyle='#22292d';ctx.beginPath();ctx.ellipse(0,0,27,12,-.2,0,Math.PI*2);ctx.fill();
    rounded(ctx,-4,-9,16,18,6,'#64716d');ctx.fillStyle='#9cb2ab';ctx.beginPath();ctx.ellipse(5,-3,9,6,-.2,0,Math.PI*2);ctx.fill();
    rect(ctx,-22,-2,17,4,'#454d4a');rect(ctx,-27,-6,5,12,'#313a39');
    rect(ctx,-17,10,3,7,'#515a57');rect(ctx,14,8,9,3,'#4c5552');
    const rotor=Math.sin(time/55)*4;rect(ctx,-2,-21,4,18,'#737d79');rect(ctx,-31,-22+rotor,62,3,'#89928b');
    rect(ctx,15,12,15,3,'#89928b');rect(ctx,26,8,3,11,'#89928b');
  }else if(vehicleType==='exosuit'){
    rounded(ctx,-18,-20,36,39,8,'#263033');rounded(ctx,-13,-16,26,29,5,'#556057');
    rounded(ctx,-13,-27,26,17,6,'#353d3b');rounded(ctx,-9,-24,18,8,4,'#9d7046');
    rect(ctx,-21,-15,9,17,'#414a43');rect(ctx,12,-15,9,17,'#414a43');
    rect(ctx,-14,16,10,9,'#333a35');rect(ctx,4,16,10,9,'#333a35');
    rounded(ctx,-11,-8,22,15,3,'#7b5134');rect(ctx,-3,-7,6,11,'#d49a50');
    ctx.save();ctx.translate(13,3);drawFlamethrower(ctx);ctx.restore();
  }else if(vehicleType==='mech'){
    rounded(ctx,-34,-36,68,72,12,'#252c31');rounded(ctx,-28,-30,56,60,9,'#4a5557');
    rounded(ctx,-21,-27,42,23,7,'#343d40');ctx.fillStyle='#f06d57';ctx.beginPath();ctx.arc(0,-16,8,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#ffc879';ctx.beginPath();ctx.arc(0,-16,3,0,Math.PI*2);ctx.fill();
    rounded(ctx,-40,-22,12,30,4,'#343e40');rounded(ctx,28,-22,12,30,4,'#343e40');
    rect(ctx,-31,18,18,18,'#313a3d');rect(ctx,13,18,18,18,'#313a3d');
    rect(ctx,-25,30,11,6,'#dd744f');rect(ctx,14,30,11,6,'#dd744f');
    rect(ctx,-11,-3,22,8,'#687471');rect(ctx,-4,4,8,12,'#384246');
  }else if(vehicleType==='tank'){
    rounded(ctx,-29,-19,58,38,4,'#222820');rect(ctx,-25,-15,50,5,'#6d7052');rect(ctx,-25,10,50,5,'#6d7052');
    rounded(ctx,-20,-14,40,28,5,'#747652');ctx.fillStyle='#85815a';ctx.beginPath();ctx.arc(0,0,10,0,Math.PI*2);ctx.fill();
    rect(ctx,3,-3,24,6,'#777958');rect(ctx,-3,-5,6,10,'#948b60');
  }else if(vehicleType==='van'){
    rounded(ctx,-29,-18,58,36,5,'#222b34');rounded(ctx,-24,-13,48,26,3,'#d5d1c2');
    rect(ctx,-17,-10,33,16,'#364952');rect(ctx,-2,-10,3,16,'#889396');
    rect(ctx,-25,-10,5,6,'#e0c16d');rect(ctx,20,-10,5,6,'#e0c16d');rect(ctx,-24,12,6,4,'#c54e48');rect(ctx,18,12,6,4,'#c54e48');
  }else if(vehicleType==='patrol'){
    rounded(ctx,-25,-15,50,30,6,'#252c30');rounded(ctx,-21,-12,42,24,4,'#d5d1c2');
    rect(ctx,-12,-9,24,16,'#3b4d53');rect(ctx,-3,-9,6,16,'#718188');
    rect(ctx,-23,-9,4,6,'#d4a954');rect(ctx,19,-9,4,6,'#d4a954');
    rect(ctx,-7,-14,7,3,'#db514b');rect(ctx,1,-14,7,3,'#4c81a4');
    rect(ctx,-22,10,5,4,'#ce6254');rect(ctx,17,10,5,4,'#ce6254');
  }else if(kind==='kid'){
    ctx.fillStyle='#575953';ctx.beginPath();ctx.ellipse(0,2,8,10,0,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#bd8250';ctx.beginPath();ctx.arc(0,-7,7,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#2f2b29';ctx.beginPath();ctx.arc(0,-8,7,Math.PI,Math.PI*2);ctx.fill();
    ctx.fillStyle='#edbc71';ctx.fillRect(-3,-8,2,2);ctx.fillRect(2,-8,2,2);
    ctx.fillStyle='#d58d48';ctx.beginPath();ctx.moveTo(-6,-12);ctx.lineTo(-9,-18);ctx.lineTo(-2,-13);ctx.moveTo(4,-13);ctx.lineTo(9,-18);ctx.lineTo(7,-11);ctx.fill();
  }else if(kind==='player'){
    ctx.fillStyle='#6d7c79';ctx.beginPath();ctx.ellipse(0,2,9,11,0,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#d7d0bd';ctx.beginPath();ctx.arc(0,-8,6,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#273038';ctx.beginPath();ctx.moveTo(-7,-10);ctx.lineTo(-4,-17);ctx.lineTo(7,-14);ctx.lineTo(8,-8);ctx.closePath();ctx.fill();
    ctx.fillStyle='#e7b65f';ctx.fillRect(Math.sign(faceX)*3,-9,2,2);
  }else{
    ctx.fillStyle=uniform;ctx.beginPath();ctx.ellipse(0,2,9,11,0,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#cabfa9';ctx.beginPath();ctx.arc(0,-8,6,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#1e2830';ctx.fillRect(-7,-10,14,4);ctx.fillStyle='#b86b59';ctx.fillRect(-2,-8,4,2);
    ctx.fillStyle='#dbbd75';ctx.fillRect(-5,1,3,2);ctx.fillRect(2,1,3,2);
  }
  if(kind==='cop'&&!vehicle&&weaponIndex){
    ctx.save();ctx.translate(4,2);ctx.rotate(-.2);
    const length=weaponIndex===2?10:weaponIndex===3?15:weaponIndex===6?20:13;
    rounded(ctx,-2,-2,length,4,1,weaponIndex===6?'#333b3c':'#252a2b');rect(ctx,length-2,-1,5,2,'#aeb8ae');
    if(weaponIndex===6){rect(ctx,3,2,5,5,'#59655e');rect(ctx,8,-3,3,2,'#818c83')}
    ctx.restore();
  }
  const barY=vehicleType==='mech'?-44:vehicleType==='helicopter'?-30:vehicleType==='ufo'?-24:vehicleType==='tank'?-27:vehicleType?-23:-24;
  if(kind!=='specter')drawHealthBar(ctx,0,barY,hp,maxHp,vehicleType==='mech'?62:vehicleType==='helicopter'?48:vehicleType==='ufo'?48:vehicleType==='tank'?48:vehicle?40:29,kind==='player'?'#70c6a3':kind==='kid'?'#efb967':kind==='alien'?'#72dbe0':'#d46b60');
  ctx.restore();
}

function drawFlameCloud(ctx,flame){
  const age=flame.continuous?flame.age:flame.maxLife-flame.life,progress=Math.min(1,age/flame.growthDuration),range=Math.max(1,flame.range*progress),halfWidth=range*.48,fade=flame.continuous?1:Math.min(1,flame.life/.08);
  ctx.save();ctx.translate(flame.x,flame.y);ctx.rotate(flame.angle);ctx.globalAlpha=fade*.76;ctx.shadowColor='#ff5a1f';ctx.shadowBlur=14;
  const gradient=ctx.createLinearGradient(0,0,range,0);gradient.addColorStop(0,'#fff5a8');gradient.addColorStop(.18,'#ffb52d');gradient.addColorStop(.7,'#ff5a1dcc');gradient.addColorStop(1,'#e33b1088');
  const capRadius=Math.min(halfWidth,range*.48),capX=range-capRadius;
  ctx.fillStyle=gradient;ctx.beginPath();ctx.moveTo(0,0);ctx.bezierCurveTo(range*.2,-halfWidth*.22,range*.68,-halfWidth*.72,capX,-halfWidth);
  ctx.quadraticCurveTo(range,-halfWidth,range,0);ctx.quadraticCurveTo(range,halfWidth,capX,halfWidth);
  ctx.bezierCurveTo(range*.68,halfWidth*.72,range*.2,halfWidth*.22,0,0);ctx.closePath();ctx.fill();
  ctx.globalAlpha=fade*.62;ctx.shadowBlur=5;ctx.strokeStyle='#fff0a0';ctx.lineWidth=Math.max(1,range*.035);ctx.lineCap='round';ctx.beginPath();ctx.moveTo(2,0);ctx.quadraticCurveTo(range*.28,-halfWidth*.04,range*.52,0);ctx.stroke();
  ctx.restore();
}
function drawProjectile(ctx,b){
  const angle=Math.atan2(b.vy,b.vx),enemy=b.owner==='cop';
  ctx.save();ctx.translate(b.x,b.y);ctx.rotate(angle);
  if(b.projectileType==='ufoWave'){
    ctx.globalAlpha=.9;ctx.shadowColor='#71e8ee';ctx.shadowBlur=16;
    ctx.strokeStyle='#77e8ec';ctx.lineWidth=6;ctx.beginPath();ctx.arc(0,0,b.radius,0,Math.PI*2);ctx.stroke();
    ctx.globalAlpha=.82;ctx.strokeStyle='#e3ffff';ctx.lineWidth=2;ctx.beginPath();ctx.arc(0,0,Math.max(0,b.radius-8),0,Math.PI*2);ctx.stroke();
  }else if(b.projectileType==='laser'){
    const beamColor=enemy?'#ff7184':'#72eaff';
    if(b.beamLength!==undefined){
      const length=b.beamLength*(b.beamProgress??1),fade=b.continuous?1:b.remainingTime<.14?Math.max(0,b.remainingTime/.14):1;
      ctx.globalAlpha=fade;ctx.shadowColor=beamColor;ctx.shadowBlur=16;ctx.strokeStyle=beamColor;ctx.lineWidth=7;ctx.beginPath();ctx.moveTo(0,0);ctx.lineTo(length,0);ctx.stroke();
      ctx.shadowBlur=5;ctx.strokeStyle='#fff0cd';ctx.lineWidth=1.5;ctx.beginPath();ctx.moveTo(0,0);ctx.lineTo(length,0);ctx.stroke();
    }else{
      ctx.shadowColor=beamColor;ctx.shadowBlur=14;ctx.strokeStyle=beamColor;ctx.lineWidth=5;ctx.beginPath();ctx.moveTo(-78,0);ctx.lineTo(5,0);ctx.stroke();
      ctx.strokeStyle='#fff0cd';ctx.lineWidth=1.5;ctx.beginPath();ctx.moveTo(-78,0);ctx.lineTo(5,0);ctx.stroke();
    }
  }else if(b.projectileType==='rocket'||b.projectileType==='enemyRocket'){
    ctx.shadowColor=enemy?'#ff654e':'#f0bc62';ctx.shadowBlur=9;ctx.strokeStyle=enemy?'#f2785d':'#f2ca75';ctx.lineWidth=4;ctx.beginPath();ctx.moveTo(-19,0);ctx.lineTo(3,0);ctx.stroke();
    ctx.fillStyle=enemy?'#ffd08b':'#f4ead0';ctx.beginPath();ctx.moveTo(8,0);ctx.lineTo(-2,-4);ctx.lineTo(-2,4);ctx.closePath();ctx.fill();
  }else if(b.projectileType==='grenade'){
    ctx.fillStyle='#99a76a';ctx.beginPath();ctx.arc(0,0,5,0,Math.PI*2);ctx.fill();
    ctx.strokeStyle='#e3ce8c';ctx.lineWidth=1;ctx.beginPath();ctx.arc(0,0,8,0,Math.PI*2);ctx.stroke();
  }else if(b.projectileType==='pellet'||b.projectileType==='enemyPellet'){
    ctx.fillStyle=enemy?'#ff9a73':'#ffe1a1';ctx.beginPath();ctx.arc(0,0,2.7,0,Math.PI*2);ctx.fill();
  }else if(b.projectileType==='enemyMachine'||b.projectileType==='machine'){
    const color=enemy?'#dcf0d8':'#ffe7a2';ctx.shadowColor=color;ctx.shadowBlur=8;ctx.strokeStyle=color;ctx.lineWidth=3;ctx.beginPath();ctx.moveTo(-13,0);ctx.lineTo(4,0);ctx.stroke();
  }else if(b.projectileType==='pistolBullet'){
    ctx.fillStyle='#f2a76e';ctx.beginPath();ctx.ellipse(0,0,5,2.3,0,0,Math.PI*2);ctx.fill();
  }else{
    ctx.fillStyle=enemy?'#ff725f':'#f5d58a';ctx.beginPath();ctx.arc(0,0,4,0,Math.PI*2);ctx.fill();
    ctx.fillStyle=enemy?'#ffd0aa':'#fff5d8';ctx.beginPath();ctx.arc(1,-1,1.5,0,Math.PI*2);ctx.fill();
  }
  ctx.restore();
}

export function render(ctx,width,height,s,world,time,realTime=time){
  const p=s.player,camera={x:p.x,y:p.y};ctx.clearRect(0,0,width,height);drawCity(ctx,width,height,s,world,camera,time);
  ctx.save();ctx.translate(width/2-camera.x,height/2-camera.y);
  for(const d of s.drops)drawDrop(ctx,d);
  for(const e of s.enemies)if(e.hide<=0){
    if(e.kind==='kid'&&e.emerging>0)ctx.globalAlpha=.62+.38*(1-e.emerging/.55);
    if(e.kind==='specter'&&e.emerging>0){
      const progress=1-e.emerging/.9;ctx.save();ctx.globalAlpha=.45*(1-progress);ctx.strokeStyle='#b99df0';ctx.lineWidth=2;ctx.beginPath();ctx.ellipse(e.x,e.y+8,12+progress*18,5+progress*4,0,0,Math.PI*2);ctx.stroke();ctx.restore();
      ctx.globalAlpha=.12+.48*progress;
    }
    drawPerson(ctx,e.x,e.y,e.kind,0,0,time,e.vehicleType,e.hp,e.maxHp,e.rankLabel,e.uniform,e.weaponIndex);
    ctx.globalAlpha=1;
  }
  for(const e of s.enemies)if(e.windup>0){
    const pulse=.35+.35*(.5+.5*Math.sin(time/45));ctx.save();ctx.globalAlpha=pulse;
    if(e.vehicleType==='ufo'){
      const x=e.x,y=e.y;
      ctx.strokeStyle='#86edf0';ctx.lineWidth=3;ctx.setLineDash([7,6]);ctx.beginPath();ctx.arc(x,y,42+Math.sin(time/45)*5,0,Math.PI*2);ctx.stroke();ctx.setLineDash([]);
      ctx.beginPath();ctx.moveTo(x-8,y);ctx.lineTo(x+8,y);ctx.moveTo(x,y-8);ctx.lineTo(x,y+8);ctx.stroke();
    }else if(e.vehicleType==='mech'){
      ctx.shadowColor='#ff526d';ctx.shadowBlur=12;ctx.strokeStyle='#ff566e';ctx.lineWidth=4;ctx.setLineDash([12,8]);ctx.beginPath();ctx.moveTo(e.x,e.y);ctx.lineTo(e.targetX,e.targetY);ctx.stroke();ctx.setLineDash([]);
      ctx.strokeStyle='#ffe4c5';ctx.lineWidth=1;ctx.beginPath();ctx.moveTo(e.x,e.y);ctx.lineTo(e.targetX,e.targetY);ctx.stroke();
    }else{
      ctx.strokeStyle='#ff7e6d';ctx.lineWidth=3;ctx.beginPath();ctx.arc(e.targetX,e.targetY,20+Math.sin(time/50)*4,0,Math.PI*2);ctx.stroke();
      ctx.beginPath();ctx.moveTo(e.targetX-8,e.targetY);ctx.lineTo(e.targetX+8,e.targetY);ctx.moveTo(e.targetX,e.targetY-8);ctx.lineTo(e.targetX,e.targetY+8);ctx.stroke();
    }
    ctx.restore();
  }
  for(const flame of s.flames)drawFlameCloud(ctx,flame);
  for(const b of s.shots)drawProjectile(ctx,b);
  for(const q of s.particles){ctx.globalAlpha=Math.min(1,q.life*3);ctx.fillStyle=q.color;ctx.fillRect(q.x,q.y,3,3)}ctx.globalAlpha=1;
  if(Math.floor(realTime/150)%8<5||s.player.invuln===0){
    drawPerson(ctx,p.x,p.y,'player',p.fx,p.fy,realTime,null,p.hp,p.maxHp);
    if(p.dash>0){ctx.globalAlpha=.24;drawPerson(ctx,p.x-p.fx*23,p.y-p.fy*23,'player',p.fx,p.fy,realTime,null,p.hp,p.maxHp);ctx.globalAlpha=1}
  }
  if(p.attackAnim>0){
    const aimAngle=Math.atan2(p.fy,p.fx),progress=1-p.attackAnim/Math.max(.01,p.attackDuration||.16);
    ctx.save();ctx.globalAlpha=Math.min(1,p.attackAnim/.08);
    if(p.attackWeapon===1){
      const swingAngle=aimAngle-.95+progress*1.9;
      ctx.strokeStyle='#df8e57aa';ctx.lineWidth=4;ctx.beginPath();ctx.arc(p.x,p.y,38,aimAngle-.98,aimAngle+.98);ctx.stroke();
      ctx.translate(p.x,p.y);ctx.rotate(swingAngle);ctx.shadowColor='#f6ead0';ctx.shadowBlur=9;
      ctx.strokeStyle='#e9e5d4';ctx.lineWidth=5;ctx.lineCap='round';ctx.beginPath();ctx.moveTo(12,0);ctx.lineTo(45,0);ctx.stroke();
      ctx.strokeStyle='#fff4d8';ctx.lineWidth=1.5;ctx.beginPath();ctx.moveTo(14,-1);ctx.lineTo(44,-1);ctx.stroke();
      ctx.fillStyle='#785239';ctx.fillRect(7,-3,9,6);
    }else if(p.attackWeapon===0){
      ctx.fillStyle='#f2ca80';ctx.beginPath();ctx.arc(p.x+p.fx*27,p.y+p.fy*27,5+progress*3,0,Math.PI*2);ctx.fill();
      ctx.strokeStyle='#e6c58c66';ctx.lineWidth=2;ctx.beginPath();ctx.arc(p.x+p.fx*22,p.y+p.fy*22,15,aimAngle-.42,aimAngle+.42);ctx.stroke();
    }
    ctx.restore();
  }
  ctx.restore();
}
