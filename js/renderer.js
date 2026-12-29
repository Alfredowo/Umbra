import { MAP, WALK_BOUNDS, LAMP_BASE_OFFSET, PLAYER_FOOT_OFFSET_Y } from './world.js';
import { realityFlashChildLimit, realityFlashChildrenInRange, REALITY_FLASH_DURATION, REALITY_FLASH_PRELUDE, REALITY_FLASH_TRANSITION_IN, REALITY_FLASH_CHILD_DURATION } from './game.js';

function rect(ctx, x, y, w, h, color) { ctx.fillStyle = color; ctx.fillRect(x, y, w, h) }
let loadedArt = 0, artProgressListener = () => { };
const artLoads = [];
function loadArt(path) {
  const image = new Image();
  const loaded = new Promise((resolve, reject) => {
    image.onload = () => { loadedArt++; artProgressListener(loadedArt, artLoads.length); resolve() };
    image.onerror = () => { loadedArt++; artProgressListener(loadedArt, artLoads.length); const error = new Error(`No se pudo cargar el recurso visual: ${path}`); console.error(error); reject(error) };
  });
  artLoads.push(loaded); image.src = new URL(path, import.meta.url).href; return image;
}
export const ART = {
  paving: loadArt('../assets/sprites/autumn-asphalt-tile.webp'),
  sidewalk: loadArt('../assets/sprites/autumn-sidewalk-tile.webp'),
  sidewalkCorners: loadArt('../assets/sprites/autumn-sidewalk-corner-atlas.webp'),
  gardenGrass: loadArt('../assets/sprites/autumn-garden-grass-tile.webp'),
  hero: loadArt('../assets/sprites/hero-walk-sheet.webp'),
  actors: loadArt('../assets/sprites/npc-walk-atlas.webp'),
  monsters: loadArt('../assets/sprites/monster-walk-atlas.webp'),
  robotWalk: loadArt('../assets/sprites/robot-walk-sheet.webp'),
  helicopterBody: loadArt('../assets/sprites/helicopter-body-sheet.webp'),
  soldierWalk: loadArt('../assets/sprites/soldier-walk-sheet.webp'),
  exosuitWalk: loadArt('../assets/sprites/exosuit-walk-sheet.webp'),
  rooftops: loadArt('../assets/sprites/autumn-house-facade-atlas.webp'),
  vehicles: loadArt('../assets/sprites/vehicles-atlas.webp'),
  fire: loadArt('../assets/sprites/flamethrower-fire-atlas.webp'),
  props: loadArt('../assets/sprites/city-props-atlas.webp'),
  pickups: loadArt('../assets/sprites/pickup-atlas.webp'),
  effects: loadArt('../assets/sprites/combat-effects-atlas.webp'),
  ui: loadArt('../assets/sprites/game-ui-atlas.webp')
};
export const artReady = Promise.all(artLoads);
export function onArtProgress(listener) { artProgressListener = listener; listener(loadedArt, artLoads.length) }
export const WORLD_ZOOM = 1.7;
const BUILDING_OCCLUSION_HEIGHT = 40;
const PEDESTRIAN_OCCLUSION_HALF_WIDTH = 12;
export function buildingOcclusionBounds(building) {
  return { x: building.x, y: building.y, width: building.w, height: BUILDING_OCCLUSION_HEIGHT };
}
export function groundActorDepthY(actor) { return actor.y + PLAYER_FOOT_OFFSET_Y }
export function buildingOccludesActor(actor, building) {
  const footY = groundActorDepthY(actor), halfWidth = actor.vehicleType && actor.vehicleType !== 'specter' ? 32 : PEDESTRIAN_OCCLUSION_HALF_WIDTH;
  return footY >= building.y + 10 && footY <= building.collisionBounds.top &&
    actor.x + halfWidth > building.x && actor.x - halfWidth < building.x + building.w;
}
export function buildingOccludesPlayer(player, building) { return buildingOccludesActor(player, building) }
export function groundDepthLayers(actors, lamps) {
  return [
    ...actors.map(actor => ({ kind: 'actor', depthY: groundActorDepthY(actor), actor })),
    ...lamps.map(lamp => ({ kind: 'lamp', depthY: lamp.baseY, lamp }))
  ].sort((a, b) => a.depthY - b.depthY || (a.kind === b.kind ? 0 : a.kind === 'lamp' ? -1 : 1));
}
export function cameraPosition(player, width, height) {
  const axis = (position, bound, viewSize) => {
    const halfView = viewSize / (2 * WORLD_ZOOM), margin = halfView * .5, minimum = halfView - margin, maximum = bound - halfView + margin;
    return minimum > maximum ? bound / 2 : Math.max(minimum, Math.min(maximum, position));
  };
  return { x: axis(player.x, WALK_BOUNDS.width, width), y: axis(player.y, WALK_BOUNDS.height, height) };
}
function drawAtlas(ctx, image, index, columns, rows, x, y, width, height, rotation = 0) {
  if (!image.complete || !image.naturalWidth) return false;
  const cellWidth = image.naturalWidth / columns, cellHeight = image.naturalHeight / rows;
  ctx.save(); ctx.translate(x, y); if (rotation) ctx.rotate(rotation);
  const smoothing = ctx.imageSmoothingEnabled; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(image, (index % columns) * cellWidth, Math.floor(index / columns) * cellHeight, cellWidth, cellHeight, -width / 2, -height / 2, width, height);
  ctx.imageSmoothingEnabled = smoothing; ctx.restore(); return true;
}
const atlasBoundsCache = new WeakMap();
function atlasContentBounds(image, index, columns, rows) {
  if (!image.complete || !image.naturalWidth) return null;
  let imageCache = atlasBoundsCache.get(image);
  if (!imageCache) { imageCache = new Map(); atlasBoundsCache.set(image, imageCache) }
  const key = `${index}:${columns}:${rows}`, cached = imageCache.get(key);
  if (cached) return cached;
  const cellWidth = image.naturalWidth / columns, cellHeight = image.naturalHeight / rows;
  const cellX = (index % columns) * cellWidth, cellY = Math.floor(index / columns) * cellHeight;
  const canvas = document.createElement('canvas'); canvas.width = Math.ceil(cellWidth); canvas.height = Math.ceil(cellHeight);
  const scan = canvas.getContext('2d', { willReadFrequently: true });
  scan.drawImage(image, cellX, cellY, cellWidth, cellHeight, 0, 0, canvas.width, canvas.height);
  const pixels = scan.getImageData(0, 0, canvas.width, canvas.height).data;
  let left = canvas.width, top = canvas.height, right = -1, bottom = -1;
  for (let y = 0; y < canvas.height; y++)for (let x = 0; x < canvas.width; x++) {
    if (pixels[(y * canvas.width + x) * 4 + 3] <= 16) continue;
    if (x < left) left = x; if (x > right) right = x; if (y < top) top = y; if (y > bottom) bottom = y;
  }
  if (right < left || bottom < top) { imageCache.set(key, null); return null }
  const scaleX = cellWidth / canvas.width, scaleY = cellHeight / canvas.height;
  const bounds = { x: cellX + left * scaleX, y: cellY + top * scaleY, width: (right - left + 1) * scaleX, height: (bottom - top + 1) * scaleY };
  imageCache.set(key, bounds); return bounds;
}
function drawAtlasFit(ctx, image, index, columns, rows, x, y, maxWidth, maxHeight, rotation = 0) {
  const bounds = atlasContentBounds(image, index, columns, rows);
  if (!bounds) return false;
  const scale = Math.min(maxWidth / bounds.width, maxHeight / bounds.height), width = bounds.width * scale, height = bounds.height * scale;
  ctx.save(); ctx.translate(x, y); if (rotation) ctx.rotate(rotation);
  const smoothing = ctx.imageSmoothingEnabled; ctx.imageSmoothingEnabled = false;
  ctx.drawImage(image, bounds.x, bounds.y, bounds.width, bounds.height, -width / 2, -height / 2, width, height);
  ctx.imageSmoothingEnabled = smoothing; ctx.restore(); return true;
}
function drawHelicopterRotor(ctx, x, y, rotation, time, scale = 1) {
  ctx.save(); ctx.translate(x, y); ctx.scale(scale, scale); ctx.rotate(rotation); ctx.translate(0, -11);
  ctx.fillStyle = '#777582'; ctx.globalAlpha = .2; ctx.beginPath(); ctx.ellipse(0, 0, 22, 4, 0, 0, Math.PI * 2); ctx.fill();
  ctx.rotate((time * .055) % (Math.PI * 2)); ctx.globalAlpha = .5; ctx.fillStyle = '#292835'; ctx.fillRect(-22, -1.5, 44, 3);
  ctx.globalAlpha = .28; ctx.fillStyle = '#b4a9a0'; ctx.fillRect(-20, -.5, 40, 1);
  ctx.globalAlpha = .95; ctx.fillStyle = '#262431'; ctx.beginPath(); ctx.arc(0, 0, 2.6, 0, Math.PI * 2); ctx.fill();
  ctx.globalAlpha = 1; ctx.strokeStyle = '#928b8e'; ctx.lineWidth = .8; ctx.beginPath(); ctx.arc(0, 0, 1.4, 0, Math.PI * 2); ctx.stroke(); ctx.restore();
}
const COMBAT_CROPS = [[131, 162, 190, 192], [127, 162, 185, 192], [124, 128, 181, 224], [125, 120, 174, 229], [109, 156, 228, 178], [101, 156, 217, 178], [53, 123, 232, 206], [52, 123, 216, 205], [109, 80, 224, 209], [37, 108, 287, 181], [61, 135, 246, 155], [42, 40, 256, 252], [126, 79, 224, 205], [52, 103, 256, 189], [142, 132, 164, 154], [55, 56, 236, 215]];
const AUTUMN_LEAF_COLORS = ['#9a4d39', '#ad6540', '#87423a', '#a15d36', '#b27b43'];
const AUTUMN_LEAF_DENSITY = .22;
const autumnLeafClusters = new Map();
const LAMP_LIGHT_STOPS = [
  [0, 'rgba(226, 132, 55, 0.32)'],
  [.16, 'rgba(220, 123, 50, 0.16)'],
  [.42, 'rgba(206, 110, 46, 0.055)'],
  [.72, 'rgba(187, 96, 41, 0.015)'],
  [1, 'rgba(164, 82, 34, 0)']
];
export const LAMP_POST_SIZE = Object.freeze({ width: 40, height: 52 });
export const LAMP_LIGHT_RADIUS = 82;
const lampLightSprites = new Map();
const AUTUMN_LEAF_SPRITE_WIDTH = 48, AUTUMN_LEAF_SPRITE_HEIGHT = 40, AUTUMN_LEAF_SPRITE_PIXEL_BUDGET = 12_000_000;
const autumnLeafSprites = new Map();
let autumnLeafSpritePixels = 0;
export function autumnLeafClusterAt(column, row) {
  const key = `${column}:${row}`;
  if (autumnLeafClusters.has(key)) return autumnLeafClusters.get(key);
  if (Math.random() >= AUTUMN_LEAF_DENSITY) { autumnLeafClusters.set(key, null); return null }
  const randomBetween = (minimum, maximum) => minimum + Math.random() * (maximum - minimum), leaves = 2 + Math.floor(Math.random() * 3);
  const cluster = {
    x: randomBetween(0, 112),
    y: randomBetween(0, 112),
    leaves: Array.from({ length: leaves }, () => ({
      x: randomBetween(-11, 11),
      y: randomBetween(-8, 8),
      rotation: randomBetween(0, Math.PI * 2),
      scale: randomBetween(.62, 1.26),
      color: AUTUMN_LEAF_COLORS[Math.floor(Math.random() * AUTUMN_LEAF_COLORS.length)]
    }))
  };
  autumnLeafClusters.set(key, cluster);
  return cluster;
}
export function drawLampLight(ctx, x, y, radius = LAMP_LIGHT_RADIUS) {
  const transform = ctx.getTransform?.(), scale = transform ? Math.max(Math.abs(transform.a), Math.abs(transform.d)) : 0;
  if (scale > 0 && typeof document !== 'undefined' && document.createElement && ctx.drawImage) {
    const key = `${radius}:${scale}`;
    let sprite = lampLightSprites.get(key);
    if (!sprite) {
      const canvas = document.createElement('canvas'), size = Math.ceil(radius * 2 * scale);
      canvas.width = size; canvas.height = size;
      const lightContext = canvas.getContext('2d');
      if (lightContext) {
        lightContext.setTransform(scale, 0, 0, scale, 0, 0);
        const gradient = lightContext.createRadialGradient(radius, radius, 0, radius, radius, radius);
        for (const [position, color] of LAMP_LIGHT_STOPS) gradient.addColorStop(position, color);
        lightContext.fillStyle = gradient; lightContext.beginPath(); lightContext.arc(radius, radius, radius, 0, Math.PI * 2); lightContext.fill();
        sprite = canvas; lampLightSprites.set(key, sprite);
      }
    }
    if (sprite) { ctx.drawImage(sprite, x - radius, y - radius, radius * 2, radius * 2); return }
  }
  const gradient = ctx.createRadialGradient(x, y, 0, x, y, radius);
  for (const [position, color] of LAMP_LIGHT_STOPS) gradient.addColorStop(position, color);
  ctx.save(); ctx.fillStyle = gradient; ctx.beginPath(); ctx.arc(x, y, radius, 0, Math.PI * 2); ctx.fill(); ctx.restore();
}
function drawCombatSprite(ctx, index, x, y, width, height, rotation = 0) {
  const image = ART.effects, bounds = COMBAT_CROPS[index];
  if (!bounds || !image.complete || !image.naturalWidth) return false;
  const column = index % 4, row = Math.floor(index / 4), cellX = Math.round(column * image.naturalWidth / 4), cellY = Math.round(row * image.naturalHeight / 4);
  const [left, top, right, bottom] = bounds, smoothing = ctx.imageSmoothingEnabled;
  ctx.save(); ctx.translate(x, y); if (rotation) ctx.rotate(rotation); ctx.imageSmoothingEnabled = false;
  ctx.drawImage(image, cellX + left, cellY + top, right - left + 1, bottom - top + 1, -width / 2, -height / 2, width, height);
  ctx.imageSmoothingEnabled = smoothing; ctx.restore(); return true;
}
function drawPunchArc(ctx, x, y, angle, progress) {
  const trail = Math.sin(Math.PI * progress);
  if (trail <= 0) return;
  ctx.save(); ctx.translate(x, y); ctx.rotate(angle + .34 - progress * .68); ctx.globalAlpha = .78 * trail; ctx.lineCap = 'round'; ctx.lineJoin = 'round';
  const stroke = (color, width) => { ctx.strokeStyle = color; ctx.lineWidth = width; ctx.beginPath(); ctx.moveTo(11, -12); ctx.bezierCurveTo(23, -8, 23, 8, 11, 12); ctx.stroke() };
  stroke('#9d6246', 9); stroke('#d49a5b', 6); stroke('#ead1a1', 2);
  ctx.restore();
}
function rayEndAtMapEdge(x, y, targetX, targetY) {
  const dx = targetX - x, dy = targetY - y, length = Math.hypot(dx, dy) || 1, ux = dx / length, uy = dy / length;
  const horizontal = ux > 0 ? (MAP.width - x) / ux : ux < 0 ? -x / ux : Infinity;
  const vertical = uy > 0 ? (MAP.height - y) / uy : uy < 0 ? -y / uy : Infinity;
  const distance = Math.max(0, Math.min(horizontal, vertical));
  return { x: x + ux * distance, y: y + uy * distance };
}
function drawPaving(ctx, left, right, top, bottom) {
  const image = ART.paving; if (!image.complete || !image.naturalWidth) return;
  const tile = 256, startX = Math.floor(left / tile) * tile, startY = Math.floor(top / tile) * tile;
  for (let x = startX; x < right; x += tile)for (let y = startY; y < bottom; y += tile) {
    ctx.drawImage(image, x, y, tile, tile);
  }
}
export function drawAutumnLeaves(ctx, left, right, top, bottom) {
  const cellSize = 112, startColumn = Math.floor(left / cellSize), endColumn = Math.ceil(right / cellSize);
  const startRow = Math.floor(top / cellSize), endRow = Math.ceil(bottom / cellSize);
  const transform = ctx.getTransform?.(), scale = transform ? Math.max(Math.abs(transform.a), Math.abs(transform.d)) : 0;
  for (let column = startColumn; column < endColumn; column++)for (let row = startRow; row < endRow; row++) {
    const cluster = autumnLeafClusterAt(column, row); if (!cluster) continue;
    const centerX = column * cellSize + cluster.x, centerY = row * cellSize + cluster.y;
    let sprite;
    if (scale > 0 && typeof document !== 'undefined' && document.createElement && ctx.drawImage) {
      const key = `${column}:${row}:${scale}`;
      sprite = autumnLeafSprites.get(key);
      if (sprite) { autumnLeafSprites.delete(key); autumnLeafSprites.set(key, sprite) }
      else {
        const canvas = document.createElement('canvas'), width = Math.ceil(AUTUMN_LEAF_SPRITE_WIDTH * scale), height = Math.ceil(AUTUMN_LEAF_SPRITE_HEIGHT * scale);
        canvas.width = width; canvas.height = height;
        const leafContext = canvas.getContext('2d');
        if (leafContext) {
          leafContext.setTransform(scale, 0, 0, scale, 0, 0);
          drawAutumnLeafCluster(leafContext, cluster, AUTUMN_LEAF_SPRITE_WIDTH / 2, AUTUMN_LEAF_SPRITE_HEIGHT / 2);
          sprite = { canvas, pixels: width * height };
          autumnLeafSprites.set(key, sprite); autumnLeafSpritePixels += sprite.pixels;
          while (autumnLeafSpritePixels > AUTUMN_LEAF_SPRITE_PIXEL_BUDGET && autumnLeafSprites.size > 1) {
            const [oldestKey, oldest] = autumnLeafSprites.entries().next().value;
            autumnLeafSprites.delete(oldestKey); autumnLeafSpritePixels -= oldest.pixels;
          }
        }
      }
    }
    if (sprite) {
      ctx.drawImage(sprite.canvas, centerX - AUTUMN_LEAF_SPRITE_WIDTH / 2, centerY - AUTUMN_LEAF_SPRITE_HEIGHT / 2, AUTUMN_LEAF_SPRITE_WIDTH, AUTUMN_LEAF_SPRITE_HEIGHT);
    } else {
      drawAutumnLeafCluster(ctx, cluster, centerX, centerY);
    }
  }
}
function drawAutumnLeafCluster(ctx, cluster, centerX, centerY) {
  for (const leaf of cluster.leaves) {
    ctx.save(); ctx.translate(centerX + leaf.x, centerY + leaf.y); ctx.rotate(leaf.rotation); ctx.scale(leaf.scale, leaf.scale);
    ctx.fillStyle = leaf.color; ctx.beginPath(); ctx.moveTo(0, -4.5); ctx.quadraticCurveTo(5, -2.5, 4, 0);
    ctx.quadraticCurveTo(2.5, 3.5, 0, 5); ctx.quadraticCurveTo(-4, 2, 0, -4.5); ctx.fill();
    ctx.strokeStyle = '#492d3455'; ctx.lineWidth = .75; ctx.beginPath(); ctx.moveTo(0, -3.5); ctx.lineTo(0, 4); ctx.stroke(); ctx.restore();
  }
}
function drawMapBoundary(ctx) {
  const { width, height } = WALK_BOUNDS;
  // A fine curb line and amber reflectors mark the boundary without an outer dark band.
  ctx.save();
  ctx.strokeStyle = '#77726d'; ctx.lineWidth = 5; ctx.strokeRect(0, 0, width, height);
  ctx.strokeStyle = '#d4a44c'; ctx.lineWidth = 2; ctx.setLineDash([20, 34]); ctx.strokeRect(3, 3, width - 6, height - 6); ctx.setLineDash([]);
  ctx.restore();
}
function drawExteriorStreet(ctx) {
  const { width, height } = WALK_BOUNDS, road = MAP.street, asphalt = '#171d2bce', edge = '#8b74645c', shadow = '#1117229c';
  // The grid already has perimeter streets at x/y=0; extend only the opposite edges.
  rect(ctx, 0, height, width + road, road, asphalt);
  rect(ctx, width, 0, road, height + road, asphalt);
  rect(ctx, 0, height + road - 3, width + road, 3, edge); rect(ctx, 0, height + road - 8, width + road, 2, shadow);
  rect(ctx, width + road - 3, 0, 3, height + road, edge); rect(ctx, width + road - 8, 0, 2, height + road, shadow);
}
export function sidewalkBands(streetIndex, orientation = 'vertical') {
  const roadStart = streetIndex * MAP.block, width = 32;
  const isHorizontal = orientation === 'horizontal', length = isHorizontal ? MAP.width : MAP.height;
  const intervals = [];
  for (let start = MAP.street; start < length; start += MAP.block) {
    const end = Math.min(length, start + MAP.block - MAP.street);
    if (end > start) intervals.push({ start, size: end - start });
  }
  return intervals.flatMap(({ start, size }) => isHorizontal ? [
    { x: start, y: roadStart - width, width: size, height: width },
    { x: start, y: roadStart + MAP.street, width: size, height: width }
  ] : [
    { x: roadStart - width, y: start, width, height: size },
    { x: roadStart + MAP.street, y: start, width, height: size }
  ]);
}
export function sidewalkCornerTiles(column, row) {
  const roadX = column * MAP.block, roadY = row * MAP.block, size = 32;
  return [
    { x: roadX - size, y: roadY - size, index: 0, size },
    { x: roadX + MAP.street, y: roadY - size, index: 1, size },
    { x: roadX - size, y: roadY + MAP.street, index: 2, size },
    { x: roadX + MAP.street, y: roadY + MAP.street, index: 3, size }
  ];
}
function drawSidewalkBand(ctx, image, band, orientation, roadSide) {
  if (!image.complete || !image.naturalWidth) return;
  const tile = 64, cornerSize = 32, left = band.x, top = band.y, right = left + band.width, bottom = top + band.height;
  const fillLeft = left + (orientation === 'horizontal' ? cornerSize : 0), fillTop = top + (orientation === 'vertical' ? cornerSize : 0);
  const fillRight = right - (orientation === 'horizontal' ? cornerSize : 0), fillBottom = bottom - (orientation === 'vertical' ? cornerSize : 0);
  if (fillRight > fillLeft && fillBottom > fillTop) {
    ctx.save(); ctx.beginPath(); ctx.rect(fillLeft, fillTop, fillRight - fillLeft, fillBottom - fillTop); ctx.clip();
    for (let x = Math.floor(fillLeft / tile) * tile; x < fillRight; x += tile)for (let y = Math.floor(fillTop / tile) * tile; y < fillBottom; y += tile) {
      ctx.drawImage(image, x, y, tile, tile);
    }
    ctx.restore();
  }
  const curbColor = '#a1928170';
  if (orientation === 'vertical') {
    if (bottom - top > cornerSize * 2) rect(ctx, roadSide === 'right' ? right - 3 : left, top + cornerSize, 3, bottom - top - cornerSize * 2, curbColor);
  } else if (right - left > cornerSize * 2) {
    rect(ctx, left + cornerSize, roadSide === 'bottom' ? bottom - 3 : top, right - left - cornerSize * 2, 3, curbColor);
  }
}
function drawSidewalks(ctx, left, right, top, bottom) {
  const firstColumn = Math.floor(left / MAP.block), lastColumn = Math.ceil(right / MAP.block);
  const firstRow = Math.floor(top / MAP.block), lastRow = Math.ceil(bottom / MAP.block);
  for (let index = firstColumn; index <= lastColumn; index++) {
    for (const [band, roadSide] of sidewalkBands(index).map((band, side) => [band, side % 2 === 0 ? 'right' : 'left'])) {
      if (band.y + band.height >= top && band.y <= bottom) drawSidewalkBand(ctx, ART.sidewalk, band, 'vertical', roadSide);
    }
  }
  for (let index = firstRow; index <= lastRow; index++) {
    for (const [band, roadSide] of sidewalkBands(index, 'horizontal').map((band, side) => [band, side % 2 === 0 ? 'bottom' : 'top'])) {
      if (band.x + band.width >= left && band.x <= right) drawSidewalkBand(ctx, ART.sidewalk, band, 'horizontal', roadSide);
    }
  }
}
function drawSidewalkCorners(ctx, left, right, top, bottom) {
  const firstColumn = Math.floor(left / MAP.block), lastColumn = Math.ceil(right / MAP.block);
  const firstRow = Math.floor(top / MAP.block), lastRow = Math.ceil(bottom / MAP.block);
  for (let column = firstColumn; column <= lastColumn; column++)for (let row = firstRow; row <= lastRow; row++) {
    for (const corner of sidewalkCornerTiles(column, row)) {
      if (corner.x + corner.size < left || corner.x > right || corner.y + corner.size < top || corner.y > bottom) continue;
      drawAtlas(ctx, ART.sidewalkCorners, corner.index, 2, 2, corner.x + corner.size / 2, corner.y + corner.size / 2, corner.size, corner.size);
    }
  }
}
function drawGardenGrass(ctx, image, garden) {
  if (!image.complete || !image.naturalWidth) return;
  const tile = 128, left = garden.x, top = garden.y, right = left + garden.w, bottom = top + garden.h, radius = 16;
  const corners = garden.roundedCorners || { topLeft: true, topRight: true, bottomLeft: true, bottomRight: true };
  const topLeft = corners.topLeft ? radius : 0, topRight = corners.topRight ? radius : 0;
  const bottomLeft = corners.bottomLeft ? radius : 0, bottomRight = corners.bottomRight ? radius : 0;
  ctx.save(); ctx.beginPath();
  ctx.moveTo(left + topLeft, top); ctx.lineTo(right - topRight, top); if (topRight) ctx.quadraticCurveTo(right, top, right, top + topRight);
  ctx.lineTo(right, bottom - bottomRight); if (bottomRight) ctx.quadraticCurveTo(right, bottom, right - bottomRight, bottom);
  ctx.lineTo(left + bottomLeft, bottom); if (bottomLeft) ctx.quadraticCurveTo(left, bottom, left, bottom - bottomLeft);
  ctx.lineTo(left, top + topLeft); if (topLeft) ctx.quadraticCurveTo(left, top, left + topLeft, top); ctx.clip();
  ctx.filter = 'brightness(.72) saturate(.78)';
  for (let x = Math.floor(left / tile) * tile; x < right; x += tile)for (let y = Math.floor(top / tile) * tile; y < bottom; y += tile) {
    ctx.drawImage(image, x, y, tile, tile);
  }
  ctx.restore();
}
export function lampIsInFrontOfActor(lampBaseY, actorY) { return actorY < lampBaseY }
function drawLampPost(ctx, lamp) {
  drawAtlasFit(ctx, ART.props, 1, 2, 2, lamp.x, lamp.y, LAMP_POST_SIZE.width, LAMP_POST_SIZE.height);
}
function drawCity(ctx, w, h, s, world, camera, time) {
  ctx.save(); ctx.translate(Math.round(w / 2 - camera.x), Math.round(h / 2 - camera.y));
  const left = camera.x - w / 2 - 200, right = camera.x + w / 2 + 200, top = camera.y - h / 2 - 200, bottom = camera.y + h / 2 + 200;
  const step = MAP.block;
  rect(ctx, left, top, right - left, bottom - top, '#151622');
  rect(ctx, 0, 0, MAP.width, MAP.height, '#191827'); drawPaving(ctx, left, right, top, bottom);
  ctx.save(); ctx.beginPath(); ctx.rect(0, 0, WALK_BOUNDS.width, WALK_BOUNDS.height); ctx.clip();
  // Keep the streets translucent so the block paving continues beneath them.
  ctx.fillStyle = '#1b1a2c82'; ctx.beginPath();
  for (let x = Math.floor(left / step) * step; x < right; x += step) {
    ctx.rect(x, 0, MAP.street, MAP.height);
  }
  for (let y = Math.floor(top / step) * step; y < bottom; y += step) {
    ctx.rect(0, y, MAP.width, MAP.street);
  }
  ctx.fill();
  drawSidewalks(ctx, left, right, top, bottom);
  drawSidewalkCorners(ctx, left, right, top, bottom);
  for (const garden of world.gardens) {
    if (garden.x > right || garden.x + garden.w < left || garden.y > bottom || garden.y + garden.h < top) continue;
    drawGardenGrass(ctx, ART.gardenGrass, garden);
  }
  drawAutumnLeaves(ctx, left, right, top, bottom);
  // Quiet olive blocks keep streets legible under combat.
  for (let x = Math.floor(left / step) * step; x < right; x += step)for (let y = Math.floor(top / step) * step; y < bottom; y += step) {
    rect(ctx, x + MAP.street + 9, y + MAP.street + 10, step - MAP.street - 20, step - MAP.street - 20, '#62604a20');
  }
  // Pools stay on the ground; posts are depth-sorted with other world objects.
  for (const lamp of world.lamps) {
    if (lamp.x < left - LAMP_LIGHT_RADIUS || lamp.x > right + LAMP_LIGHT_RADIUS || lamp.y < top - LAMP_LIGHT_RADIUS || lamp.y > bottom + LAMP_LIGHT_RADIUS) continue;
    drawLampLight(ctx, lamp.x, lamp.y);
  }
  const cityObjects = [], visibleBuildings = [];
  for (const b of world.buildings) {
    if (b.x < left - 180 || b.x > right + 100 || b.y < top - 150 || b.y > bottom + 100) continue;
    visibleBuildings.push(b);
    cityObjects.push({ kind: 'building', depth: b.y + b.h, object: b });
  }
  cityObjects.sort((a, b) => a.depth - b.depth);
  drawBuildings(ctx, cityObjects.map(cityObject => cityObject.object));
  for (const decoration of world.decorations || []) {
    if (decoration.x < left - 40 || decoration.x > right + 40 || decoration.y < top - 40 || decoration.y > bottom + 40) continue;
    const index = decoration.kind === 'pumpkin' ? 2 : 3;
    drawAtlasFit(ctx, ART.props, index, 2, 2, decoration.x, decoration.y, decoration.w, decoration.h);
  }
  ctx.restore();
  drawExteriorStreet(ctx);
  drawMapBoundary(ctx);
  ctx.restore();
  return visibleBuildings;
}
function drawBuildings(ctx, buildings) {
  for (const object of buildings) {
    const facade = object.facadeIndex ?? (object.kind === 'shop' ? 3 : ((object.id ?? 0) % 3));
    drawAtlasFit(ctx, ART.rooftops, facade, 2, 2, object.x + object.w / 2, object.y + object.h / 2, object.w, object.h);
  }
}

function drawHealthBar(ctx, x, y, hp, maxHp, width, color) {
  const ratio = Math.max(0, Math.min(1, hp / Math.max(1, maxHp)));
  rect(ctx, x - width / 2, y, width, 5, '#111416e8');
  rect(ctx, x - width / 2 + 1, y + 1, (width - 2) * ratio, 3, color);
  ctx.strokeStyle = '#e9e1cd77'; ctx.lineWidth = .6; ctx.strokeRect(x - width / 2, y, width, 5);
}

// The wave charge icon is centered on the pickup point like every other drop.
export const WAVE_CHARGE_ICON = Object.freeze({ center: Object.freeze({ x: 0, y: 0 }), outerRadius: 10, innerRadius: 6, coreRadius: 2.5, glowBlur: 9 });
export function drawWaveChargeIcon(ctx) {
  const { center, outerRadius, innerRadius, coreRadius, glowBlur } = WAVE_CHARGE_ICON;
  ctx.save(); ctx.shadowColor = '#b994e8'; ctx.shadowBlur = glowBlur; ctx.strokeStyle = '#d7b9ff'; ctx.lineWidth = 2.5;
  ctx.beginPath(); ctx.arc(center.x, center.y, outerRadius, -Math.PI * .78, Math.PI * .78); ctx.stroke();
  ctx.beginPath(); ctx.arc(center.x, center.y, innerRadius, -Math.PI * .68, Math.PI * .68); ctx.stroke();
  ctx.fillStyle = '#fff1bd'; ctx.beginPath(); ctx.arc(center.x, center.y, coreRadius, 0, Math.PI * 2); ctx.fill(); ctx.restore();
}
function drawDrop(ctx, d) {
  ctx.save(); ctx.translate(d.x, d.y + Math.sin(d.bob) * 4);
  if (d.life <= 5) { const warningTime = 5 - d.life, phase = 2 * Math.PI * (2 * warningTime + .3 * warningTime * warningTime); ctx.globalAlpha = Math.cos(phase) >= 0 ? 1 : .2 }
  drawAtlas(ctx, ART.ui, 10, 4, 4, 0, 8, 35, 14);
  if (d.type === 'waveCharge') { drawWaveChargeIcon(ctx); ctx.restore(); return }
  const pickupIndex = { candy: 0, focusCandy: 1, medkit: 2, vest: 3, knife: 4, pistol: 5, shotgun: 6, bazooka: 8, grenade: 9, machinegun: 10, flamethrower: 11, laser: 12 };
  const ammoIcons = [15, 15, 15, 7, 13, 9, 14, 12, 11];
  const icon = d.type === 'ammo' ? (ammoIcons[d.weaponIndex] ?? 15) : pickupIndex[d.type];
  const wide = ['knife', 'pistol', 'shotgun', 'bazooka', 'machinegun', 'flamethrower', 'laser', 'ammo'].includes(d.type);
  if (icon === undefined) console.error(`No hay sprite configurado para el pickup: ${d.type}`);
  else drawAtlas(ctx, ART.pickups, icon, 4, 4, 0, 0, wide ? 42 : 34, 34);
  ctx.restore();
}

function drawKidSprite(ctx, x, y, time, moving, monsterVariant, showAsChild) {
  const frame = moving ? Math.floor(time / 125) % 4 : 0;
  if (showAsChild) return drawAtlas(ctx, ART.actors, 4 + frame, 4, 4, x, y, 36, 44);
  const row = Math.abs(monsterVariant) % 4;
  return drawAtlas(ctx, ART.monsters, row * 4 + frame, 4, 4, x, y, 43, 47);
}
const LARGE_VEHICLE_SCALE = 1.3, HELICOPTER_SCALE = 1.37;
const VEHICLE_SPRITE_BASE_SIZE = Object.freeze({ patrol: [53, 36], van: [62, 41], tank: [48, 58], ufo: [73, 50] });
export function vehicleSpriteSize(vehicleType) {
  if (vehicleType === 'exosuit') return { width: Math.round(45 * LARGE_VEHICLE_SCALE), height: Math.round(68 * LARGE_VEHICLE_SCALE) };
  if (vehicleType === 'mech') return { width: Math.round(69 * LARGE_VEHICLE_SCALE), height: Math.round(80 * LARGE_VEHICLE_SCALE) };
  if (vehicleType === 'helicopter') return { width: Math.round(76 * HELICOPTER_SCALE * 1.08), height: Math.round(66 * HELICOPTER_SCALE * 1.08) };
  const [baseW, baseH] = VEHICLE_SPRITE_BASE_SIZE[vehicleType] || [52, 42];
  const scale = 1.4 * 1.15 * (vehicleType === 'ufo' ? .9 : 1);
  return { width: Math.round(baseW * scale), height: Math.round(baseH * scale) };
}
export function drawVehicleSprite(ctx, vehicleType, x, y, time, angle) {
  const spriteIndex = { patrol: 0, van: 1, tank: 2, helicopter: 3, exosuit: 4, mech: 4, ufo: 5 }[vehicleType];
  if (spriteIndex === undefined) return false;
  const { width, height } = vehicleSpriteSize(vehicleType);
  const floatY = vehicleType === 'ufo' ? Math.sin(time / 145) * 2 : vehicleType === 'mech' ? Math.sin(time / 190) : 0;
  const rotation = vehicleType === 'ufo' ? 0 : angle + Math.PI / 2;
  const draw = ['patrol', 'van', 'tank', 'ufo'].includes(vehicleType) ? drawAtlasFit : drawAtlas;
  return draw(ctx, ART.vehicles, spriteIndex, 2, 3, x, floatY, width, height, rotation);
}
function drawPerson(ctx, x, y, kind, faceX, faceY, time, vehicleType = null, hp = 1, maxHp = 1, rankLabel = '', uniform = '#384c5d', weaponIndex = null, angle = Math.PI / 2, moving = true, monsterVariant = 0, rankId = '', damageTint = false, childReveal = 0) {
  const vehicle = Boolean(vehicleType);
  ctx.save(); ctx.translate(x, y);
  const vehicleScale = ['exosuit', 'mech'].includes(vehicleType) ? LARGE_VEHICLE_SCALE : vehicleType === 'helicopter' ? HELICOPTER_SCALE : 1.15;
  const shadowWidth = vehicle ? Math.round((vehicleType === 'exosuit' ? 56 : vehicleType === 'mech' ? 84 : vehicleType === 'helicopter' ? 82 * 1.08 : vehicleType === 'ufo' ? 82 : 73) * vehicleScale) : 30;
  const shadowHeight = vehicleType === 'helicopter' ? Math.round(24 * vehicleScale) : vehicle ? Math.round((vehicleType === 'exosuit' ? 16 : vehicleType === 'mech' ? 22 : 19) * vehicleScale) : 13;
  drawAtlas(ctx, ART.ui, 10, 4, 4, 0, 8, shadowWidth, shadowHeight);
  const vehicleSprite = { patrol: 0, van: 1, tank: 2, helicopter: 3, exosuit: 4, mech: 4, ufo: 5 }[vehicleType];
  if (vehicleType === 'exosuit') {
    const frame = moving ? Math.floor(time / 135) % 4 : 0;
    const { width, height } = vehicleSpriteSize(vehicleType);
    drawAtlasFit(ctx, ART.exosuitWalk, frame, 4, 1, 0, 0, width, height);
  } else if (vehicleType === 'mech') {
    const frame = moving ? Math.floor(time / 135) % 4 : 0;
    const { width, height } = vehicleSpriteSize(vehicleType);
    drawAtlasFit(ctx, ART.robotWalk, frame, 2, 2, 0, 0, width, height);
  } else if (vehicleType === 'helicopter') {
    const rotation = angle + Math.PI / 2;
    const { width, height } = vehicleSpriteSize(vehicleType);
    drawAtlas(ctx, ART.helicopterBody, 0, 2, 2, 0, 0, width, height, rotation);
    drawHelicopterRotor(ctx, 0, 0, rotation, time, 1.06 * HELICOPTER_SCALE * 1.08);
  } else if (vehicleSprite !== undefined && vehicleType !== 'specter') {
    drawVehicleSprite(ctx, vehicleType, 0, 0, time, angle);
  } else if (kind === 'player') {
    const row = Math.abs(faceX) < .1 ? (faceY >= 0 ? 0 : 3) : (faceX < 0 ? 1 : 2), frame = moving ? Math.floor(time / 110) % 4 : 0;
    if (damageTint) { ctx.save(); ctx.filter = 'sepia(.52) saturate(1.4) hue-rotate(325deg)' }
    drawAtlas(ctx, ART.hero, row * 4 + frame, 4, 4, 0, -2, 48, 48);
    if (damageTint) ctx.restore();
  } else if (kind === 'kid') {
    const alpha = ctx.globalAlpha, reveal = Math.max(0, Math.min(1, childReveal));
    if (reveal < 1) { ctx.globalAlpha = alpha * (1 - reveal); drawKidSprite(ctx, 0, -2, time, moving, monsterVariant, false) }
    if (reveal > 0) { ctx.globalAlpha = alpha * reveal; drawKidSprite(ctx, 0, -2, time, moving, monsterVariant, true) }
    ctx.globalAlpha = alpha;
  } else if (kind === 'cop' && rankId === 'soldier') {
    const frame = moving ? Math.floor(time / 125) % 4 : 0;
    drawAtlasFit(ctx, ART.soldierWalk, frame, 4, 1, 0, -2, 26, 32);
  } else {
    const actorRow = { cop: 0, alien: 2, specter: 3 }[kind];
    if (actorRow !== undefined) {
      const frame = moving ? Math.floor(time / 125) % 4 : 0;
      const [spriteW, spriteH] = kind === 'specter' ? [42, 48] : kind === 'alien' ? [42, 47] : [36, 44];
      drawAtlas(ctx, ART.actors, actorRow * 4 + frame, 4, 4, 0, -2, spriteW, spriteH);
    }
  }
  ctx.shadowBlur = 0;
  const barY = vehicleType === 'mech' ? -60 : vehicleType === 'helicopter' ? -54 : vehicleType === 'ufo' ? -45 : vehicleType === 'tank' ? -42 : vehicleType === 'exosuit' ? -50 : vehicleType === 'van' ? -37 : vehicleType === 'patrol' ? -33 : vehicle ? -41 : -24;
  const barColor = '#b86b67';
  const healthBarWidth = vehicle ? Math.round((vehicleType === 'mech' ? 77 : vehicleType === 'helicopter' ? 71 * 1.08 : vehicleType === 'ufo' ? 69 : vehicleType === 'tank' ? 65 : 58) * vehicleScale) : 31;
  if (kind !== 'specter' && kind !== 'player') drawHealthBar(ctx, 0, barY, hp, maxHp, healthBarWidth, barColor);
  ctx.restore();
}
function drawAlienSpawnShield(ctx, actor, time) {
  const fade = Math.min(1, actor.spawnProtection / .2), pulse = .7 + .16 * (.5 + .5 * Math.sin(time / 55)), scale = 1 + .025 * Math.sin(time / 48), radius = 27 + 2 * Math.sin(time / 55);
  ctx.save(); ctx.translate(actor.x, actor.y); ctx.scale(scale, scale); ctx.globalAlpha = fade * pulse;
  ctx.shadowColor = '#a4ff88'; ctx.shadowBlur = 4; ctx.fillStyle = 'rgba(157,252,136,.06)'; ctx.strokeStyle = 'rgba(216,255,208,.78)'; ctx.lineWidth = 1.6;
  ctx.beginPath(); ctx.arc(0, 0, radius, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
  ctx.shadowBlur = 0; ctx.globalAlpha = fade * .25; ctx.strokeStyle = '#a4ff88'; ctx.lineWidth = 1;
  ctx.beginPath(); ctx.arc(0, 0, radius - 4, 0, Math.PI * 2); ctx.stroke();
  ctx.restore();
}
function drawFlameCloud(ctx, flame, time) {
  const age = flame.continuous ? flame.age : flame.maxLife - flame.life, progress = Math.min(1, age / flame.growthDuration), range = Math.max(1, flame.visibleRange ?? flame.range * progress), width = Math.max(16, range * .96), fade = flame.continuous ? 1 : Math.min(1, flame.life / .08);
  ctx.save(); ctx.translate(flame.x, flame.y); ctx.rotate(flame.angle); ctx.globalAlpha = fade * .68;
  const frame = Math.floor(time / 58) % 16;
  drawAtlas(ctx, ART.fire, frame, 4, 4, range / 2, 0, range, width);
  ctx.restore();
}
function drawProjectile(ctx, b) {
  const angle = Math.atan2(b.vy, b.vx), enemy = b.owner === 'cop';
  if (b.projectileType === 'alienBolt') {
    const fade = b.remainingTime < .35 ? Math.max(0, b.remainingTime / .35) : 1;
    ctx.save(); ctx.globalAlpha = fade; ctx.shadowColor = '#a4ff88'; ctx.shadowBlur = 12; ctx.fillStyle = '#a4ff88';
    ctx.beginPath(); ctx.arc(b.x, b.y, 4, 0, Math.PI * 2); ctx.fill(); ctx.shadowBlur = 0; ctx.fillStyle = '#f4ffd9';
    ctx.beginPath(); ctx.arc(b.x, b.y, 1.5, 0, Math.PI * 2); ctx.fill(); ctx.restore(); return;
  }
  if (b.projectileType === 'ufoWave') {
    const color = b.owner === 'player' ? '#c18fe8' : '#b994e8';
    ctx.save(); ctx.globalAlpha = .95; ctx.shadowColor = color; ctx.shadowBlur = 17;
    ctx.strokeStyle = color; ctx.lineWidth = 3.5; ctx.beginPath(); ctx.arc(b.x, b.y, b.radius, 0, Math.PI * 2); ctx.stroke();
    ctx.shadowBlur = 0; ctx.globalAlpha = .94; ctx.strokeStyle = '#fff'; ctx.lineWidth = 1.25; ctx.beginPath(); ctx.arc(b.x, b.y, b.radius, 0, Math.PI * 2); ctx.stroke();
    ctx.restore();
    return;
  }
  if (b.projectileType === 'laser') {
    const length = b.beamLength !== undefined ? (b.beamFilled ? b.beamLength : Math.min(b.beamLength, b.beamDistance ?? 0)) : 83;
    const fade = b.continuous ? 1 : b.remainingTime < .14 ? Math.max(0, b.remainingTime / .14) : 1;
    const color = enemy ? '#8deaff' : '#72d7c4';
    ctx.save(); ctx.globalAlpha = fade; ctx.translate(b.x, b.y); ctx.rotate(angle); ctx.lineCap = 'round'; ctx.shadowColor = color; ctx.shadowBlur = 17;
    ctx.strokeStyle = color; ctx.lineWidth = enemy ? 6 : 4; ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(length, 0); ctx.stroke();
    ctx.shadowBlur = 0; ctx.strokeStyle = '#fff'; ctx.lineWidth = enemy ? 2 : 1.5; ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(length, 0); ctx.stroke();
    ctx.restore(); return;
  }
  if (b.projectileType === 'pellet' || b.projectileType === 'enemyPellet') {
    const fill = enemy ? '#d58a5d' : '#f3e4b2', outline = enemy ? '#493239' : '#66543a';
    ctx.save(); ctx.fillStyle = fill; ctx.strokeStyle = outline; ctx.lineWidth = 1;
    ctx.beginPath(); ctx.arc(b.x, b.y, 3, 0, Math.PI * 2); ctx.fill(); ctx.stroke();
    ctx.restore(); return;
  }
  const sprites = { bullet: 0, enemyBullet: 1, machine: 4, enemyMachine: 5, rocket: 6, enemyRocket: 7, grenade: 8, pistolBullet: 0 };
  const index = sprites[b.projectileType];
  if (index === undefined) { console.error(`No hay sprite configurado para el proyectil: ${b.projectileType}`); return }
  const dimensions = b.projectileType === 'grenade' ? [17, 17] : b.projectileType.includes('Rocket') || b.projectileType === 'rocket' ? [26, 12] : b.projectileType.includes('Machine') || b.projectileType === 'machine' ? [20, 8] : [15, 9];
  drawCombatSprite(ctx, index, b.x, b.y, dimensions[0], dimensions[1], angle);
}

function worldViewBounds(camera, width, height, padding = 0) {
  const halfWidth = width / (2 * WORLD_ZOOM), halfHeight = height / (2 * WORLD_ZOOM);
  return { left: camera.x - halfWidth - padding, right: camera.x + halfWidth + padding, top: camera.y - halfHeight - padding, bottom: camera.y + halfHeight + padding };
}
function worldPointVisible(x, y, view, padding = 0) {
  return x + padding >= view.left && x - padding <= view.right && y + padding >= view.top && y - padding <= view.bottom;
}
function segmentIntersectsView(x1, y1, x2, y2, view) {
  const dx = x2 - x1, dy = y2 - y1, p = [-dx, dx, -dy, dy], q = [x1 - view.left, view.right - x1, y1 - view.top, view.bottom - y1];
  let start = 0, end = 1;
  for (let i = 0; i < 4; i++) {
    if (Math.abs(p[i]) < 1e-9) { if (q[i] < 0) return false; continue }
    const t = q[i] / p[i];
    if (p[i] < 0) start = Math.max(start, t); else end = Math.min(end, t);
    if (start > end) return false;
  }
  return true;
}
function projectileVisible(b, view) {
  if (b.projectileType === 'ufoWave') return worldPointVisible(b.x, b.y, view, b.radius || 0);
  if (b.projectileType === 'laser' && b.beamLength !== undefined) {
    const length = b.beamFilled ? b.beamLength : Math.min(b.beamLength, b.beamDistance ?? 0);
    return segmentIntersectsView(b.x, b.y, b.x + b.vx * length, b.y + b.vy * length, view);
  }
  return worldPointVisible(b.x, b.y, view, 32);
}
const clamp = (value, min, max) => Math.max(min, Math.min(max, value));
const smoothstep = (start, end, value) => { const t = clamp((value - start) / (end - start), 0, 1); return t * t * (3 - 2 * t) };
const pulse = (center, width, value) => Math.exp(-(((value - center) / width) ** 2));
export function realityFlashVisualState(progress) {
  const t = clamp(progress, 0, 1);
  const revealStart = REALITY_FLASH_PRELUDE / REALITY_FLASH_DURATION;
  const revealEnd = (REALITY_FLASH_PRELUDE + REALITY_FLASH_TRANSITION_IN) / REALITY_FLASH_DURATION;
  const returnStart = (REALITY_FLASH_PRELUDE + REALITY_FLASH_TRANSITION_IN + REALITY_FLASH_CHILD_DURATION) / REALITY_FLASH_DURATION;
  const monsterPerception = 1 - smoothstep(revealStart, revealEnd, t) + smoothstep(returnStart, 1, t);
  const distortion = clamp(pulse((revealStart + revealEnd) * .5, (revealEnd - revealStart) * .32, t) + .55 * pulse((returnStart + 1) * .5, (1 - returnStart) * .32, t), 0, 1);
  return { childReveal: 1 - clamp(monsterPerception, 0, 1), distortion, monsterPerception: clamp(monsterPerception, 0, 1) };
}
const REALITY_FLASH_PROCESSING_MAX_DIMENSION = 960;
let realityFlashCanvas = null, realityFlashContext = null, realityFlashSource = null;
export function realityFlashProcessingSize(width, height, maxDimension = REALITY_FLASH_PROCESSING_MAX_DIMENSION) {
  const scale = Math.min(1, maxDimension / Math.max(width, height, 1));
  return { width: Math.max(1, Math.round(width * scale)), height: Math.max(1, Math.round(height * scale)) };
}
export function drawRealityFlashDistortion(ctx, width, height, time, distortion, monsterPerception) {
  const strength = clamp(distortion, 0, 1), perception = clamp(monsterPerception, 0, 1);
  if (strength < .001 && perception < .001) return;
  const canvas = ctx.canvas, processingSize = realityFlashProcessingSize(canvas.width, canvas.height);
  if (!realityFlashCanvas) {
    realityFlashCanvas = canvas.ownerDocument.createElement('canvas');
    realityFlashContext = realityFlashCanvas.getContext('2d', { willReadFrequently: true });
  }
  if (realityFlashCanvas.width !== processingSize.width || realityFlashCanvas.height !== processingSize.height) {
    realityFlashCanvas.width = processingSize.width; realityFlashCanvas.height = processingSize.height;
  }
  realityFlashContext.drawImage(canvas, 0, 0, processingSize.width, processingSize.height);
  const image = realityFlashContext.getImageData(0, 0, processingSize.width, processingSize.height), pixels = image.data;
  if (!realityFlashSource || realityFlashSource.length !== pixels.length) realityFlashSource = new Uint8ClampedArray(pixels.length);
  realityFlashSource.set(pixels);
  const ca = Math.round(perception * .8 + strength * 5), amplitude = perception * 1.1 + strength * 1.5;
  const doubleExposure = strength * .28, exposure = 1 + .08 * strength * Math.sin(time * 25);
  for (let y = 0; y < processingSize.height; y++) {
    const lineShift = Math.round(Math.sin(y * .12 + time * 1.5) * amplitude + Math.sin(y * .05 + time * 8) * strength * 1.2);
    for (let x = 0; x < processingSize.width; x++) {
      const sx = clamp(x + lineShift, 0, processingSize.width - 1), redX = clamp(sx + ca, 0, processingSize.width - 1), blueX = clamp(sx - ca, 0, processingSize.width - 1), i = (y * processingSize.width + x) * 4;
      const ghostX = clamp(sx + Math.max(1, Math.round(strength * 3.5)), 0, processingSize.width - 1), ghostY = Math.max(0, y - 1), ghostI = (ghostY * processingSize.width + ghostX) * 4;
      const red = realityFlashSource[(y * processingSize.width + redX) * 4], green = realityFlashSource[(y * processingSize.width + sx) * 4 + 1], blue = realityFlashSource[(y * processingSize.width + blueX) * 4 + 2];
      pixels[i] = (red * (1 - doubleExposure) + realityFlashSource[ghostI] * doubleExposure) * exposure * (1 + .025 * perception);
      pixels[i + 1] = (green * (1 - doubleExposure) + realityFlashSource[ghostI + 1] * doubleExposure) * exposure;
      pixels[i + 2] = (blue * (1 - doubleExposure) + realityFlashSource[ghostI + 2] * doubleExposure) * exposure * (1 + .045 * perception);
    }
  }
  realityFlashContext.putImageData(image, 0, 0);
  ctx.save(); ctx.setTransform(1, 0, 0, 1, 0, 0); ctx.drawImage(realityFlashCanvas, 0, 0, canvas.width, canvas.height); ctx.restore();
}

const ULTRA_AFTERIMAGE_LIFETIME = 1000, ULTRA_AFTERIMAGE_INTERVAL = 70;
const ULTRA_AFTERIMAGE_FILTERS = [
  'sepia(1) saturate(7) hue-rotate(135deg)',
  'sepia(1) saturate(8) hue-rotate(170deg)',
  'sepia(1) saturate(8) hue-rotate(215deg)',
  'sepia(1) saturate(9) hue-rotate(270deg)'
];
export function advanceUltraInstinctAfterimages(afterimages, player, focusActive, moving, time, lastCaptureTime = -Infinity, nextId = 0) {
  const trail = afterimages.filter(image => time - image.time < ULTRA_AFTERIMAGE_LIFETIME);
  let last = lastCaptureTime, id = nextId;
  if (focusActive && moving && time - lastCaptureTime >= ULTRA_AFTERIMAGE_INTERVAL) {
    const faceX = player.dash > 0 ? player.dashX : player.lastMoveX;
    const faceY = player.dash > 0 ? player.dashY : player.lastMoveY;
    trail.push({
      x: player.x, y: player.y, faceX: faceX ?? 0, faceY: faceY ?? 1,
      time, id, filter: ULTRA_AFTERIMAGE_FILTERS[id % ULTRA_AFTERIMAGE_FILTERS.length]
    });
    last = time; id++;
  }
  return {
    afterimages: trail.map(image => ({ ...image, alpha: .28 * Math.max(0, 1 - (time - image.time) / ULTRA_AFTERIMAGE_LIFETIME) })),
    lastCaptureTime: last, nextId: id
  };
}

let previousPlayerPosition = null, playerAfterimages = [], playerAfterimageLastCapture = -Infinity, playerAfterimageNextId = 0;
function drawOffscreenIndicators(ctx, width, height, s, camera) {
  if (!s.active || s.over) return;
  const centerX = width / 2, centerY = height / 2, margin = 28, halfW = Math.max(1, centerX - margin), halfH = Math.max(1, centerY - margin), groups = new Map();
  for (const actor of s.enemies) {
    if (actor.hide > 0) continue;
    const dx = (actor.x - camera.x) * WORLD_ZOOM, dy = (actor.y - camera.y) * WORLD_ZOOM;
    if (Math.abs(dx) <= halfW && Math.abs(dy) <= halfH) continue;
    const scale = Math.min(halfW / Math.max(1, Math.abs(dx)), halfH / Math.max(1, Math.abs(dy)));
    const x = centerX + dx * scale, y = centerY + dy * scale, type = actor.kind === 'kid' ? 'kid' : 'enemy';
    const key = `${type}:${Math.round(x / 24)}:${Math.round(y / 24)}`;
    const group = groups.get(key) || { x: 0, y: 0, dx: 0, dy: 0, distance: 0, count: 0, type };
    group.x += x; group.y += y; group.dx += dx; group.dy += dy; group.distance += Math.hypot(actor.x - s.player.x, actor.y - s.player.y); group.count++; groups.set(key, group);
  }
  for (const group of groups.values()) {
    const x = group.x / group.count, y = group.y / group.count, angle = Math.atan2(group.dy, group.dx), color = '#ff786c';
    const distance = group.distance / group.count, fade = Math.max(0, Math.min(1, (distance - 250) / 1500));
    ctx.save(); ctx.globalAlpha = 1 - fade; ctx.translate(x, y); ctx.rotate(angle); ctx.fillStyle = color; ctx.shadowColor = '#090b12'; ctx.shadowBlur = 5;
    ctx.beginPath(); ctx.moveTo(9, 0); ctx.lineTo(-5, -5); ctx.lineTo(-3, 0); ctx.lineTo(-5, 5); ctx.closePath(); ctx.fill();
    if (group.count > 1) {
      ctx.shadowBlur = 0; ctx.beginPath(); ctx.arc(-12, 0, 7, 0, Math.PI * 2); ctx.fillStyle = '#111522'; ctx.fill();
      ctx.fillStyle = color; ctx.font = 'bold 9px Arial,sans-serif'; ctx.textAlign = 'center'; ctx.textBaseline = 'middle'; ctx.fillText(String(group.count), -12, 0);
    }
    ctx.restore();
  }
}
export function render(ctx, width, height, s, world, time, realTime = time) {
  const p = s.player, camera = cameraPosition(p, width, height); ctx.clearRect(0, 0, width, height);
  const view = worldViewBounds(camera, width, height);
  const flashDuration = Math.max(.001, s.realityFlashDuration || s.realityFlashTimer || .001);
  const flashProgress = s.realityFlashActive ? clamp(1 - s.realityFlashTimer / flashDuration, 0, 1) : 0;
  const flashVisual = s.realityFlashActive ? realityFlashVisualState(flashProgress) : null;
  if (!s.realityFlashActive) s.realityFlashKids = null;
  else if (!s.realityFlashKids) {
    const visibleKids = realityFlashChildrenInRange(s.enemies, camera, s.viewport);
    const shuffledKids = visibleKids.slice(), revealCount = realityFlashChildLimit(visibleKids.length);
    for (let i = shuffledKids.length - 1; i > 0; i--) {
      const j = Math.floor(Math.random() * (i + 1));
      [shuffledKids[i], shuffledKids[j]] = [shuffledKids[j], shuffledKids[i]];
    }
    s.realityFlashKids = new Set(shuffledKids.slice(0, revealCount));
  }
  const realityFlashKids = s.realityFlashKids || new Set();
  s.camera = camera;
  ctx.save(); ctx.translate(width / 2, height / 2); ctx.scale(WORLD_ZOOM, WORLD_ZOOM); ctx.translate(-width / 2, -height / 2);
  const visibleBuildings = drawCity(ctx, width, height, s, world, camera, time);
  const playerMoving = Boolean(p.dash > 0 || previousPlayerPosition && Math.hypot(p.x - previousPlayerPosition.x, p.y - previousPlayerPosition.y) > .35);
  const afterimageState = advanceUltraInstinctAfterimages(playerAfterimages, p, s.focusActive, playerMoving, realTime, playerAfterimageLastCapture, playerAfterimageNextId);
  playerAfterimages = afterimageState.afterimages; playerAfterimageLastCapture = afterimageState.lastCaptureTime; playerAfterimageNextId = afterimageState.nextId;
  previousPlayerPosition = { x: p.x, y: p.y };
  const moveX = p.lastMoveX ?? 0, moveY = p.lastMoveY ?? -1, moveAngle = Math.atan2(moveY, moveX);
  ctx.save(); ctx.translate(width / 2 - camera.x, height / 2 - camera.y);
  for (const d of s.drops) if (worldPointVisible(d.x, d.y, view, 32)) drawDrop(ctx, d);
  for (const e of s.enemies) if (e.airborne && e.hide <= 0 && worldPointVisible(e.x, e.y, view, 90)) {
    if (e.kind === 'kid' && e.emerging > 0) ctx.globalAlpha = .62 + .38 * (1 - e.emerging / .55);
    if (e.kind === 'specter' && e.emerging > 0) {
      const progress = 1 - e.emerging / .9; ctx.save(); ctx.globalAlpha = .45 * (1 - progress); drawCombatSprite(ctx, 11, e.x, e.y + 8, 28 + progress * 40, 17 + progress * 11); ctx.restore();
      ctx.globalAlpha = .12 + .48 * progress;
    }
    const monsterVariant = e.kind === 'kid' ? (e.monsterVariant ?? 0) : 0;
    drawPerson(ctx, e.x, e.y, e.kind, 0, 0, time, e.vehicleType, e.hp, e.maxHp, e.rankLabel, e.uniform, e.weaponIndex, e.angle ?? Math.PI / 2, e.speed > 0, monsterVariant, e.rankId, false, realityFlashKids.has(e) ? flashVisual?.childReveal ?? 0 : 0);
    if (e.rankId === 'alienTroop' && e.spawnProtection > 0) drawAlienSpawnShield(ctx, e, time);
    ctx.globalAlpha = 1;
  }
  for (const e of s.enemies) {
    if (e.windup <= 0) continue;
    if (e.vehicleType === 'mech') {
      const rayEnd = rayEndAtMapEdge(e.x, e.y, e.targetX, e.targetY);
      if (!segmentIntersectsView(e.x, e.y, rayEnd.x, rayEnd.y, view)) continue;
    } else if (e.vehicleType === 'ufo' ? !worldPointVisible(e.x, e.y, view, 50) : !worldPointVisible(e.targetX, e.targetY, view, 50)) continue;
    const pulse = .35 + .35 * (.5 + .5 * Math.sin(time / 45)); ctx.save(); ctx.globalAlpha = pulse;
    if (e.vehicleType === 'ufo') {
      const diameter = 84 + Math.sin(time / 45) * 10; drawCombatSprite(ctx, 11, e.x, e.y, diameter, diameter);
    } else if (e.vehicleType === 'mech') {
      const rayEnd = rayEndAtMapEdge(e.x, e.y, e.targetX, e.targetY);
      const length = Math.hypot(rayEnd.x - e.x, rayEnd.y - e.y), angle = Math.atan2(rayEnd.y - e.y, rayEnd.x - e.x);
      ctx.save(); ctx.translate(e.x, e.y); ctx.rotate(angle); ctx.lineCap = 'round'; ctx.shadowColor = '#ff526d'; ctx.shadowBlur = 15;
      ctx.strokeStyle = '#ff566e'; ctx.lineWidth = 4; ctx.setLineDash([12, 8]); ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(length, 0); ctx.stroke();
      ctx.shadowBlur = 0; ctx.strokeStyle = '#fff0df'; ctx.lineWidth = 1.5; ctx.setLineDash([2, 9]); ctx.beginPath(); ctx.moveTo(0, 0); ctx.lineTo(length, 0); ctx.stroke(); ctx.setLineDash([]); ctx.restore();
    } else {
      const size = 42 + Math.sin(time / 50) * 8; drawAtlas(ctx, ART.ui, 3, 4, 4, e.targetX, e.targetY, size, size);
    }
    ctx.restore();
  }
  for (const flame of s.flames) if (worldPointVisible(flame.x, flame.y, view, flame.range + 20)) drawFlameCloud(ctx, flame, time);
  for (const b of s.shots) if (projectileVisible(b, view)) drawProjectile(ctx, b);
  drawBuildings(ctx, visibleBuildings);
  for (const q of s.particles) if (worldPointVisible(q.x, q.y, view, 16)) { ctx.globalAlpha = Math.min(1, q.life * 3); drawCombatSprite(ctx, q.life > .42 ? 14 : 15, q.x, q.y, q.life > .42 ? 8 : 16, q.life > .42 ? 8 : 16) } ctx.globalAlpha = 1;
  const playerFlashing = s.player.invuln > 0 || s.player.hitFlash > 0;
  const groundActors = s.enemies.filter(e => !e.airborne && e.hide <= 0 && worldPointVisible(e.x, e.y, view, 90));
  groundActors.push(p);
  const visibleLamps = world.lamps.filter(lamp => worldPointVisible(lamp.x, lamp.y, view, LAMP_POST_SIZE.height));
  for (const depthEntry of groundDepthLayers(groundActors, visibleLamps)) {
    if (depthEntry.kind === 'lamp') { drawLampPost(ctx, depthEntry.lamp); continue }
    const actor = depthEntry.actor;
    if (actor === p) {
      const dashX = p.dashX ?? moveX, dashY = p.dashY ?? moveY, dashAngle = Math.atan2(dashY, dashX);
      for (const afterimage of playerAfterimages) {
        ctx.save(); ctx.globalAlpha = afterimage.alpha; ctx.filter = afterimage.filter;
        drawPerson(ctx, afterimage.x, afterimage.y, 'player', afterimage.faceX, afterimage.faceY, afterimage.time, null, p.hp, p.maxHp, '', '#384c5d', null, Math.atan2(afterimage.faceY, afterimage.faceX), true);
        ctx.restore();
      }
      if (!playerFlashing || Math.floor(realTime / 100) % 8 < 5) {
        drawPerson(ctx, p.x, p.y, 'player', moveX, moveY, realTime, null, p.hp, p.maxHp, '', '#384c5d', null, moveAngle, playerMoving, 0, '', p.invuln > 0 || p.hitFlash > 0);
        if (p.dash > 0 && !s.focusActive) { ctx.globalAlpha = .24; drawPerson(ctx, p.x - dashX * 23, p.y - dashY * 23, 'player', dashX, dashY, realTime, null, p.hp, p.maxHp, '', '#384c5d', null, dashAngle, playerMoving); ctx.globalAlpha = 1 }
      }
    } else {
      if (actor.kind === 'kid' && actor.emerging > 0) ctx.globalAlpha = .62 + .38 * (1 - actor.emerging / .55);
      if (actor.kind === 'specter' && actor.emerging > 0) {
        const progress = 1 - actor.emerging / .9; ctx.save(); ctx.globalAlpha = .45 * (1 - progress); drawCombatSprite(ctx, 11, actor.x, actor.y + 8, 28 + progress * 40, 17 + progress * 11); ctx.restore();
        ctx.globalAlpha = .12 + .48 * progress;
      }
      const monsterVariant = actor.kind === 'kid' ? (actor.monsterVariant ?? 0) : 0;
      drawPerson(ctx, actor.x, actor.y, actor.kind, 0, 0, time, actor.vehicleType, actor.hp, actor.maxHp, actor.rankLabel, actor.uniform, actor.weaponIndex, actor.angle ?? Math.PI / 2, actor.speed > 0, monsterVariant, actor.rankId, false, realityFlashKids.has(actor) ? flashVisual?.childReveal ?? 0 : 0);
      if (actor.rankId === 'alienTroop' && actor.spawnProtection > 0) drawAlienSpawnShield(ctx, actor, time);
      ctx.globalAlpha = 1;
    }
    for (const building of visibleBuildings) {
      if (!buildingOccludesActor(actor, building)) continue;
      const facade = building.facadeIndex ?? (building.kind === 'shop' ? 3 : ((building.id ?? 0) % 3));
      const occlusion = buildingOcclusionBounds(building);
      ctx.save(); ctx.beginPath(); ctx.rect(occlusion.x, occlusion.y, occlusion.width, occlusion.height); ctx.clip();
      drawAtlasFit(ctx, ART.rooftops, facade, 2, 2, building.x + building.w / 2, building.y + building.h / 2, building.w, building.h);
      ctx.restore();
    }
  }
  if (p.attackAnim > 0) {
    const aimAngle = Math.atan2(p.fy, p.fx), progress = Math.max(0, Math.min(1, 1 - p.attackAnim / Math.max(.01, p.attackDuration || .16)));
    if (p.attackWeapon === 1) {
      const sweep = 1 - (1 - progress) * (1 - progress), bladeAngle = aimAngle - .22 + sweep * .44, trail = Math.sin(Math.PI * progress);
      ctx.globalAlpha = .9 * trail; drawCombatSprite(ctx, 12, p.x + Math.cos(bladeAngle) * 8, p.y + Math.sin(bladeAngle) * 8, 74 / WORLD_ZOOM, 88 / WORLD_ZOOM, bladeAngle);
    } else if (p.attackWeapon === 0) {
      drawPunchArc(ctx, p.x + Math.cos(aimAngle) * 7, p.y + Math.sin(aimAngle) * 7, aimAngle, progress);
    }
  }
  ctx.restore();
  ctx.restore();
  if (s.realityFlashActive) {
    drawOffscreenIndicators(ctx, width, height, s, camera);
    drawRealityFlashDistortion(ctx, width, height, realTime / 1000, flashVisual.distortion, flashVisual.monsterPerception);
  } else drawOffscreenIndicators(ctx, width, height, s, camera);
}
