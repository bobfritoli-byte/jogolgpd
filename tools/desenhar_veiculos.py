#!/usr/bin/env python3
"""Desenha os veículos da rua em pixel art (1 pixel = 1 pixel do jogo).

Escala: o detetive tem 62 px de altura, cerca de 35 px por metro.
Para trocar por outra arte, basta salvar um PNG com o mesmo nome e tamanho
parecido, com fundo transparente e as rodas encostando na última linha.
Uso: python tools/desenhar_veiculos.py   (precisa de pillow)
"""
import math
from pathlib import Path
from PIL import Image, ImageDraw, ImageOps

RAIZ = Path(__file__).resolve().parent.parent
SAIDA = RAIZ / "assets/cenario/rua"
CONTORNO = (22, 20, 34, 255)


def contornar(im):
    """Fecha o desenho com uma linha escura de 1 px por fora."""
    w, h = im.size
    o = im.copy()
    a, s = im.load(), o.load()
    for y in range(h):
        for x in range(w):
            if a[x, y][3] == 0 and any(0 <= x + i < w and 0 <= y + j < h and a[x + i, y + j][3] for i, j in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                s[x, y] = CONTORNO
    return o


def tom(c, f):
    return tuple(max(0, min(255, int(v * f))) for v in c[:3]) + (255,)


def roda(d, cx, cy, r, aro=(150, 154, 166)):
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=(28, 27, 36, 255))
    d.arc((cx - r + 1, cy - r + 1, cx + r - 1, cy + r - 1), 200, 300, fill=(62, 62, 78, 255))
    q = int(r * .62)
    d.ellipse((cx - q, cy - q, cx + q, cy + q), fill=tom(aro, .55))
    for k in range(5):
        t = math.radians(k * 72 - 90)
        d.line((cx, cy, round(cx + math.cos(t) * (q - 1)), round(cy + math.sin(t) * (q - 1))), fill=tom(aro, 1), width=2 if r > 9 else 1)
    d.rectangle((cx - 1, cy - 1, cx + 1, cy + 1), fill=tom(aro, .4))


def carro(cor, perfil, vidros, w, rodas, linhas, lanternas, macanetas, r=10, extra=None):
    h = 54
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    d.polygon(perfil, fill=tom(cor, 1))
    m = im.copy().load()
    p = im.load()
    base = h - 2 - 6
    # volume: teto claro, linha de brilho na cintura, lateral escurecendo
    for x in range(w):
        col = [y for y in range(h) if m[x, y][3]]
        if not col:
            continue
        for y in col:
            f = 1.0
            if y - col[0] < 2: f = 1.55
            elif y - col[0] < 3: f = 1.2
            if y >= 26: f = max(f, 1.0)
            if y in (27, 28): f = 1.35
            if y >= 36: f = .8
            if y >= 41: f = .6
            p[x, y] = tom(cor, f)
    for v in vidros:
        d.polygon(v, fill=(44, 58, 82, 255))
        xs = [a for a, _ in v]; ys = [b for _, b in v]
        cam = Image.new("L", im.size); ImageDraw.Draw(cam).polygon(v, fill=255)
        br = Image.new("RGBA", im.size); b = ImageDraw.Draw(br)
        x0 = min(xs) + (max(xs) - min(xs)) // 3
        b.polygon([(x0 + 8, min(ys)), (x0 + 13, min(ys)), (x0 + 1, max(ys)), (x0 - 4, max(ys))], fill=(92, 116, 148, 255))
        b.line((min(xs), min(ys) + 1, max(xs), min(ys) + 1), fill=(74, 92, 122, 255))
        im.paste(br, (0, 0), Image.composite(br.getchannel("A"), Image.new("L", im.size), cam))
        d.polygon(v, outline=(24, 24, 38, 255))
    for l in linhas:
        d.line(l, fill=tom(cor, .5))
    for x, y in macanetas:
        d.line((x, y, x + 5, y), fill=tom(cor, 1.7))
        d.line((x, y + 1, x + 5, y + 1), fill=tom(cor, .45))
    for caixa, c in lanternas:
        d.rectangle(caixa, fill=c)
        d.line((caixa[0], caixa[1], caixa[2], caixa[1]), fill=tom(c, 1.4))
    if extra:
        extra(d)
    cy = h - 2 - r
    for cx in rodas:
        d.pieslice((cx - r - 2, cy - r - 2, cx + r + 2, cy + r + 2), 180, 360, fill=(20, 19, 30, 255))
        d.rectangle((cx - r - 2, cy, cx + r + 2, base + 1), fill=(20, 19, 30, 255))
        roda(d, cx, cy, r)
    return contornar(im)


def seda(cor=(112, 42, 56), taxi=False):
    perfil = [(3, 30), (5, 25), (26, 22), (40, 7), (45, 5), (91, 5), (98, 8), (116, 23), (142, 26), (150, 31), (151, 44), (147, 46), (5, 46), (2, 42)]
    vid = [[(33, 22), (44, 8), (64, 8), (64, 22)], [(68, 22), (68, 8), (90, 8), (96, 11), (108, 22)]]
    def extra(d):
        d.rectangle((2, 39, 12, 42), fill=(96, 98, 112, 255))
        d.rectangle((142, 39, 151, 42), fill=(96, 98, 112, 255))
        d.rectangle((14, 34, 140, 35), fill=(26, 24, 34, 255))
        d.rectangle((105, 19, 110, 23), fill=tom(cor, .6))
        if taxi:
            d.rectangle((60, 0, 78, 5), fill=(250, 244, 214, 255))
            d.rectangle((60, 5, 78, 6), fill=(60, 58, 66, 255))
            letras = {"T": "111010010010", "A": "010101111101", "X": "101010010101", "I": "111010010111"}
            for n, l in enumerate("TAXI"):
                for i, c in enumerate(letras[l]):
                    if c == "1":
                        d.point((62 + n * 4 + i % 3, 1 + i // 3), fill=(40, 34, 40, 255))
            for i in range(16, 138, 4):   # faixa quadriculada
                d.rectangle((i, 33, i + 1, 34), fill=(240, 240, 236, 255))
                d.rectangle((i + 2, 35, i + 3, 36), fill=(240, 240, 236, 255))
                d.rectangle((i, 35, i + 1, 36), fill=(30, 30, 38, 255))
                d.rectangle((i + 2, 33, i + 3, 34), fill=(30, 30, 38, 255))
    return carro(cor, perfil, vid, 154, (30, 121), [(66, 8, 66, 42), (99, 23, 101, 42), (42, 24, 45, 32)],
                 [((3, 29, 7, 34), (178, 40, 44, 255)), ((145, 30, 150, 34), (206, 208, 190, 255)), ((141, 31, 144, 34), (206, 140, 60, 255))],
                 [(56, 31), (91, 31)], extra=extra)


def furgao():
    perfil = [(3, 12), (5, 5), (9, 3), (94, 3), (101, 6), (118, 22), (138, 26), (146, 32), (147, 44), (143, 46), (5, 46), (3, 42)]
    vid = [[(76, 22), (76, 8), (95, 8), (110, 22)]]
    def extra(d):
        for y in (12, 18):
            d.line((12, y, 66, y), fill=(64, 92, 98, 255))
        d.rectangle((3, 26, 72, 28), fill=(196, 170, 96, 255))
        d.rectangle((2, 39, 11, 42), fill=(70, 72, 84, 255))
        d.rectangle((136, 38, 147, 42), fill=(70, 72, 84, 255))
        d.rectangle((108, 18, 113, 23), fill=(38, 54, 60, 255))
        d.point([(20, 40), (21, 41), (48, 41), (49, 40), (86, 40)], fill=(126, 78, 54, 255))
        d.line((20, 1, 60, 1), fill=(120, 122, 134, 255))
        for x in (22, 40, 58):
            d.line((x, 1, x, 3), fill=(120, 122, 134, 255))
    return carro((84, 122, 128), perfil, vid, 150, (28, 116), [(73, 4, 73, 43), (39, 5, 39, 38), (103, 23, 104, 42)],
                 [((3, 20, 6, 25), (178, 40, 44, 255)), ((141, 31, 146, 35), (210, 206, 178, 255))],
                 [(78, 31), (42, 32)], extra=extra)


def base_moto(capacete=False):
    im = Image.new("RGBA", (92, 84))
    d = ImageDraw.Draw(im)
    chao = 82
    pt, pd = (17, chao - 13), (74, chao - 13)
    metal, escuro, cinza = (148, 152, 168, 255), (40, 38, 52, 255), (92, 94, 110, 255)
    verm, vermc, verme = (132, 34, 44, 255), (196, 72, 74, 255), (88, 24, 38, 255)
    for cx, cy in (pt, pd):
        d.ellipse((cx - 13, cy - 13, cx + 13, cy + 13), fill=(26, 25, 34, 255))
        d.arc((cx - 12, cy - 12, cx + 12, cy + 12), 200, 300, fill=(64, 64, 80, 255))
        d.ellipse((cx - 8, cy - 8, cx + 8, cy + 8), fill=(0, 0, 0, 0))
        d.ellipse((cx - 9, cy - 9, cx + 9, cy + 9), outline=cinza)
        for k in range(6):
            t = math.radians(k * 60 + 15)
            d.line((cx, cy, round(cx + math.cos(t) * 8), round(cy + math.sin(t) * 8)), fill=(110, 112, 128, 255))
        d.ellipse((cx - 3, cy - 3, cx + 3, cy + 3), fill=metal)
    # quadro, garfo e escapamento
    d.line((17, 69, 36, 60), fill=cinza, width=3)
    d.line((74, 69, 61, 40), fill=metal, width=3)
    d.line((76, 69, 63, 40), fill=(206, 210, 222, 255))
    d.line((34, 62, 60, 46), fill=escuro, width=3)
    d.line((58, 48, 54, 70), fill=escuro, width=3)
    d.rectangle((30, 69, 55, 72), fill=escuro)
    # motor em V com aletas
    d.rectangle((36, 57, 54, 69), fill=(70, 72, 88, 255))
    for y in range(57, 65, 2):
        d.line((37, y, 53, y), fill=(136, 140, 156, 255))
    d.ellipse((38, 61, 48, 71), fill=(116, 120, 138, 255)); d.ellipse((41, 64, 45, 68), fill=(60, 62, 78, 255))
    d.line((50, 66, 36, 74), fill=metal, width=2)
    d.rectangle((6, 72, 36, 75), fill=metal); d.line((6, 72, 36, 72), fill=(224, 228, 238, 255)); d.line((6, 75, 36, 75), fill=cinza)
    # para-lamas
    d.arc((2, 54, 32, 84), 195, 325, fill=verm, width=3); d.arc((2, 54, 32, 84), 220, 290, fill=vermc)
    d.arc((60, 55, 88, 83), 210, 320, fill=verm, width=2)
    # banco e tanque
    d.polygon([(12, 53), (15, 49), (32, 51), (40, 49), (43, 54), (34, 58), (16, 56)], fill=(52, 38, 40, 255))
    d.line((15, 50, 38, 50), fill=(98, 72, 66, 255))
    d.polygon([(39, 53), (42, 46), (52, 42), (60, 43), (62, 48), (56, 54), (44, 56)], fill=verm)
    d.line((43, 46, 52, 43), fill=vermc, width=2); d.line((44, 55, 56, 53), fill=verme)
    d.rectangle((46, 48, 54, 49), fill=(214, 190, 128, 255))
    # guidão, farol, lanterna
    d.line((61, 41, 57, 35), fill=metal, width=2); d.line((52, 34, 58, 35), fill=escuro, width=2)
    d.ellipse((62, 39, 71, 48), fill=cinza); d.rectangle((68, 40, 71, 47), fill=(255, 240, 190, 255))
    d.rectangle((3, 56, 6, 59), fill=(226, 48, 48, 255))
    if capacete:  # estacionada: descanso lateral e capacete no banco
        d.line((40, 72, 34, 81), fill=cinza, width=1)
        desenhar_capacete(d, 27, 42)
    return im


def desenhar_capacete(d, x, y):
    d.ellipse((x - 7, y - 7, x + 7, y + 7), fill=(44, 48, 64, 255))
    d.rectangle((x - 5, y + 3, x + 6, y + 7), fill=(44, 48, 64, 255))
    d.arc((x - 6, y - 6, x + 6, y + 6), 190, 280, fill=(118, 128, 152, 255), width=2)
    d.polygon([(x + 1, y - 2), (x + 7, y - 2), (x + 7, y + 3), (x + 2, y + 3)], fill=(84, 176, 190, 255))
    d.line((x + 2, y - 1, x + 5, y - 1), fill=(206, 244, 246, 255))
    d.line((x - 6, y + 1, x, y + 1), fill=(170, 46, 56, 255))


def moto_com_detetive():
    im = base_moto()
    spr = Image.open(RAIZ / "assets/personagens/detetive/anim/parado/0.png").convert("RGBA")
    # tronco do próprio sprite, do cachecol ao quadril, inclinado para a frente
    tronco = spr.crop((24, 26, 58, 57)).rotate(-14, Image.NEAREST, expand=True)
    casaco, claro, fundo = (45, 78, 88, 255), (74, 116, 122, 255), (28, 48, 62, 255)
    d = ImageDraw.Draw(im)
    # perna: coxa sobre o tanque, canela até a pedaleira
    im.alpha_composite(tronco, (13, 20))
    d.line((32, 52, 49, 56), fill=(46, 46, 60, 255), width=7); d.line((33, 49, 49, 53), fill=(70, 70, 88, 255))
    d.line((49, 57, 45, 69), fill=(40, 40, 54, 255), width=6)
    d.polygon([(42, 68), (49, 68), (54, 71), (54, 74), (42, 74)], fill=(24, 23, 32, 255)); d.line((44, 68, 48, 68), fill=(70, 68, 84, 255))
    # aba do casaco voando atrás
    d.polygon([(20, 46), (33, 50), (32, 56), (18, 60), (9, 58), (13, 52)], fill=casaco)
    d.line((14, 52, 28, 50), fill=claro); d.line((11, 58, 28, 56), fill=fundo)
    # braço até o guidão
    d.line((37, 32, 45, 40), fill=casaco, width=6); d.line((45, 40, 54, 36), fill=casaco, width=5)
    d.line((38, 30, 46, 38), fill=claro); d.line((37, 36, 44, 43), fill=fundo)
    d.rectangle((52, 32, 57, 37), fill=(26, 25, 36, 255))
    desenhar_capacete(d, 41, 18)
    return im


if __name__ == "__main__":
    SAIDA.mkdir(parents=True, exist_ok=True)
    seda().save(SAIDA / "carro_seda.png")
    seda((214, 110, 34), True).save(SAIDA / "taxi.png")
    furgao().save(SAIDA / "carro_furgao.png")
    contornar(base_moto(True)).save(SAIDA / "moto.png")
    contornar(moto_com_detetive()).save(SAIDA / "moto_detetive.png")
