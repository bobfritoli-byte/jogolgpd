class_name Musica
extends Node
## O tocador das músicas em arquivo. No computador é um AudioStreamPlayer comum.
## No navegador a música toca pelo próprio navegador, aos poucos: o motor abriria
## cada uma inteira na memória (uns 120 MB) e o celular derrubava a página.

const JS := """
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
"""

var stream: AudioStream
var playing := false
var volume_db := 0.0:
	set(v):
		volume_db = v
		if _web:
			_web.volume(db_to_linear(v))
		else:
			_som.volume_db = v
var stream_paused := false:
	set(v):
		stream_paused = v
		if not _web:
			_som.stream_paused = v
		elif playing:
			_web.pausar(v)

var _som := AudioStreamPlayer.new()
var _web: JavaScriptObject
var _olhar := 0.0


func _init() -> void:
	add_child(_som)
	if OS.has_feature("web"):
		# a página já traz este mesmo trecho antes do motor; o eval é para quando não traz
		JavaScriptBridge.eval(JS, true)
		_web = JavaScriptBridge.get_interface("detetiveMusica")
		_som.playback_type = AudioServer.PLAYBACK_TYPE_STREAM  # o plano B também não abre tudo


func play(de := 0.0) -> void:
	playing = true
	if _web and stream is AudioStreamMP3:
		var nome := stream.resource_path.get_file()
		if not _web.tem(nome):
			_web.guardar(nome, Marshalls.raw_to_base64((stream as AudioStreamMP3).data))
		_web.tocar(nome, de)
		_web.pausar(stream_paused)
		return
	_so_motor()
	_som.stream = stream
	_som.play(de)
	_som.stream_paused = stream_paused


func get_playback_position() -> float:
	return float(_web.onde()) if _web else _som.get_playback_position()


func _so_motor() -> void:
	if _web:
		_web.pausar(true)
		_web = null
		_som.volume_db = volume_db


## Se o navegador recusar o arquivo, a música volta para o motor.
func _process(dt: float) -> void:
	if not _web or not playing:
		return
	_olhar += dt
	if _olhar > 1.0:
		_olhar = 0.0
		if _web.falhou():
			_so_motor()
			play()
