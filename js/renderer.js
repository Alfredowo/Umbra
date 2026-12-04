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

function drawPerson(ctx,x,y,kind,faceX,faceY,time,vehicleType=null,hp=1,maxHp=1,rankLabel='',uniform='#384c5d'){
  const vehicle=Boolean(vehicleType);
  ctx.save();ctx.translate(x,y);
  ctx.fillStyle='#090b0d99';ctx.beginPath();ctx.ellipse(0,8,vehicle?22:11,6,0,0,Math.PI*2);ctx.fill();
  if(vehicleType==='tank'){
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
  const barY=vehicleType==='tank'?-27:vehicleType?-23:-24;
  drawHealthBar(ctx,0,barY,hp,maxHp,vehicleType==='tank'?48:vehicle?40:29,kind==='player'?'#70c6a3':kind==='kid'?'#efb967':'#d46b60');
  if(rankLabel){ctx.font='8px monospace';ctx.textAlign='center';ctx.lineWidth=2;ctx.strokeStyle='#111416dd';ctx.strokeText(rankLabel.toUpperCase(),0,barY-3);ctx.fillStyle='#f0e4ce';ctx.fillText(rankLabel.toUpperCase(),0,barY-3)}
  ctx.restore();
}

export function render(ctx,width,height,s,world,time){
  const p=s.player,camera={x:p.x,y:p.y};ctx.clearRect(0,0,width,height);drawCity(ctx,width,height,s,world,camera,time);
  ctx.save();ctx.translate(width/2-camera.x,height/2-camera.y);
  for(const d of s.drops){
    const y=d.y+Math.sin(d.bob)*4;
    ctx.fillStyle=d.type==='candy'?'#f0c96b':d.type==='medkit'?'#ece5cf':d.type==='ammo'?'#e4ba68':'#d5d8cc';ctx.beginPath();ctx.arc(d.x,y,8,0,Math.PI*2);ctx.fill();
    ctx.fillStyle=d.type==='medkit'?'#c7504b':d.type==='ammo'?'#40382d':'#47362c';ctx.font='10px monospace';ctx.textAlign='center';ctx.fillText(d.type==='candy'?'✦':d.type==='knife'?'╱':d.type==='pistol'?'▰':d.type==='medkit'?'✚':d.type==='ammo'?'▥':'▦',d.x,y+4);
  }
  for(const e of s.enemies)if(e.hide<=0){
    if(e.kind==='kid'&&e.emerging>0)ctx.globalAlpha=.62+.38*(1-e.emerging/.55);
    drawPerson(ctx,e.x,e.y,e.kind,0,0,time,e.vehicleType,e.hp,e.maxHp,e.rankLabel,e.uniform);
    ctx.globalAlpha=1;
  }
  for(const b of s.shots){ctx.fillStyle=b.owner==='cop'?'#ef7865':'#f5d58a';ctx.beginPath();ctx.arc(b.x,b.y,4,0,Math.PI*2);ctx.fill()}
  for(const q of s.particles){ctx.globalAlpha=Math.min(1,q.life*3);ctx.fillStyle=q.color;ctx.fillRect(q.x,q.y,3,3)}ctx.globalAlpha=1;
  if(Math.floor(time/150)%8<5||s.player.invuln===0){
    drawPerson(ctx,p.x,p.y,'player',p.fx,p.fy,time,null,p.hp,p.maxHp);
    if(p.dash>0){ctx.globalAlpha=.24;drawPerson(ctx,p.x-p.fx*23,p.y-p.fy*23,'player',p.fx,p.fy,time,null,p.hp,p.maxHp);ctx.globalAlpha=1}
  }
  ctx.strokeStyle='#e6c58cbb';ctx.lineWidth=2;ctx.beginPath();ctx.moveTo(p.x+p.fx*9,p.y+p.fy*9);ctx.lineTo(p.x+p.fx*19,p.y+p.fy*19);ctx.stroke();
  if(p.attackAnim>0){
    ctx.save();ctx.globalAlpha=Math.min(1,p.attackAnim/.08);ctx.strokeStyle='#e6c58caa';ctx.lineWidth=3;
    ctx.translate(p.x,p.y);ctx.rotate(Math.atan2(p.fy,p.fx));ctx.beginPath();ctx.arc(22,0,20,-1.1,1.1);ctx.stroke();ctx.restore();
  }
  ctx.restore();
}
