#!/usr/bin/env python3
"""Monta a recepção da clínica a partir de sala.jpg, balcao.jpg e moveis.jpg.

A sala original tem porta e corrimão grandes demais para o detetive (62 px).
Por isso teto, parede e piso são reduzidos em escalas diferentes e remontados
em 800x360, com a parte lisa da parede esticada para cima e para a direita.
Uso: python tools/preparar_clinica.py PASTA_COM_OS_ORIGINAIS
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from preparar_predios import achar_fundo, finalizar

SAIDA = Path(__file__).resolve().parent.parent / "assets/cenario/clinica"
LARG = 2576            # largura em que as medidas abaixo foram tiradas
W, CHAO, H = 800, 300, 360
# nome: (esquerda, topo, direita, base, escala)
MOVEIS = {
    "cadeiras": (110, 640, 748, 981, .13),
    "planta": (760, 395, 1058, 981, .115),
    "bebedouro": (1096, 370, 1280, 981, .09),
    "mesinha": (1340, 750, 1750, 981, .105),
    "servidor": (1810, 112, 2122, 981, .13),
    "totem": (2196, 420, 2462, 981, .1),
}


def ler(p: Path):
    im = Image.open(p).convert("RGB")
    rgb = np.asarray(im).astype(np.float32)
    return rgb, ~achar_fundo(rgb), im.width / LARG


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
    trechos = [(0, 1962), (1330, 2390), (1962, LARG)]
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
