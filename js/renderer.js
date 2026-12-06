import {MAP} from './world.js';

function rect(ctx,x,y,w,h,color){ctx.fillStyle=color;ctx.fillRect(x,y,w,h)}
function rounded(ctx,x,y,w,h,r,color){ctx.fillStyle=color;ctx.beginPath();ctx.roundRect(x,y,w,h,r);ctx.fill()}
function loadArt(path){const image=new Image();image.src=new URL(path,import.meta.url).href;return image}
const ART={
  paving:loadArt('../assets/sprites/night-paving-tile.png'),
  hero:loadArt('../assets/sprites/hero-walk-sheet.png'),
  actors:loadArt('../assets/sprites/npc-walk-atlas.png'),
  monsters:loadArt('../assets/sprites/monster-walk-atlas.png'),
  roofs:loadArt('../assets/sprites/rooftop-atlas.png'),
  vehicles:loadArt('../assets/sprites/vehicles-atlas.png'),
  fire:loadArt('../assets/sprites/flamethrower-fire-atlas.png'),
  car:loadArt('../assets/sprites/civilian-car.png'),
  props:loadArt('../assets/sprites/city-props-atlas.png'),
  pickups:loadArt('../assets/sprites/pickup-atlas.png')
};
function drawAtlas(ctx,image,index,columns,rows,x,y,width,height,rotation=0){
  if(!image.complete||!image.naturalWidth)return false;
  const cellWidth=image.naturalWidth/columns,cellHeight=image.naturalHeight/rows;
  ctx.save();ctx.translate(x,y);if(rotation)ctx.rotate(rotation);
  const smoothing=ctx.imageSmoothingEnabled;ctx.imageSmoothingEnabled=false;
  ctx.drawImage(image,(index%columns)*cellWidth,Math.floor(index/columns)*cellHeight,cellWidth,cellHeight,-width/2,-height/2,width,height);
  ctx.imageSmoothingEnabled=smoothing;ctx.restore();return true;
}
function rayEndAtMapEdge(x,y,targetX,targetY){
  const dx=targetX-x,dy=targetY-y,length=Math.hypot(dx,dy)||1,ux=dx/length,uy=dy/length;
  const horizontal=ux>0?(MAP.width-x)/ux:ux<0?-x/ux:Infinity;
  const vertical=uy>0?(MAP.height-y)/uy:uy<0?-y/uy:Infinity;
  const distance=Math.max(0,Math.min(horizontal,vertical));
  return{x:x+ux*distance,y:y+uy*distance};
}
function drawPaving(ctx,left,right,top,bottom){
  const image=ART.paving;if(!image.complete||!image.naturalWidth)return;
  const tile=256,startX=Math.floor(left/tile)*tile,startY=Math.floor(top/tile)*tile;
  for(let x=startX;x<right;x+=tile)for(let y=startY;y<bottom;y+=tile){
    if(x>=0&&y>=0&&x<MAP.width&&y<MAP.height)ctx.drawImage(image,x,y,tile,tile);
  }
}
function drawCity(ctx,w,h,s,world,camera,time){
  ctx.save();ctx.translate(Math.round(w/2-camera.x),Math.round(h/2-camera.y));
  const left=camera.x-w/2-200,right=camera.x+w/2+200,top=camera.y-h/2-200,bottom=camera.y+h/2+200;
  const step=MAP.block;
  rect(ctx,0,0,MAP.width,MAP.height,'#171a2a');drawPaving(ctx,left,right,top,bottom);
  for(let x=Math.floor(left/step)*step;x<right;x+=step){
    rect(ctx,x,0,MAP.street,MAP.height,'#171d2bce');
    rect(ctx,x+MAP.street,0,3,MAP.height,'#8b74645c');rect(ctx,x+MAP.street+5,0,2,MAP.height,'#1117229c');
    for(let y=Math.floor(top/54)*54;y<bottom;y+=54)rect(ctx,x+64,y,3,21,'#c1a97555');
  }
  for(let y=Math.floor(top/step)*step;y<bottom;y+=step){
    rect(ctx,0,y,MAP.width,MAP.street,'#171d2bce');
    rect(ctx,0,y+MAP.street,MAP.width,3,'#8b74645c');rect(ctx,0,y+MAP.street+5,MAP.width,2,'#1117229c');
    for(let x=Math.floor(left/54)*54;x<right;x+=54)rect(ctx,x,y+64,21,3,'#c1a97555');
  }
  // Quiet olive blocks and sparse crossings keep streets legible under combat.
  for(let x=Math.floor(left/step)*step;x<right;x+=step)for(let y=Math.floor(top/step)*step;y<bottom;y+=step){
    rect(ctx,x+MAP.street+9,y+MAP.street+10,step-MAP.street-20,step-MAP.street-20,'#62604a13');
    if(((x+y)/step)%3===0){for(let i=0;i<5;i++)rect(ctx,x+MAP.street+17+i*12,y+MAP.street-17,7,12,'#d4c39b40')}
  }
  for(const b of world.buildings){
    if(b.x<left-180||b.x>right+100||b.y<top-150||b.y>bottom+100)continue;
    const roof=b.kind==='shop'?3:((b.id??0)%3),width=b.w+20,height=b.h+20;
    drawAtlas(ctx,ART.roofs,roof,2,2,b.x+b.w/2,b.y+b.h/2,width,height);
    if(b.id%3===0)drawAtlas(ctx,ART.props,0,2,2,b.x+b.w/2,b.y-6,86,28);
    if(b.id%5===0)drawAtlas(ctx,ART.props,2,2,2,b.x+b.w+15,b.y+b.h-7,39,31);
  }
  for(const c of world.cars){
    if(c.x<left-70||c.x>right+70||c.y<top-70||c.y>bottom+70)continue;
    drawAtlas(ctx,ART.car,0,1,1,c.x,c.y,108,62,c.angle+Math.PI/2);
  }
  for(const t of world.trees){
    if(t.x<left-60||t.x>right+60||t.y<top-60||t.y>bottom+60)continue;
    drawAtlas(ctx,ART.props,3,2,2,t.x,t.y-2,t.r*2.8,t.r*2.5);
  }
  // Warm light stays close to each lamp; the paving and combat stay visible.
  for(let x=Math.floor(left/step)*step+MAP.street;x<right;x+=step)for(let y=Math.floor(top/step)*step+MAP.street;y<bottom;y+=step){
    const light=ctx.createRadialGradient(x+18,y+20,3,x+18,y+20,84);
    light.addColorStop(0,'#d99b5330');light.addColorStop(.42,'#c58a3c15');light.addColorStop(1,'#c58a3c00');
    ctx.fillStyle=light;ctx.beginPath();ctx.arc(x+18,y+20,84,0,Math.PI*2);ctx.fill();
    drawAtlas(ctx,ART.props,1,2,2,x+18,y+20,24,32);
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
  ctx.fillStyle='#090c15bd';ctx.beginPath();ctx.ellipse(0,8,13,4.5,0,0,Math.PI*2);ctx.fill();
  const pickupIndex={candy:0,focusCandy:1,medkit:2,vest:3,knife:4,pistol:5,shotgun:6,bazooka:8,grenade:9,machinegun:10,flamethrower:11,laser:12};
  const ammoIcons=[15,15,15,7,13,9,14,12,11];
  const icon=d.type==='ammo'?(ammoIcons[d.weaponIndex]??15):pickupIndex[d.type];
  const wide=['knife','pistol','shotgun','bazooka','machinegun','flamethrower','laser','ammo'].includes(d.type);
  if(icon!==undefined&&drawAtlas(ctx,ART.pickups,icon,4,4,0,0,wide?42:34,wide?34:34)){
    ctx.restore();return;
  }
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

function drawPerson(ctx,x,y,kind,faceX,faceY,time,vehicleType=null,hp=1,maxHp=1,rankLabel='',uniform='#384c5d',weaponIndex=null,angle=Math.PI/2,moving=true,monsterVariant=0){
  const vehicle=Boolean(vehicleType);
  ctx.save();ctx.translate(x,y);
  ctx.fillStyle='#090b0d99';ctx.beginPath();ctx.ellipse(0,8,vehicle?29:11,vehicle?8:6,0,0,Math.PI*2);ctx.fill();
  const vehicleSprite={patrol:0,van:1,tank:2,helicopter:3,exosuit:4,mech:4,ufo:5}[vehicleType];
  let spriteDrawn=false;
  if(vehicleSprite!==undefined&&vehicleType!=='specter'){
    const dimensions={patrol:[53,36],van:[62,41],tank:[59,48],helicopter:[64,55],exosuit:[48,56],mech:[67,70],ufo:[66,45]};
    const [baseW,baseH]=dimensions[vehicleType]||[52,42],spriteW=Math.round(baseW*1.3),spriteH=Math.round(baseH*1.3);
    const floatY=vehicleType==='ufo'?Math.sin(time/145)*2:vehicleType==='mech'?Math.sin(time/190):0;
    const rotation=vehicleType==='ufo'?0:angle+Math.PI/2;
    spriteDrawn=drawAtlas(ctx,ART.vehicles,vehicleSprite,2,3,0,floatY,spriteW,spriteH,rotation);
    if(spriteDrawn&&vehicleType==='helicopter'){
      ctx.save();ctx.translate(0,-2);ctx.rotate(time/42);ctx.globalAlpha=.48;ctx.strokeStyle='#c0c2ba';ctx.lineWidth=1.5;
      ctx.beginPath();ctx.moveTo(-25,0);ctx.lineTo(25,0);ctx.moveTo(0,-25);ctx.lineTo(0,25);ctx.stroke();ctx.restore();
    }
    if(spriteDrawn&&vehicleType==='ufo')for(let i=0;i<5;i++){
      ctx.fillStyle=(Math.floor(time/170)+i)%2?'#d99b53':'#d7c49b';ctx.fillRect(-19+i*9,floatY+4,3,3);
    }
  }else if(kind==='player'){
    const row=Math.abs(faceX)<.1?(faceY>=0?0:3):(faceX<0?1:2),frame=moving?Math.floor(time/110)%4:0;
    spriteDrawn=drawAtlas(ctx,ART.hero,row*4+frame,4,4,0,-2,48,48);
  }else if(kind==='kid'){
    const row=Math.abs(monsterVariant)%4,frame=moving?Math.floor(time/125)%4:0;
    spriteDrawn=drawAtlas(ctx,ART.monsters,row*4+frame,4,4,0,-2,43,47,angle-Math.PI/2);
  }else{
    const actorRow={cop:0,alien:2,specter:3}[kind];
    if(actorRow!==undefined){
      const frame=moving?Math.floor(time/125)%4:0;
      const [spriteW,spriteH]=kind==='specter'?[42,48]:kind==='alien'?[42,47]:[36,44];
      spriteDrawn=drawAtlas(ctx,ART.actors,actorRow*4+frame,4,4,0,-2,spriteW,spriteH,angle-Math.PI/2);
    }
  }
  if(spriteDrawn){
    if(kind==='cop'&&!vehicle&&weaponIndex!==null&&weaponIndex!==undefined)drawAtlas(ctx,ART.pickups,5,4,4,8,-4,14,12,angle-Math.PI/2);
    const barY=vehicleType==='mech'?-56:vehicleType==='helicopter'?-54:vehicleType==='ufo'?-49:vehicleType==='tank'?-51:vehicleType?-47:-24;
    if(kind!=='specter')drawHealthBar(ctx,0,barY,hp,maxHp,vehicleType==='mech'?72:vehicleType==='helicopter'?62:vehicleType==='ufo'?60:vehicleType==='tank'?60:vehicle?54:31,kind==='player'?'#778d73':kind==='kid'?'#c59a62':kind==='alien'?'#c47a62':'#b86b67');
    ctx.restore();return;
  }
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
    const facing=Math.atan2(faceY,faceX)+Math.PI/2;
    ctx.save();ctx.rotate(facing);
    const bob=Math.sin(time/115)*.45;
    ctx.fillStyle='#090b10b8';ctx.beginPath();ctx.ellipse(1,8,11,6,0,0,Math.PI*2);ctx.fill();
    // Compact hooded silhouette: no face detail, logo, or bright outline.
    rounded(ctx,-8,-1+bob,16,17,5,'#59615b');
    rounded(ctx,-7,-2+bob,14,16,5,'#242b2d');
    rounded(ctx,-6,1+bob,12,9,3,'#303a39');
    rect(ctx,-5,7+bob,4,4,'#202629');rect(ctx,2,7+bob,4,4,'#202629');
    ctx.fillStyle='#666a5e';ctx.beginPath();ctx.arc(0,-7+bob,8,0,Math.PI*2);ctx.fill();
    ctx.fillStyle='#1b2225';ctx.beginPath();ctx.arc(0,-7+bob,6,0,Math.PI*2);ctx.fill();
    rounded(ctx,-4,-5+bob,8,5,2,'#817c69');
    rect(ctx,-5,-6+bob,10,2,'#262d30');
    ctx.restore();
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

function drawFlameCloud(ctx,flame,time){
  const age=flame.continuous?flame.age:flame.maxLife-flame.life,progress=Math.min(1,age/flame.growthDuration),range=Math.max(1,flame.range*progress),width=Math.max(16,range*.96),fade=flame.continuous?1:Math.min(1,flame.life/.08);
  ctx.save();ctx.translate(flame.x,flame.y);ctx.rotate(flame.angle);ctx.globalAlpha=fade;
  const frame=Math.floor(time/58)%16;
  drawAtlas(ctx,ART.fire,frame,4,4,range/2,0,range,width);
  ctx.restore();
}
function drawProjectile(ctx,b){
  const angle=Math.atan2(b.vy,b.vx),enemy=b.owner==='cop';
  ctx.save();ctx.translate(b.x,b.y);ctx.rotate(angle);
  if(b.projectileType==='ufoWave'){
    ctx.globalAlpha=.9;ctx.shadowColor='#b994e8';ctx.shadowBlur=13;
    ctx.strokeStyle='#b994e8';ctx.lineWidth=5;ctx.beginPath();ctx.arc(0,0,b.radius,0,Math.PI*2);ctx.stroke();
  }else if(b.projectileType==='laser'){
    const beamColor=enemy?'#9beaff':'#e7d6ae',beamGlow=enemy?13:0;
    if(b.beamLength!==undefined){
      const length=b.beamLength*(b.beamProgress??1),fade=b.continuous?1:b.remainingTime<.14?Math.max(0,b.remainingTime/.14):1;
      ctx.globalAlpha=fade;ctx.shadowColor=beamColor;ctx.shadowBlur=beamGlow;ctx.strokeStyle=beamColor;ctx.lineWidth=enemy?6:4;ctx.beginPath();ctx.moveTo(0,0);ctx.lineTo(length,0);ctx.stroke();
      ctx.shadowBlur=enemy?4:0;ctx.strokeStyle=enemy?'#effbff':'#fff4d8';ctx.lineWidth=1.5;ctx.beginPath();ctx.moveTo(0,0);ctx.lineTo(length,0);ctx.stroke();
    }else{
      ctx.shadowColor=beamColor;ctx.shadowBlur=beamGlow;ctx.strokeStyle=beamColor;ctx.lineWidth=enemy?5:4;ctx.beginPath();ctx.moveTo(-78,0);ctx.lineTo(5,0);ctx.stroke();
      ctx.shadowBlur=enemy?4:0;ctx.strokeStyle=enemy?'#effbff':'#fff4d8';ctx.lineWidth=1.5;ctx.beginPath();ctx.moveTo(-78,0);ctx.lineTo(5,0);ctx.stroke();
    }
  }else if(b.projectileType==='rocket'||b.projectileType==='enemyRocket'){
    ctx.strokeStyle=enemy?'#c76b59':'#c59454';ctx.lineWidth=3;ctx.beginPath();ctx.moveTo(-16,0);ctx.lineTo(3,0);ctx.stroke();
    ctx.fillStyle=enemy?'#e4b28a':'#e8d8b6';ctx.beginPath();ctx.moveTo(7,0);ctx.lineTo(-2,-3);ctx.lineTo(-2,3);ctx.closePath();ctx.fill();
  }else if(b.projectileType==='grenade'){
    ctx.fillStyle='#99a76a';ctx.beginPath();ctx.arc(0,0,5,0,Math.PI*2);ctx.fill();
    ctx.strokeStyle='#e3ce8c';ctx.lineWidth=1;ctx.beginPath();ctx.arc(0,0,8,0,Math.PI*2);ctx.stroke();
  }else if(b.projectileType==='pellet'||b.projectileType==='enemyPellet'){
    ctx.fillStyle=enemy?'#ff9a73':'#ffe1a1';ctx.beginPath();ctx.arc(0,0,2.7,0,Math.PI*2);ctx.fill();
  }else if(b.projectileType==='enemyMachine'||b.projectileType==='machine'){
    ctx.strokeStyle=enemy?'#db9a78':'#e5cd91';ctx.lineWidth=3;ctx.beginPath();ctx.moveTo(-12,0);ctx.lineTo(3,0);ctx.stroke();
  }else if(b.projectileType==='pistolBullet'){
    ctx.fillStyle='#f2a76e';ctx.beginPath();ctx.ellipse(0,0,5,2.3,0,0,Math.PI*2);ctx.fill();
  }else{
    ctx.fillStyle=enemy?'#dc8a72':'#e4c888';ctx.beginPath();ctx.ellipse(0,0,4.5,2.7,0,0,Math.PI*2);ctx.fill();
  }
  ctx.restore();
}

let previousPlayerPosition=null;
export function render(ctx,width,height,s,world,time,realTime=time){
  const p=s.player,camera={x:p.x,y:p.y};ctx.clearRect(0,0,width,height);drawCity(ctx,width,height,s,world,camera,time);
  const playerMoving=Boolean(p.dash>0||previousPlayerPosition&&Math.hypot(p.x-previousPlayerPosition.x,p.y-previousPlayerPosition.y)>.35);
  previousPlayerPosition={x:p.x,y:p.y};
  const moveX=p.lastMoveX??0,moveY=p.lastMoveY??-1,moveAngle=Math.atan2(moveY,moveX);
  ctx.save();ctx.translate(width/2-camera.x,height/2-camera.y);
  for(const d of s.drops)drawDrop(ctx,d);
  for(const e of s.enemies)if(e.hide<=0){
    if(e.kind==='kid'&&e.emerging>0)ctx.globalAlpha=.62+.38*(1-e.emerging/.55);
    if(e.kind==='specter'&&e.emerging>0){
      const progress=1-e.emerging/.9;ctx.save();ctx.globalAlpha=.45*(1-progress);ctx.strokeStyle='#b99df0';ctx.lineWidth=2;ctx.beginPath();ctx.ellipse(e.x,e.y+8,12+progress*18,5+progress*4,0,0,Math.PI*2);ctx.stroke();ctx.restore();
      ctx.globalAlpha=.12+.48*progress;
    }
    const monsterVariant=e.kind==='kid'?Math.abs(Math.floor((e.homeX??e.x)/MAP.block)*3+Math.floor((e.homeY??e.y)/MAP.block)*5)%4:0;
    drawPerson(ctx,e.x,e.y,e.kind,0,0,time,e.vehicleType,e.hp,e.maxHp,e.rankLabel,e.uniform,e.weaponIndex,e.angle??Math.PI/2,e.speed>0,monsterVariant);
    ctx.globalAlpha=1;
  }
  for(const e of s.enemies)if(e.windup>0){
    const pulse=.35+.35*(.5+.5*Math.sin(time/45));ctx.save();ctx.globalAlpha=pulse;
    if(e.vehicleType==='ufo'){
      const x=e.x,y=e.y;
      ctx.strokeStyle='#86edf0';ctx.lineWidth=3;ctx.setLineDash([7,6]);ctx.beginPath();ctx.arc(x,y,42+Math.sin(time/45)*5,0,Math.PI*2);ctx.stroke();ctx.setLineDash([]);
      ctx.beginPath();ctx.moveTo(x-8,y);ctx.lineTo(x+8,y);ctx.moveTo(x,y-8);ctx.lineTo(x,y+8);ctx.stroke();
    }else if(e.vehicleType==='mech'){
      const rayEnd=rayEndAtMapEdge(e.x,e.y,e.targetX,e.targetY);
      ctx.shadowColor='#ff526d';ctx.shadowBlur=12;ctx.strokeStyle='#ff566e';ctx.lineWidth=4;ctx.setLineDash([12,8]);ctx.beginPath();ctx.moveTo(e.x,e.y);ctx.lineTo(rayEnd.x,rayEnd.y);ctx.stroke();ctx.setLineDash([]);
      ctx.strokeStyle='#ffe4c5';ctx.lineWidth=1;ctx.beginPath();ctx.moveTo(e.x,e.y);ctx.lineTo(rayEnd.x,rayEnd.y);ctx.stroke();
    }else{
      ctx.strokeStyle='#ff7e6d';ctx.lineWidth=3;ctx.beginPath();ctx.arc(e.targetX,e.targetY,20+Math.sin(time/50)*4,0,Math.PI*2);ctx.stroke();
      ctx.beginPath();ctx.moveTo(e.targetX-8,e.targetY);ctx.lineTo(e.targetX+8,e.targetY);ctx.moveTo(e.targetX,e.targetY-8);ctx.lineTo(e.targetX,e.targetY+8);ctx.stroke();
    }
    ctx.restore();
  }
  for(const flame of s.flames)drawFlameCloud(ctx,flame,time);
  for(const b of s.shots)drawProjectile(ctx,b);
  for(const q of s.particles){ctx.globalAlpha=Math.min(1,q.life*3);ctx.fillStyle=q.color;ctx.fillRect(q.x,q.y,3,3)}ctx.globalAlpha=1;
  if(Math.floor(realTime/150)%8<5||s.player.invuln===0){
    drawPerson(ctx,p.x,p.y,'player',moveX,moveY,realTime,null,p.hp,p.maxHp,'','#384c5d',null,moveAngle,playerMoving);
    if(p.dash>0){const dashX=p.dashX??moveX,dashY=p.dashY??moveY,dashAngle=Math.atan2(dashY,dashX);ctx.globalAlpha=.24;drawPerson(ctx,p.x-dashX*23,p.y-dashY*23,'player',dashX,dashY,realTime,null,p.hp,p.maxHp,'','#384c5d',null,dashAngle,playerMoving);ctx.globalAlpha=1}
  }
  if(p.attackAnim>0){
    const aimAngle=Math.atan2(p.fy,p.fx),progress=Math.max(0,Math.min(1,1-p.attackAnim/Math.max(.01,p.attackDuration||.16)));
    if(p.attackWeapon===1){
      const sweep=1-(1-progress)*(1-progress),bladeAngle=aimAngle-1.25+sweep*2.5,trail=Math.sin(Math.PI*progress);
      ctx.save();ctx.translate(p.x,p.y);ctx.globalAlpha=.38*trail;ctx.strokeStyle='#d99b53';ctx.lineWidth=4;ctx.beginPath();ctx.arc(0,0,39,bladeAngle-.45,bladeAngle+.08);ctx.stroke();
      ctx.globalAlpha=.56*trail;ctx.strokeStyle='#e7d8b7';ctx.lineWidth=1.5;ctx.beginPath();ctx.arc(0,0,42,bladeAngle-.35,bladeAngle+.02);ctx.stroke();
      ctx.globalAlpha=.98;ctx.rotate(bladeAngle);
      rounded(ctx,8,-4,15,8,2,'#493a34');ctx.fillStyle='#bd9866';ctx.fillRect(10,-2,9,4);
      ctx.fillStyle='#d4d0bf';ctx.beginPath();ctx.moveTo(21,-3);ctx.lineTo(42,-2);ctx.lineTo(49,0);ctx.lineTo(42,2);ctx.lineTo(21,3);ctx.closePath();ctx.fill();
      ctx.strokeStyle='#fff0d3';ctx.lineWidth=1;ctx.beginPath();ctx.moveTo(24,-1);ctx.lineTo(44,-1);ctx.stroke();ctx.restore();
    }else if(p.attackWeapon===0){
      const ease=value=>value*value*(3-2*value),extension=progress<.18?1-.22*ease(progress/.18):progress<.52?.78+.22*ease((progress-.18)/.34):1-ease((progress-.52)/.48);
      const reach=12+extension*19,impact=Math.max(0,1-Math.abs(progress-.48)/.17);
      ctx.save();ctx.translate(p.x,p.y);ctx.rotate(aimAngle);
      rounded(ctx,5,-5,reach,10,3,'#34383a');rounded(ctx,reach+2,-6,12,12,4,'#737665');
      ctx.fillStyle='#92917b';ctx.fillRect(reach+5,-5,5,3);ctx.fillRect(reach+5,1,5,3);
      ctx.globalAlpha=impact*.52;ctx.strokeStyle='#d8c39c';ctx.lineWidth=2;ctx.beginPath();ctx.moveTo(reach+17,-5);ctx.lineTo(reach+23,-9);ctx.moveTo(reach+18,0);ctx.lineTo(reach+27,0);ctx.moveTo(reach+17,5);ctx.lineTo(reach+23,9);ctx.stroke();ctx.restore();
    }
  }
  ctx.restore();
}
