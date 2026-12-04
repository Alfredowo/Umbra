import {MAP,WALK_BOUNDS,blocked,houseExit,randomHouseExit,randomOffscreenPoint} from './world.js';

const WEAPONS=[
  {name:'Puños',kind:'melee',cost:8,range:43,damage:1,rate:.34},
  {name:'Navaja',kind:'melee',cost:11,range:65,damage:2,rate:.38},
  {name:'Pistola',kind:'ranged',cost:17,range:340,damage:2,rate:.52,ammo:0},
  {name:'Escopeta',kind:'ranged',range:195,damage:1,rate:.9,ammo:0,projectileSpeed:500,pellets:5,spread:.24},
  {name:'Bazuca',kind:'ranged',range:520,damage:9,rate:1.05,ammo:0,projectileSpeed:420,explosionRadius:58},
  {name:'Granadas',kind:'throwable',range:300,damage:8,rate:.75,ammo:0,projectileSpeed:360,explosionRadius:88,fuse:.8},
  {name:'Ametralladora',kind:'ranged',range:420,damage:1,rate:.105,ammo:0,projectileSpeed:610}
];
const POLICE_RANKS=[
  {id:'officer',label:'Policía',minScore:0,hp:3,speed:58,points:250,weaponIndex:2,uniform:'#384c5d',fireRate:1.45,shotSpeed:255,shotDamage:1,contactDamage:1,weight:1},
  {id:'sergeant',label:'Sargento',minScore:250,hp:4,speed:66,points:450,weaponIndex:2,uniform:'#384452',fireRate:1.25,shotSpeed:275,shotDamage:1,contactDamage:1,weight:1.2},
  {id:'soldier',label:'Soldado',minScore:700,hp:6,speed:74,points:800,weaponIndex:3,uniform:'#4c5140',fireRate:1.05,shotSpeed:300,shotDamage:1,contactDamage:1,weight:1.4},
  {id:'patrol',label:'Patrulla',minScore:1200,hp:8,speed:92,points:1300,weaponIndex:3,vehicleType:'patrol',fireRate:1.2,shotSpeed:300,shotDamage:1,contactDamage:1,weight:1.6},
  {id:'van',label:'Camioneta',minScore:2000,hp:11,speed:108,points:2200,weaponIndex:6,vehicleType:'van',fireRate:.32,shotSpeed:370,shotDamage:1,contactDamage:1,weight:1.8},
  {id:'tank',label:'Tanque',minScore:3200,hp:18,speed:82,points:4200,weaponIndex:4,vehicleType:'tank',fireRate:1.65,shotSpeed:370,shotDamage:2,contactDamage:2,weight:2},
  {id:'helicopter',label:'Helicóptero',minScore:4500,hp:16,speed:96,points:7000,weaponIndex:6,vehicleType:'helicopter',airborne:true,fireRate:.24,shotSpeed:410,shotDamage:1,contactDamage:1,weight:1.1},
  {id:'mech',label:'Robot',minScore:9000,hp:34,speed:62,points:14000,weaponIndex:null,vehicleType:'mech',fireRate:2.1,shotSpeed:780,shotDamage:2,contactDamage:2,weight:.8}
];
const CANDY_BOOST_DURATION=14;
const PLAYER_COLLISION_RADIUS=13,PLAYER_EDGE_RADIUS_X=9,PLAYER_EDGE_RADIUS_Y=13;
const clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
const distance=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
const actorGroup=e=>e.airborne?'air':'ground';
const actorRadius=e=>e.airborne?30:e.kind==='kid'?12:e.vehicleType==='tank'?32:e.vehicleType==='mech'?38:e.vehicleType?28:15;
const actorsCrowded=(a,b)=>actorGroup(a)===actorGroup(b)&&distance(a,b)<actorRadius(a)+actorRadius(b);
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
function makeEnemy(player,world,score=0,viewport,rankOverride=null){
  const p=randomOffscreenPoint(world,player,viewport);
  const rank=rankOverride||choosePoliceRank(score);
  return {kind:'cop',x:p.x,y:p.y,rankId:rank.id,rankLabel:rank.label,points:rank.points,
    tier:POLICE_RANKS.indexOf(rank),weaponIndex:rank.weaponIndex,uniform:rank.uniform,hp:rank.hp,maxHp:rank.hp,speed:rank.speed,vehicleType:rank.vehicleType||null,airborne:Boolean(rank.airborne),
    fireRate:rank.fireRate,shotSpeed:rank.shotSpeed,shotDamage:rank.shotDamage,contactDamage:rank.contactDamage,
    angle:Math.random()*Math.PI*2,cool:.4+Math.random(),windup:0,hide:0};
}
function makeKid(player,world,minDistance=150,maxDistance=720,house=null){
  const exit=house?houseExit(house):randomHouseExit(world,player,minDistance,maxDistance);
  return {kind:'kid',x:exit.x,y:exit.y,homeX:exit.homeX,homeY:exit.homeY,hp:1,maxHp:1,
    speed:34,angle:Math.random()*Math.PI*2,cool:.4+Math.random(),homeTimer:36+Math.random()*20,
    goingHome:false,emerging:.55,hide:0};
}

export function createGame(world){
  const state={world,active:false,paused:false,over:false,elapsed:0,kills:0,alerted:false,alertTimer:0,policeSpawned:0,helicoptersSpawned:0,mechsSpawned:0,stallTime:0,stallWarning:false,interceptTimer:0,
    enemies:[],drops:[],shots:[],particles:[],events:[],toast:'',toastTime:0,boost:0,viewport:{width:1280,height:720},
    player:{x:MAP.width/2,y:MAP.height/2,hp:5,maxHp:5,energy:100,candy:0,score:0,weapon:0,owned:[true,false,false,false,false,false,false],
      ammo:[0,0,0,0,0,0,0],heals:0,fx:0,fy:-1,lastMoveX:0,lastMoveY:-1,dashX:0,dashY:-1,attackWait:0,attackAnim:0,attackDuration:.16,attackWeapon:0,dash:0,invuln:0,regenDelay:0}};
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
function spawnPolice(s,close=false){
  const activeLimit=6+Math.floor(Math.sqrt((s.elapsed+s.player.score/220+s.stallTime*2)/30));
  if(s.enemies.filter(e=>e.kind==='cop').length>=activeLimit)return false;
  const viewport=close?{width:s.viewport.width*.72,height:s.viewport.height*.72}:s.viewport;
  let rankOverride=null;
  if(s.player.score>=4500&&s.helicoptersSpawned===0)rankOverride=POLICE_RANKS.find(rank=>rank.id==='helicopter');
  else if(s.player.score>=9000&&s.mechsSpawned===0)rankOverride=POLICE_RANKS.find(rank=>rank.id==='mech');
  const enemy=makeEnemy(s.player,s.world,s.player.score,viewport,rankOverride);
  s.enemies.push(enemy);
  if(enemy.rankId==='helicopter'){s.helicoptersSpawned++;s.events.push('helicopterArrive')}
  if(enemy.rankId==='mech'){s.mechsSpawned++;s.events.push('mechArrive')}
  s.policeSpawned++;
  return true;
}
function drop(s,type,x,y,extra={}){s.drops.push({type,x,y,...extra,bob:Math.random()*6,life:30})}
function dropAmmo(s,x,y){
  const owned=[2,3,4,5,6].filter(index=>s.player.owned[index]);
  const weaponIndex=owned.length?owned[Math.floor(Math.random()*owned.length)]:(Math.random()<.5?2:3);
  const amount=[0,0,8,5,2,2,30][weaponIndex];
  drop(s,'ammo',x,y,{weaponIndex,amount});
}
function fireEnemyWeapon(s,e,dx,dy,pressure){
  const weapon=e.weaponIndex,spread=weapon===3 ? .28 : 0,count=weapon===3?5:1;
  const projectileType=weapon===4?'enemyRocket':weapon===3?'enemyPellet':weapon===6?'enemyMachine':'enemyBullet';
  s.events.push(e.airborne?'helicopterGun':weapon===2?'enemyPistol':weapon===3?'enemyShotgun':weapon===4?'enemyBazooka':'enemyMachinegun');
  for(let i=0;i<count;i++){
    const offset=count===1?0:(i/(count-1)-.5)*spread,angle=Math.atan2(dy,dx)+offset;
    s.shots.push({x:e.x,y:e.y,vx:Math.cos(angle)*e.shotSpeed*Math.sqrt(pressure),vy:Math.sin(angle)*e.shotSpeed*Math.sqrt(pressure),
      owner:'cop',damage:weapon===3?1:e.shotDamage,projectileType,explosionRadius:weapon===4?58:0,
      remainingRange:weapon===3?195:weapon===6?(e.airborne?620:420):weapon===2?340:weapon===4?520:undefined});
  }
  e.cool=(e.fireRate+Math.random()*.25)/pressure;
}
function hitEnemy(s,e,damage){
  s.stallTime=0;s.stallWarning=false;s.interceptTimer=0;
  e.hp-=damage;s.events.push('enemyHit');
  for(let i=0;i<5;i++)s.particles.push({x:e.x,y:e.y,vx:(Math.random()-.5)*90,vy:(Math.random()-.5)*90,life:.35,color:e.kind==='cop'?'#df7567':'#efa958'});
  if(s.alerted===false)awakenPolice(s);
  if(e.hp>0)return;
  const reward=e.kind==='kid'?100:e.points;
  s.player.score+=reward;s.kills++;
  s.events.push('enemyDown');
  if(e.kind==='kid'){
    if(Math.random()<.8)drop(s,'candy',e.x,e.y);
    if(Math.random()<.14)drop(s,'knife',e.x+12,e.y);
    tell(s,'+ '+reward+' PUNTOS');
  }else{
    const tier=e.tier||0;
    const weaponChance=Math.min(.52,.28+tier*.035),ammoChance=Math.min(.72,.32+tier*.055),healChance=Math.min(.48,.18+tier*.04);
    if(e.weaponIndex&&Math.random()<weaponChance){const index=e.weaponIndex;drop(s,['','','pistol','shotgun','bazooka','grenade','machinegun'][index],e.x,e.y)}
    if(Math.random()<ammoChance)dropAmmo(s,e.x-12,e.y+8);
    if(Math.random()<healChance)drop(s,'medkit',e.x+12,e.y);
    if(e.vehicleType&&e.vehicleType!=='helicopter'){
      drop(s,'candy',e.x,e.y+14);
      if(tier>=4&&Math.random()<.4)drop(s,'candy',e.x+14,e.y+14);
    }else if(Math.random()<Math.min(.65,.12+tier*.09))drop(s,'candy',e.x,e.y+14);
    tell(s,'+ '+reward+' · '+e.rankLabel.toUpperCase());
  }
  const i=s.enemies.indexOf(e);if(i!==-1)s.enemies.splice(i,1);
}

function meleeStrike(s,weapon){
  const p=s.player;
  const targets=s.enemies.slice().filter(e=>{const dx=e.x-p.x,dy=e.y-p.y,d=Math.hypot(dx,dy)||1;
    return !e.airborne&&d<weapon.range&&((dx*p.fx+dy*p.fy)/d)>-.05}).sort((a,b)=>distance(p,a)-distance(p,b));
  if(targets.length)hitEnemy(s,targets[0],weapon.damage);
}
function explode(s,x,y,radius,damage,owner='player'){
  s.events.push(owner==='player'?'playerExplosion':'enemyExplosion');
  if(owner==='player')for(const e of [...s.enemies]){
    const d=distance({x,y},e);
    if(d<=radius&&s.enemies.includes(e))hitEnemy(s,e,Math.max(1,Math.round(damage*(1-d/radius))));
  }
  else if(distance({x,y},s.player)<=radius)hurtPlayer(s,damage);
  for(let i=0;i<22;i++){const angle=Math.random()*Math.PI*2,speed=30+Math.random()*150;s.particles.push({x,y,vx:Math.cos(angle)*speed,vy:Math.sin(angle)*speed,life:.3+Math.random()*.3,color:i%2?'#f5b05d':'#e76d4f'})}
}
function attack(s){
  const p=s.player,w=WEAPONS[p.weapon];if(p.attackWait>0)return;
  const rate=w.rate*(s.boost>0?.62:1);
  if(w.kind==='ranged'||w.kind==='throwable'){
    if(p.ammo[p.weapon]<=0){
      const fists=WEAPONS[0];if(!spend(s,fists.cost))return;
      p.attackWait=fists.rate*(s.boost>0?.62:1);p.attackAnim=.16;p.attackDuration=.16;p.attackWeapon=0;s.events.push('fistAttack');tell(s,'SIN MUNICIÓN · GOLPE');
      meleeStrike(s,fists);return;
    }
    p.attackWait=rate;p.attackAnim=.16;p.attackDuration=.16;p.attackWeapon=p.weapon;p.ammo[p.weapon]--;
    s.events.push(['','','pistolShot','shotgunShot','bazookaShot','grenadeThrow','machinegunShot'][p.weapon]||'pistolShot');
    const projectileType=p.weapon===4?'rocket':p.weapon===5?'grenade':p.weapon===3?'pellet':p.weapon===6?'machine':p.weapon===2?'pistolBullet':'bullet';
    const count=w.pellets||1,spread=w.spread||0;
    for(let i=0;i<count;i++){
      const offset=count===1?0:(i/(count-1)-.5)*spread,angle=Math.atan2(p.fy,p.fx)+offset,speed=w.projectileSpeed||500;
      s.shots.push({x:p.x+Math.cos(angle)*22,y:p.y+Math.sin(angle)*22,vx:Math.cos(angle)*speed,vy:Math.sin(angle)*speed,owner:'player',damage:w.damage,
        projectileType,explosionRadius:w.explosionRadius||0,fuse:w.fuse||0,remainingRange:w.range});
    }
    return;
  }
  if(!spend(s,w.cost))return;
  const swingDuration=p.weapon===1 ? .28 : .16;
  p.attackWait=rate;p.attackAnim=swingDuration;p.attackDuration=swingDuration;p.attackWeapon=p.weapon;s.events.push(p.weapon===1?'knifeAttack':'fistAttack');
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
  s.events.push('weaponSwitch');tell(s,WEAPONS[p.weapon].name.toUpperCase());
}
function selectWeapon(s,index){
  if(!Number.isInteger(index)||!s.player.owned[index])return;
  s.player.weapon=index;s.events.push('weaponSwitch');tell(s,WEAPONS[index].name.toUpperCase());
}
function hurtPlayer(s,damage=1){
  const p=s.player;if(p.invuln>0||p.dash>0)return;
  p.hp=Math.max(0,p.hp-damage);p.invuln=1.1;s.events.push('playerHit');tell(s,'¡TE HAN LOCALIZADO!');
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
  const speed=(p.dash>0?690:243)*(s.boost>0?1.25:1);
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
  const airborne=Boolean(actor.airborne),classMatches=e=>actorGroup(e)===actorGroup(actor);
  let pushX=0,pushY=0;
  for(const other of s.enemies){
    if(other===actor||!classMatches(other))continue;
    const awayX=actor.x-other.x,awayY=actor.y-other.y,distance=Math.hypot(awayX,awayY)||.001,minDistance=actorRadius(actor)+actorRadius(other);
    if(distance<minDistance){
      const strength=(minDistance-distance)/minDistance;
      if(distance<1){const sign=s.enemies.indexOf(actor)<s.enemies.indexOf(other)?-1:1;pushX+=sign;pushY+=.35*sign}
      else{pushX+=awayX/distance*strength;pushY+=awayY/distance*strength}
    }
  }
  const options=[];
  options.push([dx,dy],[1,0],[0,1],[-1,0],[0,-1],[.707,.707],[-.707,.707],[-.707,-.707],[.707,-.707]);
  options.sort((a,b)=>(b[0]*dx+b[1]*dy)-(a[0]*dx+a[1]*dy));
  if(pushX||pushY)options.unshift([pushX,pushY]);
  for(const [ox,oy] of options){
    const d=Math.hypot(ox,oy)||1,nx=actor.x+ox/d*speed*dt,ny=actor.y+oy/d*speed*dt;
    const collidesWithActor=s.enemies.some(other=>{
      if(other===actor||!classMatches(other))return false;
      const minimum=actorRadius(actor)+actorRadius(other),oldDistance=distance(actor,other),newDistance=Math.hypot(nx-other.x,ny-other.y);
      return newDistance<minimum&&newDistance<=oldDistance;
    });
    if((airborne||actor.vehicleType==='mech'||!blocked(nx,ny,radius,s.world))&&!collidesWithActor){actor.x=nx;actor.y=ny;actor.angle=Math.atan2(dy,dx);return}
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
  const previousPlayerX=p.x,previousPlayerY=p.y;
  movePlayer(s,input.dx,input.dy,dt);
  if(Math.hypot(p.x-previousPlayerX,p.y-previousPlayerY)>.4){s.stallTime=0;s.stallWarning=false;s.interceptTimer=0}else s.stallTime+=dt;
  if(input.attack)attack(s);if(input.dash)dash(s);if(input.candy)useCandy(s);
  if(input.swap)cycleWeapon(s,input.swap);if(input.weapon!==undefined)selectWeapon(s,input.weapon);
  if(input.heal)useHealing(s);

  if(!s.alerted&&s.elapsed>=25){awakenPolice(s);tell(s,'LA POLICÍA INVESTIGA LA ZONA')}

  if(s.enemies.filter(e=>e.kind==='kid').length<Math.max(2,7-Math.floor(s.kills/3))&&Math.random()<dt*.65)
    s.enemies.push(makeKid(p,s.world));
  if(s.alerted){
    s.alertTimer-=dt;
    if(s.alertTimer<=0){
      const interval=Math.max(.75,8/(1+Math.log1p(s.elapsed/60)*.5+p.score/18000+s.stallTime/30));
      s.alertTimer=spawnPolice(s)?interval:.75;
    }
  }
  if(s.stallTime>=6&&!s.stallWarning){s.stallWarning=true;s.interceptTimer=3;s.events.push('warning');tell(s,'¡NO TE QUEDES QUIETO! VIENEN REFUERZOS')}
  if(s.alerted&&s.stallWarning){
    s.interceptTimer-=dt;
    if(s.interceptTimer<=0){
      if(spawnPolice(s,true)){s.interceptTimer=Math.max(7,20-s.stallTime*.18);tell(s,'UNIDADES CERRANDO TU POSICIÓN')}
      else s.interceptTimer=.75;
    }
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
      const pressure=1+Math.log1p(s.elapsed/55)*.55+p.score/18000+s.stallTime/45,speed=e.speed*pressure;
      if(e.airborne){
        if(d>210||s.enemies.some(other=>other!==e&&actorsCrowded(e,other)))moveActor(s,e,dx,dy,speed,dt,22);
        if(e.windup>0){
          e.windup-=dt;
          if(e.windup<=0){const tx=e.targetX-e.x,ty=e.targetY-e.y,len=Math.hypot(tx,ty)||1;fireEnemyWeapon(s,e,tx/len,ty/len,pressure)}
        }else if(d>=160&&d<620&&e.cool<=0){e.targetX=p.x;e.targetY=p.y;e.windup=.72;s.events.push('helicopterLock')}
      }else if(e.vehicleType==='mech'){
        if(d>38||s.enemies.some(other=>other!==e&&actorsCrowded(e,other)))moveActor(s,e,dx,dy,speed,dt,38);
        if(e.windup>0){
          e.windup-=dt;
          if(e.windup<=0){const tx=e.targetX-e.x,ty=e.targetY-e.y,len=Math.hypot(tx,ty)||1;s.shots.push({x:e.x,y:e.y,vx:tx/len*e.shotSpeed*Math.sqrt(pressure),vy:ty/len*e.shotSpeed*Math.sqrt(pressure),owner:'cop',damage:e.shotDamage,projectileType:'laser'});e.cool=e.fireRate/pressure;s.events.push('laserShot')}
        }else if(d>=70&&d<900&&e.cool<=0){e.targetX=p.x;e.targetY=p.y;e.windup=.9;s.events.push('laserCharge')}
        if(d<52&&e.cool<=0){hurtPlayer(s,e.contactDamage);e.cool=.85}
      }else{
        const r=e.vehicleType==='tank'?27:e.vehicleType?21:12;
        const weaponRange=e.weaponIndex===2?340:e.weaponIndex===3?195:e.weaponIndex===6?420:430;
        if(d>36||s.enemies.some(other=>other!==e&&actorsCrowded(e,other)))moveActor(s,e,dx,dy,speed,dt,r);
        if(d<52&&e.cool<=0){hurtPlayer(s,e.contactDamage);e.cool=.85}
        if(d>=52&&d<weaponRange&&e.cool<=0)fireEnemyWeapon(s,e,dx,dy,pressure);
      }
    }
  }

  for(let i=s.shots.length-1;i>=0;i--){
    const b=s.shots[i],oldX=b.x,oldY=b.y;b.x+=b.vx*dt;b.y+=b.vy*dt;
    if(b.remainingRange!==undefined){b.remainingRange-=Math.hypot(b.vx,b.vy)*dt;if(b.remainingRange<=0){if(b.projectileType==='grenade')explode(s,b.x,b.y,b.explosionRadius,b.damage);s.shots.splice(i,1);continue}}
    if(b.projectileType==='grenade'){b.fuse-=dt;if(b.fuse<=0){explode(s,b.x,b.y,b.explosionRadius,b.damage);s.shots.splice(i,1);continue}}
    if(b.x<0||b.y<0||b.x>WALK_BOUNDS.width||b.y>WALK_BOUNDS.height){s.shots.splice(i,1);continue}
    if(b.owner==='player'){
      const e=s.enemies.find(q=>distance(q,b)<20);
      if(e){if(b.explosionRadius)explode(s,b.x,b.y,b.explosionRadius,b.damage);else hitEnemy(s,e,b.damage);s.shots.splice(i,1)}
    }else if(segmentDistance(p.x,p.y,oldX,oldY,b.x,b.y)<(b.projectileType==='enemyRocket'?30:22)){
      if(b.explosionRadius)explode(s,b.x,b.y,b.explosionRadius,b.damage,'cop');else hurtPlayer(s,b.damage);
      s.shots.splice(i,1);
    }
  }
  for(let i=s.drops.length-1;i>=0;i--){
    const d=s.drops[i];d.life-=dt;d.bob+=dt*3;
    if(d.life<=0){s.drops.splice(i,1);continue}
    if(distance(d,p)<27){
      if(d.type==='candy'){p.candy++;s.events.push('candyPickup');tell(s,'DULCE GUARDADO')}
      else if(d.type==='medkit'){p.heals++;s.events.push('medkitPickup');tell(s,'CURACIÓN GUARDADA · +2 CORAZONES')}
      else if(d.type==='ammo'){p.ammo[d.weaponIndex]+=d.amount;s.events.push('ammoPickup');tell(s,'MUNICIÓN +'+d.amount+' · '+WEAPONS[d.weaponIndex].name.toUpperCase())}
      else{const index=d.type==='knife'?1:d.type==='pistol'?2:d.type==='shotgun'?3:d.type==='bazooka'?4:d.type==='grenade'?5:d.type==='machinegun'?6:3;
        const amount=[0,0,8,5,2,2,30][index];p.owned[index]=true;p.ammo[index]+=amount;s.events.push('weaponPickup');
        tell(s,'ARMA RECOGIDA: '+WEAPONS[index].name.toUpperCase()+(WEAPONS[index].kind==='melee'?'':' · '+p.ammo[index]+' CARGAS'))}
      s.drops.splice(i,1);
    }
  }
  for(let i=s.particles.length-1;i>=0;i--){const q=s.particles[i];q.x+=q.vx*dt;q.y+=q.vy*dt;q.life-=dt;if(q.life<=0)s.particles.splice(i,1)}
}

export function startGame(s){
  const w=s.world;
  s.active=true;s.paused=false;s.over=false;s.elapsed=0;s.kills=0;s.alerted=false;s.alertTimer=0;s.policeSpawned=0;s.helicoptersSpawned=0;s.mechsSpawned=0;s.stallTime=0;s.stallWarning=false;s.interceptTimer=0;
  s.enemies.length=0;s.drops.length=0;s.shots.length=0;s.particles.length=0;s.boost=0;
  s.player={x:MAP.width/2,y:MAP.height/2,hp:5,maxHp:5,energy:100,candy:0,heals:0,score:0,weapon:0,owned:[true,false,false,false,false,false,false],
    ammo:[0,0,0,0,0,0,0],fx:0,fy:-1,lastMoveX:0,lastMoveY:-1,dashX:0,dashY:-1,attackWait:0,attackAnim:0,attackDuration:.16,attackWeapon:0,dash:0,invuln:0,regenDelay:0};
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
