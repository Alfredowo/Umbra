import test from 'node:test';
import assert from 'node:assert/strict';
import { AudioSfx } from '../js/audio.js';
import { createGame, startGame, stepGame, returnToMenu, WEAPONS, ENEMY_RANKS, CANDY_BOOST_DURATION, FOCUS_METER_MAX, REALITY_FLASH_DURATION, REALITY_FLASH_PRELUDE, REALITY_FLASH_CHILD_DURATION, realityFlashChildLimit, realityFlashChildrenInRange, realityFlashHasEnoughVisibleChildren, UFO_WAVE_SPEED } from '../js/game.js';
import { MAP, WALK_BOUNDS, PLAYER_FOOT_OFFSET_Y, blocked, createWorld } from '../js/world.js';

function newTestGame() {
  const state = createGame(createWorld());
  startGame(state, { testMode: true });
  return state;
}

function defeatEnemyWithRandomValues(state, enemy, values = [0]) {
  const originalRandom = Math.random;
  let randomIndex = 0;
  state.nextReinforcementScore = Number.MAX_SAFE_INTEGER;
  Math.random = () => values[randomIndex++] ?? values.at(-1) ?? 0;
  state.enemies.push(enemy);
  state.shots.push({ x: enemy.x - 10, y: enemy.y, vx: 1000, vy: 0, owner: 'player', damage: 100, projectileType: 'bullet' });
  try { stepGame(state, {}, .01) } finally { Math.random = originalRandom }
}

test('regular police do not hurt the player by touching them', () => {
  const state = newTestGame(), p = state.player;
  const officerRank = ENEMY_RANKS.find(rank => rank.id === 'officer');
  assert.equal(officerRank.contactDamage, 0);
  state.alerted = true;
  state.enemies = [{
    kind: 'cop', rankId: 'officer', x: p.x + 25, y: p.y, hp: 3, maxHp: 3, speed: 58,
    points: 250, weaponIndex: 2, fireRate: 1.45, shotSpeed: 255, shotDamage: 1,
    contactDamage: officerRank.contactDamage, contactCool: 0, vehicleType: null, airborne: false,
    intangible: false, isPatrol: false, pursuing: true, cool: 0.01, windup: 0
  }];
  stepGame(state, {}, .01);
  assert.equal(p.hp, 5);
  assert.equal(state.shots.filter(shot => shot.owner === 'cop').length, 1);
  assert.equal(state.enemies[0].contactCool, .85);
  assert.ok(state.enemies[0].cool >= 1.45 && state.enemies[0].cool <= 1.70);
});

test('the documented weapon table keeps its costs, damage, range and cadence', () => {
  assert.deepEqual(WEAPONS.map(({ name, cost, damage, range, rate }) => ({ name, cost, damage, range, rate })), [
    { name: 'Puños', cost: 8, damage: 1, range: 43, rate: .34 },
    { name: 'Navaja', cost: 8, damage: 2, range: 65, rate: .38 },
    { name: 'Pistola', cost: 17, damage: 2, range: 340, rate: .52 },
    { name: 'Escopeta', cost: undefined, damage: 1, range: 195, rate: .9 },
    { name: 'Bazuca', cost: undefined, damage: 9, range: 520, rate: 1.05 },
    { name: 'Granadas', cost: undefined, damage: 8, range: 300, rate: .75 },
    { name: 'Ametralladora', cost: undefined, damage: 2, range: 420, rate: .105 },
    { name: 'Rayo láser', cost: undefined, damage: 2, range: 900, rate: .3 },
    { name: 'Lanzallamas', cost: undefined, damage: 1, range: 155, rate: .1 }
  ]);
  assert.equal(WEAPONS[3].pellets, 5);
  assert.equal(WEAPONS[3].spread, .56);
  assert.equal(WEAPONS[4].explosionRadius, 58);
  assert.equal(WEAPONS[5].explosionRadius, 140);
});

test('the test room and normal game start with their expected player resources', () => {
  const normal = createGame(createWorld());
  startGame(normal);
  assert.deepEqual([normal.player.hp, normal.player.maxHp, normal.player.energy, normal.player.score, normal.player.candy, normal.player.heals], [5, 5, 100, 0, 0, 0]);
  assert.deepEqual([normal.player.fx, normal.player.fy, normal.player.lastMoveX, normal.player.lastMoveY], [0, 1, 0, 1]);
  assert.equal(normal.player.armor, 0);
  assert.deepEqual(normal.player.owned, [true, false, false, false, false, false, false, false, false]);
  assert.equal(normal.enemies.filter(enemy => enemy.kind === 'cop' && enemy.isPatrol).length, 6);

  const testRoom = newTestGame();
  assert.equal(testRoom.player.candy, 99);
  assert.equal(testRoom.player.ufoWaves, 99);
  assert.equal(testRoom.player.heals, 99);
  assert.equal(testRoom.player.armor, 3);
  assert.equal(testRoom.player.focus, FOCUS_METER_MAX);
  assert.deepEqual([testRoom.player.fx, testRoom.player.fy, testRoom.player.lastMoveX, testRoom.player.lastMoveY], [0, 1, 0, 1]);
  assert.ok(testRoom.player.owned.every(Boolean));
  assert.equal(testRoom.enemies.length, 0);
});

test('returning to the main menu resets the run and restores the six menu pedestrians', () => {
  const state = createGame(createWorld());
  startGame(state);
  state.player.score = 1250;
  state.shots.push({ owner: 'player' });
  returnToMenu(state);
  assert.equal(state.active, false);
  assert.equal(state.paused, false);
  assert.equal(state.over, false);
  assert.equal(state.testMode, false);
  assert.equal(state.player.score, 0);
  assert.deepEqual([state.player.hp, state.player.maxHp, state.player.energy, state.player.candy, state.player.focus, state.player.ufoWaves, state.player.armor, state.player.heals], [5, 5, 100, 0, 0, 0, 0, 0]);
  assert.deepEqual(state.player.owned, [true, false, false, false, false, false, false, false, false]);
  assert.deepEqual(state.player.ammo, Array(WEAPONS.length).fill(0));
  assert.equal(state.enemies.length, 6);
  assert.ok(state.enemies.every(enemy => enemy.kind === 'kid'));
  assert.equal(state.shots.length, 0);
});

test('dash spends only available energy and energy regeneration respects its delay', () => {
  const state = newTestGame(), p = state.player;
  p.energy = 10; p.lastMoveX = 1; p.lastMoveY = 0;
  stepGame(state, { dash: true }, .01);
  assert.equal(p.energy, 0);
  assert.ok(state.events.includes('dash'));
  assert.equal(p.energyRegenDelay, .8);

  stepGame(state, {}, .8);
  assert.equal(p.energy, 0);
  stepGame(state, {}, .1);
  assert.equal(p.energy, 1.5);

  p.energy = 0;
  stepGame(state, { dash: true }, .01);
  assert.ok(!state.events.includes('dash'));
  assert.ok(Math.abs(p.energy - .15) < 1e-9);
});

test('candy refills energy, activates its timed boost and discounts dash energy', () => {
  const state = newTestGame(), p = state.player;
  p.candy = 1; p.energy = 20; p.lastMoveX = 1; p.lastMoveY = 0;
  stepGame(state, { candy: true }, .01);
  assert.equal(p.candy, 0);
  assert.equal(p.energy, 100);
  assert.equal(state.boost, CANDY_BOOST_DURATION);

  p.energy = 50;
  stepGame(state, { dash: true }, .01);
  assert.ok(Math.abs(p.energy - 31.6) < 1e-9);
});

test('candy can be reused during Frenesí only after energy reaches zero', () => {
  const state = newTestGame(), p = state.player;
  p.candy = 2; p.energy = 0; state.boost = 4;

  stepGame(state, { candy: true }, .01);

  assert.equal(p.candy, 1);
  assert.equal(p.energy, 100);
  assert.equal(state.boost, CANDY_BOOST_DURATION);
  assert.ok(state.events.includes('sweet'));

  p.energy = 1; p.candy = 1;
  stepGame(state, { candy: true }, 0);
  assert.equal(p.candy, 1);
  assert.equal(p.energy, 1);
});

test('Ultra Instinto slows the Frenesí timer with world time and normal speed resumes afterward', () => {
  const state = newTestGame();
  state.player.focus = 100;
  state.boost = 8;

  stepGame(state, { focus: true }, .5);
  assert.ok(state.focusActive);
  assert.ok(Math.abs(state.boost - 7.825) < 1e-12);

  stepGame(state, {}, .5);
  assert.equal(state.focusActive, false);
  assert.ok(Math.abs(state.boost - 7.325) < 1e-12);
});

test('Ultra Instinto drains focus and slows world time while player time stays normal', () => {
  const state = newTestGame(), p = state.player;
  p.focus = 100; p.energy = 50;
  stepGame(state, { focus: true }, .5);
  assert.ok(state.focusActive);
  assert.equal(p.focus, 96);
  assert.equal(state.elapsed, .175);
  assert.equal(state.worldTime, .175);
  assert.equal(p.energy, 57.5);
});

test('dash can run at player speed while Ultra Instinto slows the world', () => {
  const state = newTestGame(), p = state.player;
  p.focus = 100; p.energy = 50; p.lastMoveX = 1; p.lastMoveY = 0;

  stepGame(state, { focus: true, dash: true }, .01);

  assert.equal(state.focusActive, true);
  assert.equal(p.dash, .19);
  assert.equal(p.energy, 27);
  assert.ok(Math.abs(state.worldTime - .0035) < 1e-12);
  assert.ok(state.events.includes('dash'));
});

test('Ultra Instinto allows at most one reality flash per 100 focus spent, and sometimes none', () => {
  const originalRandom = Math.random;
  try {
    Math.random = () => .99;
    const noFlashState = newTestGame();
    noFlashState.player.focus = 45;
    for (let i = 0; i < 125; i++)stepGame(noFlashState, { focus: true }, .1);
    assert.equal(noFlashState.realityFlashActive, false);

    Math.random = () => .005;
    const oneFlashState = newTestGame();
    const player = oneFlashState.player;
    oneFlashState.enemies.push({
      kind: 'kid', x: player.x + 200, y: player.y, speed: 0, hp: 1, maxHp: 1, hide: 0, emerging: 0,
      intangible: false, waitingAtHouse: true, houseWait: 100, goingHome: false
    });
    let flashStarts = 0, glitchEvents = 0, wasFlashing = false;
    for (let i = 0; i < 125; i++) {
      stepGame(oneFlashState, { focus: true }, .1);
      if (oneFlashState.realityFlashActive && !wasFlashing) flashStarts++;
      glitchEvents += oneFlashState.events.filter(event => event === 'realityFlashGlitch').length;
      wasFlashing = oneFlashState.realityFlashActive;
    }
    assert.equal(flashStarts, 1);
    assert.equal(glitchEvents, 1);
    assert.equal(REALITY_FLASH_PRELUDE, .1165);
    assert.equal(REALITY_FLASH_CHILD_DURATION, .38);
    assert.equal(REALITY_FLASH_DURATION, .75);
    assert.equal(oneFlashState.realityFlashDuration, .75);
  } finally {
    Math.random = originalRandom;
  }
});

test('reality glitch requires half of the NPCs in the centered view area to be children', () => {
  const player = { x: 1000, y: 1000 }, viewport = { width: 400, height: 300 };
  const npc = (kind, x = 1000, y = 1000, hide = 0) => ({ kind, x, y, hide });

  assert.equal(realityFlashHasEnoughVisibleChildren([], player, viewport), false);
  assert.equal(realityFlashHasEnoughVisibleChildren([npc('kid'), npc('cop'), npc('cop')], player, viewport), false);
  assert.equal(realityFlashHasEnoughVisibleChildren([npc('kid'), npc('cop')], player, viewport), true);
  assert.equal(realityFlashHasEnoughVisibleChildren([npc('kid', 1200), npc('cop')], player, viewport), false);
  assert.equal(realityFlashHasEnoughVisibleChildren([npc('kid'), npc('cop', 1150)], player, viewport), true);
  assert.equal(realityFlashHasEnoughVisibleChildren([npc('kid', 1120, 1090), npc('cop', 1121)], player, viewport), true);
  assert.equal(realityFlashHasEnoughVisibleChildren([npc('kid', 10000), npc('cop')], player, viewport), false);
  assert.equal(realityFlashHasEnoughVisibleChildren([npc('kid', 1000, 1000, 1), npc('cop')], player, viewport), false);

  const state = newTestGame();
  state.player.focus = 100;
  state.realityFlashTrigger = .0001;
  stepGame(state, { focus: true }, .1);
  assert.equal(state.realityFlashActive, false);
  assert.equal(state.events.includes('realityFlashGlitch'), false);
});

test('does not start a reality flash without enough focus to finish its duration', () => {
  const state = newTestGame();
  state.player.focus = .01;
  state.realityFlashTrigger = .0001;

  stepGame(state, { focus: true }, .0001);

  assert.equal(state.focusActive, true);
  assert.equal(state.realityFlashTimer, 0);
  assert.equal(state.realityFlashActive, false);
  assert.equal(state.events.includes('realityFlashGlitch'), false);
});

test('player damage flash keeps decaying during normal game updates', () => {
  const state = newTestGame();
  state.player.hitFlash = .2;

  stepGame(state, {}, .05);

  assert.ok(Math.abs(state.player.hitFlash - .15) < 1e-9);
});

test('reality flash sound plays the loaded MP3 through the effects bus', () => {
  const audio = new AudioSfx(), calls = [];
  const source = { playbackRate: { value: 1 }, connect: destination => calls.push(['source-connect', destination]), start: time => calls.push(['start', time]), stop: () => { } };
  const sampleGain = { gain: { value: 1 }, connect: destination => calls.push(['gain-connect', destination]) };
  audio.ctx = { currentTime: 2, createBufferSource: () => source, createGain: () => sampleGain };
  audio.unlock = () => { };
  audio.realityFlashBuffer = { duration: .4 };
  audio.effectsGain = { name: 'effects' };

  audio.play('realityFlashGlitch', .8);

  assert.equal(source.buffer, audio.realityFlashBuffer);
  assert.equal(source.playbackRate.value, .5);
  assert.equal(sampleGain.gain.value, .15);
  assert.deepEqual(calls, [['source-connect', sampleGain], ['gain-connect', audio.effectsGain], ['start', 2]]);
});

test('reality flash MP3 is preloaded once and decoded for the active audio context', async () => {
  const audio = new AudioSfx(), buffer = { duration: .4 }, originalFetch = globalThis.fetch;
  let fetchCount = 0;
  audio.ctx = { decodeAudioData: async () => buffer };
  globalThis.fetch = async url => {
    fetchCount++;
    assert.match(new URL(url).pathname, /assets\/audio\/reality-flash-glitch\.mp3$/);
    return { ok: true, arrayBuffer: async () => new ArrayBuffer(0) };
  };
  try {
    const [first, second] = await Promise.all([audio.loadRealityFlashSound(), audio.loadRealityFlashSound()]);
    assert.equal(first, buffer);
    assert.equal(second, buffer);
    assert.equal(fetchCount, 1);
  } finally {
    globalThis.fetch = originalFetch;
  }
});

test('reality flashes transform at least half the children in range and never reveal all when several are visible', () => {
  assert.equal(realityFlashChildLimit(0, () => .5), 0);
  assert.equal(realityFlashChildLimit(1, () => 0), 1);
  assert.equal(realityFlashChildLimit(1, () => .99), 1);
  assert.deepEqual([.01, .2, .5, .7, .95].map(roll => realityFlashChildLimit(6, () => roll)), [3, 3, 4, 4, 5]);
  assert.equal(realityFlashChildLimit(8, () => .5), 5);
  assert.equal(realityFlashChildLimit(8, () => .999), 7);
  assert.equal(realityFlashChildLimit(5, () => .3), 3);
  assert.equal(realityFlashChildLimit(5, () => .7), 4);
  for (let count = 2; count <= 12; count++) for (let i = 0; i < 100; i++) {
    const revealCount = realityFlashChildLimit(count, () => i / 100);
    assert.ok(revealCount >= Math.ceil(count / 2));
    assert.ok(revealCount < count);
  }
});

test('reality flash transforms only children inside the centered 60 percent range', () => {
  const center = { x: 1000, y: 1000 }, viewport = { width: 400, height: 300 };
  const kids = [
    { kind: 'kid', x: 1000, y: 1000, hide: 0 },
    { kind: 'kid', x: 1120, y: 1090, hide: 0 },
    { kind: 'kid', x: 1121, y: 1000, hide: 0 },
    { kind: 'kid', x: 1000, y: 1091, hide: 0 },
    { kind: 'kid', x: 1000, y: 1000, hide: 1 },
    { kind: 'cop', x: 1000, y: 1000, hide: 0 }
  ];

  assert.deepEqual(realityFlashChildrenInRange(kids, center, viewport), kids.slice(0, 2));
});

test('a focus candy requires releasing the control before Ultra Instinto activates', () => {
  const state = newTestGame(), p = state.player;
  p.focus = 0;
  state.drops.push({ type: 'focusCandy', x: p.x, y: p.y, life: 30, bob: 0 });
  stepGame(state, { focus: true }, .1);
  assert.equal(p.focus, 45);
  assert.equal(state.focusRequiresRelease, true);
  assert.equal(state.focusActive, false);

  stepGame(state, { focus: true }, .1);
  assert.equal(p.focus, 45);
  stepGame(state, { focus: false }, .01);
  stepGame(state, { focus: true }, .1);
  assert.equal(p.focus, 44.2);
  assert.equal(state.focusActive, true);
});

test('melee attacks hit only the nearest target in range and in front', () => {
  const state = newTestGame(), p = state.player;
  p.fx = 1; p.fy = 0;
  const near = { kind: 'kid', x: p.x + 25, y: p.y, hp: 2, maxHp: 2, speed: 0, waitingAtHouse: true, houseWait: 10, emerging: 0, intangible: false };
  const far = { ...near, x: p.x + 35, hp: 2, maxHp: 2 };
  const behind = { ...near, x: p.x - 20 };
  state.enemies.push(far, behind, near);
  stepGame(state, { attack: true }, .01);
  assert.equal(near.hp, 1);
  assert.equal(far.hp, 2);
  assert.equal(behind.hp, 2);
  assert.ok(state.alerted);
});

test('fists and knife strike once per click even while the mouse stays held', () => {
  for (const [weapon, damage] of [[0, 1], [1, 2]]) {
    const state = newTestGame(), p = state.player;
    p.weapon = weapon; p.fx = 1; p.fy = 0;
    const target = { kind: 'kid', x: p.x + 25, y: p.y, hp: 10, maxHp: 10, speed: 0, waitingAtHouse: true, houseWait: 10, emerging: 0, intangible: false };
    state.enemies.push(target);
    for (let frame = 0; frame < 30; frame++) stepGame(state, { attack: true }, .02);
    assert.equal(target.hp, 10 - damage, `${WEAPONS[weapon].name} repeated while held`);
    stepGame(state, { attack: false }, .01);
    stepGame(state, { attack: true }, .01);
    assert.equal(target.hp, 10 - damage * 2, `${WEAPONS[weapon].name} did not attack on the next click`);
  }
});

test('defeating children awards their score and reaching a reinforcement threshold calls one unit', () => {
  const state = newTestGame(), p = state.player;
  p.fx = 1; p.fy = 0; p.score = 450;
  state.alerted = true;
  state.nextReinforcementScore = 500;
  const child = { kind: 'kid', x: p.x + 25, y: p.y, hp: 1, maxHp: 1, speed: 0, waitingAtHouse: true, houseWait: 10, emerging: 0, intangible: false };
  state.enemies.push(child);
  stepGame(state, { attack: true }, .01);
  assert.equal(p.score, 500);
  assert.equal(state.kills, 1);
  assert.equal(state.enemies.filter(enemy => enemy.kind === 'cop' && !enemy.isPatrol).length, 1);
  assert.equal(state.nextReinforcementScore, 1000);
});

test('ranged weapons consume ammunition and fall back to a paid punch when empty', () => {
  const state = newTestGame(), p = state.player;
  p.weapon = 2; p.ammo[2] = 1;
  stepGame(state, { attack: true }, .01);
  assert.equal(p.ammo[2], 0);
  assert.ok(state.events.includes('pistolShot'));
  assert.equal(state.shots.filter(shot => shot.owner === 'player').length, 1);

  stepGame(state, { attack: false }, .53);
  const energyBefore = p.energy;
  stepGame(state, { attack: true }, .01);
  assert.ok(state.events.includes('fistAttack'));
  assert.equal(p.energy, energyBefore - 8);
  assert.equal(state.shots.filter(shot => shot.owner === 'player').length, 1);
});

test('the knife costs the same energy as fists, including during Frenesí', () => {
  const state = newTestGame(), p = state.player;
  p.weapon = 1; p.energy = 20;

  stepGame(state, { attack: true }, .01);
  assert.equal(p.energy, 12);
  assert.ok(state.events.includes('knifeAttack'));

  stepGame(state, { attack: false }, .01);
  p.attackWait = 0; p.energy = 20; state.boost = 1;
  stepGame(state, { attack: true }, .01);
  assert.equal(p.energy, 13.6);
});

test('enemy ammo drops give an unowned weapon when none with ammo is owned', () => {
  const state = newTestGame(), p = state.player, originalRandom = Math.random;
  p.owned = Array(WEAPONS.length).fill(false); p.owned[0] = true; p.owned[1] = true; p.ammo = Array(WEAPONS.length).fill(0);
  p.weapon = 1; p.fx = 1; p.fy = 0;
  state.alerted = true; state.nextReinforcementScore = Number.MAX_SAFE_INTEGER;
  state.enemies.push({ kind: 'cop', rankId: 'officer', rankLabel: 'Policía', x: p.x + 25, y: p.y, hp: 1, maxHp: 1, speed: 0, points: 10, weaponIndex: null, cool: 10, windup: 0 });

  Math.random = () => 0;
  try { stepGame(state, { attack: true }, .01) } finally { Math.random = originalRandom }

  assert.equal(p.owned[2], true);
  assert.equal(p.ammo[2], 8);
  assert.equal(p.owned[3], false);
  assert.equal(state.drops.some(drop => drop.type === 'ammo'), false);
});

test('enemy ammo drops choose only ammunition for weapons already owned', () => {
  const state = newTestGame(), p = state.player, originalRandom = Math.random;
  p.owned = Array(WEAPONS.length).fill(false); p.owned[0] = true; p.owned[1] = true; p.owned[6] = true; p.ammo = Array(WEAPONS.length).fill(0);
  p.weapon = 1; p.fx = 1; p.fy = 0;
  state.alerted = true; state.nextReinforcementScore = Number.MAX_SAFE_INTEGER;
  state.enemies.push({ kind: 'cop', rankId: 'officer', rankLabel: 'Policía', x: p.x + 25, y: p.y, hp: 1, maxHp: 1, speed: 0, points: 10, weaponIndex: null, cool: 10, windup: 0 });

  Math.random = () => 0;
  try { stepGame(state, { attack: true }, .01) } finally { Math.random = originalRandom }

  assert.equal(p.ammo[6], 30);
  assert.deepEqual(p.ammo, [0, 0, 0, 0, 0, 0, 30, 0, 0]);
  assert.equal(p.owned[2], false);
  assert.equal(p.owned[3], false);
});

test('only exosuits can drop flamethrower fuel as enemy ammunition', () => {
  const state = newTestGame(), p = state.player;
  p.x = 1500; p.y = 1500; p.owned = Array(WEAPONS.length).fill(false); p.owned[0] = true; p.owned[8] = true;
  p.ammo = Array(WEAPONS.length).fill(0); state.alerted = true;
  defeatEnemyWithRandomValues(state, {
    kind: 'cop', rankId: 'officer', rankLabel: 'Policía', tier: 0, x: p.x + 25, y: p.y,
    hp: 1, maxHp: 1, speed: 0, points: 250, weaponIndex: 2, vehicleType: null, airborne: false,
    cool: 100, fireRate: 1.45, shotSpeed: 255, shotDamage: 1, contactDamage: 1, windup: 0, angle: 0
  });

  assert.equal(p.ammo[8], 0);
  assert.equal(state.drops.some(drop => drop.type === 'ammo' && drop.weaponIndex === 8), false);
});

test('shotgun fires five pellets for one ammunition unit', () => {
  const state = newTestGame(), p = state.player;
  p.weapon = 3; p.ammo[3] = 2;
  stepGame(state, { attack: true }, .01);
  assert.equal(p.ammo[3], 1);
  assert.equal(state.shots.filter(shot => shot.projectileType === 'pellet').length, 5);
  assert.ok(state.shots.every(shot => shot.damage === 1));
});

test('the player laser deals two damage no more than once every 0.3 seconds per enemy', () => {
  const state = newTestGame(), p = state.player, target = {
    kind: 'cop', rankId: 'officer', x: p.x + 100, y: p.y, hp: 20, maxHp: 20, speed: 0, points: 0,
    weaponIndex: null, vehicleType: null, airborne: false, cool: 100, fireRate: 1, shotDamage: 1, contactDamage: 0, windup: 0, angle: 0
  };
  p.weapon = 7; p.owned[7] = true; p.ammo[7] = 15;
  state.enemies.push(target);

  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .04);
  assert.equal(target.hp, 18);
  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .29);
  assert.equal(target.hp, 18);
  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .021);
  assert.equal(target.hp, 16);
});

test('the player laser spends one charge every 0.3 seconds after activation', () => {
  const state = newTestGame(), p = state.player;
  p.owned[7] = true; p.weapon = 7; p.ammo[7] = 15;

  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .01);
  assert.equal(p.ammo[7], 14);
  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .28);
  assert.equal(p.ammo[7], 14);
  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .011);
  assert.equal(p.ammo[7], 13);
});

test('the player wave deals three damage to every enemy it reaches', () => {
  const state = newTestGame(), p = state.player, target = {
    kind: 'cop', rankId: 'officer', x: p.x + 30, y: p.y, hp: 10, maxHp: 10, speed: 0, points: 0,
    weaponIndex: null, vehicleType: null, airborne: false, cool: 100, fireRate: 1, shotDamage: 1, contactDamage: 0, windup: 0, angle: 0
  };
  p.ufoWaves = 1; state.enemies.push(target);

  stepGame(state, { wave: true }, .1);

  assert.equal(target.hp, 7);
});

test('bazooka pickups and ammo drops grant three rockets', () => {
  const state = newTestGame(), p = state.player;
  p.ammo[4] = 0;
  state.drops.push({ type: 'bazooka', x: p.x, y: p.y, life: 30, bob: 0 });
  stepGame(state, {}, .01);
  assert.equal(p.ammo[4], 3);

  const enemy = {
    kind: 'cop', rankId: 'officer', rankLabel: 'Policía', tier: 0, x: p.x + 25, y: p.y,
    hp: 1, maxHp: 1, speed: 0, points: 10, weaponIndex: null, vehicleType: null, airborne: false,
    cool: 100, fireRate: 1, shotDamage: 1, contactDamage: 0, windup: 0, angle: 0
  };
  p.ammo[4] = 0; p.owned.fill(false); p.owned[0] = true; p.owned[4] = true; state.alerted = true;
  defeatEnemyWithRandomValues(state, enemy);
  assert.equal(p.ammo[4], 3);
});

test('patrols can drop shotguns and vehicles drop at most one candy', () => {
  const patrolState = newTestGame(), patrolPlayer = patrolState.player;
  patrolPlayer.owned.fill(false); patrolPlayer.owned[0] = true; patrolPlayer.ammo.fill(0); patrolPlayer.candy = 0;
  patrolState.alerted = true;
  defeatEnemyWithRandomValues(patrolState, {
    kind: 'cop', rankId: 'patrol', rankLabel: 'Patrulla', tier: 2, x: patrolPlayer.x + 25, y: patrolPlayer.y,
    hp: 1, maxHp: 1, speed: 0, points: 1300, weaponIndex: 2, vehicleType: 'patrol', airborne: false,
    cool: 100, fireRate: 1, shotSpeed: 300, shotDamage: 1, contactDamage: 0, windup: 0, angle: 0
  }, [0, 0, 0, 0, 0, 0, .25, 0, 0, 0, 0, 0, 0, 0]);
  assert.equal(patrolPlayer.owned[3], true);
  assert.equal(patrolPlayer.ammo[3], 5);
  assert.equal(patrolState.drops.filter(drop => drop.type === 'candy' || drop.type === 'focusCandy').length, 1);

  const vanState = newTestGame(), vanPlayer = vanState.player;
  vanPlayer.candy = 0;
  vanState.alerted = true;
  defeatEnemyWithRandomValues(vanState, {
    kind: 'cop', rankId: 'van', rankLabel: 'Camioneta', tier: 3, x: vanPlayer.x + 25, y: vanPlayer.y,
    hp: 1, maxHp: 1, speed: 0, points: 2200, weaponIndex: 6, vehicleType: 'van', airborne: false,
    cool: 100, fireRate: 1, shotSpeed: 370, shotDamage: 1, contactDamage: 0, windup: 0, angle: 0
  });
  assert.equal(vanState.drops.filter(drop => drop.type === 'candy' || drop.type === 'focusCandy').length, 1);
});

test('a vest absorbs one hit and invulnerability blocks an immediate second hit', () => {
  const state = newTestGame(), p = state.player;
  p.armor = 1;
  const addHit = () => state.shots.push({ x: p.x - 5, y: p.y, vx: 0, vy: 0, owner: 'cop', damage: 1, projectileType: 'enemyBullet' });
  addHit(); stepGame(state, {}, .01);
  assert.equal(p.armor, 0);
  assert.equal(p.hp, 5);
  assert.ok(state.events.includes('armorHit'));
  assert.equal(state.toast, '');

  addHit(); stepGame(state, {}, .01);
  assert.equal(p.hp, 5);
  assert.ok(state.events.includes('playerHit') === false);
});

test('vests absorb full hits until no charges remain, then health can be lost', () => {
  const state = newTestGame(), p = state.player;
  p.hp = 1; p.armor = 2;
  const addHit = () => state.shots.push({ x: p.x - 5, y: p.y, vx: 0, vy: 0, owner: 'cop', damage: 2, projectileType: 'enemyBullet' });

  addHit();
  stepGame(state, {}, .01);
  assert.equal(p.hp, 1);
  assert.equal(p.armor, 1);
  assert.equal(state.over, false);

  p.invuln = 0; addHit(); stepGame(state, {}, .01);
  assert.equal(p.hp, 1);
  assert.equal(p.armor, 0);
  assert.equal(state.over, false);

  p.invuln = 0; addHit(); stepGame(state, {}, .01);
  assert.equal(p.hp, 0);
  assert.equal(state.over, true);
  assert.equal(state.toast, '');
});

test('a full armor pickup stays on the ground and requests one shake per contact', () => {
  const state = newTestGame(), p = state.player;
  p.armor = 3;
  state.drops.push({ type: 'vest', x: p.x, y: p.y, life: 30, bob: 0 });

  stepGame(state, {}, .01);
  assert.ok(state.events.includes('armorFull'));
  assert.equal(state.drops.length, 1);
  assert.equal(p.armor, 3);

  stepGame(state, {}, .01);
  assert.equal(state.events.includes('armorFull'), false);

  p.x += 100; stepGame(state, {}, .01);
  p.x -= 100; stepGame(state, {}, .01);
  assert.ok(state.events.includes('armorFull'));
});

test('a full Ultra Instinto pickup stays silent, repeats its shake after leaving, and stays on the ground', () => {
  const state = newTestGame(), p = state.player;
  p.focus = FOCUS_METER_MAX;
  state.drops.push({ type: 'focusCandy', x: p.x, y: p.y, life: 30, bob: 0 });

  stepGame(state, {}, .01);

  assert.ok(state.events.includes('focusFull'));
  assert.equal(state.events.includes('focusCandyPickup'), false);
  assert.equal(state.drops.length, 1);
  assert.equal(p.focus, FOCUS_METER_MAX);

  stepGame(state, {}, .01);
  assert.equal(state.events.includes('focusFull'), false);
  p.x += 100; stepGame(state, {}, .01);
  p.x -= 100; stepGame(state, {}, .01);
  assert.ok(state.events.includes('focusFull'));
  assert.equal(state.events.includes('focusCandyPickup'), false);
});

test('Frenesí regenerates energy at the increased rate', () => {
  const state = newTestGame();
  state.player.energy = 50;
  state.boost = 1;

  stepGame(state, {}, .1);

  assert.equal(state.player.energy, 54);
});

test('the player flamethrower spends one fuel every 0.1 seconds', () => {
  const state = newTestGame(), p = state.player;
  p.owned[8] = true; p.weapon = 8; p.ammo[8] = 10;

  stepGame(state, { attack: true, aimX: 1 }, .01);
  assert.equal(state.playerFlame.growthDuration, .12);
  assert.equal(p.ammo[8], 9);
  stepGame(state, { attack: true, aimX: 1 }, .08);
  assert.equal(p.ammo[8], 9);
  stepGame(state, { attack: true, aimX: 1 }, .02);
  assert.equal(p.ammo[8], 8);
  stepGame(state, { attack: true, aimX: 1 }, .1);

  assert.equal(p.ammo[8], 7);
});

test('the player flamethrower deals one damage to a target every 0.1 seconds', () => {
  const state = newTestGame(), p = state.player, target = {
    kind: 'cop', rankId: 'officer', x: p.x + 100, y: p.y, hp: 20, maxHp: 20, speed: 0, points: 0,
    weaponIndex: null, vehicleType: null, airborne: false, cool: 100, fireRate: 1, shotDamage: 1, contactDamage: 0, windup: 0, angle: 0
  };
  p.owned[8] = true; p.weapon = 8; p.ammo[8] = 10;
  state.enemies.push(target);

  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .01);
  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .1);
  assert.equal(target.hp, 19);
  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .09);
  assert.equal(target.hp, 19);
  stepGame(state, { attack: true, aimX: 1, aimY: 0 }, .011);
  assert.equal(target.hp, 18);
});

test('an exosuit drops a flamethrower with 50 fuel', () => {
  const state = newTestGame(), p = state.player;
  p.x = 1500; p.y = 1500; p.owned[8] = false; p.ammo[8] = 0;
  state.alerted = true;
  defeatEnemyWithRandomValues(state, {
    kind: 'cop', rankId: 'exosuit', rankLabel: 'Soldado exotraje', tier: 6, x: p.x + 25, y: p.y,
    hp: 1, maxHp: 1, speed: 0, points: 9000, weaponIndex: 8, vehicleType: 'exosuit', airborne: false,
    cool: 100, fireRate: 1.25, shotSpeed: 270, shotDamage: 1, contactDamage: 2, windup: 0, angle: 0
  });

  assert.equal(p.owned[8], true);
  assert.equal(p.ammo[8], 50);
});

test('a flamethrower pickup without an explicit amount grants 50 fuel', () => {
  const state = newTestGame(), p = state.player;
  p.owned = Array(WEAPONS.length).fill(false); p.owned[0] = true; p.ammo = Array(WEAPONS.length).fill(0);
  state.drops.push({ type: 'flamethrower', x: p.x, y: p.y, life: 30, bob: 0 });

  stepGame(state, {}, .01);

  assert.equal(p.owned[8], true);
  assert.equal(p.ammo[8], 50);
});

test('a robot pickup grants fifteen laser charges', () => {
  const state = newTestGame(), p = state.player;
  p.x = 1500; p.y = 1500; p.ammo[7] = 0; p.owned[7] = false;
  state.alerted = true;
  defeatEnemyWithRandomValues(state, {
    kind: 'cop', rankId: 'mech', rankLabel: 'Robot', tier: 7, x: p.x + 25, y: p.y,
    hp: 1, maxHp: 1, speed: 0, points: 14000, weaponIndex: null, vehicleType: 'mech', airborne: false,
    cool: 100, fireRate: 1, shotSpeed: 780, shotDamage: 2, contactDamage: 2, windup: 0, angle: 0
  });
  assert.equal(p.owned[7], true);
  assert.equal(p.ammo[7], 15);
});

test('a laser pickup without an explicit amount grants fifteen charges', () => {
  const state = newTestGame(), p = state.player;
  p.owned[7] = false; p.ammo[7] = 0;
  state.drops.push({ type: 'laser', x: p.x, y: p.y, life: 30, bob: 0 });

  stepGame(state, {}, .01);

  assert.equal(p.owned[7], true);
  assert.equal(p.ammo[7], 15);
});

test('police and soldiers receive only their corresponding weapon from ammo fallback', () => {
  for (const [rankId, tier, expected, forbidden] of [
    ['officer', 0, 2, 3],
    ['soldier', 1, 3, 2]
  ]) {
    const state = newTestGame(), p = state.player;
    p.x = 1500; p.y = 1500; p.owned.fill(false); p.owned[0] = true; p.ammo.fill(0);
    state.alerted = true;
    const rankLabel = rankId === 'officer' ? 'Policía' : 'Soldado';
    defeatEnemyWithRandomValues(state, {
      kind: 'cop', rankId, rankLabel, tier, x: p.x + 25, y: p.y,
      hp: 1, maxHp: 1, speed: 0, points: 250, weaponIndex: expected, vehicleType: null, airborne: false,
      cool: 100, fireRate: 1, shotSpeed: 255, shotDamage: 1, contactDamage: 1, windup: 0, angle: 0
    }, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, .99, 0]);
    assert.equal(p.owned[expected], true, `${rankLabel} should give its matching weapon`);
    assert.equal(p.owned[forbidden], false, `${rankLabel} should not give the other weapon`);
  }
});

test('exosuit flame follows the player more slowly without changing its movement or firing cadence', () => {
  const state = newTestGame(), p = state.player;
  const exosuit = {
    kind: 'cop', rankId: 'exosuit', rankLabel: 'Soldado exotraje', x: p.x + 150, y: p.y,
    hp: 22, maxHp: 22, speed: 74, points: 9000, weaponIndex: 8, vehicleType: 'exosuit', airborne: false,
    fireRate: 1.25, shotSpeed: 270, shotDamage: 1, contactDamage: 2, angle: 0, cool: 0, windup: 0
  };
  state.enemies.push(exosuit);

  stepGame(state, {}, .1);

  assert.equal(state.flames.length, 1);
  assert.equal(state.flames[0].growthDuration, .15);
  assert.ok(Math.abs(state.flames[0].angle - exosuit.angle - .16) < 1e-9);
  assert.ok(Math.abs(exosuit.x - (p.x + 142.6)) < .01);
  assert.ok(exosuit.cool > 1.24 && exosuit.cool < 1.36);
});

test('dash prevents damage while it is active', () => {
  const state = newTestGame(), p = state.player;
  p.energy = 100; p.lastMoveX = 1; p.lastMoveY = 0;
  stepGame(state, { dash: true }, .01);
  state.shots.push({ x: p.x - 5, y: p.y, vx: 0, vy: 0, owner: 'cop', damage: 1, projectileType: 'enemyBullet' });
  stepGame(state, {}, .01);
  assert.equal(p.hp, 5);
  assert.ok(!state.events.includes('playerHit'));
});

test('healing restores at most two health and is not consumed at full health', () => {
  const state = newTestGame(), p = state.player;
  p.hp = 3; p.heals = 2;
  stepGame(state, { heal: true }, .01);
  assert.equal(p.hp, 5);
  assert.equal(p.heals, 1);
  stepGame(state, { heal: true }, .01);
  assert.equal(p.hp, 5);
  assert.equal(p.heals, 1);
});

test('pickups grant their resource once and expired drops disappear', () => {
  const state = newTestGame(), p = state.player;
  p.candy = 0; p.owned[2] = false; p.ammo[2] = 0;
  state.drops.push({ type: 'candy', x: p.x, y: p.y, life: 30, bob: 0 });
  stepGame(state, {}, .01);
  assert.equal(p.candy, 1);
  assert.equal(state.drops.length, 0);

  state.drops.push({ type: 'pistol', x: p.x, y: p.y, life: 30, bob: 0 });
  stepGame(state, {}, .01);
  assert.equal(p.owned[2], true);
  assert.equal(p.ammo[2], 8);
  assert.equal(state.drops.length, 0);

  state.drops.push({ type: 'candy', x: 0, y: 0, life: .01, bob: 0 });
  stepGame(state, {}, .02);
  assert.equal(state.drops.length, 0);
  assert.equal(p.candy, 1);
});

test('destroying a UFO releases three temporary alien troops', () => {
  const state = newTestGame(), p = state.player, ufo = { kind: 'alien', rankId: 'ufo', rankLabel: 'OVNI', x: p.x + 25, y: p.y, hp: 2, maxHp: 2, speed: 0, points: 0, vehicleType: 'ufo', airborne: true, angle: 0, cool: 10, windup: 0 };
  state.enemies.push(ufo);
  state.shots.push({ x: ufo.x - 10, y: ufo.y, vx: 1000, vy: 0, owner: 'player', damage: 2, projectileType: 'bullet' });
  stepGame(state, {}, .02);
  const troops = state.enemies.filter(enemy => enemy.rankId === 'alienTroop');
  assert.equal(troops.length, 3);
  assert.ok(troops.every(troop => troop.kind === 'alien' && troop.lifetime === undefined && troop.shotSpeed === 243));
  assert.ok(troops.every(troop => troop.hide === 0));
  assert.ok(troops.every(troop => troop.cool === 1 && troop.spawnProtection === 1));
});

test('UFO dashes move faster and select farther destinations around the player', () => {
  const state = newTestGame(), p = state.player;
  const ufo = { kind: 'alien', rankId: 'ufo', rankLabel: 'OVNI', x: p.x + 900, y: p.y, hp: 30, maxHp: 30, speed: 250, points: 0, vehicleType: 'ufo', airborne: true, angle: 0, cool: 10, windup: 0, dashing: false, dashTimer: .01 };
  state.enemies.push(ufo);
  const originalRandom = Math.random;
  Math.random = () => .999;
  try { stepGame(state, {}, .02) } finally { Math.random = originalRandom }

  const destinationDistance = Math.hypot(ufo.dashTargetX - p.x, ufo.dashTargetY - p.y);
  assert.ok(destinationDistance > 380 && destinationDistance < 410);
  assert.ok(ufo.dashing);
  assert.ok(ufo.dashTimer > .61 && ufo.dashTimer < .63);

  const startX = ufo.x;
  ufo.dashTargetX = ufo.x + 1000; ufo.dashTargetY = ufo.y; ufo.dashTimer = 1;
  stepGame(state, {}, .1);
  assert.ok(Math.abs(ufo.x - startX - 42.5) < .001);
});

test('alien troops pursue and fire glowing projectiles that expire after three seconds', () => {
  const state = newTestGame(), p = state.player;
  const troop = {
    kind: 'alien', rankId: 'alienTroop', x: p.x + 220, y: p.y, hp: 3, maxHp: 3, speed: 70, points: 500, weaponIndex: null, airborne: false,
    fireRate: 1.1, shotSpeed: 243, shotDamage: 1, contactDamage: 0, angle: Math.PI, cool: .01, windup: 0
  };
  state.enemies.push(troop);
  stepGame(state, {}, .02);
  assert.ok(troop.x < p.x + 220);
  const shot = state.shots.find(projectile => projectile.owner === 'alien');
  assert.ok(shot);
  assert.equal(shot.projectileType, 'alienBolt');
  assert.equal(shot.collidesWithBuildings, undefined);
  assert.equal(shot.speed, 243);
  assert.ok(shot.remainingTime > 2.9 && shot.remainingTime <= 3);

  shot.x = 0; shot.y = 0;
  p.x = MAP.width - 200; p.y = MAP.height - 200;
  stepGame(state, {}, 2.6);
  assert.ok(state.shots.includes(shot));
  stepGame(state, {}, .5);
  assert.ok(!state.shots.includes(shot));
});

test('alien projectiles turn toward the player while keeping their speed', () => {
  const state = newTestGame(), p = state.player;
  const shot = { x: p.x - 100, y: p.y + 100, vx: 243, vy: 0, speed: 243, turnRate: 2.4, owner: 'alien', damage: 1, projectileType: 'alienBolt', remainingTime: 2.5 };
  state.shots.push(shot);
  stepGame(state, {}, .1);
  assert.ok(shot.vy < 0);
  assert.ok(Math.abs(Math.hypot(shot.vx, shot.vy) - 243) < 1e-9);
});

test('new alien troops are briefly immune to damage, then can be defeated', () => {
  const state = newTestGame(), p = state.player;
  const troop = {
    kind: 'alien', rankId: 'alienTroop', x: p.x + 220, y: p.y, hp: 3, maxHp: 3, speed: 0, points: 500, airborne: false,
    fireRate: 1.1, shotSpeed: 243, shotDamage: 1, contactDamage: 0, angle: Math.PI, cool: 100, spawnProtection: .8, windup: 0
  };
  state.enemies.push(troop);
  const fireAtTroop = () => state.shots.push({ x: troop.x - 10, y: troop.y, vx: 1000, vy: 0, owner: 'player', damage: 1, projectileType: 'bullet' });

  fireAtTroop(); stepGame(state, {}, .02);
  assert.equal(troop.hp, 3);
  assert.ok(state.enemies.includes(troop));

  stepGame(state, {}, .81);
  fireAtTroop(); stepGame(state, {}, .01);
  assert.equal(troop.hp, 2);
});

test('alien troops do not disappear with time', () => {
  const state = newTestGame(), p = state.player;
  const troop = {
    kind: 'alien', rankId: 'alienTroop', x: p.x + 220, y: p.y, hp: 3, maxHp: 3, speed: 0, points: 500, airborne: false,
    fireRate: 1.1, shotSpeed: 270, shotDamage: 1, contactDamage: 0, angle: Math.PI, cool: 100, windup: 0
  };
  state.enemies.push(troop);
  stepGame(state, {}, 20);
  assert.ok(state.enemies.includes(troop));
});

test('grenade detonation applies distance-scaled radial damage', () => {
  const state = newTestGame(), p = state.player;
  const target = { kind: 'kid', x: p.x + 29, y: p.y, hp: 10, maxHp: 10, speed: 0, waitingAtHouse: true, houseWait: 10, emerging: 0, intangible: false };
  state.enemies.push(target);
  state.shots.push({ x: p.x, y: p.y, vx: 0, vy: 0, owner: 'player', damage: 9, projectileType: 'grenade', explosionRadius: 58, fuse: .01, remainingRange: 300 });
  stepGame(state, {}, .02);
  assert.equal(target.hp, 5);
  assert.ok(state.events.includes('playerExplosion'));
});

test('movement respects map boundaries and normalizes diagonal speed', () => {
  const state = newTestGame(), p = state.player;
  p.x = MAP.width / 2; p.y = MAP.height / 2;
  stepGame(state, { dx: 1, dy: 1 }, .1);
  const diagonalDistance = Math.hypot(p.x - MAP.width / 2, p.y - MAP.height / 2);
  assert.ok(Math.abs(diagonalDistance - 24.3) < .01);

  p.x = WALK_BOUNDS.width - 9; p.y = WALK_BOUNDS.height - 13;
  stepGame(state, { dx: 1, dy: 1 }, .1);
  assert.ok(p.x <= WALK_BOUNDS.width - 9);
  assert.ok(p.y <= WALK_BOUNDS.height - 13);
});

test('player world collision is measured at the feet against buildings', () => {
  const state = newTestGame(), player = state.player, building = state.world.buildings[0];
  state.enemies.length = 0;
  player.x = building.x + building.w / 2;
  player.y = building.collisionBounds.top - 30;

  for (let step = 0; step < 20; step++)stepGame(state, { dx: 0, dy: 1 }, .01);

  assert.ok(player.y > building.collisionBounds.top - 20);
  assert.ok(player.y < building.collisionBounds.top - 16);
});

test('pedestrians navigate around buildings without colliding at their feet', () => {
  const state = newTestGame(), building = state.world.buildings[0], kid = {
    kind: 'kid', x: building.x + building.w / 2, y: building.collisionBounds.top - 40,
    visitX: building.x + building.w / 2, visitY: building.y + building.h + 17, visitBuilding: building, previousBuilding: null, waitingAtHouse: false, goingHome: false, emerging: 0, hide: 0, speed: 34, angle: Math.PI / 2,
    hp: 1, maxHp: 1, houseWait: 100, monsterVariant: 0, cool: 4
  };
  state.player.x = MAP.width - 100; state.player.y = MAP.height - 100; state.enemies = [kid];

  for (let step = 0; step < 90; step++)stepGame(state, {}, .1);

  assert.ok(kid.y > building.collisionBounds.bottom + 5);
  assert.equal(blocked(kid.x, kid.y + PLAYER_FOOT_OFFSET_Y, 23, state.world, 9, 9, MAP.width, MAP.height, 14, 35), false);
});

test('pedestrians reroute around lamp bases instead of stopping in front of them', () => {
  const state = newTestGame(), kid = {
    kind: 'kid', x: 700, y: 200, hp: 1, maxHp: 1, speed: 34, angle: 0,
    emerging: 0, hide: 0, goingHome: true, homeX: 1200, homeY: 700,
    visitX: 1200, visitY: 700, waitingAtHouse: false, houseWait: 10, monsterVariant: 0, cool: 4
  };
  state.player.x = MAP.width - 20; state.player.y = MAP.height - 20; state.enemies = [kid];

  for (let step = 0; step < 1200 && state.enemies.includes(kid); step++)stepGame(state, {}, .05);

  assert.equal(state.enemies.includes(kid), false, `kid stopped ${Math.hypot(kid.x - kid.homeX, kid.y - kid.homeY).toFixed(1)} units from home`);
});

test('ground vehicles reroute around lamp bases while pursuing the player', () => {
  const state = newTestGame(), player = state.player, van = {
    kind: 'cop', rankId: 'van', x: 700, y: 200, hp: 10, maxHp: 10, speed: 108,
    vehicleType: 'van', airborne: false, intangible: false, angle: 0, isPatrol: false,
    pursuing: true, cool: 20, fireRate: 2, weaponIndex: 2, shotSpeed: 250, shotDamage: 1, contactDamage: 1
  };
  player.x = 1200; player.y = 700; player.hp = player.maxHp = 100; state.enemies = [van];

  for (let step = 0; step < 1200 && Math.hypot(van.x - player.x, van.y - player.y) > 40; step++)stepGame(state, {}, .05);

  assert.ok(Math.hypot(van.x - player.x, van.y - player.y) <= 40, `van stopped ${Math.hypot(van.x - player.x, van.y - player.y).toFixed(1)} units from player`);
});

test('pedestrians stay outside the visual footprint of street lamps', () => {
  const state = newTestGame(), lamp = state.world.lamps[0], kid = {
    kind: 'kid', x: lamp.x, y: lamp.y - 25 - PLAYER_FOOT_OFFSET_Y - 20,
    visitX: lamp.x, visitY: lamp.baseY + 40, waitingAtHouse: false, goingHome: false, emerging: 0, hide: 0, speed: 34, angle: Math.PI / 2,
    hp: 1, maxHp: 1, houseWait: 4, monsterVariant: 0, cool: 4
  };
  state.player.x = MAP.width - 100; state.player.y = MAP.height - 100; state.enemies = [kid];

  for (let step = 0; step < 30; step++) {
    stepGame(state, {}, .1);
    const footY = kid.y + PLAYER_FOOT_OFFSET_Y;
    assert.ok(Math.abs(kid.x - lamp.x) >= 30 || footY <= lamp.y - 25 || footY >= lamp.baseY + 25);
  }
});

test('player can move up beside either edge of a lamp base', () => {
  const state = newTestGame(), player = state.player, lamp = state.world.lamps[0];
  state.enemies.length = 0;
  player.x = lamp.x + 12;
  player.y = lamp.baseY - PLAYER_FOOT_OFFSET_Y;
  let previousY = player.y;

  stepGame(state, { dx: 0, dy: -1 }, .01);
  assert.ok(player.y < previousY);

  player.x = lamp.x - 12;
  player.y = lamp.baseY - PLAYER_FOOT_OFFSET_Y;
  previousY = player.y;
  stepGame(state, { dx: 0, dy: -1 }, .01);
  assert.ok(player.y < previousY);
});

test('the UFO shockwave expands slower than the player wave', () => {
  assert.equal(UFO_WAVE_SPEED, 360);
  const state = newTestGame();
  state.shots.length = 0;
  const ufo = {
    kind: 'cop', rankId: 'ufo', x: state.player.x + 200, y: state.player.y, hp: 30, maxHp: 30, speed: 0, points: 0,
    weaponIndex: null, vehicleType: 'ufo', airborne: true, cool: 0, fireRate: 1, shotDamage: 2, contactDamage: 0, windup: .001, angle: 0
  };
  state.enemies.push(ufo);
  stepGame(state, {}, .05);
  const wave = state.shots.find(shot => shot.projectileType === 'ufoWave' && shot.owner === 'ufo');
  assert.ok(wave, 'the UFO releases its wave when its wind-up ends');
  assert.equal(wave.expansionSpeed, UFO_WAVE_SPEED);
});
