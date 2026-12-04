export class AudioSfx{
  constructor(){this.ctx=null;this.enabled=true;this.musicTimer=null;this.musicNodes=[];this.musicGain=null;this.musicStep=0;this.noiseBuffer=null}
  unlock(){if(!this.enabled)return;if(!this.ctx){const A=window.AudioContext||window.webkitAudioContext;if(A)this.ctx=new A()}if(this.ctx?.state==='suspended')this.ctx.resume()}
  tone(freq,duration=.08,type='triangle',volume=.04,slide=0){
    if(!this.enabled||!this.ctx)return;
    const c=this.ctx,o=c.createOscillator(),g=c.createGain(),t=c.currentTime;
    o.type=type;o.frequency.setValueAtTime(freq,t);if(slide)o.frequency.exponentialRampToValueAtTime(Math.max(30,freq+slide),t+duration);
    g.gain.setValueAtTime(volume,t);g.gain.exponentialRampToValueAtTime(.001,t+duration);
    o.connect(g);g.connect(c.destination);o.start(t);o.stop(t+duration);
  }
  startMusic(){
    this.unlock();if(!this.ctx||this.musicTimer)return;
    const c=this.ctx,master=c.createGain();master.gain.value=.55;master.connect(c.destination);this.musicGain=master;
    const pad=c.createGain();pad.gain.value=.8;pad.connect(master);
    const chords=[[55,65.41,82.41],[43.65,58.27,73.42],[49,58.27,73.42],[41.2,49,61.74]],pads=[];
    for(const [freq,type,volume] of [[55,'sine',.028],[65.41,'triangle',.018],[82.41,'sine',.012]]){
      const o=c.createOscillator(),g=c.createGain();o.type=type;o.frequency.value=freq;g.gain.value=volume;
      o.connect(g);g.connect(pad);o.start();pads.push(o);this.musicNodes.push(o,g);
    }
    const melody=[220,0,261.63,293.66,0,261.63,196,0,220,0,164.81,196,0,261.63,220,0];
    const playNote=(freq,duration,volume,type,slide=0)=>{
      const o=c.createOscillator(),g=c.createGain(),t=c.currentTime;
      o.type=type;o.frequency.setValueAtTime(freq,t);if(slide)o.frequency.exponentialRampToValueAtTime(Math.max(30,freq+slide),t+duration);
      g.gain.setValueAtTime(.0001,t);g.gain.exponentialRampToValueAtTime(volume,t+.015);g.gain.exponentialRampToValueAtTime(.0001,t+duration);
      o.connect(g);g.connect(master);o.start(t);o.stop(t+duration+.02);
    };
    const playNoise=(duration,volume,cutoff)=>{
      if(!this.noiseBuffer){
        this.noiseBuffer=c.createBuffer(1,c.sampleRate*2,c.sampleRate);
        const data=this.noiseBuffer.getChannelData(0);for(let i=0;i<data.length;i++)data[i]=Math.random()*2-1;
      }
      const source=c.createBufferSource(),filter=c.createBiquadFilter(),g=c.createGain(),t=c.currentTime;
      source.buffer=this.noiseBuffer;filter.type='highpass';filter.frequency.value=cutoff;
      g.gain.setValueAtTime(volume,t);g.gain.exponentialRampToValueAtTime(.0001,t+duration);
      source.connect(filter);filter.connect(g);g.connect(master);source.start(t,0,duration);
    };
    this.musicStep=0;
    this.musicTimer=setInterval(()=>{
      if(c.state!=='running')return;
      const step=this.musicStep%16,bar=Math.floor(this.musicStep/16)%chords.length,t=c.currentTime;
      if(step===0)for(let i=0;i<pads.length;i++)pads[i].frequency.setTargetAtTime(chords[bar][i],t,.3);
      if(melody[step])playNote(melody[step],.25,.027,'triangle');
      if(step%4===0)playNote(chords[bar][0]*2,.26,.055,'sine',-chords[bar][0]*.8);
      if(step===0||step===8)playNote(125,.19,.075,'sine',-88);
      if(step===4||step===12)playNoise(.12,.025,1350);
      if(step%4===2)playNoise(.045,.009,6500);
      this.musicStep++;
    },300);
  }
  stopMusic(){
    if(this.musicTimer){clearInterval(this.musicTimer);this.musicTimer=null}
    for(const node of this.musicNodes){try{node.stop?.()}catch{}try{node.disconnect()}catch{}}
    this.musicNodes.length=0;this.musicGain?.disconnect();this.musicGain=null;
  }
  play(name){
    this.unlock();
    if(name==='attack')this.tone(165,.07,'square',.025,-75);
    if(name==='dash')this.tone(430,.13,'sawtooth',.018,-300);
    if(name==='pickup'){this.tone(650,.1,'sine',.035,190);setTimeout(()=>this.tone(900,.12,'sine',.03,160),65)}
    if(name==='sweet'){this.tone(540,.1,'sine',.04,240);setTimeout(()=>this.tone(760,.12,'sine',.03,190),80)}
    if(name==='hit')this.tone(95,.16,'sawtooth',.05,-40);
    if(name==='heal')this.tone(620,.22,'sine',.04,250);
    if(name==='alert'){this.tone(490,.18,'square',.035,-130);setTimeout(()=>this.tone(360,.22,'square',.035,-100),210)}
  }
}
