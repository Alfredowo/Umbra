import test from 'node:test';
import assert from 'node:assert/strict';
import { updateResourceOrder } from '../js/hud-resources.js';

test('resource items keep acquisition order and append again when reacquired', () => {
  let order = [];
  order = updateResourceOrder(order, [
    { id: 'candy', count: 1 }, { id: 'wave', count: 0 }, { id: 'heal', count: 1 }
  ]);
  assert.deepEqual(order, ['candy', 'heal']);

  order = updateResourceOrder(order, [
    { id: 'candy', count: 1 }, { id: 'wave', count: 1 }, { id: 'heal', count: 1 }
  ]);
  assert.deepEqual(order, ['candy', 'heal', 'wave']);

  order = updateResourceOrder(order, [
    { id: 'candy', count: 0 }, { id: 'wave', count: 1 }, { id: 'heal', count: 1 }
  ]);
  assert.deepEqual(order, ['heal', 'wave']);

  order = updateResourceOrder(order, [
    { id: 'candy', count: 1 }, { id: 'wave', count: 1 }, { id: 'heal', count: 1 }
  ]);
  assert.deepEqual(order, ['heal', 'wave', 'candy']);
});
