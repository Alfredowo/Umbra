import test from 'node:test';
import assert from 'node:assert/strict';

globalThis.Image=class TestImage{
  constructor(){this.complete=true;this.naturalWidth=64;this.naturalHeight=64}
  set src(value){this.source=value}
};

const {realityFlashVisualState,drawRealityFlashDistortion}=await import('../js/renderer.js');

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

test('reality flash glitch visibly separates color channels at full rupture strength',()=>{
  const width=20,height=1,image={data:new Uint8ClampedArray(width*4)};
  for(let x=0;x<width;x++){
    const i=x*4;image.data[i]=x*10;image.data[i+1]=x*10;image.data[i+2]=x*10;image.data[i+3]=255;
  }
  let output;
  const ctx={getImageData:()=>image,putImageData:result=>{output=result.data}};

  drawRealityFlashDistortion(ctx,width,height,0,1,0);

  const pixel=10*4;
  assert.ok(output[pixel]-output[pixel+2]>=60);
});

test('reality flash horizontal displacement keeps its previous low-amplitude motion',()=>{
  const width=80,image={data:new Uint8ClampedArray(width*4)};
  for(let x=0;x<width;x++){
    const i=x*4;image.data[i]=x*2;image.data[i+1]=x*2;image.data[i+2]=x*2;image.data[i+3]=255;
  }
  let output;
  const ctx={getImageData:()=>image,putImageData:result=>{output=result.data}};

  drawRealityFlashDistortion(ctx,width,1,.5,1,0);

  assert.equal(output[20*4+1],42);
});
