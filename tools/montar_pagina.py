"""Monta em build/pagina a versão do jogo para hospedagens com limite por arquivo ou que
proíbem eval (é a que vai para a página do Claude). O motor vai comprimido e é aberto na própria página.

Uso: deploy/exportar.sh e depois  python3 tools/montar_pagina.py
"""
import gzip
import shutil
from pathlib import Path

RAIZ = Path(__file__).resolve().parent.parent
WEB = RAIZ / "build" / "web"
DESTINO = RAIZ / "build" / "pagina"
DESTINO.mkdir(parents=True, exist_ok=True)
for nome in ["index.js", "index.pck", "index.audio.worklet.js"]:
    shutil.copy(WEB / nome, DESTINO / nome)
(DESTINO / "index.wasm.gz").write_bytes(gzip.compress((WEB / "index.wasm").read_bytes(), 9))
pck = (WEB / "index.pck").stat().st_size
wasm = (WEB / "index.wasm").stat().st_size
TOCADOR = (WEB / "musica.js").read_text(encoding="utf8").replace("%", "%%")
(DESTINO / 'index.html').open('w', encoding='utf8').write('''<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, user-scalable=no">
<title>Detetive LGPD</title>
<meta name="claude:search" content="Jogo educativo em pixel art sobre LGPD e vazamento de dados, feito em Godot e jogado no navegador. Um detetive resolve casos numa cidade chuvosa à noite, conversa com personagens e procura pistas. Inclui uma perseguição de moto em 2D e outra em 3D, vista por trás, em que se anota a placa e se registra um boletim de ocorrência.">
<style>
html,body{margin:0;height:100%%;background:#0b0b1a;color:#e8eef5;overflow:hidden;touch-action:none;color-scheme:dark}
body{font:16px/1.5 system-ui,sans-serif}
canvas{display:block;outline:none}
#carga{position:fixed;inset:0;display:flex;flex-direction:column;justify-content:center;gap:14px;padding:24px;box-sizing:border-box;background:#0b0b1a}
#carga>*{width:min(440px,100%%);margin:0 auto;box-sizing:border-box}
h1{font-size:44px;line-height:1.05;color:#8ff0ec}
#barra{height:10px;background:#22223c;border-radius:5px;overflow:hidden}
#cheio{height:100%%;width:0;background:#ff7fa8}
</style>
</head>
<body>
<canvas id="canvas">Este navegador não mostra o jogo.</canvas>
<div id="carga" role="status">
<h1>Detetive LGPD</h1>
<div id="barra"><div id="cheio"></div></div>
<p id="aviso">Carregando o jogo...</p>
<p>Toque ou clique na tela para ligar o som. No celular, jogue com ele deitado.</p>
</div>
<script>
// o tocador de música: o mesmo trecho de scripts/Musica.gd, aqui porque a página proíbe eval
'''+TOCADOR+'''</script>
<script src="index.js"></script>
<script>
{
const TAM = {"index.pck": %d, "index.wasm": %d};
const aviso = document.getElementById("aviso"), cheio = document.getElementById("cheio");
const falhou = e => { console.error(e); aviso.textContent = "O jogo não carregou: " + (e && e.message || e); };
// o motor passa do limite por arquivo, então vai comprimido e é aberto aqui
const buscar = window.fetch.bind(window);
window.fetch = async (url, op) => {
  if (!String(url && url.url || url).endsWith("index.wasm")) return buscar(url, op);
  const r = await buscar("index.wasm.gz", op);
  if (!r.ok) return r;
  // alguns servidores já entregam o .gz aberto: decide pelos dois primeiros bytes
  const dados = new Uint8Array(await r.arrayBuffer());
  let corpo = new Blob([dados]).stream();
  if (dados[0] === 0x1f && dados[1] === 0x8b) corpo = corpo.pipeThrough(new DecompressionStream("gzip"));
  return new Response(corpo, {headers: {"Content-Type": "application/wasm"}});
};
const falta = Engine.getMissingFeatures({threads: false});
if (falta.length) falhou(falta.join(", "));
else new Engine({args: [], canvasResizePolicy: 2, executable: "index", experimentalVK: false, fileSizes: TAM, focusCanvas: true, gdextensionLibs: []})
  .startGame({onProgress: (n, total) => {
    if (!(total > 0)) return;
    cheio.style.width = Math.min(100, 100 * n / total) + "%%";
    aviso.textContent = n >= total ? "Abrindo..." : "Carregando o jogo: " + (n / 1048576).toFixed(0) + " de " + (total / 1048576).toFixed(0) + " MB";
  }}).then(() => document.getElementById("carga").remove(), falhou);
}
</script>
</body>
</html>
''' % (pck, wasm))
