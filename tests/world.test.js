import test from 'node:test';
import assert from 'node:assert/strict';
import { MAP, PLAYER_FOOT_OFFSET_Y, LAMP_BASE_COLLISION_SIZE, buildingExit, blocked, createWorld } from '../js/world.js';

test('houses fill a 2 by 2 layout per block without rotating the lower row', () => {
  const world = createWorld();
  const buildings = world.buildings.filter(building => building.blockX === 0 && building.blockY === 0);

  assert.equal(buildings.length, 4);
  assert.ok(buildings.every(building => building.frontage === 'south'));
  assert.equal(new Set(buildings.map(building => building.x)).size, 2);
  assert.equal(new Set(buildings.map(building => building.y)).size, 2);
  assert.deepEqual([...new Set(buildings.map(building => building.x))].sort((a, b) => a - b), [220, 412]);
  for (const rowY of new Set(buildings.map(building => building.y))) {
    const row = buildings.filter(building => building.y === rowY).sort((a, b) => a.x - b.x);
    assert.equal(row.length, 2);
    assert.ok(row[0].x < row[1].x);
  }
  assert.ok(buildings.every(building => Number.isInteger(building.facadeIndex) && building.facadeIndex >= 0 && building.facadeIndex < 4));
});

test('house body blocks the player while the front step remains reachable', () => {
  const world = createWorld();

  for (const building of world.buildings) {
    assert.ok(blocked(building.x + building.w / 2, building.y + building.h / 2, 8, world));
    assert.ok(blocked(building.x + 4, building.y + building.h / 2, 8, world));
    const exit = buildingExit(building);
    assert.ok(!blocked(exit.x, exit.y, 8, world));
  }
});

test('building collision starts lower than the roof edge to let the player tuck behind it', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;

  assert.equal(bounds.top, building.y + 32);
  assert.ok(!blocked(building.x + building.w / 2, bounds.top - 6, 1, world));
  assert.ok(blocked(building.x + building.w / 2, bounds.top + 6, 1, world));
});

test('building collision leaves a little room along each right edge', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;

  assert.equal(bounds.right, building.x + building.w - 8);
  assert.ok(blocked(bounds.right + 4, (bounds.top + bounds.bottom) / 2, 8, world));
  assert.ok(!blocked(bounds.right + 8, (bounds.top + bounds.bottom) / 2, 8, world));
});

test('building collision is slightly inset along each left edge', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;

  assert.equal(bounds.left, building.x + 1);
  assert.ok(blocked(bounds.left - 4, (bounds.top + bounds.bottom) / 2, 8, world));
  assert.ok(!blocked(bounds.left - 9, (bounds.top + bounds.bottom) / 2, 8, world));
});

test('building collision extends lower to catch the player feet at the back edge', () => {
  const world = createWorld(), building = world.buildings[0], bounds = building.collisionBounds;

  assert.equal(bounds.bottom, building.y + building.h - 8);
  assert.ok(blocked(building.x + building.w / 2, bounds.bottom - 2, 5, world));
  assert.ok(!blocked(building.x + building.w / 2, bounds.bottom + 6, 5, world));
});

test('lamp collision is limited to its base, with upper posts raised to the block corner', () => {
  const world = createWorld(), lamp = world.lamps[0];

  assert.equal(lamp.y, MAP.street + 43);
  assert.equal(lamp.baseY, MAP.street + 64);
  assert.deepEqual(LAMP_BASE_COLLISION_SIZE, { width: 22, height: 22 });
  assert.ok(blocked(lamp.x, lamp.baseY, 0, world));
  assert.ok(!blocked(lamp.x, lamp.baseY - 20, 0, world));
  assert.ok(blocked(lamp.x + 10, lamp.baseY, 0, world));
  assert.ok(blocked(lamp.x - 10, lamp.baseY, 0, world));
  assert.ok(!blocked(lamp.x + 12, lamp.baseY, 0, world));
  assert.ok(!blocked(lamp.x - 12, lamp.baseY, 0, world));
  assert.equal(PLAYER_FOOT_OFFSET_Y, 12);
});

test('pumpkins and shrubs decorate the grass without adding collisions', () => {
  const world = createWorld(), secondWorld = createWorld();

  assert.equal(world.decorations.length, MAP.width / MAP.block * MAP.height / MAP.block * 2);
  assert.equal(world.decorations.filter(item => item.kind === 'pumpkin').length, world.decorations.length / 2);
  assert.equal(world.decorations.filter(item => item.kind === 'shrub').length, world.decorations.length / 2);
  assert.ok(world.decorations.every(item => !blocked(item.x, item.y, 1, world)));
  assert.notDeepEqual(world.decorations, secondWorld.decorations);
});

test('city generation no longer places trees', () => {
  const world = createWorld();

  assert.deepEqual(world.trees, []);
});

test('garden grass patches sit beneath each facade and remain inside the block', () => {
  const world = createWorld();

  assert.equal(world.gardens.length, world.buildings.length);
  for (const building of world.buildings) {
    const garden = world.gardens.find(patch => patch.buildingId === building.id);
    assert.ok(garden);
    assert.ok(garden.x <= building.x && garden.x + garden.w >= building.x + building.w);
    assert.ok(garden.y <= building.y && garden.y + garden.h >= building.y + building.h);
    assert.ok(garden.x % MAP.block > MAP.street && garden.x % MAP.block + garden.w < MAP.block);
    assert.ok(garden.y % MAP.block > MAP.street && garden.y % MAP.block + garden.h < MAP.block);
  }
});
