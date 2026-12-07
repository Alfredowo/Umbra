import test from 'node:test';
import assert from 'node:assert/strict';
import {ENEMY_RANKS, KID_POINTS, getAvailableEnemyRanks, createKidMonsterVariants, createGame, startGame, awakenPolice, INITIAL_CITY_PATROL_COUNT, REINFORCEMENT_SCORE_STEP, shouldCallReinforcement, activePoliceLimit, getCityPatrolQuota, getCityPatrolTarget, shouldPursuePolice} from '../js/game.js';
import {MAP} from '../js/world.js';
import {createWorld} from '../js/world.js';

test('children give fewer points than police',()=>{
  assert.equal(KID_POINTS,50);
  assert.ok(KID_POINTS<ENEMY_RANKS.find(rank=>rank.id==='officer').points);
});

test('the opening ranks unlock gradually and without a sergeant',()=>{
  const ids=score=>getAvailableEnemyRanks(score,false,false,false).map(rank=>rank.id);
  assert.deepEqual(ids(0),['officer']);
  assert.deepEqual(ids(600),['officer']);
  assert.deepEqual(ids(1499),['officer']);
  assert.deepEqual(ids(1500),['officer','soldier']);
  assert.deepEqual(ids(3999),['officer','soldier']);
  assert.deepEqual(ids(4000),['officer','soldier','patrol']);
  assert.ok(!ENEMY_RANKS.some(rank=>rank.id==='sergeant'));
});

test('later ranks unlock in ascending stages',()=>{
  const thresholds=ENEMY_RANKS.slice(1).map(rank=>rank.minScore);
  assert.deepEqual(thresholds,[1500,4000,7000,11000,16000,24000,35000,50000,70000]);
  assert.ok(thresholds.every((threshold,index)=>index===0||threshold>thresholds[index-1]));
});

test('groups of children keep their size and use distinct monster variants',()=>{
  for(let count=1;count<=3;count++){
    const variants=createKidMonsterVariants(count);
    assert.equal(variants.length,count);
    assert.equal(new Set(variants).size,count);
    assert.ok(variants.every(variant=>variant>=0&&variant<4));
  }
});

test('the initial city has fewer patrols and score, not time, gates reinforcements',()=>{
  const state=createGame(createWorld());
  startGame(state);
  assert.equal(state.enemies.filter(enemy=>enemy.kind==='cop'&&enemy.isPatrol).length,INITIAL_CITY_PATROL_COUNT);
  assert.equal(INITIAL_CITY_PATROL_COUNT,6);
  const copsBeforeAlert=state.enemies.filter(enemy=>enemy.kind==='cop').length;
  awakenPolice(state);
  assert.equal(state.alerted,true);
  assert.equal(state.enemies.filter(enemy=>enemy.kind==='cop').length,copsBeforeAlert);
  assert.equal(REINFORCEMENT_SCORE_STEP,500);
  assert.equal(shouldCallReinforcement(50,500),false);
  assert.equal(shouldCallReinforcement(500,500),true);
  assert.equal(activePoliceLimit(50),6);
  assert.equal(activePoliceLimit(500),7);
  assert.equal(activePoliceLimit(27000),60);
});

test('city coverage grows from one to three assigned officers earlier',()=>{
  assert.equal(getCityPatrolTarget(0),6);
  assert.equal(getCityPatrolTarget(1500),24);
  assert.equal(getCityPatrolQuota(2499),0);
  assert.equal(getCityPatrolQuota(2500),1);
  assert.equal(getCityPatrolTarget(2500),48);
  assert.equal(getCityPatrolQuota(4999),1);
  assert.equal(getCityPatrolQuota(5000),2);
  assert.equal(getCityPatrolTarget(5000),96);
  assert.equal(getCityPatrolQuota(14999),2);
  assert.equal(getCityPatrolQuota(15000),3);
  assert.equal(getCityPatrolTarget(15000),144);
  assert.equal(getCityPatrolQuota(300000),3);
});

test('police pursue by proximity and disengage after falling behind',()=>{
  assert.equal(shouldPursuePolice(false,MAP.block*2),true);
  assert.equal(shouldPursuePolice(false,MAP.block*2+1),false);
  assert.equal(shouldPursuePolice(true,MAP.block*3),true);
  assert.equal(shouldPursuePolice(true,MAP.block*3+1),false);
});
