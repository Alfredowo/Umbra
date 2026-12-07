import test from 'node:test';
import assert from 'node:assert/strict';
import {createGame, startGame, stepGame, WEAPONS, CANDY_BOOST_DURATION, FOCUS_METER_MAX} from '../js/game.js';
import {MAP, WALK_BOUNDS, createWorld} from '../js/world.js';

function newTestGame(){
  const state=createGame(createWorld());
  startGame(state,{testMode:true});
  return state;
}

test('the documented weapon table keeps its costs, damage, range and cadence',()=>{
  assert.deepEqual(WEAPONS.map(({name,cost,damage,range,rate})=>({name,cost,damage,range,rate})),[
    {name:'Puños',cost:8,damage:1,range:43,rate:.34},
    {name:'Navaja',cost:11,damage:2,range:65,rate:.38},
    {name:'Pistola',cost:17,damage:2,range:340,rate:.52},
    {name:'Escopeta',cost:undefined,damage:1,range:195,rate:.9},
    {name:'Bazuca',cost:undefined,damage:9,range:520,rate:1.05},
    {name:'Granadas',cost:undefined,damage:8,range:300,rate:.75},
    {name:'Ametralladora',cost:undefined,damage:2,range:420,rate:.105},
    {name:'Rayo láser',cost:undefined,damage:6,range:900,rate:.9},
    {name:'Lanzallamas',cost:undefined,damage:2,range:155,rate:.105}
  ]);
  assert.equal(WEAPONS[3].pellets,5);
  assert.equal(WEAPONS[3].spread,.56);
  assert.equal(WEAPONS[4].explosionRadius,58);
  assert.equal(WEAPONS[5].explosionRadius,140);
});

test('the test room and normal game start with their expected player resources',()=>{
  const normal=createGame(createWorld());
  startGame(normal);
  assert.deepEqual([normal.player.hp,normal.player.maxHp,normal.player.energy,normal.player.score,normal.player.candy,normal.player.heals], [5,5,100,0,0,0]);
  assert.deepEqual(normal.player.owned,[true,false,false,false,false,false,false,false,false]);
  assert.equal(normal.enemies.filter(enemy=>enemy.kind==='cop'&&enemy.isPatrol).length,6);

  const testRoom=newTestGame();
  assert.equal(testRoom.player.candy,99);
  assert.equal(testRoom.player.ufoWaves,99);
  assert.equal(testRoom.player.heals,99);
  assert.equal(testRoom.player.focus,FOCUS_METER_MAX);
  assert.ok(testRoom.player.owned.every(Boolean));
  assert.equal(testRoom.enemies.length,0);
});

test('dash spends only available energy and energy regeneration respects its delay',()=>{
  const state=newTestGame(),p=state.player;
  p.energy=10;p.lastMoveX=1;p.lastMoveY=0;
  stepGame(state,{dash:true},.01);
  assert.equal(p.energy,0);
  assert.ok(state.events.includes('dash'));
  assert.equal(p.energyRegenDelay,.8);

  stepGame(state,{},.8);
  assert.equal(p.energy,0);
  stepGame(state,{},.1);
  assert.equal(p.energy,1.5);

  p.energy=0;
  stepGame(state,{dash:true},.01);
  assert.ok(!state.events.includes('dash'));
  assert.ok(Math.abs(p.energy-.15)<1e-9);
});

test('candy refills energy, activates its timed boost and discounts dash energy',()=>{
  const state=newTestGame(),p=state.player;
  p.candy=1;p.energy=20;p.lastMoveX=1;p.lastMoveY=0;
  stepGame(state,{candy:true},.01);
  assert.equal(p.candy,0);
  assert.equal(p.energy,100);
  assert.equal(state.boost,CANDY_BOOST_DURATION);

  p.energy=50;
  stepGame(state,{dash:true},.01);
  assert.ok(Math.abs(p.energy-31.6)<1e-9);
});

test('Ultra Instinto drains focus and slows world time while player time stays normal',()=>{
  const state=newTestGame(),p=state.player;
  p.focus=100;p.energy=50;
  stepGame(state,{focus:true},.5);
  assert.ok(state.focusActive);
  assert.equal(p.focus,96);
  assert.equal(state.elapsed,.175);
  assert.equal(state.worldTime,.175);
  assert.equal(p.energy,57.5);
});

test('a focus candy requires releasing the control before Ultra Instinto activates',()=>{
  const state=newTestGame(),p=state.player;
  p.focus=0;
  state.drops.push({type:'focusCandy',x:p.x,y:p.y,life:30,bob:0});
  stepGame(state,{focus:true},.1);
  assert.equal(p.focus,45);
  assert.equal(state.focusRequiresRelease,true);
  assert.equal(state.focusActive,false);

  stepGame(state,{focus:true},.1);
  assert.equal(p.focus,45);
  stepGame(state,{focus:false},.01);
  stepGame(state,{focus:true},.1);
  assert.equal(p.focus,44.2);
  assert.equal(state.focusActive,true);
});

test('melee attacks hit only the nearest target in range and in front',()=>{
  const state=newTestGame(),p=state.player;
  p.fx=1;p.fy=0;
  const near={kind:'kid',x:p.x+25,y:p.y,hp:2,maxHp:2,speed:0,waitingAtHouse:true,houseWait:10,emerging:0,intangible:false};
  const far={...near,x:p.x+35,hp:2,maxHp:2};
  const behind={...near,x:p.x-20};
  state.enemies.push(far,behind,near);
  stepGame(state,{attack:true},.01);
  assert.equal(near.hp,1);
  assert.equal(far.hp,2);
  assert.equal(behind.hp,2);
  assert.ok(state.alerted);
});

test('defeating children awards their score and reaching a reinforcement threshold calls one unit',()=>{
  const state=newTestGame(),p=state.player;
  p.fx=1;p.fy=0;p.score=450;
  state.alerted=true;
  state.nextReinforcementScore=500;
  const child={kind:'kid',x:p.x+25,y:p.y,hp:1,maxHp:1,speed:0,waitingAtHouse:true,houseWait:10,emerging:0,intangible:false};
  state.enemies.push(child);
  stepGame(state,{attack:true},.01);
  assert.equal(p.score,500);
  assert.equal(state.kills,1);
  assert.equal(state.enemies.filter(enemy=>enemy.kind==='cop'&&!enemy.isPatrol).length,1);
  assert.equal(state.nextReinforcementScore,1000);
});

test('ranged weapons consume ammunition and fall back to a paid punch when empty',()=>{
  const state=newTestGame(),p=state.player;
  p.weapon=2;p.ammo[2]=1;
  stepGame(state,{attack:true},.01);
  assert.equal(p.ammo[2],0);
  assert.ok(state.events.includes('pistolShot'));
  assert.equal(state.shots.filter(shot=>shot.owner==='player').length,1);

  stepGame(state,{attack:false},.53);
  const energyBefore=p.energy;
  stepGame(state,{attack:true},.01);
  assert.ok(state.events.includes('fistAttack'));
  assert.equal(p.energy,energyBefore-8);
  assert.equal(state.shots.filter(shot=>shot.owner==='player').length,1);
});

test('shotgun fires five pellets for one ammunition unit',()=>{
  const state=newTestGame(),p=state.player;
  p.weapon=3;p.ammo[3]=2;
  stepGame(state,{attack:true},.01);
  assert.equal(p.ammo[3],1);
  assert.equal(state.shots.filter(shot=>shot.projectileType==='pellet').length,5);
  assert.ok(state.shots.every(shot=>shot.damage===1));
});

test('armor reduces a hit once and invulnerability blocks an immediate second hit',()=>{
  const state=newTestGame(),p=state.player;
  p.armor=1;
  const addHit=()=>state.shots.push({x:p.x-5,y:p.y,vx:0,vy:0,owner:'cop',damage:1,projectileType:'enemyBullet'});
  addHit();stepGame(state,{},.01);
  assert.equal(p.armor,0);
  assert.equal(p.hp,5);
  assert.ok(state.events.includes('armorHit'));

  addHit();stepGame(state,{},.01);
  assert.equal(p.hp,5);
  assert.ok(state.events.includes('playerHit')===false);
});

test('dash prevents damage while it is active',()=>{
  const state=newTestGame(),p=state.player;
  p.energy=100;p.lastMoveX=1;p.lastMoveY=0;
  stepGame(state,{dash:true},.01);
  state.shots.push({x:p.x-5,y:p.y,vx:0,vy:0,owner:'cop',damage:1,projectileType:'enemyBullet'});
  stepGame(state,{},.01);
  assert.equal(p.hp,5);
  assert.ok(!state.events.includes('playerHit'));
});

test('healing restores at most two health and is not consumed at full health',()=>{
  const state=newTestGame(),p=state.player;
  p.hp=3;p.heals=2;
  stepGame(state,{heal:true},.01);
  assert.equal(p.hp,5);
  assert.equal(p.heals,1);
  stepGame(state,{heal:true},.01);
  assert.equal(p.hp,5);
  assert.equal(p.heals,1);
});

test('pickups grant their resource once and expired drops disappear',()=>{
  const state=newTestGame(),p=state.player;
  p.candy=0;p.owned[2]=false;p.ammo[2]=0;
  state.drops.push({type:'candy',x:p.x,y:p.y,life:30,bob:0});
  stepGame(state,{},.01);
  assert.equal(p.candy,1);
  assert.equal(state.drops.length,0);

  state.drops.push({type:'pistol',x:p.x,y:p.y,life:30,bob:0});
  stepGame(state,{},.01);
  assert.equal(p.owned[2],true);
  assert.equal(p.ammo[2],8);
  assert.equal(state.drops.length,0);

  state.drops.push({type:'candy',x:0,y:0,life:.01,bob:0});
  stepGame(state,{},.02);
  assert.equal(state.drops.length,0);
  assert.equal(p.candy,1);
});

test('grenade detonation applies distance-scaled radial damage',()=>{
  const state=newTestGame(),p=state.player;
  const target={kind:'kid',x:p.x+29,y:p.y,hp:10,maxHp:10,speed:0,waitingAtHouse:true,houseWait:10,emerging:0,intangible:false};
  state.enemies.push(target);
  state.shots.push({x:p.x,y:p.y,vx:0,vy:0,owner:'player',damage:9,projectileType:'grenade',explosionRadius:58,fuse:.01,remainingRange:300});
  stepGame(state,{},.02);
  assert.equal(target.hp,5);
  assert.ok(state.events.includes('playerExplosion'));
});

test('movement respects map boundaries and normalizes diagonal speed',()=>{
  const state=newTestGame(),p=state.player;
  p.x=MAP.width/2;p.y=MAP.height/2;
  stepGame(state,{dx:1,dy:1},.1);
  const diagonalDistance=Math.hypot(p.x-MAP.width/2,p.y-MAP.height/2);
  assert.ok(Math.abs(diagonalDistance-24.3)<.01);

  p.x=WALK_BOUNDS.width-9;p.y=WALK_BOUNDS.height-13;
  stepGame(state,{dx:1,dy:1},.1);
  assert.ok(p.x<=WALK_BOUNDS.width-9);
  assert.ok(p.y<=WALK_BOUNDS.height-13);
});
