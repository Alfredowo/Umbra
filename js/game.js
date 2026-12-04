import {MAP,WALK_BOUNDS,blocked,houseExit,randomHouseExit,randomOffscreenPoint} from './world.js';

const WEAPONS=[
  {name:'Puños',kind:'melee',cost:8,range:43,damage:1,rate:.34},
  {name:'Navaja',kind:'melee',cost:11,range:65,damage:2,rate:.38},
  {name:'Pistola',kind:'ranged',cost:17,range:340,damage:2,rate:.52,ammo:0},
  {name:'Escopeta',kind:'ranged',cost:24,range:170,damage:4,rate:.8,ammo:0}
];
const POLICE_RANKS=[
  {id:'officer',label:'Policía',minScore:0,hp:3,speed:42,points:250,uniform:'#384c5d',fireRate:1.6,shotSpeed:235,shotDamage:1,contactDamage:1,weight:1},
  {id:'sergeant',label:'Sargento',minScore:250,hp:4,speed:48,points:450,uniform:'#384452',fireRate:1.35,shotSpeed:260,shotDamage:1,contactDamage:1,weight:1.2},
  {id:'soldier',label:'Soldado',minScore:700,hp:6,speed:53,points:800,uniform:'#4c5140',fireRate:1.15,shotSpeed:285,shotDamage:1,contactDamage:1,weight:1.4},
  {id:'patrol',label:'Patrulla',minScore:1200,hp:8,speed:62,points:1300,vehicleType:'patrol',fireRate:1.3,shotSpeed:285,shotDamage:1,contactDamage:1,weight:1.6},
  {id:'van',label:'Camioneta',minScore:2000,hp:11,speed:48,points:2200,vehicleType:'van',fireRate:1.15,shotSpeed:310,shotDamage:2,contactDamage:1,weight:1.8},
  {id:'tank',label:'Tanque',minScore:3200,hp:18,speed:34,points:4200,vehicleType:'tank',fireRate:1.8,shotSpeed:360,shotDamage:2,contactDamage:2,weight:2}
];
const CHILD_SPAWN_CUTOFF=4;
const CANDY_BOOST_DURATION=14;
const PLAYER_COLLISION_RADIUS=13,PLAYER_EDGE_RADIUS_X=9,PLAYER_EDGE_RADIUS_Y=13;
const clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
const distance=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
function segmentDistance(px,py,x1,y1,x2,y2){
  const dx=x2-x1,dy=y2-y1,len=dx*dx+dy*dy;
  const t=len?clamp(((px-x1)*dx+(py-y1)*dy)/len,0,1):0;
  return Math.hypot(px-(x1+dx*t),py-(y1+dy*t));
}

function choosePoliceRank(score){
  const available=POLICE_RANKS.filter(rank=>score>=rank.minScore);
  const weightTotal=available.reduce((total,rank)=>total+rank.weight,0);
  let roll=Math.random()*weightTotal;
  for(const rank of available){roll-=rank.weight;if(roll<=0)return rank}
  return available[available.length-1];
}
function makeEnemy(player,world,score=0,viewport){
  const p=randomOffscreenPoint(world,player,viewport);
  const rank=choosePoliceRank(score);
  return {kind:'cop',x:p.x,y:p.y,rankId:rank.id,rankLabel:rank.label,points:rank.points,
    uniform:rank.uniform,hp:rank.hp,maxHp:rank.hp,speed:rank.speed,vehicleType:rank.vehicleType||null,
    fireRate:rank.fireRate,shotSpeed:rank.shotSpeed,shotDamage:rank.shotDamage,contactDamage:rank.contactDamage,
    angle:Math.random()*Math.PI*2,cool:.4+Math.random(),hide:0};
}
function makeKid(player,world,minDistance=150,maxDistance=720,house=null){
  const exit=house?houseExit(house):randomHouseExit(world,player,minDistance,maxDistance);
  return {kind:'kid',x:exit.x,y:exit.y,homeX:exit.homeX,homeY:exit.homeY,hp:1,maxHp:1,
    speed:34,angle:Math.random()*Math.PI*2,cool:.4+Math.random(),homeTimer:36+Math.random()*20,
    goingHome:false,emerging:.55,hide:0};
}

export function createGame(world){
  const state={world,active:false,paused:false,over:false,elapsed:0,kills:0,alerted:false,alertTimer:0,policeSpawned:0,
    enemies:[],drops:[],shots:[],particles:[],events:[],toast:'',toastTime:0,boost:0,viewport:{width:1280,height:720},
    player:{x:MAP.width/2,y:MAP.height/2,hp:5,maxHp:5,energy:100,candy:0,score:0,weapon:0,owned:[true,false,false,false],
      ammo:[0,0,0,0],heals:0,fx:0,fy:-1,lastMoveX:0,lastMoveY:-1,dashX:0,dashY:-1,attackWait:0,attackAnim:0,dash:0,invuln:0,regenDelay:0}};
  for(let i=0;i<6;i++)state.enemies.push(makeKid(state.player,world,90,420));
  return state;
}

function tell(s,message){s.toast=message;s.toastTime=1.8}
function spend(s,cost){
  const paid=cost*(s.boost>0?.38:1);
  if(s.player.energy<paid){tell(s,'ENERGÍA INSUFICIENTE');return false}
  s.player.energy-=paid;s.player.regenDelay=.55;return true}
function awakenPolice(s){
  if(s.alerted)return;
  s.alerted=true;s.alertTimer=3.5;
  spawnPolice(s);
  s.events.push('alert');tell(s,'LA POLICÍA HA SIDO ALERTADA');
}
function spawnPolice(s){
  s.enemies.push(makeEnemy(s.player,s.world,s.player.score,s.viewport));
  s.policeSpawned++;
}
function drop(s,type,x,y){s.drops.push({type,x,y,bob:Math.random()*6,life:30})}
function dropAmmo(s,x,y){
  const owned=[2,3].filter(index=>s.player.owned[index]);
  const weaponIndex=owned.length?owned[Math.floor(Math.random()*owned.length)]:(Math.random()<.75?2:3);
  const amount=weaponIndex===2?8:5;
  s.drops.push({type:'ammo',weaponIndex,amount,x,y,bob:Math.random()*6,life:30});
}
function hitEnemy(s,e,damage){
  e.hp-=damage;s.events.push('attack');
  for(let i=0;i<5;i++)s.particles.push({x:e.x,y:e.y,vx:(Math.random()-.5)*90,vy:(Math.random()-.5)*90,life:.35,color:e.kind==='cop'?'#df7567':'#efa958'});
  if(s.alerted===false)awakenPolice(s);
  if(e.hp>0)return;
  const reward=e.kind==='kid'?100:e.points;
  s.player.score+=reward;s.kills++;
  if(e.kind==='kid'){
    if(Math.random()<.8)drop(s,'candy',e.x,e.y);
    if(Math.random()<.14)drop(s,'knife',e.x+12,e.y);
    tell(s,'+ '+reward+' PUNTOS');
  }else{
    if(Math.random()<.34)drop(s,Math.random()<.76?'pistol':'shotgun',e.x,e.y);
    if(Math.random()<.38)dropAmmo(s,e.x-12,e.y+8);
    if(Math.random()<.28)drop(s,'medkit',e.x+12,e.y);
    tell(s,'+ '+reward+' · '+e.rankLabel.toUpperCase());
  }
  const i=s.enemies.indexOf(e);if(i!==-1)s.enemies.splice(i,1);
}

function meleeStrike(s,weapon){
  const p=s.player;
  const targets=s.enemies.slice().filter(e=>{const dx=e.x-p.x,dy=e.y-p.y,d=Math.hypot(dx,dy)||1;
    return d<weapon.range&&((dx*p.fx+dy*p.fy)/d)>-.05}).sort((a,b)=>distance(p,a)-distance(p,b));
  if(targets.length)hitEnemy(s,targets[0],weapon.damage);
}
function attack(s){
  const p=s.player,w=WEAPONS[p.weapon];if(p.attackWait>0)return;
  const rate=w.rate*(s.boost>0?.62:1);
  if(w.kind==='ranged'){
    if(p.ammo[p.weapon]<=0){
      const fists=WEAPONS[0];if(!spend(s,fists.cost))return;
      p.attackWait=fists.rate*(s.boost>0?.62:1);p.attackAnim=.16;s.events.push('attack');tell(s,'SIN MUNICIÓN · GOLPE');
      meleeStrike(s,fists);return;
    }
    p.attackWait=rate;p.attackAnim=.16;p.ammo[p.weapon]--;s.events.push('attack');
    s.shots.push({x:p.x+p.fx*22,y:p.y+p.fy*22,vx:p.fx*500,vy:p.fy*500,owner:'player',damage:w.damage});
    return;
  }
  if(!spend(s,w.cost))return;
  p.attackWait=rate;p.attackAnim=.16;s.events.push('attack');
  meleeStrike(s,w);
}

function dash(s){
  if(!spend(s,23))return;
  const p=s.player;p.dash=.19;p.dashX=p.lastMoveX;p.dashY=p.lastMoveY;
  s.events.push('dash');
}
function useCandy(s){
  const p=s.player;if(s.boost>0){tell(s,'INSTINTO YA ACTIVO');return}
  if(!p.candy){tell(s,'NO LLEVAS DULCES');return}
  p.candy--;p.energy=clamp(p.energy+55,0,100);p.regenDelay=.2;s.boost=CANDY_BOOST_DURATION;s.events.push('sweet');
  tell(s,'INSTINTO ACTIVADO · ENERGÍA POTENCIADA');
}
function cycleWeapon(s,direction=1){
  const p=s.player,usable=[];
  for(let i=0;i<WEAPONS.length;i++)if(p.owned[i])usable.push(i);
  const current=usable.indexOf(p.weapon),step=Math.sign(direction);
  if(step)p.weapon=usable[(current+step+usable.length)%usable.length];
  tell(s,WEAPONS[p.weapon].name.toUpperCase());
}
function selectWeapon(s,index){
  if(!Number.isInteger(index)||!s.player.owned[index])return;
  s.player.weapon=index;tell(s,WEAPONS[index].name.toUpperCase());
}
function hurtPlayer(s,damage=1){
  const p=s.player;if(p.invuln>0||p.dash>0)return;
  p.hp=Math.max(0,p.hp-damage);p.invuln=1.1;s.events.push('hit');tell(s,'¡TE HAN LOCALIZADO!');
  if(p.hp<=0){s.over=true;s.active=false}
}
function healPlayer(s,amount){
  const p=s.player,healed=Math.min(amount,p.maxHp-p.hp);
  if(healed<=0)return false;
  p.hp+=healed;s.events.push('heal');tell(s,'BOTIQUÍN · +'+healed+' VIDA');return true;
}
function useHealing(s){
  const p=s.player;
  if(p.heals<=0){tell(s,'NO TIENES CURACIONES');return}
  if(p.hp>=p.maxHp){tell(s,'YA TIENES TODA LA VIDA');return}
  p.heals--;healPlayer(s,2);
}

function movePlayer(s,dx,dy,dt){
  const p=s.player;
  if(p.dash>0){dx=p.dashX;dy=p.dashY}
  else {
    const len=Math.hypot(dx,dy);if(!len)return;
    dx/=len;dy/=len;p.lastMoveX=dx;p.lastMoveY=dy;
  }
  const speed=(p.dash>0?690:184)*(s.boost>0?1.32:1);
  const nx=clamp(p.x+dx*speed*dt,PLAYER_EDGE_RADIUS_X,WALK_BOUNDS.width-PLAYER_EDGE_RADIUS_X);
  const ny=clamp(p.y+dy*speed*dt,PLAYER_EDGE_RADIUS_Y,WALK_BOUNDS.height-PLAYER_EDGE_RADIUS_Y);
  const extendsPastRightEdge=nx>MAP.width-PLAYER_EDGE_RADIUS_X;
  const extendsPastBottomEdge=ny>MAP.height-PLAYER_EDGE_RADIUS_Y;
  if(!(extendsPastRightEdge&&p.y>MAP.height-PLAYER_EDGE_RADIUS_Y)&&
    !blocked(nx,p.y,PLAYER_COLLISION_RADIUS,s.world,PLAYER_EDGE_RADIUS_X,PLAYER_EDGE_RADIUS_Y,WALK_BOUNDS.width,WALK_BOUNDS.height))p.x=nx;
  if(!(p.x>MAP.width-PLAYER_EDGE_RADIUS_X&&extendsPastBottomEdge)&&
    !blocked(p.x,ny,PLAYER_COLLISION_RADIUS,s.world,PLAYER_EDGE_RADIUS_X,PLAYER_EDGE_RADIUS_Y,WALK_BOUNDS.width,WALK_BOUNDS.height))p.y=ny;
}
function moveActor(s,actor,dx,dy,speed,dt,radius){
  const length=Math.hypot(dx,dy);if(!length)return;
  dx/=length;dy/=length;
  const options=[[dx,dy],[1,0],[0,1],[-1,0],[0,-1],[.707,.707],[-.707,.707],[-.707,-.707],[.707,-.707]];
  options.sort((a,b)=>(b[0]*dx+b[1]*dy)-(a[0]*dx+a[1]*dy));
  for(const [ox,oy] of options){
    const d=Math.hypot(ox,oy)||1,nx=actor.x+ox/d*speed*dt,ny=actor.y+oy/d*speed*dt;
    if(!blocked(nx,ny,radius,s.world)){actor.x=nx;actor.y=ny;return}
  }
}

export function stepGame(s,input,dt){
  if(!s.active||s.paused||s.over)return;
  const p=s.player;s.events.length=0;s.elapsed+=dt;
  p.attackWait=Math.max(0,p.attackWait-dt);p.attackAnim=Math.max(0,p.attackAnim-dt);p.dash=Math.max(0,p.dash-dt);p.invuln=Math.max(0,p.invuln-dt);
  p.regenDelay=Math.max(0,p.regenDelay-dt);if(p.regenDelay===0)p.energy=clamp(p.energy+dt*12,0,100);
  s.boost=Math.max(0,s.boost-dt);s.toastTime=Math.max(0,s.toastTime-dt);
  const aimLength=Math.hypot(input.aimX||0,input.aimY||0);
  if(aimLength){p.fx=input.aimX/aimLength;p.fy=input.aimY/aimLength}
  movePlayer(s,input.dx,input.dy,dt);
  if(input.attack)attack(s);if(input.dash)dash(s);if(input.candy)useCandy(s);
  if(input.swap)cycleWeapon(s,input.swap);if(input.weapon!==undefined)selectWeapon(s,input.weapon);
  if(input.heal)useHealing(s);

  if(s.policeSpawned<CHILD_SPAWN_CUTOFF&&s.enemies.filter(e=>e.kind==='kid').length<Math.max(2,7-Math.floor(s.kills/3))&&Math.random()<dt*.65)
    s.enemies.push(makeKid(p,s.world));
  if(s.alerted){
    s.alertTimer-=dt;
    if(s.alertTimer<=0){s.alertTimer=Math.max(4.5,8-p.score/500);spawnPolice(s)}
  }

  for(const e of [...s.enemies]){
    const d=distance(e,p)||1,dx=(p.x-e.x)/d,dy=(p.y-e.y)/d;e.cool-=dt;
    if(e.kind==='kid'){
      e.emerging=Math.max(0,e.emerging-dt);
      e.homeTimer-=dt;
      if(e.homeTimer<=0)e.goingHome=true;
      if(e.goingHome){
        const hx=e.homeX-e.x,hy=e.homeY-e.y,homeDistance=Math.hypot(hx,hy);
        if(homeDistance<16){s.enemies.splice(s.enemies.indexOf(e),1);continue}
        moveActor(s,e,hx,hy,e.speed*1.35,dt,9);
      }else if(s.alerted){
        moveActor(s,e,-dx,-dy,e.speed,dt,9);
      }else{
        e.angle+=(Math.random()-.5)*dt;
        moveActor(s,e,Math.cos(e.angle),Math.sin(e.angle),e.speed*.25,dt,9);
      }
    }else{
      if(d>36){const r=e.vehicleType==='tank'?27:e.vehicleType?21:12;moveActor(s,e,dx,dy,e.speed,dt,r)}
      if(d<52&&e.cool<=0){hurtPlayer(s,e.contactDamage);e.cool=.85}
      if(d>=52&&d<430&&e.cool<=0){s.shots.push({x:e.x,y:e.y,vx:dx*e.shotSpeed,vy:dy*e.shotSpeed,owner:'cop',damage:e.shotDamage});e.cool=e.fireRate+Math.random()*.35}
    }
  }

  for(let i=s.shots.length-1;i>=0;i--){
    const b=s.shots[i],oldX=b.x,oldY=b.y;b.x+=b.vx*dt;b.y+=b.vy*dt;
    if(b.x<0||b.y<0||b.x>WALK_BOUNDS.width||b.y>WALK_BOUNDS.height){s.shots.splice(i,1);continue}
    if(b.owner==='player'){
      const e=s.enemies.find(q=>distance(q,b)<20);
      if(e){hitEnemy(s,e,b.damage);s.shots.splice(i,1)}
    }else if(segmentDistance(p.x,p.y,oldX,oldY,b.x,b.y)<22){hurtPlayer(s,b.damage);s.shots.splice(i,1)}
  }
  for(let i=s.drops.length-1;i>=0;i--){
    const d=s.drops[i];d.life-=dt;d.bob+=dt*3;
    if(d.life<=0){s.drops.splice(i,1);continue}
    if(distance(d,p)<27){
      if(d.type==='candy'){p.candy++;s.events.push('pickup');tell(s,'DULCE GUARDADO')}
      else if(d.type==='medkit'){p.heals++;s.events.push('pickup');tell(s,'CURACIÓN GUARDADA · +2 CORAZONES')}
      else if(d.type==='ammo'){p.ammo[d.weaponIndex]+=d.amount;s.events.push('pickup');tell(s,'MUNICIÓN +'+d.amount+' · '+WEAPONS[d.weaponIndex].name.toUpperCase())}
      else{const index=d.type==='knife'?1:d.type==='pistol'?2:3;p.owned[index]=true;
        p.ammo[index]+=(index===2?8:5);p.weapon=index;s.events.push('pickup');tell(s,WEAPONS[index].name.toUpperCase()+' · '+p.ammo[index]+' CARGAS')}
      s.drops.splice(i,1);
    }
  }
  for(let i=s.particles.length-1;i>=0;i--){const q=s.particles[i];q.x+=q.vx*dt;q.y+=q.vy*dt;q.life-=dt;if(q.life<=0)s.particles.splice(i,1)}
}

export function startGame(s){
  const w=s.world;
  s.active=true;s.paused=false;s.over=false;s.elapsed=0;s.kills=0;s.alerted=false;s.alertTimer=0;s.policeSpawned=0;
  s.enemies.length=0;s.drops.length=0;s.shots.length=0;s.particles.length=0;s.boost=0;
  s.player={x:MAP.width/2,y:MAP.height/2,hp:5,maxHp:5,energy:100,candy:0,heals:0,score:0,weapon:0,owned:[true,false,false,false],
    ammo:[0,0,0,0],fx:0,fy:-1,lastMoveX:0,lastMoveY:-1,dashX:0,dashY:-1,attackWait:0,attackAnim:0,dash:0,invuln:0,regenDelay:0};
  const halfW=s.viewport.width/2+40,halfH=s.viewport.height/2+40;
  const visible=w.houses.filter(house=>{
    const exit=houseExit(house);
    return Math.abs(exit.x-s.player.x)<=halfW&&Math.abs(exit.y-s.player.y)<=halfH&&!blocked(exit.x,exit.y,10,w);
  });
  const blocks=new Map();
  for(const house of visible){const key=house.blockX+':'+house.blockY;if(!blocks.has(key))blocks.set(key,[]);blocks.get(key).push(house)}
  for(const houses of blocks.values())for(let i=0;i<3;i++){
    const house=houses[i%houses.length];s.enemies.push(makeKid(s.player,w,0,0,house));
  }
  if(s.enemies.length===0)for(let i=0;i<8;i++)s.enemies.push(makeKid(s.player,w,70,420));
}
export {WEAPONS,CANDY_BOOST_DURATION};
