#!/usr/bin/env python3
"""Peças do Caso 7: fachada da farmácia, ponto de ônibus, prateleiras de
remédio, a farmacêutica e a caminhada da Bia.
Uso: python tools/preparar_caso7.py   (depois de preparar_predios.py)
"""
import math
import random
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from desenhar_veiculos import contornar

RAIZ = Path(__file__).resolve().parent.parent / "assets"
RUA, FARM, PERS = RAIZ / "cenario/rua", RAIZ / "cenario/farmacia", RAIZ / "personagens"


def fachada():
    """A loja de celular com toldo e vitrine em verde."""
    for suf in ("", "_luz"):
        a = np.asarray(Image.open(RUA / f"celular{suf}.png").convert("RGBA")).astype(int)
        r, g, b = a[..., 0], a[..., 1], a[..., 2]
        m = (b - r > 26) & (np.arange(a.shape[0])[:, None] > 190)
        n = a.copy()
        n[..., 0] = np.where(m, r * .85 + 8, r)
        n[..., 1] = np.where(m, np.maximum(b, g) * .92 + 6, g)
        n[..., 2] = np.where(m, np.minimum(b, g) * .82, b)
        Image.fromarray(np.clip(n, 0, 255).astype(np.uint8)).save(RUA / f"farmacia{suf}.png")


def ponto():
    im = Image.new("RGBA", (112, 100))
    d = ImageDraw.Draw(im)
    aco, claro, esc = (78, 84, 98, 255), (128, 138, 154, 255), (44, 48, 60, 255)
    d.rectangle((6, 10, 104, 74), fill=(120, 160, 180, 46))
    for x in (6, 54, 102):
        d.rectangle((x, 8, x + 3, 98), fill=aco); d.line((x, 8, x, 98), fill=claro)
        d.rectangle((x - 1, 96, x + 4, 98), fill=esc)
    d.rectangle((1, 2, 110, 8), fill=aco); d.line((1, 2, 110, 2), fill=claro); d.line((1, 8, 110, 8), fill=esc)
    d.rectangle((9, 73, 101, 75), fill=esc)
    d.rectangle((60, 78, 100, 81), fill=(122, 82, 54, 255)); d.line((60, 78, 100, 78), fill=(164, 114, 76, 255))
    for x in (64, 94):
        d.rectangle((x, 82, x + 2, 98), fill=esc)
    for x0, dx in ((66, 14), (84, 8)):      # reflexos do vidro
        d.line((x0 + dx, 14, x0 - 4, 70), fill=(200, 225, 235, 60), width=3)
    contornar(im).save(RUA / "ponto.png")


def prateleira(nome, w, h, andares, semente):
    rnd = random.Random(semente)
    im = Image.new("RGBA", (w, h))
    d = ImageDraw.Draw(im)
    corpo, luz, fundo, sombra = (206, 214, 212, 255), (240, 246, 244, 255), (150, 170, 170, 255), (112, 130, 134, 255)
    d.rectangle((1, 1, w - 2, h - 2), fill=corpo); d.line((1, 1, w - 2, 1), fill=luz)
    d.rectangle((1, 3, w - 2, 8), fill=(60, 150, 104, 255)); d.line((1, 3, w - 2, 3), fill=(110, 200, 150, 255))
    alt = (h - 18) // andares
    cores = [(214, 74, 74), (236, 236, 230), (72, 132, 200), (240, 176, 72), (90, 176, 120), (170, 110, 190), (238, 214, 120), (90, 190, 200)]
    for k in range(andares):
        y1 = 11 + (k + 1) * alt
        d.rectangle((5, y1 - alt + 1, w - 6, y1 - 3), fill=fundo)
        d.rectangle((5, y1 - alt + 1, w - 6, y1 - alt + 2), fill=sombra)
        x = 7
        while x < w - 12:
            lar, qt = rnd.randint(3, 7), rnd.randint(1, 3)
            al = rnd.randint(max(4, alt - 12), alt - 5)
            c = rnd.choice(cores)
            for _ in range(qt):
                if x + lar > w - 7: break
                d.rectangle((x, y1 - 3 - al, x + lar - 1, y1 - 4), fill=c + (255,))
                d.line((x, y1 - 3 - al, x, y1 - 4), fill=tuple(min(255, int(v * 1.25)) for v in c) + (255,))
                d.line((x + lar - 1, y1 - 3 - al, x + lar - 1, y1 - 4), fill=tuple(int(v * .65) for v in c) + (255,))
                if lar > 3 and al > 6:
                    d.rectangle((x + 1, y1 - 1 - al, x + lar - 2, y1 - al), fill=(250, 250, 246, 255) if c != (236, 236, 230) else (72, 132, 200, 255))
                x += lar
            x += rnd.randint(0, 3)
        d.rectangle((3, y1 - 3, w - 4, y1 - 1), fill=luz); d.line((3, y1, w - 4, y1), fill=sombra)
    d.rectangle((1, h - 6, w - 2, h - 2), fill=(70, 84, 92, 255))
    contornar(im).save(FARM / f"{nome}.png")


def farmaceutica():
    """Juliana de jaleco: blazer azul vira branco e o cabelo, preto."""
    a = np.asarray(Image.open(PERS / "juliana/south.png").convert("RGBA")).astype(int).copy()
    for y, x in zip(*np.where(a[..., 3] > 0)):
        r, g, b = a[y, x, :3]
        v = (r + g + b) / 3
        if y < 17 and r > g + 22 and v < 150 and not (r > 190 and g > 130):
            a[y, x, :3] = [v * .42, v * .38, v * .46]
        elif 15 <= y < 41 and b > r + 14 and v < 130:
            k = min(1, v / 85)
            a[y, x, :3] = [120 + 118 * k, 134 + 108 * k, 146 + 98 * k]
    Image.fromarray(np.clip(a, 0, 255).astype(np.uint8)).save(FARM / "farmaceutica.png")


def caminhada(pasta, quadril, pivo):
    """Oito quadros de caminhada a partir do sprite de perfil: gira as pernas no
    quadril, a de trás mais escura, e o corpo sobe 1 px na passada."""
    base = Image.open(PERS / pasta / "east.png").convert("RGBA")
    destino = PERS / pasta / "anim/andar"
    destino.mkdir(parents=True, exist_ok=True)
    perna = base.crop((0, quadril, 64, 64))
    tronco = base.copy(); tronco.paste((0, 0, 0, 0), (0, quadril + 2, 64, 64))
    esc = np.asarray(perna).astype(float); esc[..., :3] *= .72
    tras = Image.fromarray(esc.astype(np.uint8))
    for i in range(8):
        t = 2 * math.pi * i / 8
        ang = 24 * math.cos(t)
        q = Image.new("RGBA", (64, 64))
        for im, a, levanta in ((tras, -ang, max(0, math.sin(t))), (perna, ang, max(0, -math.sin(t)))):
            c = Image.new("RGBA", (64, 64)); c.paste(im, (0, quadril))
            c = c.rotate(a, Image.NEAREST, center=(pivo, quadril + 1))
            q.alpha_composite(c, (0, 0)) if levanta < .5 else q.alpha_composite(c.crop((0, 2, 64, 64)), (0, 0))
        sobe = 1 if abs(math.cos(t)) < .5 else 0
        q.alpha_composite(tronco.crop((0, sobe, 64, 64)), (0, 0))
        q.save(destino / f"{i}.png")


if __name__ == "__main__":
    FARM.mkdir(parents=True, exist_ok=True)
    fachada(); ponto(); farmaceutica()
    prateleira("prateleira_a", 88, 112, 5, 4)
    prateleira("prateleira_b", 88, 112, 5, 11)
    prateleira("gondola", 74, 58, 3, 23)
    caminhada("recepcionista", 41, 31)
