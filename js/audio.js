export class AudioSfx{
  constructor(){this.ctx=null;this.enabled=true;this.musicTimer=null;this.musicNodes=[];this.musicGain=null;this.musicStep=0}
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
    const pad=c.createGain();pad.gain.value=.026;pad.connect(master);
    for(const [freq,type,volume] of [[55,'sine',1],[82.41,'triangle',.42],[110,'sine',.2]]){
      const o=c.createOscillator(),g=c.createGain();o.type=type;o.frequency.value=freq;g.gain.value=volume;
      o.connect(g);g.connect(pad);o.start();this.musicNodes.push(o,g);
    }
    const notes=[220,261.63,196,174.61,220,164.81,196,261.63,174.61,196,146.83,164.81];
    this.musicTimer=setInterval(()=>{
      if(c.state!=='running')return;
      const o=c.createOscillator(),g=c.createGain(),t=c.currentTime;
      o.type='sine';o.frequency.value=notes[this.musicStep%notes.length];this.musicStep++;
      g.gain.setValueAtTime(.0001,t);g.gain.exponentialRampToValueAtTime(.015,t+.12);
      g.gain.exponentialRampToValueAtTime(.0001,t+1.18);o.connect(g);g.connect(master);o.start(t);o.stop(t+1.2);
    },860);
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
    if(name==='special'){this.tone(250,.2,'triangle',.04,520)}
  }
}
