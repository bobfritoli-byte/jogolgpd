"""Desenhos do Modo História (uso: python3 tools/preparar_historia.py).

- rostos: recortes em pixel art colados na cabeça dos bonecos 3D.
- retratos: Célia, Tião e Dona Lourdes, a partir das figuras do jogo.
- objetos: papéis e pequenas coisas para encontrar.
"""
import colorsys, math, pathlib
from PIL import Image, ImageDraw

R = pathlib.Path(__file__).resolve().parent.parent / "assets"
P = R / "personagens"
S = R / "historia"
S.mkdir(exist_ok=True)


def trocar(im, regra):
    im = im.copy()
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a:
                h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
                h, s, v = regra(x, y, h * 360, s, v)
                r, g, b = colorsys.hsv_to_rgb(h / 360 % 1, min(1, s), min(1, v))
                px[x, y] = (round(r * 255), round(g * 255), round(b * 255), a)
    return im


def celia(x, y, h, s, v):
    if 195 < h < 265 and s > 0.25:
        return 350, s * 0.8, v * 1.15       # blazer vinho
    if y < 24 and 10 < h < 45 and v < 0.62:
        return h, s * 0.45, v * 0.55        # cabelo escuro
    return h, s, v


def pedestre_a(x, y, h, s, v):
    if 180 < h < 240 and s > 0.2:
        return 45, s * 1.1, v * 0.8         # blusa mostarda
    if 37 < y < 58 and not 180 < h < 240 or (y > 37 and s < 0.35 and v > 0.4):
        return 225, 0.45, v * 0.45          # calça escura
    if y < 26 and (h < 25 or h > 345) and v < 0.55:
        return 30, s * 0.5, v * 0.6
    return h, s, v


def pedestre_b(x, y, h, s, v):
    if 190 < h < 265 and s > 0.2:
        return 150, s * 0.7, v
    return h, s, v


# Rostos dos bonecos 3D (Boneco3D.gd): recorte da figura de frente, sem o contorno.
ROSTOS = {
    "detetive": ("personagens/detetive/south", (25, 7, 34, 17), None),
    "capuz": ("personagens/golpista/south", (26, 7, 34, 16), None),
    "celia": ("personagens/juliana/south", (26, 7, 35, 17), celia),
    "lourdes": ("cenario/clinica/paciente_senhora", (25, 7, 35, 18), None),
    "tiao": ("cenario/clinica/paciente_rapaz", (25, 7, 36, 17), None),
    "pedestre_a": ("personagens/recepcionista/south", (25, 8, 35, 19), pedestre_a),
    "pedestre_b": ("personagens/informante/south", (26, 10, 37, 21), pedestre_b),
}
(S / "rosto").mkdir(exist_ok=True)
for nome, (arq, corte, regra) in ROSTOS.items():
    im = Image.open(R / f"{arq}.png").convert("RGBA")
    im = (trocar(im, regra) if regra else im).crop(corte)
    px = im.load()
    pele = max(im.getcolors(9999), key=lambda c: c[0] if c[1][3] and max(c[1][:3]) > 110 and c[1][0] > c[1][2] else 0)[1]
    if nome == "capuz":
        pele = (16, 12, 20, 255)
    for y in range(im.height):
        for x in range(im.width):
            borda = x in (0, im.width - 1) or y >= im.height - 2
            if px[x, y][3] < 128 or (borda and max(px[x, y][:3]) < 60):
                px[x, y] = pele
    im.save(S / "rosto" / f"{nome}.png")
cel = trocar(Image.open(P / "juliana" / "south.png").convert("RGBA"), celia)
cel.save(S / "celia.png")
C = R / "cenario" / "clinica"
senhora = Image.open(C / "paciente_senhora.png").convert("RGBA")
senhora.save(S / "lourdes.png")
Image.open(C / "paciente_rapaz.png").convert("RGBA").save(S / "tiao.png")

# ---- objetos ----
PAPEL, SOMBRA, TINTA = (238, 232, 212, 255), (190, 182, 160, 255), (92, 96, 120, 255)
BORDA = (34, 30, 44, 255)


def tela(w, h):
    im = Image.new("RGBA", (w, h))
    return im, ImageDraw.Draw(im)


def papel(nome, w, h, faixa=None, linhas=4, cor=PAPEL):
    im, d = tela(w, h)
    d.rectangle((0, 0, w - 1, h - 1), fill=cor, outline=BORDA)
    if faixa:
        d.rectangle((1, 1, w - 2, 3), fill=faixa)
    for i in range(linhas):
        y = 6 + i * 3
        if y < h - 2:
            d.line((3, y, w - 4 - (i * 5) % 4, y), fill=TINTA)
    im.save(S / f"{nome}.png")


papel("boleto", 18, 12, (60, 120, 90, 255), 2)
papel("bloco", 13, 15, (200, 70, 70, 255), 3, (246, 226, 140, 255))
papel("extrato", 13, 17, (70, 100, 170, 255), 4)
papel("folheto", 16, 12, (220, 150, 50, 255), 2)
papel("cartaz", 18, 24, (210, 60, 80, 255), 6)
papel("mural", 26, 22, (50, 90, 170, 255), 5, (220, 234, 246, 255))
papel("rascunho", 14, 18, None, 5)
papel("postit", 9, 9, None, 1, (250, 220, 90, 255))
im, d = tela(12, 17)  # crachá com cordão
d.line((2, 0, 5, 5), fill=(200, 60, 90, 255)); d.line((9, 0, 6, 5), fill=(200, 60, 90, 255))
d.rectangle((0, 5, 11, 16), fill=PAPEL, outline=BORDA); d.rectangle((2, 8, 5, 12), fill=(120, 90, 130, 255)); d.line((7, 9, 9, 9), fill=TINTA); d.line((7, 11, 9, 11), fill=TINTA); d.line((2, 14, 9, 14), fill=(200, 60, 90, 255))
im.save(S / "cracha.png")
im, d = tela(12, 13)  # caixa de remédio
d.rectangle((0, 2, 11, 12), fill=(235, 238, 242, 255), outline=BORDA); d.rectangle((1, 7, 10, 9), fill=(60, 140, 200, 255)); d.rectangle((5, 3, 6, 6), fill=(210, 60, 70, 255)); d.rectangle((4, 4, 7, 5), fill=(210, 60, 70, 255)); d.line((0, 2, 4, 0), fill=BORDA); d.line((11, 2, 7, 0), fill=BORDA)
im.save(S / "remedio.png")
im, d = tela(24, 16)  # telefone de mesa
d.rectangle((4, 6, 19, 14), fill=(120, 40, 46, 255), outline=BORDA); d.rectangle((1, 2, 22, 6), fill=(150, 52, 58, 255), outline=BORDA); d.ellipse((8, 7, 15, 13), fill=(230, 220, 200, 255), outline=BORDA); d.point((11, 10), fill=BORDA)
im.save(S / "telefone.png")
im, d = tela(18, 22)  # lixeira
d.polygon([(1, 3), (16, 3), (14, 21), (3, 21)], fill=(70, 78, 92, 255), outline=BORDA); d.rectangle((0, 1, 17, 4), fill=(96, 106, 122, 255), outline=BORDA)
for x in (6, 9, 12):
    d.line((x, 7, x, 18), fill=(48, 54, 68, 255))
im.save(S / "lixeira.png")
im, d = tela(70, 26)  # banco de praça
for y in (2, 7, 14):
    d.rectangle((0, y, 69, y + 3), fill=(120, 80, 52, 255), outline=(52, 34, 30, 255))
for x in (5, 62):
    d.rectangle((x, 0, x + 2, 25), fill=(44, 48, 60, 255))
im.save(S / "banco.png")

# foto antiga: a mulher jovem e o menino de cachecol
foto = Image.new("RGBA", (96, 72), (150, 140, 120, 255))
d = ImageDraw.Draw(foto)
d.rectangle((0, 48, 95, 71), fill=(110, 100, 84, 255))
d.rectangle((8, 6, 40, 48), fill=(176, 164, 140, 255)); d.rectangle((14, 14, 24, 30), fill=(90, 82, 74, 255))
moca = trocar(Image.open(P / "juliana" / "south.png").convert("RGBA"), lambda x, y, h, s, v: (h, s, v * 1.05))
foto.alpha_composite(moca, (22, 5))
menino = trocar(Image.open(P / "detetive" / "south.png").convert("RGBA"), lambda x, y, h, s, v: (h, s, v * 0.42) if y < 11 and s < 0.35 else (h, s, v))
cabeca = menino.crop((0, 0, 64, 24)); resto = menino.crop((0, 24, 64, 64)).resize((64, 22), Image.NEAREST)
peq = Image.new("RGBA", (64, 46)); peq.alpha_composite(resto, (0, 23)); peq.alpha_composite(cabeca, (0, 0))
foto.alpha_composite(peq.crop((0, 0, 64, 46)), (42 - 10, 23))
sep = Image.new("RGBA", foto.size)
for y in range(foto.height):
    for x in range(foto.width):
        r, g, b, _ = foto.getpixel((x, y))
        c = (r * 0.3 + g * 0.55 + b * 0.15) / 255
        vermelho = r > 120 and g < 70 and b < 80
        beira = 1 - 0.35 * max(abs(x / 48 - 1), abs(y / 36 - 1)) ** 3
        t = (225, 90, 80) if vermelho else (250, 218, 170)
        sep.putpixel((x, y), tuple(min(255, int((0.12 + c * 0.95) * k * beira)) for k in t) + (255,))
sep.save(S / "foto.png")
im, d = tela(20, 17)
d.rectangle((0, 0, 19, 16), fill=(120, 80, 48, 255), outline=BORDA)
im.alpha_composite(sep.resize((14, 11), Image.BOX), (3, 3))
im.save(S / "porta_retrato.png")
