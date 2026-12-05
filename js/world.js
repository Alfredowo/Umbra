export const MAP={width:4200,height:3200,street:132,block:520};
const streetEnd=size=>Math.max(size,Math.floor((size-1)/MAP.block)*MAP.block+MAP.street);
export const WALK_BOUNDS={width:streetEnd(MAP.width),height:streetEnd(MAP.height)};

export function createWorld(){
  const buildings=[],trees=[],cars=[];
  let n=0;
  for(let y=0;y<MAP.height-480;y+=MAP.block){
    for(let x=0;x<MAP.width-480;x+=MAP.block){
      buildings.push({id:n++,blockX:Math.floor(x/MAP.block),blockY:Math.floor(y/MAP.block),x:x+150,y:y+145,w:132,h:120,kind:(n%3===0?'shop':'house')});
      buildings.push({id:n++,blockX:Math.floor(x/MAP.block),blockY:Math.floor(y/MAP.block),x:x+322,y:y+320,w:132,h:112,kind:(n%4===0?'shop':'house')});
      trees.push({x:x+468,y:y+174,r:23},{x:x+290,y:y+463,r:24});
      cars.push({x:x+68,y:y+180,w:48,h:25,angle:0},{x:x+190,y:y+468,w:48,h:25,angle:Math.PI/2});
    }
  }
  return {buildings,trees,cars,houses:buildings.filter(building=>building.kind==='house')};
}

export function blocked(x,y,r,world,edgeX=r,edgeY=r,maxX=MAP.width,maxY=MAP.height){
  if(x<edgeX||y<edgeY||x>maxX-edgeX||y>maxY-edgeY)return true;
  for(const b of world.buildings)if(x+r>b.x&&x-r<b.x+b.w&&y+r>b.y&&y-r<b.y+b.h)return true;
  for(const c of world.cars)if(Math.abs(x-c.x)<c.w*.55+r&&Math.abs(y-c.y)<c.h*.75+r)return true;
  return false;
}

export function randomHouseExit(world,player,minDistance=150,maxDistance=720){
  const candidates=world.houses.map(house=>houseExit(house)).map(exit=>({
    ...exit,distance:Math.hypot(exit.homeX-player.x,exit.homeY-player.y)
  })).filter(exit=>exit.distance>minDistance&&exit.distance<maxDistance&&!blocked(exit.x,exit.y,10,world));
  const options=candidates.length?candidates:world.houses.map(house=>{
    return {...houseExit(house),distance:0};
  });
  return options[Math.floor(Math.random()*options.length)];
}

export function houseExit(house){
  const homeX=house.x+house.w/2,homeY=house.y+house.h+17;
  return {house,homeX,homeY,x:homeX,y:homeY+12};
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
