import {createWorld,MAP} from './world.js';
import {createGame,stepGame,startGame,WEAPONS,CANDY_BOOST_DURATION,FOCUS_METER_MAX} from './game.js';
import {render,WORLD_ZOOM,artReady,onArtProgress} from './renderer.js';
import {AudioSfx} from './audio.js';

const canvas=document.querySelector('#world'),ctx=canvas.getContext('2d');
const gameElement=document.querySelector('#game'),aimCursor=document.querySelector('#aim-cursor');
const world=createWorld(),state=createGame(world),audio=new AudioSfx();
const down=new Set(),pressed=new Set();
const pointer={x:innerWidth/2,y:innerHeight/2};
let mouseAttack=false,mouseAttackQueued=false,mouseAutoAim=false,weaponDelta=0;
function clearHeldInput(){down.clear();pressed.clear();mouseAttack=false;mouseAttackQueued=false;mouseAutoAim=false;weaponDelta=0}
const ui={
  startScreen:document.querySelector('#start-screen'),pause:document.querySelector('#pause-screen'),end:document.querySelector('#end-screen'),
  start:document.querySelector('#start'),restart:document.querySelector('#restart'),loading:document.querySelector('#assets-loading'),loadingText:document.querySelector('#asset-status'),loadingCount:document.querySelector('#asset-count'),loadingProgress:document.querySelector('#asset-progress'),reloadAssets:document.querySelector('#asset-retry'),openSettings:document.querySelector('#open-settings'),pauseSettings:document.querySelector('#pause-settings'),closeSettings:document.querySelector('#close-settings'),settingsScreen:document.querySelector('#settings-screen'),endCopy:document.querySelector('#end-copy'),finalScore:document.querySelector('#final-score'),boost:document.querySelector('#boost-indicator'),boostFill:document.querySelector('#boost-fill'),sugarGlow:document.querySelector('#sugar-glow'),ultraGlow:document.querySelector('#ultra-glow'),
  musicVolume:document.querySelector('#music-volume'),effectsVolume:document.querySelector('#effects-volume'),masterVolume:document.querySelector('#master-volume'),
  musicVolumeValue:document.querySelector('#music-volume-value'),effectsVolumeValue:document.querySelector('#effects-volume-value'),masterVolumeValue:document.querySelector('#master-volume-value'),
  hearts:document.querySelector('#hearts'),energy:document.querySelector('#energy-value'),fill:document.querySelector('#energy-fill'),
  focusMeter:document.querySelector('#focus-meter'),focusValue:document.querySelector('#focus-value'),focusFill:document.querySelector('#focus-fill'),focusTrack:document.querySelector('#focus-track'),focusMode:document.querySelector('#focus-mode'),
  weapon:document.querySelector('#weapon'),weaponList:document.querySelector('#weapon-list'),candy:document.querySelector('#candy-count'),ufoWaves:document.querySelector('#ufo-wave-count'),heals:document.querySelector('#heal-count'),armor:document.querySelector('#armor-count'),score:document.querySelector('#score-value'),clock:document.querySelector('#clock')
};
let width=innerWidth,height=innerHeight,dpr=1,last=0,weaponListSignature='';
let resourcesLoaded=false,resourcesFailed=false;
function openSettings(){ui.settingsScreen.hidden=false}
function closeSettings(){ui.settingsScreen.hidden=true}
function updateAssetProgress(loaded,total){
  if(resourcesFailed)return;
  const percent=total?loaded/total*100:0;
  ui.loadingProgress.style.width=percent+'%';ui.loadingCount.textContent=`${loaded}/${total}`;
}

function resize(){
  dpr=Math.min(2,window.devicePixelRatio||1);width=innerWidth;height=innerHeight;
  state.viewport={width:width/WORLD_ZOOM,height:height/WORLD_ZOOM};
  canvas.width=Math.round(width*dpr);canvas.height=Math.round(height*dpr);canvas.style.width=width+'px';canvas.style.height=height+'px';
  ctx.setTransform(dpr,0,0,dpr,0,0);
}
function begin(){
  if(!resourcesLoaded)return;
  clearHeldInput();
  audio.unlock();audio.startMusic();startGame(state);ui.startScreen.hidden=true;ui.pause.hidden=true;ui.end.hidden=true;
  ui.settingsScreen.hidden=true;ui.start.hidden=false;ui.openSettings.textContent='AJUSTES';
  gameElement.classList.add('playing');aimCursor.style.left=pointer.x+'px';aimCursor.style.top=pointer.y+'px';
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
  const boostActive=state.active&&!state.over&&state.boost>0;
  ui.fill.style.filter=boostActive?'brightness(1.45)':'';
  const focusActive=state.active&&!state.over&&state.focusActive&&!state.paused&&p.focus>0;
  ui.focusMeter.hidden=p.focus<=0;
  ui.focusMeter.classList.toggle('active',focusActive);
  ui.focusValue.textContent=Math.ceil(p.focus)+'%';
  ui.focusFill.style.width=(p.focus/FOCUS_METER_MAX*100)+'%';
  ui.focusTrack.setAttribute('aria-valuenow',String(Math.round(p.focus)));
  ui.focusMode.textContent=focusActive?'ULTRA INSTINTO ACTIVO':p.focus>0?'MANTÉN SHIFT':'RECOGE DULCE ESPECIAL';
  ui.weapon.textContent=WEAPONS[p.weapon].name.toUpperCase();
  ui.candy.textContent=String(p.candy);
  ui.ufoWaves.textContent=String(p.ufoWaves);
  ui.heals.textContent=String(p.heals);
  ui.armor.textContent=`${p.armor}/3`;
  ui.score.textContent=p.score.toLocaleString('es-MX');
  ui.boost.hidden=!boostActive;
  ui.sugarGlow.hidden=!boostActive;
  ui.ultraGlow.hidden=!focusActive;
  ui.boostFill.style.width=(Math.max(0,Math.min(1,state.boost/CANDY_BOOST_DURATION))*100)+'%';
  const total=47+Math.floor(state.elapsed),minute=total%60,hour=(23+Math.floor(total/60))%24;
  ui.clock.innerHTML=String(hour).padStart(2,'0')+':'+String(minute).padStart(2,'0')+' <span>31 OCT</span>';
}
function actionInput(){
  return {
    dx:(down.has('KeyD')?1:0)-(down.has('KeyA')?1:0),
    dy:(down.has('KeyS')?1:0)-(down.has('KeyW')?1:0),
    aimX:(pointer.x-width/2)/WORLD_ZOOM,aimY:(pointer.y-height/2)/WORLD_ZOOM,
    attack:mouseAttack||mouseAttackQueued,focus:down.has('ShiftLeft')||down.has('ShiftRight'),autoAim:mouseAutoAim,dash:pressed.has('Space'),candy:pressed.has('KeyE'),wave:pressed.has('KeyR'),
    swap:weaponDelta,weapon:['Digit1','Digit2','Digit3','Digit4','Digit5','Digit6','Digit7','Digit8','Digit9'].findIndex(code=>pressed.has(code)),
    heal:pressed.has('KeyQ')
  };
}
function updateAimCursor(){
  const target=state.active&&!state.over&&state.autoAimActive&&!state.paused?state.autoAimTarget:null;
  const x=target?width/2+(target.x-state.player.x)*WORLD_ZOOM:pointer.x;
  const y=target?height/2+(target.y-state.player.y)*WORLD_ZOOM:pointer.y;
  aimCursor.style.left=x+'px';aimCursor.style.top=y+'px';
}
function frame(now){
  const dt=Math.min(.04,(now-last)/1000||0);last=now;
  if(state.active&&!state.paused){
    const input=actionInput();stepGame(state,input,dt);mouseAttackQueued=false;
    for(const event of state.events)audio.play(event);
    if(state.over){
      ui.endCopy.textContent='Resististe '+Math.floor(state.elapsed)+' segundos.';
      ui.finalScore.textContent=state.player.score.toLocaleString('es-MX');
      ui.end.hidden=false;gameElement.classList.remove('playing');
    }
  }
  weaponDelta=0;
  updateAimCursor();
  render(ctx,width,height,state,world,state.worldTime*1000,now);
  updateHud();pressed.clear();requestAnimationFrame(frame);
}

window.addEventListener('resize',resize);
window.addEventListener('keydown',e=>{
  if(['Space','KeyW','KeyA','KeyS','KeyD'].includes(e.code))e.preventDefault();
  if(e.repeat)return;
  if(e.code==='Escape'&&!ui.settingsScreen.hidden){closeSettings();return}
  if(e.code==='Escape'&&state.active&&!state.over){
    state.paused=!state.paused;ui.pause.hidden=!state.paused;
    if(state.paused)clearHeldInput();
    gameElement.classList.toggle('playing',!state.paused);
    if(!state.paused){aimCursor.style.left=pointer.x+'px';aimCursor.style.top=pointer.y+'px'}
    return;
  }
  if(!state.active&&!state.over&&ui.settingsScreen.hidden&&e.code==='Enter'){begin();return}
  down.add(e.code);pressed.add(e.code);
});
window.addEventListener('keyup',e=>down.delete(e.code));
window.addEventListener('pointermove',e=>{
  pointer.x=e.clientX;pointer.y=e.clientY;
  aimCursor.style.left=pointer.x+'px';aimCursor.style.top=pointer.y+'px';
});
window.addEventListener('mousedown',e=>{
  if(e.button===0&&!e.target.closest('button')){mouseAttack=true;mouseAttackQueued=state.active&&!state.paused}
  if(e.button===2&&state.active&&!state.paused&&!state.over)mouseAutoAim=true;
});
window.addEventListener('mouseup',e=>{if(e.button===0)mouseAttack=false;if(e.button===2)mouseAutoAim=false});
window.addEventListener('contextmenu',e=>{if(state.active&&!state.paused&&!state.over)e.preventDefault()});
window.addEventListener('pointercancel',clearHeldInput);
window.addEventListener('wheel',e=>{
  if(!state.active||state.paused||state.over)return;
  weaponDelta+=Math.sign(e.deltaY);e.preventDefault();
},{passive:false});
window.addEventListener('blur',clearHeldInput);
document.addEventListener('visibilitychange',()=>{if(document.hidden)clearHeldInput()});
ui.start.addEventListener('click',begin);
ui.restart.addEventListener('click',begin);
ui.openSettings.addEventListener('click',openSettings);
ui.pauseSettings.addEventListener('click',openSettings);
ui.closeSettings.addEventListener('click',closeSettings);
ui.reloadAssets.addEventListener('click',()=>location.reload());
for(const [slider,output,key] of [[ui.musicVolume,ui.musicVolumeValue,'music'],[ui.effectsVolume,ui.effectsVolumeValue,'effects'],[ui.masterVolume,ui.masterVolumeValue,'master']]){
  slider.addEventListener('input',()=>{output.value=slider.value+'%';output.textContent=output.value;audio.setVolume(key,Number(slider.value)/100)});
}
onArtProgress(updateAssetProgress);
artReady.then(()=>{resourcesLoaded=true;ui.start.disabled=false;ui.loading.hidden=true}).catch(error=>{
  resourcesFailed=true;ui.loadingText.textContent='NO SE PUDO CARGAR EL JUEGO';
  ui.loadingCount.textContent='REVISA TU CONEXIÓN Y VUELVE A INTENTAR';ui.reloadAssets.hidden=false;
  console.error('Falló la carga de los recursos visuales.',error);
});
resize();last=performance.now();requestAnimationFrame(frame);
