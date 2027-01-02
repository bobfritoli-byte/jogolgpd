(() => {
  if (window.detetiveMusica) return;
  const a = new Audio(), enderecos = {};
  a.loop = true; a.preload = 'auto';
  // iPhone: toca mesmo com a chave de silencioso, como um vídeo
  try { if (navigator.audioSession) navigator.audioSession.type = 'playback'; } catch (e) {}
  // guarda os canais de som que o motor abrir, para acordar todos a cada toque
  const canais = [];
  for (const k of ['AudioContext', 'webkitAudioContext']) {
    const C = window[k];
    if (C) window[k] = new Proxy(C, {construct(t, p) { const c = new t(...p); canais.push(c); return c; }});
  }
  const acordar = () => { for (const c of canais) if (c.state !== 'running' && c.state !== 'closed') c.resume().catch(() => {}); };
  let ctx = null, ganho = null, quer = false, volume = 1, falhou = false;
  a.addEventListener('error', () => { if (a.src) falhou = true; });
  const ligar = () => {  // o volume passa pelo ganho: no iPhone, a.volume não muda nada
    if (ctx) return;
    try {
      ctx = new (window.AudioContext || window.webkitAudioContext)();
      ganho = ctx.createGain(); ganho.gain.value = volume;
      ctx.createMediaElementSource(a).connect(ganho); ganho.connect(ctx.destination);
    } catch (e) { ctx = ganho = null; }
  };
  const tentar = () => {
    if (!quer || document.hidden || !a.src) return;
    acordar();
    if (a.paused) a.play().catch(e => { if (e.name === 'NotSupportedError') falhou = true; });
  };
  // o navegador só deixa tocar depois de um toque
  for (const q of ['pointerdown', 'pointerup', 'touchend', 'click', 'keydown'])
    window.addEventListener(q, () => { ligar(); acordar(); tentar(); }, {capture: true, passive: true});
  document.addEventListener('visibilitychange', () => document.hidden ? a.pause() : tentar());
  window.detetiveMusica = {
    tem: n => n in enderecos,
    guardar(n, b64) {
      const s = atob(b64), d = new Uint8Array(s.length);
      for (let i = 0; i < s.length; i++) d[i] = s.charCodeAt(i);
      enderecos[n] = URL.createObjectURL(new Blob([d], {type: 'audio/mpeg'}));
    },
    tocar(n, de) { a.src = enderecos[n]; if (de > 0) a.currentTime = de; quer = true; tentar(); },
    pausar(sim) { quer = !sim; sim ? a.pause() : tentar(); },
    volume(v) { volume = v; if (ganho) ganho.gain.value = v; else a.volume = Math.min(1, v); },
    onde: () => a.currentTime || 0,
    falhou: () => falhou,
    estado: () => ({tocando: !a.paused, onde: a.currentTime, ctx: ctx && ctx.state, volume, dur: a.duration}),
  };
})()
