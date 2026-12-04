export const MAP={width:4200,height:3200,street:132,block:520};

export function createWorld(){
  const buildings=[],trees=[],cars=[];
  let n=0;
  for(let y=0;y<MAP.height-480;y+=MAP.block){
    for(let x=0;x<MAP.width-480;x+=MAP.block){
      buildings.push({id:n++,x:x+150,y:y+145,w:132,h:120,kind:(n%3===0?'shop':'house')});
      buildings.push({id:n++,x:x+322,y:y+320,w:132,h:112,kind:(n%4===0?'shop':'house')});
      trees.push({x:x+62,y:y+330,r:25},{x:x+468,y:y+174,r:23},{x:x+290,y:y+463,r:24});
      cars.push({x:x+68,y:y+180,w:48,h:25,angle:0},{x:x+282,y:y+468,w:48,h:25,angle:Math.PI/2});
    }
  }
  return {buildings,trees,cars};
}

export function blocked(x,y,r,world){
  if(x<r||y<r||x>MAP.width-r||y>MAP.height-r)return true;
  for(const b of world.buildings)if(x+r>b.x&&x-r<b.x+b.w&&y+r>b.y&&y-r<b.y+b.h)return true;
  for(const t of world.trees)if(Math.hypot(x-t.x,y-t.y)<r+t.r*.72)return true;
  for(const c of world.cars)if(Math.abs(x-c.x)<c.w*.55+r&&Math.abs(y-c.y)<c.h*.75+r)return true;
  return false;
}

export function randomStreetPoint(player,world,minDistance=240,maxDistance=390){
  for(let i=0;i<80;i++){
    const a=Math.random()*Math.PI*2,d=minDistance+Math.random()*(maxDistance-minDistance);
    const x=Math.max(30,Math.min(MAP.width-30,player.x+Math.cos(a)*d));
    const y=Math.max(30,Math.min(MAP.height-30,player.y+Math.sin(a)*d));
    if(!blocked(x,y,15,world))return{x,y};
  }
  return{x:player.x+180,y:player.y+100};
}
