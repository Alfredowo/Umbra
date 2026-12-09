import test from 'node:test';
import assert from 'node:assert/strict';
import { existsSync, readFileSync, readdirSync } from 'node:fs';
import { join, extname } from 'node:path';
import { fileURLToPath } from 'node:url';

globalThis.Image = class TestImage { set src(value) { this.source = value } get src() { return this.source } };
const projectRoot = fileURLToPath(new URL('../', import.meta.url));
const imageExtensions = new Set(['.png', '.jpg', '.jpeg', '.gif', '.bmp', '.tif', '.tiff', '.webp']);
const { ART } = await import('../js/renderer.js');
function walkImages(directory) {
  return readdirSync(directory, { withFileTypes: true }).flatMap(entry => {
    const path = join(directory, entry.name);
    if (entry.isDirectory()) return walkImages(path);
    return imageExtensions.has(extname(entry.name).toLowerCase()) ? [path] : [];
  });
}

test('project artwork uses WebP and houses load from the new facade atlas', () => {
  const spriteRoot = join(projectRoot, 'assets', 'sprites');
  const imageFiles = [...walkImages(join(projectRoot, 'assets')), ...walkImages(join(projectRoot, 'art-direction'))];
  assert.ok(imageFiles.length > 0);
  assert.deepEqual(imageFiles.filter(path => extname(path).toLowerCase() !== '.webp'), []);
  assert.equal(existsSync(join(spriteRoot, 'optimized')), false);
  for (const [name, image] of Object.entries(ART)) {
    assert.equal(extname(fileURLToPath(image.src)).toLowerCase(), '.webp', `${name} should use WebP`);
    assert.ok(existsSync(fileURLToPath(image.src)), `${name} asset should exist`);
  }

  const houseAtlas = readFileSync(join(spriteRoot, 'autumn-house-facade-atlas.webp'));
  assert.equal(houseAtlas.toString('ascii', 0, 4), 'RIFF');
  assert.equal(houseAtlas.toString('ascii', 8, 12), 'WEBP');
  assert.ok(ART.rooftops.src.endsWith('/assets/sprites/autumn-house-facade-atlas.webp'));
});
