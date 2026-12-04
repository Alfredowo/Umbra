import {createWorld,MAP} from './world.js';
import {createGame,stepGame,startGame,WEAPONS} from './game.js';
import {render} from './renderer.js';
import {AudioSfx} from './audio.js';

const canvas=document.querySelector('#world'),ctx=canvas.getContext('2d');
const root=document.querySelector('#game');
const world=createWorld(),state=createGame(world),audio=new AudioSfx();
const down=new Set(),pressed=new Set();
const ui={
  startScreen:document.querySelector('#start-screen'),pause:document.querySelector('#pause-screen'),end:document.querySelector('#end-screen'),
  start:document.querySelector('#start'),restart:document.querySelector('#restart'),endCopy:document.querySelector('#end-copy'),
  hearts:document.querySelector('#hearts'),energy:document.querySelector('#energy-value'),fill:document.querySelector('#energy-fill'),
  weapon:document.querySelector('#weapon'),candy:document.querySelector('#candy-count'),clock:document.querySelector('#clock'),
  alert:document.querySelector('#alert'),toast:document.querySelector('#toast')
};
let width=innerWidth,height=innerHeight,dpr=1,last=0,toastText='';

function resize(){
  dpr=Math.min(2,window.devicePixelRatio||1);width=innerWidth;height=innerHeight;
  canvas.width=Math.round(width*dpr);canvas.height=Math.round(height*dpr);canvas.style.width=width+'px';canvas.style.height=height+'px';
  ctx.setTransform(dpr,0,0,dpr,0,0);
}
function toggleFullscreen(){
  if(document.fullscreenElement)document.exitFullscreen?.().catch(()=>{});
  else root.requestFullscreen?.().catch(()=>{});
}
function begin(){
  audio.unlock();startGame(state);ui.startScreen.hidden=true;ui.pause.hidden=true;ui.end.hidden=true;
  document.documentElement.requestFullscreen?.().catch(()=>{});
}
function showToast(){
  if(state.toast&&state.toast!==toastText){toastText=state.toast;ui.toast.textContent=toastText;ui.toast.classList.add('show')}
  else if(state.toastTime<=0){toastText='';ui.toast.classList.remove('show')}
}
function updateHud(){
  const p=state.player;
  ui.hearts.innerHTML='';
  for(let i=0;i<5;i++){const heart=document.createElement('i');heart.className='heart'+(i>=p.hp?' off':'');ui.hearts.append(heart)}
  ui.energy.textContent=String(Math.floor(p.energy));ui.fill.style.width=p.energy+'%';
  ui.fill.style.filter=state.boost>0?'brightness(1.45)':'';
  ui.weapon.textContent=WEAPONS[p.weapon].name.toUpperCase();
  ui.candy.textContent=String(p.candy);
  ui.alert.hidden=!state.alerted;
  const total=47+Math.floor(state.elapsed),minute=total%60,hour=(23+Math.floor(total/60))%24;
  ui.clock.innerHTML=String(hour).padStart(2,'0')+':'+String(minute).padStart(2,'0')+' <span>31 OCT</span>';
  showToast();
}
function actionInput(){
  return {
    dx:(down.has('ArrowRight')?1:0)-(down.has('ArrowLeft')?1:0),
    dy:(down.has('ArrowDown')?1:0)-(down.has('ArrowUp')?1:0),
    attack:pressed.has('KeyZ'),dash:pressed.has('KeyX'),candy:pressed.has('KeyC'),
    swap:pressed.has('KeyA'),special:pressed.has('KeyS')
  };
}
function frame(now){
  const dt=Math.min(.04,(now-last)/1000||0);last=now;
  if(state.active&&!state.paused){
    stepGame(state,actionInput(),dt);
    for(const event of state.events)audio.play(event);
    if(state.over){
      ui.endCopy.textContent='Resististe '+Math.floor(state.elapsed)+' segundos y detuviste a '+state.kills+' figuras.';
      ui.end.hidden=false;
    }
  }
  render(ctx,width,height,state,world,now);
  updateHud();pressed.clear();requestAnimationFrame(frame);
}

window.addEventListener('resize',resize);
window.addEventListener('keydown',e=>{
  if(['ArrowUp','ArrowDown','ArrowLeft','ArrowRight','Space'].includes(e.code))e.preventDefault();
  if(e.repeat)return;
  if(e.code==='KeyF'){toggleFullscreen();return}
  if(e.code==='Escape'&&state.active&&!state.over){
    state.paused=!state.paused;ui.pause.hidden=!state.paused;return;
  }
  if(!state.active&&!state.over&&e.code==='Enter'){begin();return}
  down.add(e.code);pressed.add(e.code);
});
window.addEventListener('keyup',e=>down.delete(e.code));
window.addEventListener('blur',()=>down.clear());
ui.start.addEventListener('click',begin);
ui.restart.addEventListener('click',begin);
resize();last=performance.now();requestAnimationFrame(frame);
