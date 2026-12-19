import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';

const styles = await readFile(new URL('../styles.css', import.meta.url), 'utf8');
const html = await readFile(new URL('../index.html', import.meta.url), 'utf8');
const main = await readFile(new URL('../js/main.js', import.meta.url), 'utf8');

test('main menu uses larger controls and preserves a compact test-room panel', () => {
  assert.match(styles, /\.menu-actions\s*\{[^}]*width:\s*min\(320px,\s*90vw\)/s);
  assert.match(styles, /\.start-screen \.start-button,\s*\.start-screen \.menu-button\s*\{[^}]*min-height:\s*58px/s);
  assert.match(styles, /\.test-tools\s*\{[^}]*width:\s*min\(280px,\s*calc\(100vw - 36px\)\)/s);
});

test('test-room generation releases keyboard focus after activating Generate', () => {
  assert.match(main, /function generateTestEnemies\(\)\s*\{[^}]*ui\.spawnTest\.blur\(\)/s);
});

test('consumable counters use icons in the top HUD instead of text labels in the lower inventory', () => {
  const vitals = html.match(/<section class="vitals">([\s\S]*?)<\/section>/)?.[1];
  const inventory = html.match(/<section class="inventory">([\s\S]*?)<\/section>/)?.[1];

  assert.ok(vitals);
  assert.ok(inventory);
  assert.match(vitals, /id="resource-items"/);
  assert.doesNotMatch(inventory, /candy-count|ufo-wave-count|heal-count|DULCES|ONDAS EXPANSIVAS|CURACIONES/);
  assert.match(main, /ui\.candy\.textContent\s*=\s*['"]x ['"]\s*\+\s*p\.candy/);
  assert.match(main, /ui\.ufoWaves\.textContent\s*=\s*['"]x ['"]\s*\+\s*p\.ufoWaves/);
  assert.match(main, /ui\.heals\.textContent\s*=\s*['"]x ['"]\s*\+\s*p\.heals/);
  assert.match(html, /id="candy-item"[^>]*\shidden/);
  assert.match(html, /id="ufo-wave-item"[^>]*\shidden/);
  assert.match(html, /id="heal-item"[^>]*\shidden/);
  assert.match(main, /ui\.candyItem\.hidden\s*=\s*p\.candy\s*<=\s*0/);
  assert.match(main, /ui\.ufoWaveItem\.hidden\s*=\s*p\.ufoWaves\s*<=\s*0/);
  assert.match(main, /ui\.healItem\.hidden\s*=\s*p\.heals\s*<=\s*0/);
  assert.match(main, /syncResourceItemOrder\(p\)/);
  assert.match(main, /for \(const id of resourceItemOrder\) ui\.resourceItems\.append\(itemById\[id\]\)/);
  assert.equal((main.match(/resetResourceItemOrder\(\);/g) || []).length, 3);
  assert.match(styles, /\.resource-items\s*\{[^}]*justify-content:\s*flex-start/s);
  assert.match(styles, /\.resource-item\s*\{[^}]*flex:\s*0 0 auto/s);
  assert.equal((vitals.match(/class="resource-icon" width="32" height="32"/g) || []).length, 3);
  assert.match(main, /context\.drawImage\(ART\.pickups, tileSize \* index/);
  assert.match(main, /context\.arc\(wave\.width \/ 2, wave\.height \/ 2/);
});

test('vitals HUD keeps the energy bar without status or percentage labels', () => {
  const vitals = html.match(/<section class="vitals">([\s\S]*?)<\/section>/)?.[1];

  assert.ok(vitals);
  assert.match(vitals, /id="energy-fill"/);
  assert.doesNotMatch(vitals, /ESTADO|ENERGÍA|energy-value/);
  assert.doesNotMatch(main, /ui\.energy\.textContent/);
});

test('consumable HUD icons mirror horizontally like the armor icons', () => {
  assert.match(styles, /\.resource-icon\s*\{[^}]*transform:\s*scaleX\(-1\)/s);
  assert.match(styles, /\.resource-icon\s*\{[^}]*width:\s*32px;[^}]*height:\s*32px/s);
  assert.match(styles, /#heal-icon\s*\{\s*position:\s*relative;\s*top:\s*-3px/);
});

test('lower equipment panel is headed ARMAS without a selected-weapon label', () => {
  const inventory = html.match(/<section class="inventory">([\s\S]*?)<\/section>/)?.[1];

  assert.ok(inventory);
  assert.match(inventory, /class="eyebrow">ARMAS<\/div>/);
  assert.doesNotMatch(inventory, /id="weapon"|owned-weapons-label/);
  assert.doesNotMatch(main, /ui\.weapon\.textContent/);
  assert.match(styles, /\.owned-weapons\s*\{[^}]*margin-top:\s*8px/s);
});

test('weapon list sits under the upper-left HUD and appends weapons downward', () => {
  const stack = html.match(/<div class="left-hud-stack">([\s\S]*?)<\/div>\s*<section class="score-box">/)?.[1];

  assert.ok(stack);
  assert.ok(stack.indexOf('<section class="vitals">') < stack.indexOf('<section class="inventory">'));
  assert.match(styles, /\.left-hud-stack\s*\{[^}]*display:\s*flex;[^}]*flex-direction:\s*column/s);
  assert.match(styles, /\.owned-weapons-list\s*\{[^}]*grid-template-columns:\s*1fr/s);
  assert.match(main, /ui\.weaponList\.append\(row\)/);
});

test('test room is visible and reachable only on local hosts', () => {
  assert.match(main, /const localTestRoom = \['localhost', '127\.0\.0\.1', '::1'\]\.includes\(location\.hostname\)/);
  assert.match(main, /ui\.openTest\.hidden = !localTestRoom/);
  assert.match(main, /if \(localTestRoom\) ui\.openTest\.addEventListener\('click', \(\) => begin\(\{ testMode: true \}\)\)/);
  assert.match(main, /ui\.openTest\.disabled = !localTestRoom/);
});

test('pause menu matches Godot actions and Escape or P toggles pause', () => {
  const pauseScreen = html.match(/<section class="pause-screen"[\s\S]*?<\/section>/)?.[0];
  assert.ok(pauseScreen);
  assert.match(pauseScreen, /id="pause-resume"[^>]*>REANUDAR<\/button>/);
  assert.match(pauseScreen, /id="pause-restart"[^>]*>REINICIAR PARTIDA<\/button>/);
  assert.match(pauseScreen, /id="pause-menu"[^>]*>MENÚ PRINCIPAL<\/button>/);
  assert.match(pauseScreen, /id="pause-settings"[^>]*>AJUSTES<\/button>/);
  assert.match(pauseScreen, /ESC(?:APE)?\s*(?:\/|O)\s*P/i);
  assert.match(main, /\['Escape',\s*'KeyP'\]\.includes\(e\.code\)/);
  assert.match(main, /ui\.pauseResume\.addEventListener\('click',\s*\(\)\s*=>\s*setPaused\(false\)\)/);
  assert.match(main, /ui\.pauseRestart\.addEventListener\('click',\s*\(\)\s*=>\s*begin\(\{ testMode: state\.testMode \}\)\)/);
  assert.match(main, /ui\.pauseMenu\.addEventListener\('click',\s*leaveToMenu\)/);
});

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

test('central power indicators show only their title and a bar, with no status text', () => {
  const boost = html.match(/<div class="boost-indicator"[\s\S]*?<\/div>\s*<\/div>/)?.[0] ?? '';
  const focus = html.match(/<div id="focus-meter"[\s\S]*?<\/div>\s*<\/div>\s*(?=<\/div>)/)?.[0] ?? '';
  assert.match(boost, /<span>FRENESÍ<\/span>/);
  assert.match(focus, /<span>ULTRA INSTINTO<\/span>/);
  assert.doesNotMatch(html, /focus-value|focus-mode|SUBIDÓN|RECOGE DULCE ESPECIAL/);
  assert.doesNotMatch(main, /focusValue|focusMode|ULTRA INSTINTO ACTIVO|MANTÉN SHIFT/);
});
