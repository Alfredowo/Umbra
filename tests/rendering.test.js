import test from 'node:test';
import assert from 'node:assert/strict';

globalThis.Image = class TestImage {
  constructor() { this.complete = true; this.naturalWidth = 64; this.naturalHeight = 64 }
  set src(value) { this.source = value }
};

const { ART, realityFlashVisualState, realityFlashProcessingSize, drawRealityFlashDistortion, advanceUltraInstinctAfterimages, autumnLeafClusterAt, drawAutumnLeaves, drawLampLight, LAMP_POST_SIZE, LAMP_LIGHT_RADIUS, lampIsInFrontOfActor, sidewalkBands, sidewalkCornerTiles, buildingOccludesPlayer, buildingOcclusionBounds, buildingOccludesActor, groundActorDepthY, groundDepthLayers, vehicleSpriteSize, drawVehicleSprite, WAVE_CHARGE_ICON, drawWaveChargeIcon } = await import('../js/renderer.js');
const { REALITY_FLASH_DURATION, REALITY_FLASH_PRELUDE, REALITY_FLASH_TRANSITION_IN, REALITY_FLASH_CHILD_DURATION, REALITY_FLASH_TRANSITION_OUT } = await import('../js/game.js');
const { MAP } = await import('../js/world.js');

test('patrol, van, tank, and UFO sprites keep their atlas artwork proportions', () => {
  const originalDocument = globalThis.document, originalImage = ART.vehicles;
  const drawn = [];
  let currentSprite = 0;
  const contentBounds = { patrol: [70, 15, 188, 306], van: [50, 8, 197, 318], tank: [40, 5, 261, 331], ufo: [0, 30, 384, 161] };
  const spriteByIndex = { 0: 'patrol', 1: 'van', 2: 'tank', 5: 'ufo' };
  const scanCanvas = {
    width: 0, height: 0,
    getContext: () => ({ drawImage(_image, sourceX, sourceY) { currentSprite = Math.floor(sourceY / (1024 / 3)) * 2 + Math.floor(sourceX / 384) }, getImageData(_x, _y, width, height) {
      const data = new Uint8ClampedArray(width * height * 4);
      const [left, top, spriteWidth, spriteHeight] = contentBounds[spriteByIndex[currentSprite]];
      for (let y = top; y < top + spriteHeight; y++)for (let x = left; x < left + spriteWidth; x++) data[(y * width + x) * 4 + 3] = 255;
      return { data };
    } })
  };
  globalThis.document = { createElement: () => scanCanvas };
  ART.vehicles = { complete: true, naturalWidth: 768, naturalHeight: 1024 };
  const ctx = {
    imageSmoothingEnabled: true, save() { }, restore() { }, translate() { }, rotate() { },
    drawImage(...args) { drawn.push(args) }
  };
  try { for (const type of ['patrol', 'van', 'tank', 'ufo']) drawVehicleSprite(ctx, type, 0, 0, 0, 0) }
  finally { ART.vehicles = originalImage; if (originalDocument === undefined) delete globalThis.document; else globalThis.document = originalDocument }

  for (const [index, type] of ['patrol', 'van', 'tank', 'ufo'].entries()) {
    const [, , , sourceWidth, sourceHeight, , , width, height] = drawn[index];
    const [, , expectedWidth, expectedHeight] = contentBounds[type];
    assert.ok(Math.abs(sourceWidth / sourceHeight - expectedWidth / expectedHeight) < .01, `${type} source crop`);
    assert.ok(Math.abs(width / height - expectedWidth / expectedHeight) < .01, `${type} rendered proportions`);
  }
  assert.deepEqual(vehicleSpriteSize('tank'), { width: 77, height: 93 });
});

test('exosuit, helicopter, and mech render larger than their previous bounds', () => {
  assert.deepEqual(vehicleSpriteSize('exosuit'), { width: 59, height: 88 });
  assert.deepEqual(vehicleSpriteSize('helicopter'), { width: 112, height: 98 });
  assert.deepEqual(vehicleSpriteSize('mech'), { width: 90, height: 104 });
  assert.deepEqual(vehicleSpriteSize('ufo'), { width: 106, height: 72 });
});

test('Ultra Instinto leaves long-lived colored afterimages while walking and fades the oldest first', () => {
  const player = { x: 100, y: 50, dash: 0, dashX: 1, dashY: 0, lastMoveX: 1, lastMoveY: 0, fx: 1, fy: 0 };
  let state = advanceUltraInstinctAfterimages([], player, true, true, 0);
  assert.equal(state.afterimages.length, 1);
  assert.equal(state.afterimages[0].x, player.x);

  state = advanceUltraInstinctAfterimages(state.afterimages, { ...player, x: 120 }, true, true, 100, state.lastCaptureTime, state.nextId);
  assert.equal(state.afterimages.length, 2);
  assert.equal(new Set(state.afterimages.map(({ filter }) => filter)).size, 2);

  state = advanceUltraInstinctAfterimages(state.afterimages, player, false, false, 500, state.lastCaptureTime, state.nextId);
  assert.equal(state.afterimages.length, 2);
  assert.ok(state.afterimages[0].alpha < state.afterimages[1].alpha);
  assert.equal(advanceUltraInstinctAfterimages(state.afterimages, player, false, false, 1200, state.lastCaptureTime, state.nextId).afterimages.length, 0);
  assert.equal(advanceUltraInstinctAfterimages([], player, false, true, 0).afterimages.length, 0);
});

let distortionImage = null, distortionOutput = null, distortionReadbackSize = null, distortionSurfaceDrawSize = null;
const distortionSurfaceContext = { drawImage(_canvas, _x, _y, width, height) { distortionSurfaceDrawSize = { width, height } }, getImageData(_x, _y, width, height) { distortionReadbackSize = { width, height }; return distortionImage }, putImageData(image) { distortionOutput = image.data } };
const distortionSurface = { width: 0, height: 0, getContext: () => distortionSurfaceContext };
function distortionContext(image, width, height) {
  distortionImage = image; distortionOutput = null; distortionReadbackSize = null; distortionSurfaceDrawSize = null;
  const canvas = { width, height, ownerDocument: { createElement: () => distortionSurface } };
  return { canvas, save() { }, restore() { }, setTransform() { }, drawImage() { } };
}

test('house facade leaves only the top of the player visible at its upper edge', () => {
  const building = { x: 100, y: 200, w: 136, h: 140, collisionBounds: { left: 101, top: 232, right: 228, bottom: 332 } };

  assert.ok(buildingOccludesPlayer({ x: 150, y: 217 }, building));
  assert.ok(buildingOccludesActor({ kind: 'kid', x: 150, y: 217 }, building));
  assert.ok(!buildingOccludesPlayer({ x: 150, y: 197 }, building));
  assert.ok(!buildingOccludesPlayer({ x: 250, y: 217 }, building));
  assert.deepEqual(buildingOcclusionBounds(building), { x: 100, y: 200, width: 136, height: 40 });
});

test('ground NPC lamp depth is measured from its feet', () => {
  const npc = { kind: 'cop', x: 150, y: 88 };

  assert.equal(groundActorDepthY(npc), 100);
  assert.equal(lampIsInFrontOfActor(100, groundActorDepthY(npc)), false);
  assert.equal(lampIsInFrontOfActor(101, groundActorDepthY(npc)), true);
});

test('ground NPCs and lamps are drawn in feet-depth order', () => {
  const above = { kind: 'kid', x: 150, y: 70 }, below = { kind: 'cop', x: 150, y: 90 }, lamp = { x: 150, y: 80, baseY: 90 };
  const layers = groundDepthLayers([below, above], [lamp]);

  assert.deepEqual(layers.map(layer => layer.kind === 'lamp' ? layer.lamp : layer.actor), [above, lamp, below]);
});

test('sidewalk sprite bands sit outside the asphalt on both edges of each street', () => {
  const vertical = sidewalkBands(2), horizontal = sidewalkBands(2, 'horizontal');

  assert.deepEqual(vertical.slice(0, 2).map(({ x, width, y, height }) => [x, width, y, height]), [[1248, 32, 132, 508], [1412, 32, 132, 508]]);
  assert.deepEqual(horizontal.slice(0, 2).map(({ y, height, x, width }) => [y, height, x, width]), [[1248, 32, 132, 508], [1412, 32, 132, 508]]);
  assert.equal(vertical.length, 12);
  assert.equal(horizontal.length, 16);
  assert.ok(vertical.every(band => band.height > 0));
  assert.ok(horizontal.every(band => band.width > 0));
  assert.ok(vertical.every(band => Math.floor(band.y / MAP.block) === Math.floor((band.y + band.height - 1) / MAP.block)));
  assert.ok(horizontal.every(band => Math.floor(band.x / MAP.block) === Math.floor((band.x + band.width - 1) / MAP.block)));
});

test('sidewalk corner sprites cover the four curb turns at an intersection', () => {
  const corners = sidewalkCornerTiles(2, 3);

  assert.deepEqual(corners.map(({ x, y, index, size }) => [x, y, index, size]), [
    [1248, 1888, 0, 32], [1412, 1888, 1, 32], [1248, 2052, 2, 32], [1412, 2052, 3, 32]
  ]);
});

test('autumn leaf litter is stable, sparse, and bounded to each paving cell', () => {
  let populated = 0, empty = 0;
  let sampleCell = null, sampleCluster = null;
  for (let row = -20; row < 20; row++)for (let column = -20; column < 20; column++) {
    const cluster = autumnLeafClusterAt(column, row);
    if (cluster) {
      populated++;
      if (!sampleCell) { sampleCell = { column, row }; sampleCluster = cluster }
    } else empty++;
  }
  assert.ok(populated > 0 && empty > populated);
  assert.ok(populated / 1600 >= .18 && populated / 1600 <= .25);
  assert.deepEqual(autumnLeafClusterAt(sampleCell.column, sampleCell.row), sampleCluster);
  assert.ok(sampleCluster.x >= 0 && sampleCluster.x < 112 && sampleCluster.y >= 0 && sampleCluster.y < 112);
  assert.ok(sampleCluster.leaves.length >= 2 && sampleCluster.leaves.length <= 4);
  assert.ok(sampleCluster.leaves.every(leaf => leaf.color.startsWith('#')));
});

test('street lamp light is a translucent golden radial glow that fades at its edge', () => {
  const stops = [], calls = []; let fillStyle;
  const gradient = { addColorStop: (position, color) => stops.push({ position, color }) };
  const ctx = {
    save() { }, restore() { }, beginPath() { }, fill() { calls.push('fill') },
    createRadialGradient: (...args) => { calls.push(args); return gradient },
    arc: (...args) => calls.push(args),
    set fillStyle(value) { fillStyle = value }
  };

  drawLampLight(ctx, 40, 70, 64);

  assert.deepEqual(calls[0], [40, 70, 0, 40, 70, 64]);
  assert.deepEqual(calls[1], [40, 70, 64, 0, Math.PI * 2]);
  assert.equal(fillStyle, gradient);
  assert.equal(calls[2], 'fill');
  assert.ok(stops.length >= 3);
  const parsedStops = stops.map(({ color }) => {
    const [, red, green, blue, alpha] = color.match(/rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)/) || [];
    assert.ok(Number(red) > Number(green) && Number(green) > Number(blue));
    assert.ok(Number(green) / Number(red) > .48 && Number(green) / Number(red) < .68);
    return Number(alpha);
  });
  assert.ok(parsedStops[0] >= .28 && parsedStops[0] <= .32);
  assert.ok(parsedStops.every((alpha, index) => index === 0 || alpha < parsedStops[index - 1]));
  assert.deepEqual(stops.map(stop => stop.position), [0, .16, .42, .72, 1]);
  assert.ok(parsedStops[1] <= .17 && parsedStops[2] <= .06 && parsedStops[3] <= .02);
  assert.equal(stops.at(-1).position, 1);
  assert.equal(stops.at(-1).color.endsWith(', 0)'), true);
});

test('street lamp glows reuse a full-resolution sprite at the active canvas scale', () => {
  const originalDocument = globalThis.document, drawn = [];
  let canvases = 0, transform = null;
  const gradient = { addColorStop() { } };
  const surfaceContext = {
    setTransform(...args) { transform = args }, createRadialGradient: () => gradient,
    beginPath() { }, arc() { }, fill() { }, set fillStyle(_value) { }
  };
  const sprite = { width: 0, height: 0, getContext: () => surfaceContext };
  globalThis.document = { createElement() { canvases++; return sprite } };
  const ctx = { getTransform: () => ({ a: 2, d: 2 }), drawImage: (...args) => drawn.push(args) };

  try {
    drawLampLight(ctx, 40, 70, 64);
    drawLampLight(ctx, 100, 80, 64);
  } finally {
    if (originalDocument === undefined) delete globalThis.document; else globalThis.document = originalDocument;
  }

  assert.equal(canvases, 1);
  assert.deepEqual(transform, [2, 0, 0, 2, 0, 0]);
  assert.deepEqual([sprite.width, sprite.height], [256, 256]);
  assert.deepEqual(drawn.map(([, x, y, width, height]) => [x, y, width, height]), [[-24, 6, 128, 128], [36, 16, 128, 128]]);
});

test('autumn leaf clusters are rasterized once and reused at the active canvas scale', () => {
  const originalDocument = globalThis.document;
  let cell = null, canvases = 0, draws = 0;
  for (let row = 50; row < 100 && !cell; row++)for (let column = 50; column < 100 && !cell; column++) {
    if (autumnLeafClusterAt(column, row)) cell = { column, row };
  }
  const leafContext = {
    setTransform() { }, save() { }, restore() { }, translate() { }, rotate() { }, scale() { },
    beginPath() { }, moveTo() { }, quadraticCurveTo() { }, lineTo() { }, fill() { }, stroke() { },
    set fillStyle(_value) { }, set strokeStyle(_value) { }, set lineWidth(_value) { }
  };
  const canvas = { width: 0, height: 0, getContext: () => leafContext };
  globalThis.document = { createElement() { canvases++; return canvas } };
  const ctx = { getTransform: () => ({ a: 2, d: 2 }), drawImage() { draws++ } };
  const left = cell.column * 112, top = cell.row * 112;

  try {
    drawAutumnLeaves(ctx, left, left + 112, top, top + 112);
    drawAutumnLeaves(ctx, left, left + 112, top, top + 112);
  } finally {
    if (originalDocument === undefined) delete globalThis.document; else globalThis.document = originalDocument;
  }

  assert.ok(cell);
  assert.equal(canvases, 1);
  assert.equal(draws, 2);
  assert.deepEqual([canvas.width, canvas.height], [96, 80]);
});

test('street lamps keep their original bounds while the light pool remains large', () => {
  assert.deepEqual(LAMP_POST_SIZE, { width: 40, height: 52 });
  assert.equal(LAMP_LIGHT_RADIUS, 82);
});

test('lamp posts render over actors above their base and behind actors below it', () => {
  assert.equal(lampIsInFrontOfActor(100, 90), true);
  assert.equal(lampIsInFrontOfActor(100, 110), false);
  assert.equal(lampIsInFrontOfActor(100, 100), false);
});

test('reality flash reveals selected children, holds reality, then returns to monsters', () => {
  const revealStart = REALITY_FLASH_PRELUDE / REALITY_FLASH_DURATION;
  const revealProgress = (REALITY_FLASH_PRELUDE + REALITY_FLASH_TRANSITION_IN) / REALITY_FLASH_DURATION;
  const returnStart = (REALITY_FLASH_PRELUDE + REALITY_FLASH_TRANSITION_IN + REALITY_FLASH_CHILD_DURATION) / REALITY_FLASH_DURATION;
  const returnProgress = (returnStart + 1) / 2;
  const opening = realityFlashVisualState(0);
  const rupture = realityFlashVisualState((revealStart + revealProgress) / 2);
  const reality = realityFlashVisualState((revealProgress + returnStart) / 2);
  const extendedReality = realityFlashVisualState(returnStart);
  const returning = realityFlashVisualState(returnProgress);
  const returnRupture = realityFlashVisualState(returnProgress);
  const returned = realityFlashVisualState(1);

  assert.equal(opening.childReveal, 0);
  assert.ok(rupture.childReveal > 0 && rupture.childReveal < 1);
  assert.ok(rupture.distortion > .5);
  assert.equal(reality.childReveal, 1);
  assert.equal(extendedReality.childReveal, 1);
  assert.ok(returning.childReveal > 0 && returning.childReveal < 1);
  assert.equal(REALITY_FLASH_PRELUDE + REALITY_FLASH_TRANSITION_IN + REALITY_FLASH_CHILD_DURATION + REALITY_FLASH_TRANSITION_OUT, REALITY_FLASH_DURATION);
  assert.ok(reality.distortion < .01);
  assert.ok(returnRupture.childReveal > 0 && returnRupture.childReveal < 1);
  assert.ok(returnRupture.distortion > .2);
  assert.equal(returned.childReveal, 0);
});

test('reality flash glitch visibly separates color channels at full rupture strength', () => {
  const width = 20, height = 1, image = { data: new Uint8ClampedArray(width * 4) };
  for (let x = 0; x < width; x++) {
    const i = x * 4; image.data[i] = x * 10; image.data[i + 1] = x * 10; image.data[i + 2] = x * 10; image.data[i + 3] = 255;
  }
  const ctx = distortionContext(image, width, height);

  drawRealityFlashDistortion(ctx, width, height, 0, 1, 0);

  const pixel = 10 * 4;
  assert.ok(distortionOutput[pixel] - distortionOutput[pixel + 2] >= 60);
});

test('reality flash pixel processing stays bounded on high-resolution canvases', () => {
  assert.deepEqual(realityFlashProcessingSize(3840, 2160), { width: 960, height: 540 });
  assert.deepEqual(realityFlashProcessingSize(320, 180), { width: 320, height: 180 });
  const ctx = distortionContext({ data: new Uint8ClampedArray(960 * 540 * 4) }, 3840, 2160);

  drawRealityFlashDistortion(ctx, 3840, 2160, .5, 1, 0);

  assert.deepEqual(distortionSurfaceDrawSize, { width: 960, height: 540 });
  assert.deepEqual(distortionReadbackSize, { width: 960, height: 540 });
});

test('reality flash horizontal displacement keeps its previous low-amplitude motion', () => {
  const width = 80, image = { data: new Uint8ClampedArray(width * 4) };
  for (let x = 0; x < width; x++) {
    const i = x * 4; image.data[i] = x * 2; image.data[i + 1] = x * 2; image.data[i + 2] = x * 2; image.data[i + 3] = 255;
  }
  const ctx = distortionContext(image, width, 1);

  drawRealityFlashDistortion(ctx, width, 1, .5, 1, 0);

  assert.equal(distortionOutput[20 * 4 + 1], 42);
});

test('wave charge pickup icon is centered on the pickup point', () => {
  assert.deepEqual(WAVE_CHARGE_ICON.center, { x: 0, y: 0 });
  const arcs = [], fills = [];
  const ctx = {
    save() {}, restore() {}, beginPath() {}, stroke() {},
    arc(x, y, radius) { arcs.push({ x, y, radius }) },
    fill() { fills.push(arcs.length) }
  };
  drawWaveChargeIcon(ctx);
  assert.equal(arcs.length, 3);
  for (const arc of arcs) assert.deepEqual({ x: arc.x, y: arc.y }, { x: 0, y: 0 });
  assert.deepEqual(arcs.map(arc => arc.radius), [10, 6, 2.5]);
  assert.equal(ctx.shadowBlur, WAVE_CHARGE_ICON.glowBlur);
});
