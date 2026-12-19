import { createWorld, MAP, WALK_BOUNDS } from './world.js';
import { createGame, stepGame, startGame, returnToMenu, spawnTestEnemies, TEST_ENEMIES, WEAPONS, CANDY_BOOST_DURATION, FOCUS_METER_MAX } from './game.js';
import { render, WORLD_ZOOM, cameraPosition, artReady, onArtProgress, ART } from './renderer.js';
import { AudioSfx } from './audio.js';
import { updateResourceOrder } from './hud-resources.js';

const canvas = document.querySelector('#world'), ctx = canvas.getContext('2d');
const gameElement = document.querySelector('#game'), aimCursor = document.querySelector('#aim-cursor');
const world = createWorld(), state = createGame(world), audio = new AudioSfx();
const down = new Set(), pressed = new Set();
const pointer = { x: innerWidth / 2, y: innerHeight / 2 };
let mouseAttack = false, mouseAttackQueued = false, mouseAutoAim = false, weaponDelta = 0;
function clearHeldInput() { down.clear(); pressed.clear(); mouseAttack = false; mouseAttackQueued = false; mouseAutoAim = false; weaponDelta = 0 }
const ui = {
  startScreen: document.querySelector('#start-screen'), pause: document.querySelector('#pause-screen'), end: document.querySelector('#end-screen'), testTools: document.querySelector('#test-tools'), mapFog: document.querySelector('#map-fog'),
  start: document.querySelector('#start'), restart: document.querySelector('#restart'), pauseResume: document.querySelector('#pause-resume'), pauseRestart: document.querySelector('#pause-restart'), pauseMenu: document.querySelector('#pause-menu'), openTest: document.querySelector('#open-test'), testEnemy: document.querySelector('#test-enemy'), testCount: document.querySelector('#test-count'), spawnTest: document.querySelector('#spawn-test'), resetTest: document.querySelector('#reset-test'), exitTest: document.querySelector('#exit-test'), testMessage: document.querySelector('#test-message'), loading: document.querySelector('#assets-loading'), loadingText: document.querySelector('#asset-status'), loadingCount: document.querySelector('#asset-count'), loadingProgress: document.querySelector('#asset-progress'), reloadAssets: document.querySelector('#asset-retry'), openSettings: document.querySelector('#open-settings'), pauseSettings: document.querySelector('#pause-settings'), closeSettings: document.querySelector('#close-settings'), settingsScreen: document.querySelector('#settings-screen'), endCopy: document.querySelector('#end-copy'), finalScore: document.querySelector('#final-score'), boost: document.querySelector('#boost-indicator'), boostFill: document.querySelector('#boost-fill'), sugarGlow: document.querySelector('#sugar-glow'), ultraGlow: document.querySelector('#ultra-glow'),
  musicVolume: document.querySelector('#music-volume'), effectsVolume: document.querySelector('#effects-volume'), masterVolume: document.querySelector('#master-volume'),
  musicVolumeValue: document.querySelector('#music-volume-value'), effectsVolumeValue: document.querySelector('#effects-volume-value'), masterVolumeValue: document.querySelector('#master-volume-value'),
  hearts: document.querySelector('#hearts'), armorIcons: document.querySelector('#armor-icons'), fill: document.querySelector('#energy-fill'),
  focusMeter: document.querySelector('#focus-meter'), focusValue: document.querySelector('#focus-value'), focusFill: document.querySelector('#focus-fill'), focusTrack: document.querySelector('#focus-track'), focusMode: document.querySelector('#focus-mode'),
  weaponList: document.querySelector('#weapon-list'), resourceItems: document.querySelector('#resource-items'), candy: document.querySelector('#candy-count'), candyItem: document.querySelector('#candy-item'), ufoWaves: document.querySelector('#ufo-wave-count'), ufoWaveItem: document.querySelector('#ufo-wave-item'), heals: document.querySelector('#heal-count'), healItem: document.querySelector('#heal-item'), score: document.querySelector('#score-value'), clock: document.querySelector('#clock')
};
const localTestRoom = ['localhost', '127.0.0.1', '::1'].includes(location.hostname);
ui.openTest.hidden = !localTestRoom;
for (const enemy of TEST_ENEMIES) {
  const option = document.createElement('option'); option.value = enemy.id; option.textContent = enemy.label; ui.testEnemy.append(option);
}
let width = innerWidth, height = innerHeight, dpr = 1, last = 0, weaponListSignature = '', vitalsSignature = '', resourceItemOrder = [], resourceOrderSignature = '';
let resourcesLoaded = false, resourcesFailed = false;
function openSettings() { ui.settingsScreen.hidden = false }
function closeSettings() { ui.settingsScreen.hidden = true }
function setPaused(value) {
  if (!state.active || state.over || !ui.settingsScreen.hidden) return;
  state.paused = Boolean(value);
  ui.pause.hidden = !state.paused;
  clearHeldInput();
  gameElement.classList.toggle('playing', !state.paused);
  if (!state.paused) { aimCursor.style.left = pointer.x + 'px'; aimCursor.style.top = pointer.y + 'px' }
}
function updateAssetProgress(loaded, total) {
  if (resourcesFailed) return;
  const percent = total ? loaded / total * 100 : 0;
  ui.loadingProgress.style.width = percent + '%'; ui.loadingCount.textContent = `${loaded}/${total}`;
}
function createArmorIcon() {
  const icon = document.createElement('canvas');
  icon.width = 32; icon.height = 32; icon.className = 'armor-icon'; icon.setAttribute('aria-hidden', 'true');
  const ctx = icon.getContext('2d'), tileSize = ART.pickups.naturalWidth / 4;
  ctx.imageSmoothingEnabled = false;
  ctx.drawImage(ART.pickups, tileSize * 3, 0, tileSize, tileSize, 0, 0, icon.width, icon.height);
  return icon;
}
function drawResourceIcons() {
  const tileSize = ART.pickups.naturalWidth / 4;
  for (const [id, index] of [['#candy-icon', 0], ['#heal-icon', 2]]) {
    const icon = document.querySelector(id), context = icon.getContext('2d');
    context.imageSmoothingEnabled = false;
    context.drawImage(ART.pickups, tileSize * index, 0, tileSize, tileSize, 0, 0, icon.width, icon.height);
  }
  const wave = document.querySelector('#ufo-wave-icon'), context = wave.getContext('2d');
  context.shadowColor = '#b994e8'; context.shadowBlur = 7; context.strokeStyle = '#d7b9ff'; context.lineWidth = 2;
  context.beginPath(); context.arc(wave.width / 2, wave.height / 2, 8, -Math.PI * .78, Math.PI * .78); context.stroke();
  context.beginPath(); context.arc(wave.width / 2, wave.height / 2, 5, -Math.PI * .68, Math.PI * .68); context.stroke();
  context.fillStyle = '#fff1bd'; context.beginPath(); context.arc(wave.width / 2, wave.height / 2, 2, 0, Math.PI * 2); context.fill();
}
function showFullResourceFeedback(element) {
  element.classList.remove('full-shake');
  void element.offsetWidth;
  element.classList.add('full-shake');
}
for (const meter of [ui.armorIcons, ui.focusMeter]) meter.addEventListener('animationend', () => meter.classList.remove('full-shake'));

function resize() {
  dpr = Math.min(2, window.devicePixelRatio || 1); width = innerWidth; height = innerHeight;
  state.viewport = { width: width / WORLD_ZOOM, height: height / WORLD_ZOOM };
  canvas.width = Math.round(width * dpr); canvas.height = Math.round(height * dpr); canvas.style.width = width + 'px'; canvas.style.height = height + 'px';
  ctx.setTransform(dpr, 0, 0, dpr, 0, 0);
}
function begin({ testMode = false } = {}) {
  if (!resourcesLoaded) return;
  clearHeldInput();
  resetResourceItemOrder();
  audio.unlock(); audio.startMusic(); startGame(state, { testMode }); ui.startScreen.hidden = true; ui.pause.hidden = true; ui.end.hidden = true; ui.testTools.hidden = !testMode;
  ui.settingsScreen.hidden = true; ui.start.hidden = false; ui.openSettings.textContent = 'AJUSTES';
  gameElement.classList.add('playing'); aimCursor.style.left = pointer.x + 'px'; aimCursor.style.top = pointer.y + 'px';
}
function generateTestEnemies() {
  ui.spawnTest.blur();
  const count = Math.max(1, Math.min(8, Math.floor(Number(ui.testCount.value) || 1)));
  ui.testCount.value = String(count);
  state.events.length = 0;
  const spawned = spawnTestEnemies(state, ui.testEnemy.value, count);
  for (const event of state.events) audio.play(event);
  state.events.length = 0;
  ui.testMessage.textContent = spawned === count ? `Generados: ${spawned}` : `Generados: ${spawned}. No hubo espacio para más.`;
}
function resetTestRoom() {
  clearHeldInput(); resetResourceItemOrder(); startGame(state, { testMode: true }); ui.testMessage.textContent = 'Sala reiniciada.';
}
function leaveToMenu() {
  clearHeldInput(); resetResourceItemOrder(); returnToMenu(state);
  ui.testTools.hidden = true; ui.startScreen.hidden = false; ui.pause.hidden = true; ui.end.hidden = true; ui.settingsScreen.hidden = true; gameElement.classList.remove('playing');
}
function resetResourceItemOrder() {
  resourceItemOrder = []; resourceOrderSignature = '';
  for (const item of [ui.candyItem, ui.ufoWaveItem, ui.healItem]) item.hidden = true;
}
function syncResourceItemOrder(p) {
  resourceItemOrder = updateResourceOrder(resourceItemOrder, [
    { id: 'candy', count: p.candy }, { id: 'wave', count: p.ufoWaves }, { id: 'heal', count: p.heals }
  ]);
  const signature = resourceItemOrder.join('|');
  if (signature === resourceOrderSignature) return;
  const itemById = { candy: ui.candyItem, wave: ui.ufoWaveItem, heal: ui.healItem };
  for (const id of resourceItemOrder) ui.resourceItems.append(itemById[id]);
  resourceOrderSignature = signature;
}
function updateHud() {
  const p = state.player;
  const fogAlpha = (distance, range, strength = .34, base = .04) => String(base + strength * Math.max(0, Math.min(1, 1 - distance / range)));
  ui.mapFog.style.setProperty('--fog-left', fogAlpha(p.x, state.viewport.width * .95, .5, .06));
  ui.mapFog.style.setProperty('--fog-right', fogAlpha(WALK_BOUNDS.width - p.x, state.viewport.width * .95, .5, .06));
  ui.mapFog.style.setProperty('--fog-top', fogAlpha(p.y, state.viewport.height * .7));
  ui.mapFog.style.setProperty('--fog-bottom', fogAlpha(WALK_BOUNDS.height - p.y, state.viewport.height * .7));
  const signature = p.owned.map((owned, index) => owned ? `${index}:${p.ammo[index]}` : '-').join('|') + `|${p.weapon}`;
  if (signature !== weaponListSignature) {
    ui.weaponList.replaceChildren();
    for (let i = 0; i < WEAPONS.length; i++)if (p.owned[i]) {
      const row = document.createElement('div'); row.className = 'owned-weapon' + (i === p.weapon ? ' active' : '');
      row.setAttribute('aria-current', i === p.weapon ? 'true' : 'false');
      const shortcut = document.createElement('span'); shortcut.className = 'weapon-shortcut'; shortcut.textContent = String(i + 1);
      const name = document.createElement('span'); name.className = 'owned-weapon-name'; name.textContent = WEAPONS[i].name.toUpperCase();
      row.append(shortcut, name);
      if (WEAPONS[i].kind === 'ranged' || WEAPONS[i].kind === 'throwable') {
        const ammo = document.createElement('span'); ammo.className = 'owned-weapon-ammo'; ammo.textContent = String(p.ammo[i]); row.append(ammo);
      }
      ui.weaponList.append(row);
    }
    weaponListSignature = signature;
  }
  const vitalsNow = `${p.hp}:${p.armor}`;
  if (vitalsNow !== vitalsSignature) {
    ui.hearts.replaceChildren();
    for (let i = 0; i < p.maxHp; i++) { const heart = document.createElement('i'); heart.className = 'heart' + (i >= p.hp ? ' off' : ''); ui.hearts.append(heart) }
    ui.armorIcons.replaceChildren();
    for (let i = 0; i < p.armor; i++)ui.armorIcons.append(createArmorIcon());
    ui.armorIcons.setAttribute('aria-label', `Chalecos protectores: ${p.armor} de 3`);
    vitalsSignature = vitalsNow;
  }
  ui.fill.style.width = p.energy + '%';
  const boostActive = state.active && !state.over && state.boost > 0;
  ui.fill.style.filter = boostActive ? 'brightness(1.45)' : '';
  const focusActive = state.active && !state.over && state.focusActive && !state.paused && p.focus > 0;
  ui.focusMeter.hidden = p.focus <= 0;
  ui.focusMeter.classList.toggle('active', focusActive);
  ui.focusValue.textContent = Math.ceil(p.focus) + '%';
  ui.focusFill.style.width = (p.focus / FOCUS_METER_MAX * 100) + '%';
  ui.focusTrack.setAttribute('aria-valuenow', String(Math.round(p.focus)));
  ui.focusMode.textContent = focusActive ? 'ULTRA INSTINTO ACTIVO' : p.focus > 0 ? 'MANTÉN SHIFT' : 'RECOGE DULCE ESPECIAL';
  ui.candy.textContent = 'x ' + p.candy; ui.candyItem.setAttribute('aria-label', `Dulces: ${p.candy}`); ui.candyItem.hidden = p.candy <= 0;
  ui.ufoWaves.textContent = 'x ' + p.ufoWaves; ui.ufoWaveItem.setAttribute('aria-label', `Ondas expansivas: ${p.ufoWaves}`); ui.ufoWaveItem.hidden = p.ufoWaves <= 0;
  ui.heals.textContent = 'x ' + p.heals; ui.healItem.setAttribute('aria-label', `Curaciones: ${p.heals}`); ui.healItem.hidden = p.heals <= 0;
  syncResourceItemOrder(p);
  ui.score.textContent = p.score.toLocaleString('es-MX');
  ui.boost.hidden = !boostActive;
  ui.sugarGlow.hidden = !boostActive;
  ui.ultraGlow.hidden = !focusActive;
  ui.ultraGlow.classList.toggle('reality-flash', Boolean(state.realityFlashActive));
  ui.boostFill.style.width = (Math.max(0, Math.min(1, state.boost / CANDY_BOOST_DURATION)) * 100) + '%';
  const total = 47 + Math.floor(state.elapsed), minute = total % 60, hour = (23 + Math.floor(total / 60)) % 24;
  ui.clock.textContent = String(hour).padStart(2, '0') + ':' + String(minute).padStart(2, '0');
}
function actionInput() {
  const camera = cameraPosition(state.player, width, height); state.camera = camera;
  const playerScreenX = width / 2 + (state.player.x - camera.x) * WORLD_ZOOM, playerScreenY = height / 2 + (state.player.y - camera.y) * WORLD_ZOOM;
  return {
    dx: (down.has('KeyD') ? 1 : 0) - (down.has('KeyA') ? 1 : 0),
    dy: (down.has('KeyS') ? 1 : 0) - (down.has('KeyW') ? 1 : 0),
    aimX: (pointer.x - playerScreenX) / WORLD_ZOOM, aimY: (pointer.y - playerScreenY) / WORLD_ZOOM,
    attack: mouseAttack || mouseAttackQueued, focus: down.has('ShiftLeft') || down.has('ShiftRight'), autoAim: mouseAutoAim, dash: pressed.has('Space'), candy: pressed.has('KeyE'), wave: pressed.has('KeyR'),
    swap: weaponDelta, weapon: ['Digit1', 'Digit2', 'Digit3', 'Digit4', 'Digit5', 'Digit6', 'Digit7', 'Digit8', 'Digit9'].findIndex(code => pressed.has(code)),
    heal: pressed.has('KeyQ')
  };
}
function updateAimCursor() {
  const target = state.active && !state.over && state.autoAimActive && !state.paused ? state.autoAimTarget : null;
  const camera = state.camera || cameraPosition(state.player, width, height);
  const x = target ? width / 2 + (target.x - camera.x) * WORLD_ZOOM : pointer.x;
  const y = target ? height / 2 + (target.y - camera.y) * WORLD_ZOOM : pointer.y;
  aimCursor.style.left = x + 'px'; aimCursor.style.top = y + 'px';
}
function frame(now) {
  const dt = Math.min(.04, (now - last) / 1000 || 0); last = now;
  if (state.active && !state.paused) {
    const input = actionInput(); stepGame(state, input, dt); mouseAttackQueued = false;
    for (const event of state.events) {
      if (event === 'armorFull') { showFullResourceFeedback(ui.armorIcons); continue }
      if (event === 'focusFull') { showFullResourceFeedback(ui.focusMeter); continue }
      audio.play(event, event === 'realityFlashGlitch' ? state.realityFlashDuration : undefined);
    }
    if (state.over) {
      ui.endCopy.textContent = 'Resististe ' + Math.floor(state.elapsed) + ' segundos.';
      ui.finalScore.textContent = state.player.score.toLocaleString('es-MX');
      ui.end.hidden = false; gameElement.classList.remove('playing');
    }
  }
  weaponDelta = 0;
  updateAimCursor();
  render(ctx, width, height, state, world, state.worldTime * 1000, now);
  updateHud(); pressed.clear(); requestAnimationFrame(frame);
}

window.addEventListener('resize', resize);
window.addEventListener('keydown', e => {
  if (e.target.closest?.('input,select,textarea') && e.code !== 'Escape') return;
  if (['Space', 'KeyW', 'KeyA', 'KeyS', 'KeyD'].includes(e.code)) e.preventDefault();
  if (e.repeat) return;
  if (e.code === 'Escape' && !ui.settingsScreen.hidden) { closeSettings(); return }
  if (['Escape', 'KeyP'].includes(e.code) && state.active && !state.over && ui.settingsScreen.hidden) {
    setPaused(!state.paused);
    return;
  }
  if (!state.active && !state.over && ui.settingsScreen.hidden && e.code === 'Enter') { begin(); return }
  down.add(e.code); pressed.add(e.code);
});
window.addEventListener('keyup', e => down.delete(e.code));
window.addEventListener('pointermove', e => {
  pointer.x = e.clientX; pointer.y = e.clientY;
  aimCursor.style.left = pointer.x + 'px'; aimCursor.style.top = pointer.y + 'px';
});
window.addEventListener('mousedown', e => {
  const uiControl = e.target.closest?.('button,select,input');
  if (e.button === 0 && !uiControl) { mouseAttack = true; mouseAttackQueued = state.active && !state.paused }
  if (e.button === 2 && !uiControl && state.active && !state.paused && !state.over) mouseAutoAim = true;
});
window.addEventListener('mouseup', e => { if (e.button === 0) mouseAttack = false; if (e.button === 2) mouseAutoAim = false });
window.addEventListener('contextmenu', e => { if (state.active && !state.paused && !state.over) e.preventDefault() });
window.addEventListener('pointercancel', clearHeldInput);
window.addEventListener('wheel', e => {
  if (!state.active || state.paused || state.over) return;
  if (e.target.closest?.('select,input')) return;
  weaponDelta += Math.sign(e.deltaY); e.preventDefault();
}, { passive: false });
window.addEventListener('blur', clearHeldInput);
document.addEventListener('visibilitychange', () => { if (document.hidden) clearHeldInput() });
ui.start.addEventListener('click', begin);
ui.restart.addEventListener('click', () => begin({ testMode: state.testMode }));
if (localTestRoom) ui.openTest.addEventListener('click', () => begin({ testMode: true }));
ui.spawnTest.addEventListener('click', generateTestEnemies);
ui.resetTest.addEventListener('click', resetTestRoom);
ui.exitTest.addEventListener('click', leaveToMenu);
ui.openSettings.addEventListener('click', openSettings);
ui.pauseSettings.addEventListener('click', openSettings);
ui.pauseResume.addEventListener('click', () => setPaused(false));
ui.pauseRestart.addEventListener('click', () => begin({ testMode: state.testMode }));
ui.pauseMenu.addEventListener('click', leaveToMenu);
ui.closeSettings.addEventListener('click', closeSettings);
ui.reloadAssets.addEventListener('click', () => location.reload());
for (const [slider, output, key] of [[ui.musicVolume, ui.musicVolumeValue, 'music'], [ui.effectsVolume, ui.effectsVolumeValue, 'effects'], [ui.masterVolume, ui.masterVolumeValue, 'master']]) {
  slider.addEventListener('input', () => { output.value = slider.value + '%'; output.textContent = output.value; audio.setVolume(key, Number(slider.value) / 100) });
}
onArtProgress(updateAssetProgress);
artReady.then(() => { drawResourceIcons(); resourcesLoaded = true; ui.start.disabled = false; ui.openTest.disabled = !localTestRoom; ui.loading.hidden = true }).catch(error => {
  resourcesFailed = true; ui.loadingText.textContent = 'NO SE PUDO CARGAR EL JUEGO';
  ui.loadingCount.textContent = 'REVISA TU CONEXIÓN Y VUELVE A INTENTAR'; ui.reloadAssets.hidden = false;
  console.error('Falló la carga de los recursos visuales.', error);
});
resize(); last = performance.now(); requestAnimationFrame(frame);
