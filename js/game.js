import {MAP,blocked,randomStreetPoint} from './world.js';

const WEAPONS=[
  {name:'Puños',kind:'melee',cost:8,range:43,damage:1,rate:.34},
  {name:'Navaja',kind:'melee',cost:11,range:65,damage:2,rate:.38},
  {name:'Pistola',kind:'ranged',cost:17,range:340,damage:2,rate:.52,ammo:0},
  {name:'Escopeta',kind:'ranged',cost:24,range:170,damage:4,rate:.8,ammo:0}
];
const clamp=(n,a,b)=>Math.max(a,Math.min(b,n));
const distance=(a,b)=>Math.hypot(a.x-b.x,a.y-b.y);
function segmentDistance(px,py,x1,y1,x2,y2){
  const dx=x2-x1,dy=y2-y1,len=dx*dx+dy*dy;
  const t=len?clamp(((px-x1)*dx+(py-y1)*dy)/len,0,1):0;
  return Math.hypot(px-(x1+dx*t),py-(y1+dy*t));
}

function makeEnemy(kind,player,world,elapsed=0){
  const p=randomStreetPoint(player,world,310,440),vehicle=kind==='cop'&&elapsed>=120&&Math.random()<.22;
  return {kind,x:p.x,y:p.y,hp:vehicle?5:kind==='cop'?Math.min(5,2+Math.floor(elapsed/75)):1,
    speed:vehicle?66:kind==='cop'?Math.min(62,34+elapsed*.1):34,
    vehicle,angle:Math.random()*Math.PI*2,cool:.4+Math.random(),hide:0};
}

export function createGame(world){
  const state={world,active:false,paused:false,over:false,elapsed:0,kills:0,alerted:false,alertTimer:0,
    enemies:[],drops:[],shots:[],particles:[],events:[],toast:'',toastTime:0,boost:0,
    player:{x:MAP.width/2,y:MAP.height/2,hp:5,energy:100,candy:0,weapon:0,owned:[true,false,false,false],
      ammo:[0,0,0,0],fx:0,fy:-1,attackWait:0,dash:0,invuln:0,regenDelay:0}};
  for(let i=0;i<9;i++)state.enemies.push(makeEnemy('kid',state.player,world));
  return state;
}

function tell(s,message){s.toast=message;s.toastTime=1.8}
function spend(s,cost){if(s.player.energy<cost){tell(s,'ENERGÍA INSUFICIENTE');return false}
  s.player.energy-=cost;s.player.regenDelay=.55;return true}
function awakenPolice(s){
  if(s.alerted)return;
  s.alerted=true;s.alertTimer=8;
  s.enemies.push(makeEnemy('cop',s.player,s.world,s.elapsed));
  s.events.push('alert');tell(s,'LA POLICÍA HA SIDO ALERTADA');
}
function drop(s,type,x,y){s.drops.push({type,x,y,bob:Math.random()*6,life:30})}
function hitEnemy(s,e,damage){
  e.hp-=damage;s.events.push('attack');
  for(let i=0;i<5;i++)s.particles.push({x:e.x,y:e.y,vx:(Math.random()-.5)*90,vy:(Math.random()-.5)*90,life:.35,color:e.kind==='cop'?'#df7567':'#efa958'});
  if(s.alerted===false)awakenPolice(s);
  if(e.hp>0)return;
  s.kills++;
  if(e.kind==='kid'){
    if(Math.random()<.8)drop(s,'candy',e.x,e.y);
    if(Math.random()<.14)drop(s,'knife',e.x+12,e.y);
    tell(s,'FIGURA CAÍDA');
  }else{
    if(Math.random()<.52)drop(s,Math.random()<.76?'pistol':'shotgun',e.x,e.y);
    if(Math.random()<.45)drop(s,'candy',e.x+12,e.y);
    tell(s,'EQUIPO RECUPERABLE');
  }
  const i=s.enemies.indexOf(e);if(i!==-1)s.enemies.splice(i,1);
}

function attack(s){
  const p=s.player,w=WEAPONS[p.weapon];if(p.attackWait>0)return;
  if(!spend(s,w.cost))return;
  p.attackWait=w.rate;s.events.push('attack');
  if(w.kind==='ranged'){
    if(p.ammo[p.weapon]<=0){p.energy=clamp(p.energy+w.cost,0,100);tell(s,'SIN MUNICIÓN');return}
    p.ammo[p.weapon]--;
    s.shots.push({x:p.x+p.fx*22,y:p.y+p.fy*22,vx:p.fx*500,vy:p.fy*500,life:1,owner:'player',damage:w.damage});
    return;
  }
  const targets=s.enemies.slice().filter(e=>{const dx=e.x-p.x,dy=e.y-p.y,d=Math.hypot(dx,dy)||1;
    return d<w.range&&((dx*p.fx+dy*p.fy)/d)>-.05}).sort((a,b)=>distance(p,a)-distance(p,b));
  if(targets.length)hitEnemy(s,targets[0],w.damage);
}

function dash(s){
  if(!spend(s,23))return;
  const p=s.player;p.dash=.19;
  if(Math.hypot(p.fx,p.fy)<.1){p.fx=0;p.fy=-1}
  s.events.push('dash');
}
function special(s){
  if(!spend(s,25))return;
  s.events.push('special');tell(s,'GOLPE ESPECIAL');
  const radius=s.player.weapon===1?115:94;
  for(const e of [...s.enemies])if(distance(e,s.player)<radius)hitEnemy(s,e,s.player.weapon===3?3:2);
  for(let i=0;i<24;i++)s.particles.push({x:s.player.x,y:s.player.y,vx:(Math.random()-.5)*260,vy:(Math.random()-.5)*260,life:.4,color:'#e6b36b'});
}
function useCandy(s){
  const p=s.player;if(!p.candy){tell(s,'NO LLEVAS DULCES');return}
  p.candy--;p.energy=clamp(p.energy+42,0,100);p.regenDelay=.2;s.boost=10;s.events.push('sweet');
  tell(s,'DULCE: ENERGÍA Y COSTO REDUCIDO');
}
function cycleWeapon(s){
  const p=s.player,usable=[];
  for(let i=0;i<WEAPONS.length;i++)if(p.owned[i]&&(WEAPONS[i].kind==='melee'||p.ammo[i]>0))usable.push(i);
  const current=usable.indexOf(p.weapon);p.weapon=usable[(current+1)%usable.length];tell(s,WEAPONS[p.weapon].name.toUpperCase());
}
function hurtPlayer(s){
  const p=s.player;if(p.invuln>0||p.dash>0)return;
  p.hp--;p.invuln=1.1;s.events.push('hit');tell(s,'¡TE HAN LOCALIZADO!');
  if(p.hp<=0){s.over=true;s.active=false}
}

function movePlayer(s,dx,dy,dt){
  const p=s.player,len=Math.hypot(dx,dy);if(!len)return;
  dx/=len;dy/=len;p.fx=dx;p.fy=dy;
  const speed=p.dash>0?690:184,nx=p.x+dx*speed*dt,ny=p.y+dy*speed*dt;
  if(!blocked(nx,p.y,13,s.world))p.x=nx;
  if(!blocked(p.x,ny,13,s.world))p.y=ny;
}

export function stepGame(s,input,dt){
  if(!s.active||s.paused||s.over)return;
  const p=s.player;s.events.length=0;s.elapsed+=dt;
  p.attackWait=Math.max(0,p.attackWait-dt);p.dash=Math.max(0,p.dash-dt);p.invuln=Math.max(0,p.invuln-dt);
  p.regenDelay=Math.max(0,p.regenDelay-dt);if(p.regenDelay===0)p.energy=clamp(p.energy+dt*8,0,100);
  s.boost=Math.max(0,s.boost-dt);s.toastTime=Math.max(0,s.toastTime-dt);
  movePlayer(s,input.dx,input.dy,dt);
  if(input.attack)attack(s);if(input.dash)dash(s);if(input.special)special(s);if(input.candy)useCandy(s);if(input.swap)cycleWeapon(s);

  if(s.enemies.filter(e=>e.kind==='kid').length<Math.max(2,7-Math.floor(s.kills/3))&&Math.random()<dt*.65)
    s.enemies.push(makeEnemy('kid',p,s.world,s.elapsed));
  if(s.alerted){
    s.alertTimer-=dt;
    if(s.alertTimer<=0){s.alertTimer=Math.max(5.5,13-s.elapsed*.022);s.enemies.push(makeEnemy('cop',p,s.world,s.elapsed))}
  }

  for(const e of [...s.enemies]){
    const d=distance(e,p)||1,dx=(p.x-e.x)/d,dy=(p.y-e.y)/d;e.cool-=dt;
    if(e.kind==='kid'){
      if(s.kills>=2&&Math.random()<dt*.025)e.hide=2.6;
      if(e.hide>0){e.hide-=dt;if(e.hide<=0){const q=randomStreetPoint(p,s.world,260,460);e.x=q.x;e.y=q.y}continue}
      if(s.alerted){const nx=e.x-dx*e.speed*dt,ny=e.y-dy*e.speed*dt;if(!blocked(nx,e.y,9,s.world))e.x=nx;if(!blocked(e.x,ny,9,s.world))e.y=ny}
      else{e.angle+=(Math.random()-.5)*dt;e.x+=Math.cos(e.angle)*e.speed*.15*dt;e.y+=Math.sin(e.angle)*e.speed*.15*dt}
    }else{
      if(d>36){const nx=e.x+dx*e.speed*dt,ny=e.y+dy*e.speed*dt;if(!blocked(nx,e.y,e.vehicle?20:12,s.world))e.x=nx;if(!blocked(e.x,ny,e.vehicle?20:12,s.world))e.y=ny}
      if(d<46&&e.cool<=0){hurtPlayer(s);e.cool=.85}
      if(d>=46&&d<390&&e.cool<=0){s.shots.push({x:e.x,y:e.y,vx:dx*250,vy:dy*250,life:2,owner:'cop',damage:1});e.cool=1.25+Math.random()*.45}
    }
  }

  for(let i=s.shots.length-1;i>=0;i--){
    const b=s.shots[i],oldX=b.x,oldY=b.y;b.x+=b.vx*dt;b.y+=b.vy*dt;b.life-=dt;
    if(b.life<=0){s.shots.splice(i,1);continue}
    if(b.owner==='player'){
      const e=s.enemies.find(q=>distance(q,b)<20);
      if(e){hitEnemy(s,e,b.damage);s.shots.splice(i,1)}
    }else if(segmentDistance(p.x,p.y,oldX,oldY,b.x,b.y)<22){hurtPlayer(s);s.shots.splice(i,1)}
  }
  for(let i=s.drops.length-1;i>=0;i--){
    const d=s.drops[i];d.life-=dt;d.bob+=dt*3;
    if(d.life<=0){s.drops.splice(i,1);continue}
    if(distance(d,p)<27){
      if(d.type==='candy'){p.candy++;s.events.push('pickup');tell(s,'DULCE GUARDADO')}
      else{const index=d.type==='knife'?1:d.type==='pistol'?2:3;p.owned[index]=true;
        p.ammo[index]+=(index===2?8:5);p.weapon=index;s.events.push('pickup');tell(s,WEAPONS[index].name.toUpperCase()+' · '+p.ammo[index]+' CARGAS')}
      s.drops.splice(i,1);
    }
  }
  for(let i=s.particles.length-1;i>=0;i--){const q=s.particles[i];q.x+=q.vx*dt;q.y+=q.vy*dt;q.life-=dt;if(q.life<=0)s.particles.splice(i,1)}
}

export function startGame(s){
  const w=s.world;
  s.active=true;s.paused=false;s.over=false;s.elapsed=0;s.kills=0;s.alerted=false;s.alertTimer=0;
  s.enemies.length=0;s.drops.length=0;s.shots.length=0;s.particles.length=0;s.boost=0;
  s.player={x:MAP.width/2,y:MAP.height/2,hp:5,energy:100,candy:0,weapon:0,owned:[true,false,false,false],
    ammo:[0,0,0,0],fx:0,fy:-1,attackWait:0,dash:0,invuln:0,regenDelay:0};
  for(let i=0;i<9;i++)s.enemies.push(makeEnemy('kid',s.player,w));
}
export {WEAPONS};
