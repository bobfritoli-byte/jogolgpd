"""Junta fachadas e letreiros numa imagem só, já com a luz da noite pintada.

O modo leve da perseguição 3D não calcula iluminação: com tudo num atlas, um
quarteirão inteiro é desenhado de uma vez. Gera assets/perseguicao3d/atlas.png e
scripts/Atlas3D.gd. Uso: python3 tools/preparar_atlas3d.py <fonte_negrito.ttf>
"""
import re
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

RAIZ = Path(__file__).resolve().parent.parent
RUA = RAIZ / "assets/cenario/rua"
LARG, ALT, FOLGA = 2048, 1300, 6
NOITE = np.array([.50, .49, .66])
txt = (RAIZ / "scripts/Perseguicao.gd").read_text(encoding="utf8")
bloco = txt[txt.index("const PREDIOS"):]
bloco = bloco[:bloco.index("\n]")]
predios = []
for l in re.findall(r'\["(\w+)", (\d+)(?:, "([^"]+)", Color\(([^)]*)\), (\d+), (\d+), (\d+))?\]', bloco):
    predios.append((l[0], int(l[1]), l[2], [float(v) for v in l[3].split(",")] if l[3] else None, *(int(v or 0) for v in l[4:])))
assert len(predios) == 12

atlas = Image.new("RGBA", (LARG, ALT))
rects, x, y, linha = {}, FOLGA, FOLGA, 0


def por(nome, im):
    global x, y, linha
    if x + im.width + FOLGA > LARG:
        x, y, linha = FOLGA, y + linha + FOLGA, 0
    assert y + im.height <= ALT, "o atlas ficou pequeno"
    # borda repetida, para a redução de longe não puxar o vizinho
    a = np.pad(np.asarray(im), ((3, 3), (3, 3), (0, 0)), mode="edge")
    atlas.paste(Image.fromarray(a), (x - 3, y - 3))
    rects[nome] = (x, y, im.width, im.height)
    x += im.width + FOLGA
    linha = max(linha, im.height)


for nome, sobra, letreiro, cor, tam, lx, ly in sorted(predios, key=lambda p: p[0]):
    base = np.asarray(Image.open(RUA / f"{nome}.png").convert("RGBA")).astype(float)
    luz = np.asarray(Image.open(RUA / f"{nome}_luz.png").convert("RGBA")).astype(float)
    h, w = base.shape[:2]
    claro = np.tile(NOITE, (h, w, 1))
    if cor:  # o letreiro tinge a parede em volta
        yy, xx = np.mgrid[0:h, 0:w]
        # ly conta do topo de um prédio de 296 px
        d = ((xx - lx - sobra) / 150) ** 2 + ((yy - (h - 296 + ly) - 25) / 85) ** 2
        claro = claro + np.exp(-d * 1.4)[..., None] * np.array(cor) * .8
    a = (luz[..., 3:] / 235).clip(0, 1)
    rgb = base[..., :3] * claro * (1 - a) + luz[..., :3] * a
    por(nome, Image.fromarray(np.dstack([rgb.clip(0, 255), base[..., 3]]).astype(np.uint8)))

D = 68  # pixels por metro nos letreiros
for nome, sobra, letreiro, cor, tam, lx, ly in predios:
    if not letreiro:
        continue
    c = tuple(int(255 * (v * .65 + .35)) for v in cor) + (255,)
    escuro = tuple(int(255 * v * .35) for v in cor) + (255,)
    larg = len(letreiro) * tam * .66 / 34 * 1.25 + .3
    im = Image.new("RGBA", (round(larg * D), round(.62 * D)), (9, 9, 17, 255))
    px = 40
    while ImageFont.truetype(sys.argv[1], px).getlength(letreiro) > im.width - 10:
        px -= 1
    px = min(px, 34)
    ImageDraw.Draw(im).text((im.width / 2, im.height / 2), letreiro, c, ImageFont.truetype(sys.argv[1], px), "mm", stroke_width=2, stroke_fill=escuro)
    por("h_" + nome, im)
    palavra = letreiro.split(" ")[0]
    im = Image.new("RGBA", (round(.52 * D), round((len(palavra) * .34 + .25) * D)), (10, 10, 20, 255))
    for i, l in enumerate(palavra):
        ImageDraw.Draw(im).text((im.width / 2, (i * .34 + .295) * D), l, c, ImageFont.truetype(sys.argv[1], 23), "mm", stroke_width=2, stroke_fill=escuro)
    por("v_" + nome, im)

(RAIZ / "assets/perseguicao3d").mkdir(exist_ok=True)
atlas.save(RAIZ / "assets/perseguicao3d/atlas.png", optimize=True)
linhas = "".join(f'\t"{n}": Rect2({a}, {b}, {c}, {d}),\n' for n, (a, b, c, d) in rects.items())
(RAIZ / "scripts/Atlas3D.gd").write_text(
    f"class_name Atlas3D\n## Gerado por tools/preparar_atlas3d.py: onde está cada peça no atlas.png.\n\nconst TAMANHO := Vector2({LARG}, {ALT})\nconst PARTES := {{\n{linhas}}}\n", encoding="utf8")
print(len(rects), "peças, até a linha", y + linha)
