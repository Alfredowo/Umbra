import test from 'node:test';
import assert from 'node:assert/strict';

globalThis.Image=class TestImage{
  constructor(){this.complete=true;this.naturalWidth=64;this.naturalHeight=64}
  set src(value){this.source=value}
};

const {realityFlashVisualState,drawRealityFlashDistortion,autumnLeafClusterAt,drawLampLight,LAMP_POST_SIZE,LAMP_LIGHT_RADIUS}=await import('../js/renderer.js');

test('autumn leaf litter is stable, sparse, and bounded to each paving cell',()=>{
  let populated=0,empty=0;
  let sampleCell=null,sampleCluster=null;
  for(let row=-20;row<20;row++)for(let column=-20;column<20;column++){
    const cluster=autumnLeafClusterAt(column,row);
    if(cluster){
      populated++;
      if(!sampleCell){sampleCell={column,row};sampleCluster=cluster}
    }else empty++;
  }
  assert.ok(populated>0&&empty>populated);
  assert.ok(populated/1600>=.18&&populated/1600<=.25);
  assert.deepEqual(autumnLeafClusterAt(sampleCell.column,sampleCell.row),sampleCluster);
  assert.ok(sampleCluster.x>=0&&sampleCluster.x<112&&sampleCluster.y>=0&&sampleCluster.y<112);
  assert.ok(sampleCluster.leaves.length>=2&&sampleCluster.leaves.length<=4);
  assert.ok(sampleCluster.leaves.every(leaf=>leaf.color.startsWith('#')));
});

test('street lamp light is a translucent golden radial glow that fades at its edge',()=>{
  const stops=[],calls=[];let fillStyle;
  const gradient={addColorStop:(position,color)=>stops.push({position,color})};
  const ctx={
    save(){},restore(){},beginPath(){},fill(){calls.push('fill')},
    createRadialGradient:(...args)=>{calls.push(args);return gradient},
    arc:(...args)=>calls.push(args),
    set fillStyle(value){fillStyle=value}
  };

  drawLampLight(ctx,40,70,64);

  assert.deepEqual(calls[0],[40,70,0,40,70,64]);
  assert.deepEqual(calls[1],[40,70,64,0,Math.PI*2]);
  assert.equal(fillStyle,gradient);
  assert.equal(calls[2],'fill');
  assert.ok(stops.length>=3);
  const parsedStops=stops.map(({color})=>{
    const [,red,green,blue,alpha]=color.match(/rgba\((\d+),\s*(\d+),\s*(\d+),\s*([\d.]+)\)/)||[];
    assert.ok(Number(red)>Number(green)&&Number(green)>Number(blue));
    assert.ok(Number(green)/Number(red)>.48&&Number(green)/Number(red)<.68);
    return Number(alpha);
  });
  assert.ok(parsedStops[0]>=.28&&parsedStops[0]<=.32);
  assert.ok(parsedStops.every((alpha,index)=>index===0||alpha<parsedStops[index-1]));
  assert.deepEqual(stops.map(stop=>stop.position),[0,.16,.42,.72,1]);
  assert.ok(parsedStops[1]<=.17&&parsedStops[2]<=.06&&parsedStops[3]<=.02);
  assert.equal(stops.at(-1).position,1);
  assert.equal(stops.at(-1).color.endsWith(', 0)'),true);
});

test('street lamps grow without enlarging their light pools',()=>{
  assert.deepEqual(LAMP_POST_SIZE,{width:56,height:74});
  assert.equal(LAMP_LIGHT_RADIUS,64);
});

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
