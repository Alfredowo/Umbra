import test from 'node:test';
import assert from 'node:assert/strict';

globalThis.Image=class TestImage{
  constructor(){this.complete=true;this.naturalWidth=64;this.naturalHeight=64}
  set src(value){this.source=value}
};

const {realityFlashVisualState}=await import('../js/renderer.js');

test('reality flash reveals selected children, holds reality, then returns to monsters',()=>{
  const opening=realityFlashVisualState(0);
  const rupture=realityFlashVisualState(.3);
  const reality=realityFlashVisualState(.5);
  const returnRupture=realityFlashVisualState(.96);
  const returned=realityFlashVisualState(1);

  assert.equal(opening.childReveal,0);
  assert.ok(rupture.childReveal>0&&rupture.childReveal<1);
  assert.ok(rupture.distortion>.5);
  assert.equal(reality.childReveal,1);
  assert.ok(reality.distortion<.01);
  assert.equal(returnRupture.childReveal,0);
  assert.ok(returnRupture.distortion>.2);
  assert.equal(returned.childReveal,0);
});
