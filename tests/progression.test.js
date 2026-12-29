import test from 'node:test';
import assert from 'node:assert/strict';
import { ENEMY_RANKS, KID_POINTS, getAvailableEnemyRanks, createKidMonsterVariants, createGame, startGame, stepGame, awakenPolice, INITIAL_CITY_PATROL_COUNT, REINFORCEMENT_SCORE_STEP, shouldCallReinforcement, activePoliceLimit, getCityPatrolQuota, getCityPatrolTarget, shouldPursuePolice } from '../js/game.js';
import { MAP, blocked, segmentIntersectsBuilding } from '../js/world.js';
import { createWorld } from '../js/world.js';

test('children give fewer points than police', () => {
  assert.equal(KID_POINTS, 50);
  assert.ok(KID_POINTS < ENEMY_RANKS.find(rank => rank.id === 'officer').points);
});

test('the opening ranks unlock gradually and without a sergeant', () => {
  const ids = score => getAvailableEnemyRanks(score, false, false, false).map(rank => rank.id);
  assert.deepEqual(ids(0), ['officer']);
  assert.deepEqual(ids(600), ['officer']);
  assert.deepEqual(ids(1499), ['officer']);
  assert.deepEqual(ids(1500), ['officer', 'soldier']);
  assert.deepEqual(ids(3999), ['officer', 'soldier']);
  assert.deepEqual(ids(4000), ['officer', 'soldier', 'patrol']);
  assert.ok(!ENEMY_RANKS.some(rank => rank.id === 'sergeant'));
});

test('later ranks unlock in ascending stages', () => {
  const thresholds = ENEMY_RANKS.slice(1).map(rank => rank.minScore);
  assert.deepEqual(thresholds, [1500, 4000, 7000, 11000, 16000, 24000, 35000, 50000, 70000]);
  assert.ok(thresholds.every((threshold, index) => index === 0 || threshold > thresholds[index - 1]));
});

test('groups of children keep their size and use distinct monster variants', () => {
  for (let count = 1; count <= 3; count++) {
    const variants = createKidMonsterVariants(count);
    assert.equal(variants.length, count);
    assert.equal(new Set(variants).size, count);
    assert.ok(variants.every(variant => variant >= 0 && variant < 4));
  }
});

test('the initial city has fewer patrols and score, not time, gates reinforcements', () => {
  const state = createGame(createWorld());
  startGame(state);
  assert.equal(state.enemies.filter(enemy => enemy.kind === 'cop' && enemy.isPatrol).length, INITIAL_CITY_PATROL_COUNT);
  assert.equal(INITIAL_CITY_PATROL_COUNT, 6);
  const copsBeforeAlert = state.enemies.filter(enemy => enemy.kind === 'cop').length;
  awakenPolice(state);
  assert.equal(state.alerted, true);
  assert.equal(state.enemies.filter(enemy => enemy.kind === 'cop').length, copsBeforeAlert);
  assert.equal(REINFORCEMENT_SCORE_STEP, 500);
  assert.equal(shouldCallReinforcement(50, 500), false);
  assert.equal(shouldCallReinforcement(500, 500), true);
  assert.equal(activePoliceLimit(50), 6);
  assert.equal(activePoliceLimit(500), 7);
  assert.equal(activePoliceLimit(27000), 60);
});

test('city coverage grows from one to three assigned officers earlier', () => {
  assert.equal(getCityPatrolTarget(0), 6);
  assert.equal(getCityPatrolTarget(1500), 24);
  assert.equal(getCityPatrolQuota(2499), 0);
  assert.equal(getCityPatrolQuota(2500), 1);
  assert.equal(getCityPatrolTarget(2500), 48);
  assert.equal(getCityPatrolQuota(4999), 1);
  assert.equal(getCityPatrolQuota(5000), 2);
  assert.equal(getCityPatrolTarget(5000), 96);
  assert.equal(getCityPatrolQuota(14999), 2);
  assert.equal(getCityPatrolQuota(15000), 2);
  assert.equal(getCityPatrolTarget(15000), 96);
  assert.equal(getCityPatrolQuota(19999), 2);
  assert.equal(getCityPatrolQuota(20000), 3);
  assert.equal(getCityPatrolTarget(20000), 144);
  assert.equal(getCityPatrolQuota(300000), 3);
});

test('police pursue by proximity and disengage after falling behind', () => {
  assert.equal(shouldPursuePolice(false, MAP.block * 2), true);
  assert.equal(shouldPursuePolice(false, MAP.block * 2 + 1), false);
  assert.equal(shouldPursuePolice(true, MAP.block * 3), true);
  assert.equal(shouldPursuePolice(true, MAP.block * 3 + 1), false);
});

test('ground mechs cannot pass through rooftops', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;
  const state = createGame(world);
  startGame(state, { testMode: true });
  state.enemies.length = 0;
  state.player.x = bounds.right + 100;
  state.player.y = (bounds.top + bounds.bottom) / 2;
  const mech = {
    kind: 'cop', rankId: 'mech', vehicleType: 'mech', x: bounds.left - 50, y: state.player.y, speed: 62, hp: 34, maxHp: 34,
    weaponIndex: null, airborne: false, intangible: false, cool: 10, windup: 0, angle: 0, fireRate: 2.1, shotDamage: 2, contactDamage: 2
  };
  state.enemies.push(mech);
  stepGame(state, {}, 1);
  assert.equal(blocked(mech.x, mech.y, 38, world), false);
  assert.ok(mech.x <= bounds.left - 38);
});

test('ground enemies choose a detour when a building blocks their route to the player', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;
  const state = createGame(world);
  startGame(state, { testMode: true });
  state.enemies.length = 0;
  state.player.x = bounds.right + 100;
  state.player.y = (bounds.top + bounds.bottom) / 2;
  const mech = {
    kind: 'cop', rankId: 'mech', vehicleType: 'mech', x: bounds.left - 50, y: state.player.y, speed: 62, hp: 34, maxHp: 34,
    weaponIndex: null, airborne: false, intangible: false, cool: 10, windup: 0, angle: 0, fireRate: 2.1, shotDamage: 2, contactDamage: 2
  };
  state.enemies.push(mech);

  stepGame(state, {}, .04);

  assert.ok(mech.detourTarget);
  for (let i = 0; i < 400; i++) stepGame(state, {}, .04);
  assert.equal(blocked(mech.x, mech.y, 38, world), false);
  assert.ok(mech.x > bounds.right);
});

test('player can redirect the dash before it ends', () => {
  const state = createGame(createWorld());
  startGame(state, { testMode: true });
  stepGame(state, { dx: 1, dy: 0, dash: true }, .01);
  const xDuringDash = state.player.x, yDuringDash = state.player.y;
  stepGame(state, { dx: 0, dy: 1 }, .03);
  assert.equal(state.player.x, xDuringDash);
  assert.ok(state.player.y > yDuringDash);
});

test('ground enemy shots are marked to stop at buildings while airborne shots pass through', () => {
  const shooters = [
    { rankId: 'officer', weaponIndex: 2, vehicleType: null },
    { rankId: 'soldier', weaponIndex: 3, vehicleType: null },
    { rankId: 'patrol', weaponIndex: 2, vehicleType: 'patrol' },
    { rankId: 'van', weaponIndex: 6, vehicleType: 'van' },
    { rankId: 'tank', weaponIndex: 4, vehicleType: 'tank' },
    { rankId: 'helicopter', weaponIndex: 6, vehicleType: 'helicopter', airborne: true }
  ];
  for (const shooter of shooters) {
    const state = createGame(createWorld());
    startGame(state, { testMode: true });
    state.enemies.push({
      kind: 'cop', ...shooter, x: state.player.x - 100, y: state.player.y, speed: 0, hp: 5, maxHp: 5,
      intangible: false, isPatrol: false, pursuing: true, cool: 0, fireRate: 1, shotSpeed: 255, shotDamage: 1, windup: 0, angle: 0,
      airborne: shooter.airborne ?? false
    });
    stepGame(state, {}, .01);
    assert.ok(state.shots.length > 0, `${shooter.rankId} should fire during the test`);
    assert.ok(state.shots.every(shot => shot.collidesWithBuildings === !shooter.airborne), `${shooter.rankId} building collision should follow whether it is airborne`);
  }
});

test('building-colliding bullets are removed when their path crosses a house', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;
  const state = createGame(world);
  startGame(state, { testMode: true });
  state.player.x = MAP.width - 100; state.player.y = MAP.height - 100;
  state.shots.push({
    x: bounds.left - 10, y: (bounds.top + bounds.bottom) / 2, vx: 800, vy: 0, owner: 'cop', damage: 1,
    projectileType: 'enemyBullet', collidesWithBuildings: true
  });
  stepGame(state, {}, .05);
  assert.equal(state.shots.length, 0);
});

test('alien bolts pass through houses', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;
  const state = createGame(world);
  startGame(state, { testMode: true });
  state.player.x = MAP.width - 100; state.player.y = MAP.height - 100;
  const shot = { x: bounds.left - 10, y: (bounds.top + bounds.bottom) / 2, vx: 5000, vy: 0, speed: 5000, turnRate: 0, owner: 'alien', damage: 1, projectileType: 'alienBolt', remainingTime: 2 };
  state.shots.push(shot);
  stepGame(state, {}, .04);
  assert.ok(state.shots.includes(shot));
  assert.ok(shot.x > bounds.right);
});

test('player pistol, shotgun, bazooka, grenade and machine-gun shots stop at houses', () => {
  const weapons = [{ index: 2, event: 'pistolShot' }, { index: 3, event: 'shotgunShot' }, { index: 4, event: 'bazookaShot' }, { index: 5, event: 'grenadeThrow' }, { index: 6, event: 'machinegunShot' }];
  for (const weapon of weapons) {
    const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;
    const state = createGame(world);
    startGame(state, { testMode: true });
    state.player.x = bounds.left - 32;
    state.player.y = (bounds.top + bounds.bottom) / 2;
    state.player.fx = 1; state.player.fy = 0;
    stepGame(state, { weapon: weapon.index }, .01);
    stepGame(state, { attack: true }, .05);
    assert.ok(state.events.includes(weapon.event), `${weapon.event} should fire during the test`);
    assert.equal(state.shots.length, 0, `${weapon.event} bullets should stop at the house`);
    assert.equal(state.events.includes('playerExplosion'), weapon.index === 4 || weapon.index === 5, `${weapon.event} explosive impact should create an explosion at the house`);
  }
});

test('player laser cannot hit an enemy through a house', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;
  const state = createGame(world);
  startGame(state, { testMode: true });
  state.player.x = bounds.left - 32;
  state.player.y = building.y + 10;
  state.player.fx = 1; state.player.fy = 0;
  const enemy = { kind: 'kid', x: bounds.right + 40, y: state.player.y, hp: 10, maxHp: 10, intangible: false, speed: 0 };
  state.enemies.push(enemy);
  stepGame(state, { weapon: 7 }, .01);
  stepGame(state, { attack: true }, .05);
  assert.equal(enemy.hp, 10);
});

test('player flamethrower cannot hit an enemy through a house', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;
  const state = createGame(world);
  startGame(state, { testMode: true });
  state.player.x = bounds.left - 32;
  state.player.y = building.y + 10;
  state.player.fx = 1; state.player.fy = 0;
  state.player.owned[8] = true; state.player.ammo[8] = 2;
  const enemy = { kind: 'kid', x: bounds.right + 40, y: state.player.y, hp: 10, maxHp: 10, intangible: false, speed: 0 };
  state.enemies.push(enemy);
  stepGame(state, { weapon: 8 }, .01);
  stepGame(state, { attack: true }, .05);
  assert.equal(enemy.hp, 10);
});

test('ground enemy laser stops at a house before reaching the player', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;
  const state = createGame(world);
  startGame(state, { testMode: true });
  const source = { x: bounds.left - 30, y: building.y + 10 };
  state.player.x = bounds.right + 40;
  state.player.y = source.y;
  state.shots.push({ x: source.x, y: source.y, vx: 1, vy: 0, beamLength: MAP.width, beamDistance: MAP.width, beamFilled: true, remainingTime: .5, owner: 'cop', damage: 2, projectileType: 'laser', sourceActor: source, hitTargets: new Set(), collidesWithBuildings: true });
  stepGame(state, {}, .01);
  assert.equal(state.player.hp, state.player.maxHp);
});

test('building spatial lookup matches the full-map collision checks', () => {
  const world = createWorld(), fallbackWorld = { buildings: world.buildings };
  for (const building of world.buildings) {
    const bounds = building.collisionBounds, centerX = (bounds.left + bounds.right) / 2, centerY = (bounds.top + bounds.bottom) / 2;
    assert.equal(blocked(centerX, centerY, 1, world), blocked(centerX, centerY, 1, fallbackWorld));
    assert.equal(segmentIntersectsBuilding(bounds.left - 5, centerY, bounds.right + 5, centerY, world, 2),
      segmentIntersectsBuilding(bounds.left - 5, centerY, bounds.right + 5, centerY, fallbackWorld, 2));
  }
});

test('auto-aim keeps selecting the nearest visible enemy', () => {
  const state = createGame(createWorld());
  startGame(state, { testMode: true });
  const near = { kind: 'kid', x: state.player.x + 100, y: state.player.y, hp: 1, maxHp: 1, speed: 34, emerging: 0, hide: 0, intangible: false, waitingAtHouse: true, houseWait: 5 };
  const far = { ...near, x: state.player.x + 200 };
  state.enemies.push(far, near);
  stepGame(state, { autoAim: true }, .01);
  assert.equal(state.autoAimTarget, near);
  assert.ok(state.player.fx > .99);
});

test('auto-aim tracks specters while player shots leave them unharmed', () => {
  const state = createGame(createWorld());
  startGame(state, { testMode: true });
  const specter = { kind: 'specter', rankId: 'specter', x: state.player.x + 100, y: state.player.y, hp: 1, maxHp: 1, speed: 34, emerging: 0, hide: 0, intangible: true, vehicleType: 'specter' };
  state.player.weapon = 2; state.player.owned[2] = true; state.player.ammo[2] = 2;
  state.enemies.push(specter);
  stepGame(state, { autoAim: true, attack: true }, .01);
  assert.equal(state.autoAimTarget, specter);
  assert.ok(state.player.fx > .99);
  for (let i = 0; i < 80; i++) stepGame(state, { autoAim: true }, .05);
  assert.equal(specter.hp, 1);
});
