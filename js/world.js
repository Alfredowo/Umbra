export const MAP={width:5120,height:3840,street:132,block:640};
const streetEnd=size=>Math.max(size,Math.floor((size-1)/MAP.block)*MAP.block+MAP.street);
export const WALK_BOUNDS={width:streetEnd(MAP.width),height:streetEnd(MAP.height)};
// Alpha bounds of the four 2x2 rooftop atlas frames; right and bottom are exclusive.
const ROOF_ALPHA_BOUNDS=[
  [104,106,576,558],
  [69,106,541,555],
  [106,70,568,507],
  [73,71,535,510]
];
const ROOF_CELL_WIDTH=1281/2,ROOF_CELL_HEIGHT=1228/2,BUILDING_SPRITE_PADDING=10;
const CITY_COLUMNS=Math.ceil(MAP.width/MAP.block),CITY_ROWS=Math.ceil(MAP.height/MAP.block);
const blockKey=(column,row)=>row*CITY_COLUMNS+column;

function buildingsInBounds(world,left,top,right,bottom){
  const grid=world.buildingGrid;
  if(!grid)return world.buildings;
  const minColumn=Math.max(0,Math.floor(left/MAP.block)),maxColumn=Math.min(CITY_COLUMNS-1,Math.floor(right/MAP.block));
  const minRow=Math.max(0,Math.floor(top/MAP.block)),maxRow=Math.min(CITY_ROWS-1,Math.floor(bottom/MAP.block));
  const candidates=[];
  for(let row=minRow;row<=maxRow;row++)for(let column=minColumn;column<=maxColumn;column++){
    const bucket=grid.get(blockKey(column,row));
    if(bucket)candidates.push(...bucket);
  }
  return candidates;
}

function buildingCollisionBounds(x,y,w,h,roofIndex){
  const [left,top,right,bottom]=ROOF_ALPHA_BOUNDS[roofIndex];
  const spriteWidth=w+BUILDING_SPRITE_PADDING*2,spriteHeight=h+BUILDING_SPRITE_PADDING*2;
  return {
    left:x-BUILDING_SPRITE_PADDING+left/ROOF_CELL_WIDTH*spriteWidth,
    top:y-BUILDING_SPRITE_PADDING+top/ROOF_CELL_HEIGHT*spriteHeight,
    right:x-BUILDING_SPRITE_PADDING+right/ROOF_CELL_WIDTH*spriteWidth,
    bottom:y-BUILDING_SPRITE_PADDING+bottom/ROOF_CELL_HEIGHT*spriteHeight
  };
}

export function createWorld(){
  const buildings=[],trees=[],cars=[];
  let n=0;
  for(let y=0;y<MAP.height-480;y+=MAP.block){
    for(let x=0;x<MAP.width-480;x+=MAP.block){
      const placements=[
        {x:x+150,y:y+145,w:132,h:120},
        {x:x+340,y:y+145,w:132,h:120},
        {x:x+150,y:y+370,w:132,h:112},
        {x:x+340,y:y+370,w:132,h:112}
      ];
      for(let i=0;i<placements.length;i++){
        const id=n++,roofIndex=i===3?3:id%3,placement=placements[i];
        buildings.push({id,blockX:Math.floor(x/MAP.block),blockY:Math.floor(y/MAP.block),...placement,
          kind:i===3?'shop':'house',roofIndex,
          collisionBounds:buildingCollisionBounds(placement.x,placement.y,placement.w,placement.h,roofIndex)});
      }
      trees.push({x:x+570,y:y+310,r:23},{x:x+290,y:y+555,r:24});
    }
  }
  const buildingGrid=new Map();
  for(const building of buildings){
    const key=blockKey(building.blockX,building.blockY);
    if(!buildingGrid.has(key))buildingGrid.set(key,[]);
    buildingGrid.get(key).push(building);
  }
  return {buildings,buildingGrid,trees,cars,houses:buildings.filter(building=>building.kind==='house')};
}

export function blocked(x,y,r,world,edgeX=r,edgeY=r,maxX=MAP.width,maxY=MAP.height){
  if(x<edgeX||y<edgeY||x>maxX-edgeX||y>maxY-edgeY)return true;
  for(const b of buildingsInBounds(world,x-r,y-r,x+r,y+r)){
    const {left,top,right,bottom}=b.collisionBounds||{left:b.x,top:b.y,right:b.x+b.w,bottom:b.y+b.h};
    const nearestX=Math.max(left,Math.min(x,right)),nearestY=Math.max(top,Math.min(y,bottom));
    const dx=x-nearestX,dy=y-nearestY;
    if(dx*dx+dy*dy<r*r)return true;
  }
  return false;
}

export function segmentIntersectsBuilding(x1,y1,x2,y2,world,radius=0){
  const left=Math.min(x1,x2)-radius,right=Math.max(x1,x2)+radius;
  const top=Math.min(y1,y2)-radius,bottom=Math.max(y1,y2)+radius;
  for(const building of buildingsInBounds(world,left,top,right,bottom)){
    const bounds=building.collisionBounds||{left:building.x,top:building.y,right:building.x+building.w,bottom:building.y+building.h};
    const axes=[
      [x1,x2-x1,bounds.left-radius,bounds.right+radius],
      [y1,y2-y1,bounds.top-radius,bounds.bottom+radius]
    ];
    let start=0,end=1,intersects=true;
    for(const [origin,delta,min,max] of axes){
      if(Math.abs(delta)<1e-9){if(origin<min||origin>max){intersects=false;break}continue}
      let near=(min-origin)/delta,far=(max-origin)/delta;
      if(near>far)[near,far]=[far,near];
      start=Math.max(start,near);end=Math.min(end,far);
      if(start>end){intersects=false;break}
    }
    if(intersects)return true;
  }
  return false;
}

export function randomBuildingExit(world,player,minDistance=150,maxDistance=720){
  const candidates=world.buildings.map(building=>buildingExit(building)).map(exit=>({
    ...exit,distance:Math.hypot(exit.homeX-player.x,exit.homeY-player.y)
  })).filter(exit=>exit.distance>minDistance&&exit.distance<maxDistance&&!blocked(exit.x,exit.y,10,world));
  const options=candidates.length?candidates:world.buildings.map(building=>{
    return {...buildingExit(building),distance:0};
  });
  return options[Math.floor(Math.random()*options.length)];
}

export function buildingExit(building){
  const homeX=building.x+building.w/2,homeY=building.y+building.h+17;
  return {building,homeX,homeY,x:homeX,y:homeY+12};
}

export function randomOffscreenPoint(world,player,viewport,preferredDirection=null){
  const width=viewport?.width||1280,height=viewport?.height||720,margin=24;
  const halfW=width/2+margin,halfH=height/2+margin;
  for(let i=0;i<100;i++){
    const side=randomOffscreenSide(preferredDirection);
    const x=side<2?player.x+(Math.random()*2-1)*width/2:player.x+(side===2?-halfW:halfW);
    const y=side>=2?player.y+(Math.random()*2-1)*height/2:player.y+(side===0?-halfH:halfH);
    if(x>25&&y>25&&x<MAP.width-25&&y<MAP.height-25&&!blocked(x,y,18,world))return{x,y};
  }
  return{x:Math.max(25,Math.min(MAP.width-25,player.x+halfW)),y:Math.max(25,Math.min(MAP.height-25,player.y+halfH))};
}

function randomOffscreenSide(direction){
  if(!direction||Math.hypot(direction.x,direction.y)<.1)return Math.floor(Math.random()*4);
  const sides=[{x:0,y:-1},{x:0,y:1},{x:-1,y:0},{x:1,y:0}]
    .map((side,index)=>({index,dot:side.x*direction.x+side.y*direction.y}))
    .sort((a,b)=>b.dot-a.dot);
  const roll=Math.random();
  return sides[roll<.55?0:roll<.75?1:roll<.95?2:3].index;
}
