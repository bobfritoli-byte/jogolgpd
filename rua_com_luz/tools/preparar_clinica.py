#!/usr/bin/env python3
"""Monta a recepção da clínica a partir de sala.jpg, balcao.jpg, moveis.jpg,
ti.jpg e ti_moveis.jpg.

A sala original tem porta e corrimão grandes demais para o detetive (62 px).
Por isso teto, parede e piso são reduzidos em escalas diferentes e remontados
em 880x360, com a parte lisa da parede esticada para cima e para a direita.
Uso: python tools/preparar_clinica.py PASTA_COM_OS_ORIGINAIS
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw
from preparar_predios import achar_fundo, finalizar

SAIDA = Path(__file__).resolve().parent.parent / "assets/cenario/clinica"
LARG = 2576            # largura em que as medidas abaixo foram tiradas
W, CHAO, H = 880, 300, 360
# nome: (esquerda, topo, direita, base, escala)
MOVEIS = {
    "cadeiras": (110, 640, 748, 981, .13),
    "planta": (760, 395, 1058, 981, .115),
    "bebedouro": (1096, 370, 1280, 981, .09),
    "mesinha": (1340, 750, 1750, 981, .105),
    "servidor": (1810, 112, 2122, 981, .13),
    "totem": (2196, 420, 2462, 981, .1),
}


TI = {
    "ti_mesa": (306, 628, 880, 1084, .1),
    "ti_cadeira": (1014, 698, 1298, 1084, .1),
    "ti_nobreak": (1448, 906, 1706, 1084, .085),
    "ti_ar": (1820, 354, 2264, 526, .1),
}


def paciente(nome, cabeca, corpo, corte, pescoco, dx, quadril, centro, calca, sapato, trocar):
    """Paciente sentado, visto de frente, feito com sprites que já existem: junta
    cabeça e corpo, troca as cores e encurta as pernas na altura da coxa."""
    pers = SAIDA.parent.parent / "personagens"
    c = np.asarray(Image.open(pers / cabeca / "south.png").convert("RGBA")).astype(int)
    b = np.asarray(Image.open(pers / corpo / "south.png").convert("RGBA")).astype(int)
    t = b.copy()
    if cabeca != corpo:
        t[:pescoco] = 0
        topo = np.roll(c, dx, 1)[:corte]
        m = topo[..., 3] > 0
        t[pescoco - corte:pescoco][m] = topo[m]
    for y, x in zip(*np.where(t[..., 3] > 0)):
        t[y, x, :3] = trocar(y, *t[y, x, :3])
    # senta: guarda o tronco até o colo e desenha coxas de frente, canelas e pés
    q = np.zeros((quadril + 15, 64, 4), np.uint8)
    q[:quadril] = np.clip(t[:quadril], 0, 255)
    im = Image.fromarray(q)
    d = ImageDraw.Draw(im)
    esc = tuple(int(v * .62) for v in calca) + (255,)
    med, cla = calca + (255,), tuple(min(255, int(v * 1.35) + 8) for v in calca) + (255,)
    preto = (8, 8, 14, 255)
    y = quadril - 4
    for lado in (-1, 1):
        jx = centro + lado * 7                    # joelho
        d.rectangle((jx - 4, y + 5, jx + 4, y + 16), fill=preto)
        d.rectangle((jx - 3, y + 6, jx + 3, y + 14), fill=esc)
        d.line((jx - 1, y + 8, jx - 1, y + 14), fill=med)
        d.rectangle((jx - 5, y + 14, jx + 5, y + 18), fill=preto)
        d.rectangle((jx - 4, y + 15, jx + 4, y + 17), fill=sapato + (255,))
        d.line((jx - 4, y + 17, jx + 4, y + 17), fill=(214, 216, 226, 255))
        d.rounded_rectangle((jx - 6, y, jx + 6, y + 8), 3, fill=med, outline=preto)
        d.line((jx - 3, y + 1, jx + 3, y + 1), fill=cla)
        d.line((jx - 4, y + 2, jx + 2, y + 2), fill=cla)
        d.line((jx - 3, y + 7, jx + 3, y + 7), fill=esc)
    im.save(SAIDA / f"{nome}.png")
    print(nome, im.width, "x", im.height)


def tingir(v, cor):
    k = v / 255
    return tuple(int(c * k) for c in cor)


def cores_rapaz(y, r, g, b):
    if y < 17:                                   # cabeça do detetive
        if r > 95 and r - b > 25:                # pele
            return int(r * .72), int(g * .62), int(b * .56)
        if min(r, g, b) > 90:                    # cabelo branco vira castanho escuro
            return tingir((r + g + b) / 3, (92, 62, 48))
        return r, g, b
    if r > g + 60 and b > g + 30:                # detalhes rosa viram verde
        return tingir(r, (96, 176, 120))
    if r > 95 and r - b > 25:
        return int(r * .72), int(g * .62), int(b * .56)
    if y >= 39 and max(r, g, b) < 110 and max(r, g, b) > 35:
        return int(r * .8), int(g * .95), int(b * 1.5)      # calça jeans
    if y < 39 and 35 < max(r, g, b) < 150:
        return int(r * .7), int(g * 1.25), int(b * 1.05)    # moletom verde
    return r, g, b


def cores_senhora(y, r, g, b):
    if y < 19 and r > g * 1.45 and r < 205 and g < 110:     # cabelo ruivo vira grisalho
        return tingir(min(255, r * 1.5), (206, 206, 218))
    if b > r + 15 and 18 <= y < 41:                          # uniforme vira blusa vinho
        return tingir((g + b) / 2, (205, 92, 118))
    if 18 <= y < 41 and min(r, g, b) > 150 and abs(r - b) < 60:   # crachá some
        return 150, 66, 88
    if 41 <= y < 57 and min(r, g, b) > 90:                   # calça branca vira marrom
        return tingir((r + g + b) / 3, (124, 98, 88))
    if y >= 57 and min(r, g, b) > 90:
        return tingir((r + g + b) / 3, (96, 84, 100))
    return r, g, b


def ler(p: Path, larg=LARG):
    im = Image.open(p).convert("RGB")
    rgb = np.asarray(im).astype(np.float32)
    return rgb, ~achar_fundo(rgb), im.width / larg


def reduzir(rgb, cheio, caixa, tam):
    """Recorta e reduz por média, sem deixar o magenta entrar na conta."""
    x0, y0, x1, y1 = caixa
    a = cheio[y0:y1, x0:x1].astype(np.float32)
    c = rgb[y0:y1, x0:x1] * a[..., None]
    red = lambda m: np.asarray(Image.fromarray(m).resize(tam, Image.BOX))
    af = red(a)
    cor = np.stack([red(c[..., i]) for i in range(3)], -1) / np.maximum(af, .01)[..., None]
    return np.clip(cor, 0, 255), af > .5


def salvar(nome, q, alfa, cores=112):
    p = np.asarray(finalizar(q, cores))
    Image.fromarray(np.dstack([p, (alfa * 255).astype(np.uint8)])).save(SAIDA / f"{nome}.png", optimize=True)
    print(nome, q.shape[1], "x", q.shape[0])


def sala(p: Path):
    rgb, cheio, k = ler(p)
    e = .22
    cx = lambda *v: tuple(int(i * k) for i in v)
    q = np.zeros((H, W, 3), np.float32)
    alfa = np.ones((H, W), bool)
    teto = 53
    q[:teto] = reduzir(rgb, cheio, cx(0, 0, LARG, 170), (W, teto))[0]
    # parede: a faixa de baixo tem janela, porta e corrimão; a de cima é lisa
    baixo = round((988 - 285) * e)
    trechos = [(0, 1962), (1330, 2390), (1535, 1899), (1962, LARG)]
    x = 0
    for a, b in trechos:
        larg = min(W - x, round((b - a) * e))
        b2 = a + larg / e
        c, m = reduzir(rgb, cheio, cx(a, 285, b2, 988), (larg, baixo))
        q[CHAO - baixo:CHAO, x:x + larg] = c
        alfa[CHAO - baixo:CHAO, x:x + larg] = m
        q[teto:CHAO - baixo, x:x + larg] = reduzir(rgb, cheio, cx(a, 172, b2, 285), (larg, CHAO - baixo - teto))[0]
        x += larg
    assert x == W, x
    alt = H - CHAO
    meio, meia = LARG / 2, W / 2 / (alt / 171)
    q[CHAO:] = reduzir(rgb, cheio, cx(meio - meia, 988, meio + meia, 1159), (W, alt))[0]
    salvar("sala", q, alfa, 160)
    lum = q @ np.array([.3, .59, .11])
    luz = np.zeros((H, W), bool)
    luz[:teto] = lum[:teto] > 165
    salvar("sala_luz", q, luz)


if __name__ == "__main__":
    SAIDA.mkdir(parents=True, exist_ok=True)
    pasta = Path(sys.argv[1])
    sala(pasta / "sala.jpg")
    rgb, cheio, k = ler(pasta / "balcao.jpg")
    c = [int(v * k) for v in (590, 290, 1986, 1000)]
    salvar("balcao", *reduzir(rgb, cheio, c, (round(1396 * .11), round(710 * .11))))
    rgb, cheio, k = ler(pasta / "moveis.jpg")
    for nome, (x0, y0, x1, y1, e) in MOVEIS.items():
        salvar(nome, *reduzir(rgb, cheio, [int(v * k) for v in (x0, y0, x1, y1)], (round((x1 - x0) * e), round((y1 - y0) * e))))
    rgb, cheio, k = ler(pasta / "ti.jpg", 2324)
    c = [int(v * k) for v in (288, 190, 2036, 1378)]
    salvar("ti_vidro", *reduzir(rgb, cheio, c, (round(1748 * .11), round(1188 * .11))))
    rgb, cheio, k = ler(pasta / "ti_moveis.jpg")
    for nome, (x0, y0, x1, y1, e) in TI.items():
        salvar(nome, *reduzir(rgb, cheio, [int(v * k) for v in (x0, y0, x1, y1)], (round((x1 - x0) * e), round((y1 - y0) * e))))
    paciente("paciente_rapaz", "detetive", "golpista", 17, 17, 1, 36, 30, (62, 78, 122), (150, 152, 172), cores_rapaz)
    paciente("paciente_senhora", "recepcionista", "recepcionista", 0, 0, 0, 37, 30, (112, 88, 80), (84, 70, 88), cores_senhora)
