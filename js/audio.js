export class AudioSfx {
  constructor() { this.ctx = null; this.enabled = true; this.musicTimer = null; this.musicNodes = []; this.musicGain = null; this.effectsGain = null; this.masterGain = null; this.musicSource = null; this.musicStarted = false; this.musicLoadToken = 0; this.realityFlashBuffer = null; this.realityFlashLoadPromise = null; this.volumes = { music: .7, effects: .8, master: .8 }; this.musicStep = 0; this.noiseBuffer = null; this.lastSfx = Object.create(null) }
  unlock() {
    if (!this.enabled) return;
    if (!this.ctx) {
      const A = window.AudioContext || window.webkitAudioContext; if (!A) return;
      this.ctx = new A(); this.masterGain = this.ctx.createGain(); this.musicGain = this.ctx.createGain(); this.effectsGain = this.ctx.createGain();
      this.musicGain.gain.value = .48 * this.volumes.music; this.effectsGain.gain.value = this.volumes.effects;
      this.musicGain.connect(this.masterGain); this.effectsGain.connect(this.masterGain); this.masterGain.connect(this.ctx.destination); this.masterGain.gain.value = this.volumes.master;
      void this.loadRealityFlashSound();
    }
    if (this.ctx.state === 'suspended') this.ctx.resume();
  }
  setVolume(channel, value) {
    if (!Object.hasOwn(this.volumes, channel)) return;
    this.volumes[channel] = Math.max(0, Math.min(1, Number(value) || 0));
    if (channel === 'music' && this.musicGain) this.musicGain.gain.value = .48 * this.volumes.music;
    if (channel === 'effects' && this.effectsGain) this.effectsGain.gain.value = this.volumes.effects;
    if (channel === 'master' && this.masterGain) this.masterGain.gain.value = this.volumes.master;
  }
  tone(freq, duration = .08, type = 'triangle', volume = .04, slide = 0) {
    if (!this.enabled || !this.ctx) return;
    const c = this.ctx, o = c.createOscillator(), g = c.createGain(), t = c.currentTime;
    o.type = type; o.frequency.setValueAtTime(freq, t); if (slide) o.frequency.exponentialRampToValueAtTime(Math.max(30, freq + slide), t + duration);
    g.gain.setValueAtTime(volume, t); g.gain.exponentialRampToValueAtTime(.001, t + duration);
    o.connect(g); g.connect(this.effectsGain); o.start(t); o.stop(t + duration);
  }
  noise(duration = .06, volume = .025, cutoff = 1800, filterType = 'highpass') {
    if (!this.enabled || !this.ctx) return;
    const c = this.ctx;
    if (!this.noiseBuffer) {
      this.noiseBuffer = c.createBuffer(1, c.sampleRate * 2, c.sampleRate);
      const data = this.noiseBuffer.getChannelData(0); for (let i = 0; i < data.length; i++)data[i] = Math.random() * 2 - 1;
    }
    const source = c.createBufferSource(), filter = c.createBiquadFilter(), gain = c.createGain(), t = c.currentTime;
    source.buffer = this.noiseBuffer; filter.type = filterType; filter.frequency.value = cutoff;
    gain.gain.setValueAtTime(volume, t); gain.gain.exponentialRampToValueAtTime(.0001, t + duration);
    source.connect(filter); filter.connect(gain); gain.connect(this.effectsGain); source.start(t, 0, duration);
  }
  loadRealityFlashSound() {
    if (this.realityFlashBuffer) return Promise.resolve(this.realityFlashBuffer);
    if (this.realityFlashLoadPromise) return this.realityFlashLoadPromise;
    if (!this.ctx) return Promise.resolve(null);
    const context = this.ctx;
    this.realityFlashLoadPromise = fetch(new URL('../assets/audio/reality-flash-glitch.mp3', import.meta.url))
      .then(response => { if (!response.ok) throw new Error(`HTTP ${response.status}`); return response.arrayBuffer() })
      .then(data => context.decodeAudioData(data))
      .then(buffer => {
        if (context !== this.ctx) return null;
        this.realityFlashBuffer = buffer; return buffer;
      })
      .catch(error => { console.warn('No se pudo cargar assets/audio/reality-flash-glitch.mp3.', error); return null })
      .finally(() => { this.realityFlashLoadPromise = null });
    return this.realityFlashLoadPromise;
  }
  startMusic() {
    this.unlock(); if (!this.ctx || this.musicStarted) return;
    this.musicStarted = true;
    const c = this.ctx, token = ++this.musicLoadToken;
    fetch(new URL('../assets/audio/umbral-loop.mp3', import.meta.url))
      .then(response => { if (!response.ok) throw new Error(`HTTP ${response.status}`); return response.arrayBuffer() })
      .then(data => c.decodeAudioData(data))
      .then(buffer => {
        if (token !== this.musicLoadToken || c !== this.ctx) return;
        const source = c.createBufferSource(); source.buffer = buffer; source.loop = true; source.connect(this.musicGain); source.start(); this.musicSource = source;
      })
      .catch(error => {
        if (token !== this.musicLoadToken) return;
        console.warn('No se pudo cargar assets/audio/umbral-loop.wav; se usará la música sintetizada.', error);
        this.startProceduralMusic();
      });
  }
  startProceduralMusic() {
    if (!this.ctx || this.musicTimer) return;
    const c = this.ctx, master = this.musicGain;
    const pad = c.createGain(); pad.gain.value = .72; pad.connect(master);
    const chords = [[55, 65.41, 82.41], [43.65, 55, 65.41], [36.71, 43.65, 55], [41.2, 49, 61.74]], pads = [];
    for (const [freq, type, volume] of [[55, 'sine', .032], [65.41, 'triangle', .014], [82.41, 'sine', .009]]) {
      const o = c.createOscillator(), g = c.createGain(), filter = c.createBiquadFilter();
      o.type = type; o.frequency.value = freq; filter.type = 'lowpass'; filter.frequency.value = 540; g.gain.value = volume;
      o.connect(filter); filter.connect(g); g.connect(pad); o.start(); pads.push(o); this.musicNodes.push(o, g, filter);
    }
    // A sparse A-minor motif leaves room for enemy fire and pickup cues.
    const melody = [220, null, 261.63, null, 293.66, null, 329.63, null, 392, null, 329.63, null, 293.66, null, 261.63, null];
    const playNote = (freq, duration, volume, type, slide = 0) => {
      const o = c.createOscillator(), g = c.createGain(), t = c.currentTime;
      o.type = type; o.frequency.setValueAtTime(freq, t); if (slide) o.frequency.exponentialRampToValueAtTime(Math.max(30, freq + slide), t + duration);
      g.gain.setValueAtTime(.0001, t); g.gain.exponentialRampToValueAtTime(volume, t + .015); g.gain.exponentialRampToValueAtTime(.0001, t + duration);
      o.connect(g); g.connect(master); o.start(t); o.stop(t + duration + .02);
    };
    const playNoise = (duration, volume, cutoff) => {
      if (!this.noiseBuffer) {
        this.noiseBuffer = c.createBuffer(1, c.sampleRate * 2, c.sampleRate);
        const data = this.noiseBuffer.getChannelData(0); for (let i = 0; i < data.length; i++)data[i] = Math.random() * 2 - 1;
      }
      const source = c.createBufferSource(), filter = c.createBiquadFilter(), g = c.createGain(), t = c.currentTime;
      source.buffer = this.noiseBuffer; filter.type = 'highpass'; filter.frequency.value = cutoff;
      g.gain.setValueAtTime(volume, t); g.gain.exponentialRampToValueAtTime(.0001, t + duration);
      source.connect(filter); filter.connect(g); g.connect(master); source.start(t, 0, duration);
    };
    this.musicStep = 0;
    this.musicTimer = setInterval(() => {
      if (c.state !== 'running') return;
      const step = this.musicStep % 16, bar = Math.floor(this.musicStep / 16) % chords.length, t = c.currentTime;
      if (step === 0) for (let i = 0; i < pads.length; i++)pads[i].frequency.setTargetAtTime(chords[bar][i], t, 1.1);
      if (melody[step]) playNote(melody[step], .24, .012, 'triangle');
      if (step === 0 || step === 8) playNote(chords[bar][0], .34, .026, 'sine', -chords[bar][0] * .16);
      if (step === 12) playNoise(.045, .006, 720);
      this.musicStep++;
    }, 384.6);
  }
  stopMusic() {
    this.musicStarted = false; this.musicLoadToken++;
    if (this.musicTimer) { clearInterval(this.musicTimer); this.musicTimer = null }
    if (this.musicSource) { try { this.musicSource.stop() } catch { } try { this.musicSource.disconnect() } catch { } this.musicSource = null }
    for (const node of this.musicNodes) { try { node.stop?.() } catch { } try { node.disconnect() } catch { } }
    this.musicNodes.length = 0;
  }
  play(name, duration) {
    this.unlock(); if (!this.ctx || !this.enabled) return;
    const now = this.ctx.currentTime, gap = name === 'enemyHit' ? .055 : name === 'machinegunShot' || name === 'enemyMachinegun' || name === 'helicopterGun' ? .085 : name === 'flamethrowerShot' || name === 'enemyFlamethrower' ? .1 : .025;
    if (now - (this.lastSfx[name] ?? -Infinity) < gap) return; this.lastSfx[name] = now;
    if (name === 'realityFlashGlitch') {
      const context = this.ctx, playBuffer = buffer => {
        if (!buffer || !this.enabled || context !== this.ctx || !this.effectsGain) return;
        const source = context.createBufferSource(), gain = context.createGain(), targetDuration = Number.isFinite(duration) && duration > 0 ? duration : buffer.duration;
        source.buffer = buffer; source.playbackRate.value = buffer.duration / targetDuration; gain.gain.value = .15; source.connect(gain); gain.connect(this.effectsGain); source.onended = () => { source.disconnect(); gain.disconnect() }; source.start(context.currentTime);
      };
      if (this.realityFlashBuffer) playBuffer(this.realityFlashBuffer);
      else void this.loadRealityFlashSound().then(playBuffer);
      return;
    }
    if (name === 'attack' || name === 'fistAttack') { this.tone(145, .075, 'triangle', .032, -65); this.noise(.045, .024, 950); return }
    if (name === 'knifeAttack') { this.tone(940, .12, 'sawtooth', .018, -620); this.noise(.09, .018, 3200); return }
    if (name === 'pistolShot' || name === 'enemyPistol') { this.noise(.045, name === 'pistolShot' ? .038 : .025, 2200); this.tone(180, .065, 'square', .022, -105); return }
    if (name === 'shotgunShot' || name === 'enemyShotgun') { this.noise(.14, name === 'shotgunShot' ? .055 : .04, 1000); this.tone(105, .13, 'triangle', .04, -60); return }
    if (name === 'machinegunShot' || name === 'enemyMachinegun' || name === 'helicopterGun') {
      this.noise(.028, name === 'machinegunShot' ? .026 : .018, 3600); this.tone(260, .035, 'square', .018, -110); return;
    }
    if (name === 'flamethrowerShot' || name === 'enemyFlamethrower') {
      this.noise(.13, name === 'flamethrowerShot' ? .035 : .025, 720, 'lowpass'); this.tone(92, .14, 'sawtooth', .025, -210); return;
    }
    if (name === 'bazookaShot' || name === 'enemyBazooka') { this.noise(.2, .052, 650, 'lowpass'); this.tone(82, .22, 'sawtooth', .045, -52); return }
    if (name === 'grenadeThrow') { this.noise(.14, .022, 1700); this.tone(430, .12, 'triangle', .018, -210); return }
    if (name === 'playerExplosion' || name === 'enemyExplosion') { this.noise(.32, name === 'playerExplosion' ? .075 : .055, 520, 'lowpass'); this.tone(72, .34, 'sawtooth', .06, -45); return }
    if (name === 'enemyHit') { this.noise(.035, .018, 1450); this.tone(230, .045, 'triangle', .018, -80); return }
    if (name === 'enemyDown') { this.tone(320, .11, 'triangle', .025, -180); this.noise(.055, .015, 900); return }
    if (name === 'laserCharge') { this.tone(280, .82, 'sawtooth', .03, 760); this.noise(.65, .018, 900, 'lowpass'); return }
    if (name === 'laserShot') { this.tone(1180, .16, 'sawtooth', .04, -970); this.noise(.075, .028, 4200); return }
    if (name === 'helicopterLock') { this.tone(680, .075, 'square', .025); setTimeout(() => this.tone(860, .075, 'square', .024), 120); setTimeout(() => this.tone(1040, .09, 'square', .026), 240); return }
    if (name === 'helicopterArrive') {
      this.tone(82, .36, 'sawtooth', .025, -18); setTimeout(() => this.tone(76, .34, 'sawtooth', .022, -16), 110); setTimeout(() => this.tone(69, .32, 'sawtooth', .02, -15), 220); return;
    }
    if (name === 'mechArrive') {
      this.tone(58, .32, 'sine', .075, -28); setTimeout(() => this.tone(48, .38, 'sine', .08, -22), 180); setTimeout(() => this.tone(390, .18, 'square', .026, -110), 360); return;
    }
    if (name === 'exosuitArrive') { this.noise(.16, .035, 520, 'lowpass'); this.tone(118, .22, 'sawtooth', .035, -75); return }
    if (name === 'ufoArrive') { this.tone(420, .42, 'sine', .035, -260); setTimeout(() => this.tone(680, .38, 'sine', .025, -390), 170); return }
    if (name === 'ufoWaveCharge') { this.tone(180, .42, 'sine', .04, 300); return }
    if (name === 'ufoWave') { this.noise(.2, .045, 430, 'lowpass'); this.tone(110, .25, 'sine', .04, -40); return }
    if (name === 'specterArrive') { this.tone(310, .52, 'sine', .026, -250); this.noise(.32, .016, 520, 'lowpass'); return }
    if (name === 'dash') { this.tone(430, .13, 'sawtooth', .022, -300); this.noise(.1, .014, 2100); return }
    if (name === 'candyPickup' || name === 'focusCandyPickup' || name === 'ufoWavePickup' || name === 'sweet') {
      this.tone(540, .11, 'sine', .04, 240); setTimeout(() => this.tone(760, .12, 'sine', .032, 190), 75); return;
    }
    if (name === 'weaponPickup') {
      this.tone(420, .12, 'triangle', .032, 220); setTimeout(() => this.tone(630, .14, 'sine', .03, 330), 80); return;
    }
    if (name === 'vestPickup') { this.tone(330, .12, 'triangle', .035, 190); setTimeout(() => this.tone(510, .16, 'sine', .03, 260), 80); return }
    if (name === 'armorHit') { this.tone(180, .1, 'triangle', .035, -80); this.noise(.07, .018, 1200, 'lowpass'); return }
    if (name === 'ammoPickup') { this.tone(760, .055, 'square', .022, -260); this.noise(.045, .017, 4200); return }
    if (name === 'medkitPickup' || name === 'heal') { this.tone(620, .22, 'sine', .04, 250); setTimeout(() => this.tone(920, .2, 'sine', .025, 170), 100); return }
    if (name === 'weaponSwitch') { this.tone(340, .045, 'square', .018, 95); return }
    if (name === 'playerHit' || name === 'hit') { this.noise(.16, .05, 700, 'lowpass'); this.tone(95, .16, 'sawtooth', .05, -40); return }
    if (name === 'warning') { this.tone(430, .18, 'square', .035, -100); setTimeout(() => this.tone(430, .18, 'square', .035, -100), 230); return }
    if (name === 'alert') { this.tone(490, .18, 'square', .035, -130); setTimeout(() => this.tone(360, .22, 'square', .035, -100), 210); return }
    if (name === 'pickup') { this.tone(650, .1, 'sine', .035, 190); setTimeout(() => this.tone(900, .12, 'sine', .03, 160), 65) }
  }
}
