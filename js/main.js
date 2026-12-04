import {createWorld,MAP} from './world.js';
import {createGame,stepGame,startGame,WEAPONS,CANDY_BOOST_DURATION} from './game.js';
import {render} from './renderer.js';
import {AudioSfx} from './audio.js';

const canvas=document.querySelector('#world'),ctx=canvas.getContext('2d');
const world=createWorld(),state=createGame(world),audio=new AudioSfx();
const down=new Set(),pressed=new Set();
const ui={
  startScreen:document.querySelector('#start-screen'),pause:document.querySelector('#pause-screen'),end:document.querySelector('#end-screen'),
  start:document.querySelector('#start'),restart:document.querySelector('#restart'),endCopy:document.querySelector('#end-copy'),finalScore:document.querySelector('#final-score'),boost:document.querySelector('#boost-indicator'),boostFill:document.querySelector('#boost-fill'),instinctGlow:document.querySelector('#instinct-glow'),
  hearts:document.querySelector('#hearts'),energy:document.querySelector('#energy-value'),fill:document.querySelector('#energy-fill'),
  weapon:document.querySelector('#weapon'),ammo:document.querySelector('#ammo-count'),candy:document.querySelector('#candy-count'),heals:document.querySelector('#heal-count'),score:document.querySelector('#score-value'),clock:document.querySelector('#clock'),
  alert:document.querySelector('#alert'),toast:document.querySelector('#toast')
};
let width=innerWidth,height=innerHeight,dpr=1,last=0,toastText='';

function resize(){
  dpr=Math.min(2,window.devicePixelRatio||1);width=innerWidth;height=innerHeight;
  state.viewport={width,height};
  canvas.width=Math.round(width*dpr);canvas.height=Math.round(height*dpr);canvas.style.width=width+'px';canvas.style.height=height+'px';
  ctx.setTransform(dpr,0,0,dpr,0,0);
}
function begin(){
  audio.unlock();audio.startMusic();startGame(state);ui.startScreen.hidden=true;ui.pause.hidden=true;ui.end.hidden=true;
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
  ui.ammo.textContent=WEAPONS[p.weapon].kind==='ranged'?p.ammo[p.weapon]+' BALAS':'—';
  ui.candy.textContent=String(p.candy);
  ui.heals.textContent=String(p.heals);
  ui.score.textContent=p.score.toLocaleString('es-MX');
  ui.boost.hidden=state.boost<=0;
  ui.instinctGlow.hidden=state.boost<=0;
  ui.boostFill.style.width=(Math.max(0,Math.min(1,state.boost/CANDY_BOOST_DURATION))*100)+'%';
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
    swap:pressed.has('KeyA'),heal:pressed.has('KeyS')
  };
}
function frame(now){
  const dt=Math.min(.04,(now-last)/1000||0);last=now;
  if(state.active&&!state.paused){
    stepGame(state,actionInput(),dt);
    for(const event of state.events)audio.play(event);
    if(state.over){
      ui.endCopy.textContent='Resististe '+Math.floor(state.elapsed)+' segundos y detuviste a '+state.kills+' figuras.';
      ui.finalScore.textContent=state.player.score.toLocaleString('es-MX');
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
