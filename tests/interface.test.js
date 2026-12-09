import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

const styles = await readFile(new URL('../styles.css', import.meta.url), 'utf8');
const html = await readFile(new URL('../index.html', import.meta.url), 'utf8');

test('start screen omits the Halloween subtitle and U mark', () => {
  const startScreen = html.match(/<section class="start-screen"[\s\S]*?<\/section>/)?.[0];
  assert.ok(startScreen);
  assert.doesNotMatch(startScreen, /UNA NOCHE DE HALLOWEEN|title-mark|>\s*U\s*</i);
});

test('death screen omits the end-of-night label', () => {
  const endScreen = html.match(/<section class="end-screen"[\s\S]*?<\/section>/)?.[0];
  assert.ok(endScreen);
  assert.doesNotMatch(endScreen, /FIN DE LA NOCHE/i);
});

test('full armor and Ultra Instinto feedback share a subtle shake', () => {
  assert.match(styles, /\.armor-icons\.full-shake,\s*\.focus-meter\.full-shake\s*\{\s*animation: full-resource-shake/);
  const animation = styles.match(/@keyframes full-resource-shake\s*\{([\s\S]*?)\n\}/)?.[1];
  assert.ok(animation);
  const amplitudes = [...animation.matchAll(/translateX\((-?[\d.]+)px\)/g)].map(([, value]) => Math.abs(Number(value)));
  assert.ok(amplitudes.length > 0 && Math.max(...amplitudes) <= .7);
  const rotations = [...animation.matchAll(/rotate\((-?[\d.]+)deg\)/g)].map(([, value]) => Math.abs(Number(value)));
  assert.ok(rotations.length > 0 && Math.max(...rotations) <= .5);
});

test('death screen uses a lighter red overlay than the previous purple overlay', () => {
  const endScreen = styles.match(/\.end-screen\s*\{\s*background:\s*radial-gradient\(([^;]*)\)/)?.[1];
  assert.ok(endScreen);
  const colors = [...endScreen.matchAll(/rgba\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*,\s*([\d.]+)\s*\)/g)];
  assert.equal(colors.length, 2);
  assert.ok(colors.every(([, red, green, blue]) => Number(red) > Number(green) && Number(red) > Number(blue)));
  assert.deepEqual(colors.map(([, , , , alpha]) => Number(alpha)), [.18, .26]);
  assert.ok(colors.every(([, , , , alpha]) => Number(alpha) < .3));
});
