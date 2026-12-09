import test from 'node:test';
import assert from 'node:assert/strict';
import {MAP,buildingExit,blocked,createWorld} from '../js/world.js';

test('houses fill a 2 by 2 layout per block without rotating the lower row',()=>{
  const world=createWorld();
  const buildings=world.buildings.filter(building=>building.blockX===0&&building.blockY===0);

  assert.equal(buildings.length,4);
  assert.ok(buildings.every(building=>building.frontage==='south'));
  assert.equal(new Set(buildings.map(building=>building.x)).size,2);
  assert.equal(new Set(buildings.map(building=>building.y)).size,2);
  for(const rowY of new Set(buildings.map(building=>building.y))){
    const row=buildings.filter(building=>building.y===rowY).sort((a,b)=>a.x-b.x);
    assert.equal(row.length,2);
    assert.ok(row[0].x<row[1].x);
  }
  assert.ok(buildings.every(building=>Number.isInteger(building.facadeIndex)&&building.facadeIndex>=0&&building.facadeIndex<4));
});

test('house body blocks the player while the front step remains reachable',()=>{
  const world=createWorld();

  for(const building of world.buildings){
    assert.ok(blocked(building.x+building.w/2,building.y+building.h/2,8,world));
    assert.ok(blocked(building.x+4,building.y+building.h/2,8,world));
    const exit=buildingExit(building);
    assert.ok(!blocked(exit.x,exit.y,8,world));
  }
});

test('autumn trees stay in the yard away from roads and grow beyond old props',()=>{
  const world=createWorld();

  assert.ok(world.trees.length>0);
  assert.equal(world.trees.length,world.buildings.length);
  assert.ok(world.trees.every(tree=>tree.r>=32));
  assert.ok(world.trees.every(tree=>tree.x%MAP.block-tree.r>MAP.street));
  assert.ok(world.trees.every(tree=>tree.x%MAP.block+tree.r<MAP.block));
  assert.ok(world.trees.every(tree=>tree.y%MAP.block-tree.r>MAP.street));
  assert.ok(world.trees.every(tree=>tree.y%MAP.block+tree.r<MAP.block));
});

test('garden grass patches sit beneath each facade and remain inside the block',()=>{
  const world=createWorld();

  assert.equal(world.gardens.length,world.buildings.length);
  for(const building of world.buildings){
    const garden=world.gardens.find(patch=>patch.buildingId===building.id);
    assert.ok(garden);
    assert.ok(garden.x<=building.x&&garden.x+garden.w>=building.x+building.w);
    assert.ok(garden.y<=building.y&&garden.y+garden.h>=building.y+building.h);
    assert.ok(garden.x%MAP.block>MAP.street&&garden.x%MAP.block+garden.w<MAP.block);
    assert.ok(garden.y%MAP.block>MAP.street&&garden.y%MAP.block+garden.h<MAP.block);
  }
});
