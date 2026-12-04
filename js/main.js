import {createWorld,MAP} from './world.js';
import {createGame,stepGame,startGame,WEAPONS,CANDY_BOOST_DURATION} from './game.js';
import {render} from './renderer.js';
import {AudioSfx} from './audio.js';

const canvas=document.querySelector('#world'),ctx=canvas.getContext('2d');
const gameElement=document.querySelector('#game'),aimCursor=document.querySelector('#aim-cursor');
const world=createWorld(),state=createGame(world),audio=new AudioSfx();
const down=new Set(),pressed=new Set();
const pointer={x:innerWidth/2,y:innerHeight/2};
let mouseAttack=false,weaponDelta=0;
const ui={
  startScreen:document.querySelector('#start-screen'),pause:document.querySelector('#pause-screen'),end:document.querySelector('#end-screen'),
  start:document.querySelector('#start'),restart:document.querySelector('#restart'),endCopy:document.querySelector('#end-copy'),finalScore:document.querySelector('#final-score'),boost:document.querySelector('#boost-indicator'),boostFill:document.querySelector('#boost-fill'),instinctGlow:document.querySelector('#instinct-glow'),
  hearts:document.querySelector('#hearts'),energy:document.querySelector('#energy-value'),fill:document.querySelector('#energy-fill'),
  weapon:document.querySelector('#weapon'),weaponList:document.querySelector('#weapon-list'),ammo:document.querySelector('#ammo-count'),candy:document.querySelector('#candy-count'),heals:document.querySelector('#heal-count'),score:document.querySelector('#score-value'),clock:document.querySelector('#clock'),
  alert:document.querySelector('#alert'),toast:document.querySelector('#toast')
};
let width=innerWidth,height=innerHeight,dpr=1,last=0,toastText='',weaponListSignature='';

function resize(){
  dpr=Math.min(2,window.devicePixelRatio||1);width=innerWidth;height=innerHeight;
  state.viewport={width,height};
  canvas.width=Math.round(width*dpr);canvas.height=Math.round(height*dpr);canvas.style.width=width+'px';canvas.style.height=height+'px';
  ctx.setTransform(dpr,0,0,dpr,0,0);
}
function begin(){
  audio.unlock();audio.startMusic();startGame(state);ui.startScreen.hidden=true;ui.pause.hidden=true;ui.end.hidden=true;
  gameElement.classList.add('playing');aimCursor.style.left=pointer.x+'px';aimCursor.style.top=pointer.y+'px';
}
function showToast(){
  if(state.toast&&state.toast!==toastText){toastText=state.toast;ui.toast.textContent=toastText;ui.toast.classList.add('show')}
  else if(state.toastTime<=0){toastText='';ui.toast.classList.remove('show')}
}
function updateHud(){
  const p=state.player;
  const signature=p.owned.map((owned,index)=>owned?`${index}:${p.ammo[index]}`:'-').join('|')+`|${p.weapon}`;
  if(signature!==weaponListSignature){
    ui.weaponList.replaceChildren();
    for(let i=0;i<WEAPONS.length;i++)if(p.owned[i]){
      const row=document.createElement('div');row.className='owned-weapon'+(i===p.weapon?' active':'');
      row.setAttribute('aria-current',i===p.weapon?'true':'false');
      const shortcut=document.createElement('span');shortcut.className='weapon-shortcut';shortcut.textContent=String(i+1);
      const name=document.createElement('span');name.className='owned-weapon-name';name.textContent=WEAPONS[i].name.toUpperCase();
      row.append(shortcut,name);
      if(WEAPONS[i].kind==='ranged'||WEAPONS[i].kind==='throwable'){
        const ammo=document.createElement('span');ammo.className='owned-weapon-ammo';ammo.textContent=String(p.ammo[i]);row.append(ammo);
      }
      ui.weaponList.append(row);
    }
    weaponListSignature=signature;
  }
  ui.hearts.innerHTML='';
  for(let i=0;i<5;i++){const heart=document.createElement('i');heart.className='heart'+(i>=p.hp?' off':'');ui.hearts.append(heart)}
  ui.energy.textContent=String(Math.floor(p.energy));ui.fill.style.width=p.energy+'%';
  ui.fill.style.filter=state.boost>0?'brightness(1.45)':'';
  ui.weapon.textContent=WEAPONS[p.weapon].name.toUpperCase();
  ui.ammo.textContent=WEAPONS[p.weapon].kind==='ranged'||WEAPONS[p.weapon].kind==='throwable'?p.ammo[p.weapon]+' CARGAS':'—';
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
    dx:(down.has('KeyD')?1:0)-(down.has('KeyA')?1:0),
    dy:(down.has('KeyS')?1:0)-(down.has('KeyW')?1:0),
    aimX:pointer.x-width/2,aimY:pointer.y-height/2,
    attack:mouseAttack,dash:pressed.has('Space'),candy:pressed.has('KeyE'),
    swap:weaponDelta,weapon:['Digit1','Digit2','Digit3','Digit4','Digit5','Digit6','Digit7'].findIndex(code=>pressed.has(code)),
    heal:pressed.has('KeyQ')
  };
}
function frame(now){
  const dt=Math.min(.04,(now-last)/1000||0);last=now;
  if(state.active&&!state.paused){
    const input=actionInput();stepGame(state,input,dt);
    for(const event of state.events)audio.play(event);
    if(state.over){
      ui.endCopy.textContent='Resististe '+Math.floor(state.elapsed)+' segundos y detuviste a '+state.kills+' figuras.';
      ui.finalScore.textContent=state.player.score.toLocaleString('es-MX');
      ui.end.hidden=false;gameElement.classList.remove('playing');
    }
  }
  weaponDelta=0;
  render(ctx,width,height,state,world,now);
  updateHud();pressed.clear();requestAnimationFrame(frame);
}

window.addEventListener('resize',resize);
window.addEventListener('keydown',e=>{
  if(['Space','KeyW','KeyA','KeyS','KeyD'].includes(e.code))e.preventDefault();
  if(e.repeat)return;
  if(e.code==='Escape'&&state.active&&!state.over){
    state.paused=!state.paused;ui.pause.hidden=!state.paused;
    gameElement.classList.toggle('playing',!state.paused);
    if(!state.paused){aimCursor.style.left=pointer.x+'px';aimCursor.style.top=pointer.y+'px'}
    return;
  }
  if(!state.active&&!state.over&&e.code==='Enter'){begin();return}
  down.add(e.code);pressed.add(e.code);
});
window.addEventListener('keyup',e=>down.delete(e.code));
window.addEventListener('pointermove',e=>{
  pointer.x=e.clientX;pointer.y=e.clientY;
  aimCursor.style.left=pointer.x+'px';aimCursor.style.top=pointer.y+'px';
});
window.addEventListener('mousedown',e=>{if(e.button===0&&!e.target.closest('button'))mouseAttack=true});
window.addEventListener('mouseup',e=>{if(e.button===0)mouseAttack=false});
window.addEventListener('contextmenu',e=>e.preventDefault());
window.addEventListener('wheel',e=>{weaponDelta+=Math.sign(e.deltaY);e.preventDefault()},{passive:false});
window.addEventListener('blur',()=>{down.clear();mouseAttack=false});
ui.start.addEventListener('click',begin);
ui.restart.addEventListener('click',begin);
resize();last=performance.now();requestAnimationFrame(frame);
