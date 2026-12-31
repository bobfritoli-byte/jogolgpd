"""Imagens da tela inicial e do quadro da Academia (assets/menu/).

Uso: python3 tools/preparar_menu.py <pasta com os recortes r3.png, r5.png...> <fonte_negrito.ttf>
Os recortes são telas do próprio jogo; as provas (SMS, laudo, boleto, Pix e
áudio) são desenhadas aqui.
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

O, FT = Path(sys.argv[1]), sys.argv[2]
S = Path(__file__).resolve().parent.parent / "assets/menu"
S.mkdir(parents=True, exist_ok=True)
W, H = 192, 120
f = lambda t: ImageFont.truetype(FT, t)
rng = np.random.default_rng(4)


def mesa():
    y, x = np.mgrid[0:H // 2, 0:W // 2]
    v = 0.75 + 0.12 * np.sin(y * 1.3 + np.sin(x * .07) * 3) + rng.normal(0, .03, (H // 2, W // 2))
    v *= 1.15 - ((x - W / 4) ** 2 / 5200 + (y - H / 4) ** 2 / 2600)
    im = Image.fromarray((np.array([96, 62, 44]) * v[..., None]).clip(0, 255).astype(np.uint8)).resize((W, H), 0)
    return im, ImageDraw.Draw(im)


def girado(base, folha, ang, x, y):
    s = Image.new("RGBA", folha.size, (0, 0, 0, 110)).rotate(ang, Image.NEAREST, True)
    r = folha.convert("RGBA").rotate(ang, Image.BICUBIC, True)
    base.paste(s, (x + 4, y + 5), s)
    base.paste(r, (x, y), r)


def celular(cabeca, linhas, cor):
    c = Image.new("RGBA", (92, 112), (24, 26, 34, 255))
    d = ImageDraw.Draw(c)
    d.rectangle((4, 6, 87, 111), fill=(228, 233, 236))
    d.rectangle((4, 6, 87, 20), fill=cor)
    d.text((9, 8), cabeca, "white", f(9))
    y = 26
    for t, forte in linhas:
        w = f(9).getlength(t)
        d.rounded_rectangle((8, y, 14 + w, y + 14), 4, fill=(255, 214, 214) if forte else "white")
        d.text((11, y + 1), t, (170, 25, 35) if forte else (40, 45, 60), f(9))
        y += 18
    return c


def papel(w, h):
    p = Image.new("RGBA", (w, h), (244, 241, 230, 255))
    return p, ImageDraw.Draw(p)


im, d = mesa()
girado(im, celular("SMS", [("HORIZONTE:", 0), ("Seus dados", 0), ("vazaram!", 1), ("Clique aqui", 1)], (54, 92, 160)), 9, 45, 2)
im.save(S / "caso02.png")

im, d = mesa()
p, q = papel(92, 104)
q.text((8, 6), "LAUDO", (30, 60, 120), f(14))
for i in range(4):
    q.rectangle((8, 28 + i * 8, 80 - i * 9, 30 + i * 8), fill=(165, 170, 180))
q.line([(8, 72), (28, 72), (33, 62), (39, 84), (45, 68), (50, 72), (82, 72)], (200, 40, 50), 2)
q.text((8, 86), "URGENTE!", (200, 30, 40), f(12))
girado(im, p, -7, 12, 6)
girado(im, celular("Vitalis", [("Pix R$ 280", 1), ("agora!", 1)], (38, 130, 92)).crop((0, 0, 92, 70)), 11, 88, 34)
im.save(S / "caso04.png")

im, d = mesa()
p, q = papel(158, 92)
q.text((8, 5), "BOLETO", (25, 30, 45), f(14))
q.text((82, 7), "30% OFF", (200, 30, 40), f(13))
for i, t in enumerate(["Beneficiário: PGF LTDA", "CNPJ: 47.***.***/0001-12"]):
    q.text((8, 27 + i * 13), t, (70, 75, 90), f(9))
x = 8
while x < 146:
    w = int(rng.integers(1, 4))
    q.rectangle((x, 58, x + w - 1, 84), fill=(20, 20, 26))
    x += w + int(rng.integers(1, 4))
girado(im, p, 4, 12, 8)
ImageDraw.Draw(im).ellipse((14, 33, 128, 58), outline=(220, 40, 50), width=3)
im.save(S / "caso06.png")

im, d = mesa()
p, q = papel(112, 66)
q.text((8, 6), "REEMBOLSO", (30, 110, 70), f(13))
q.text((8, 24), "R$ 1.870,00", (30, 35, 50), f(14))
q.text((8, 46), "liberado", (120, 125, 135), f(10))
girado(im, p, 6, 6, 4)
girado(im, celular("Ligação", [("Taxa antes:", 1), ("Pix hoje!", 1)], (150, 60, 60)).crop((0, 0, 92, 72)), -8, 92, 36)
im.save(S / "caso09.png")

im = Image.new("RGB", (W, H), (16, 18, 34))
d = ImageDraw.Draw(im)
for i in range(46):
    a = abs(np.sin(i * .55) * np.sin(i * .17 + .6)) * 34 + 3
    d.rectangle((6 + i * 4, 66 - a, 8 + i * 4, 66 + a), fill=(255, 90, 140) if i > 22 else (90, 230, 225))
d.text((8, 5), "LARA (filha)", (90, 230, 225), f(12))
d.text((110, 5), "CLONE IA?", (255, 90, 140), f(12))
d.line((96, 24, 96, 108), (90, 95, 120), 1)
im.save(S / "caso10.png")

for c in (3, 5, 7, 8, 11):
    Image.open(O / f"r{c}.png").convert("RGB").resize((W, H), Image.BOX).save(S / f"caso{c:02d}.png")
Image.open(O / "extra.png").convert("RGB").resize((W, H), Image.BOX).save(S / "extra.png")
for n in ("historia", "perseguicao"):
    im = Image.open(O / f"{n}.png").convert("RGB").resize((216, 140), Image.BOX)
    im.point(lambda v: min(255, round(v * (1.6 if n == "historia" else 1.15)))).save(S / f"{n}.png")

# cortiça e um pedaço dela, repetível
v = rng.normal(0, 1, (62, 150))
v = v + np.roll(v, 1, 0) * .5 + np.roll(v, 1, 1) * .5
grao = rng.random((62, 150))
c = np.array([150, 104, 66]) * (1 + v[..., None] * .05)
c[grao > .965] *= .62
c[grao < .02] *= 1.25
Image.fromarray(c.clip(0, 255).astype(np.uint8)).save(S / "cortica.png")
print(sorted(p.name for p in S.glob("*.png")))
