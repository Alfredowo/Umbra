export class AudioSfx{
  constructor(){this.ctx=null;this.enabled=true}
  unlock(){if(!this.enabled)return;if(!this.ctx){const A=window.AudioContext||window.webkitAudioContext;if(A)this.ctx=new A()}if(this.ctx?.state==='suspended')this.ctx.resume()}
  tone(freq,duration=.08,type='triangle',volume=.04,slide=0){
    if(!this.enabled||!this.ctx)return;
    const c=this.ctx,o=c.createOscillator(),g=c.createGain(),t=c.currentTime;
    o.type=type;o.frequency.setValueAtTime(freq,t);if(slide)o.frequency.exponentialRampToValueAtTime(Math.max(30,freq+slide),t+duration);
    g.gain.setValueAtTime(volume,t);g.gain.exponentialRampToValueAtTime(.001,t+duration);
    o.connect(g);g.connect(c.destination);o.start(t);o.stop(t+duration);
  }
  play(name){
    this.unlock();
    if(name==='attack')this.tone(165,.07,'square',.025,-75);
    if(name==='dash')this.tone(430,.13,'sawtooth',.018,-300);
    if(name==='pickup'){this.tone(650,.1,'sine',.035,190);setTimeout(()=>this.tone(900,.12,'sine',.03,160),65)}
    if(name==='sweet'){this.tone(540,.1,'sine',.04,240);setTimeout(()=>this.tone(760,.12,'sine',.03,190),80)}
    if(name==='hit')this.tone(95,.16,'sawtooth',.05,-40);
    if(name==='alert'){this.tone(490,.18,'square',.035,-130);setTimeout(()=>this.tone(360,.22,'square',.035,-100),210)}
    if(name==='special'){this.tone(250,.2,'triangle',.04,520)}
  }
}
