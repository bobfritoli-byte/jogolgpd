#!/usr/bin/env python3
"""Monta as salas do Caso 3 (escritório, administrativo, Juliana) e a diretoria
do Caso 11, com os retratos do diretor falso.

Cada sala é remontada na escala do detetive (62 px): a parede é cortada em
trechos (colunas da imagem original) que se repetem até a largura do jogo, e a
faixa lisa de cima é esticada até o teto.
Uso: python tools/preparar_caso3.py PASTA_COM_OS_ORIGINAIS
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from preparar_predios import achar_fundo, finalizar

RAIZ = Path(__file__).resolve().parent.parent / "assets/cenario"
LARG, CHAO, H = 2576, 300, 360

SALAS = {
    # papel de parede e lambri têm desenho repetido: os cortes caem no mesmo ponto do padrão
    "escritorio": dict(larg=760, trechos=[(0, 2130), (1037, 2130), (1037, 1370), (2142, 2576)],
                       forro=(0, 97, 52), piso=(967, 1104), corte=180, papel=(97, 610, 1037, 2130), igualar=[(97, 700), (735, 920)]),
    "administrativo": dict(larg=1160, trechos=[(0, 748), (1960, 2446), (748, 1376), (1376, 1960), (748, 1376), (1376, 1960)] + [(1960, 2446)] * 4 + [(2446, 2576)],
                           forro=(0, 170, 53), piso=(988, 1159), corte=285, faixa=(172, 285)),
    "juliana": dict(larg=680, trechos=[(905, 1605), (0, 2576)],
                    forro=(0, 158, 50), piso=(983, 1104), corte=200, faixa=(172, 200), igualar=[(168, 728), (760, 945)]),
    # a faixa esticada passa no meio dos painéis das colunas, onde só há linhas verticais
    "diretoria": dict(larg=760, trechos=[(0, 1972), (1230, 1972), (1972, 2576)],
                      forro=(0, 155, 46), piso=(953, 1104), topo=(155, 247), corte=253, faixa=(247, 253)),
}
# Medida usada nas escalas: a porta tem 90 px, ou uns 43 px por metro.
OBJETOS = {
    "escritorio_mesa": ("escritorio", {"mesa": (706, 196, 1870, 1054, .08)}),
    "escritorio_objetos": ("escritorio", {
        "cabide": (74, 292, 320, 854, .145), "arquivo": (376, 442, 568, 854, .125), "quadro": (630, 317, 1077, 624, .235),
        "poltrona": (1118, 520, 1442, 854, .155), "estante": (1486, 488, 1864, 854, .15), "tapete": (1898, 776, 2508, 854, .3)}),
    "administrativo_objetos": ("administrativo", {
        "mesa_a": (66, 505, 512, 869, .18), "mesa_b": (556, 505, 1002, 869, .18), "impressora": (1054, 492, 1377, 869, .15),
        "armario": (1404, 562, 1696, 869, .15), "mural": (1746, 366, 2107, 626, .27), "porta": (2167, 304, 2495, 869, .165)}),
    "juliana_objetos": ("juliana", {
        "estante": (118, 256, 442, 897, .165), "mesa": (493, 503, 974, 897, .18), "quadro": (1016, 286, 1558, 660, .25),
        "diploma": (1630, 348, 1919, 578, .15), "fragmentadora": (1978, 614, 2178, 897, .12), "cofre": (2248, 654, 2454, 897, .14)}),
    "diretoria_mesa": ("diretoria", {"mesa": (133, 737, 1570, 1160, .12), "tv": (1698, 357, 2419, 842, .145)}),
    "diretoria_objetos": ("diretoria", {
        "cadeira": (138, 493, 428, 964, .11), "cadeira_costas": (498, 493, 780, 964, .11), "aparador": (850, 586, 1300, 964, .145),
        "estante": (1371, 181, 1706, 964, .11), "quadro": (1782, 226, 2145, 707, .13), "planta": (2190, 324, 2448, 964, .1)}),
    "juliana_cachorro": ("juliana", {"cachorro": (804, 471, 1772, 1460, .052)}),
}


def ler(p):
    im = Image.open(p).convert("RGB")
    im = im.resize((LARG, round(im.height * LARG / im.width)), Image.BOX if im.width > LARG else Image.BICUBIC)
    rgb = np.asarray(im).astype(np.float32)
    return rgb, ~achar_fundo(rgb)


def igualar(rgb, cheio, y0, y1):
    """Tira o escurecido das bordas, para os trechos repetidos não mostrarem emenda."""
    passo_x, passo_y = 92, max(40, (y1 - y0) // 8)
    z = rgb[y0:y1] @ np.array([.3, .59, .11], np.float32)
    ok = cheio[y0:y1]
    nx, ny = LARG // passo_x, max(1, (y1 - y0) // passo_y)
    g = np.zeros((ny, nx), np.float32)
    for j in range(ny):
        for i in range(nx):
            fy = slice(j * (y1 - y0) // ny, (j + 1) * (y1 - y0) // ny)
            fx = slice(i * LARG // nx, (i + 1) * LARG // nx)
            v = z[fy, fx][ok[fy, fx]]
            g[j, i] = np.median(v) if v.size > .97 * ok[fy, fx].size else 0
    alvo = np.median(g[g > 0])
    # células que pegam a moldura da janela ou da porta não contam
    g[np.abs(g / alvo - 1) > .4] = alvo
    mapa = np.asarray(Image.fromarray(g).resize((LARG, y1 - y0), Image.BICUBIC))
    rgb[y0:y1] = np.clip(rgb[y0:y1] * np.clip(alvo / np.maximum(mapa, 1), .7, 1.6)[..., None], 0, 255)


def reduzir(rgb, cheio, tam):
    a = cheio.astype(np.float32)
    red = lambda m: np.asarray(Image.fromarray(m).resize(tam, Image.BOX))
    af = red(a)
    cor = np.stack([red(rgb[..., i] * a) for i in range(3)], -1) / np.maximum(af, .01)[..., None]
    return np.clip(cor, 0, 255), af > .5


def salvar(destino, q, alfa, cores=112):
    destino.parent.mkdir(parents=True, exist_ok=True)
    p = np.asarray(finalizar(q, cores))
    Image.fromarray(np.dstack([p, (alfa * 255).astype(np.uint8)])).save(destino, optimize=True)
    print(destino.relative_to(RAIZ), q.shape[1], "x", q.shape[0])


def faixa_larga(rgb, y0, y1, largura, altura):
    """Forro e piso: escala própria, espelhando quando a imagem não alcança."""
    precisa = round(largura * (y1 - y0) / altura)
    f = rgb[y0:y1]
    if precisa > LARG:
        f = np.concatenate([f, f[:, ::-1]], 1)[:, :precisa]
    else:
        i = (LARG - precisa) // 2
        f = f[:, i:i + precisa]
    return reduzir(f, np.ones(f.shape[:2], bool), (largura, altura))[0]


def sala(nome, d, pasta):
    rgb, cheio = ler(pasta / f"{nome}.jpg")
    for y0, y1 in d.get("igualar", []):
        igualar(rgb, cheio, y0, y1)
    w = d["larg"]
    colunas = np.concatenate([np.arange(a, b) for a, b in d["trechos"]])
    e = w / len(colunas)
    piso = d["piso"][0]
    baixo = round((piso - d["corte"]) * e)
    teto = d["forro"][2]
    borda = 0
    if "topo" in d:
        y0, y1 = d["topo"]
        borda = round((y1 - y0) * e)
    meio = CHAO - baixo - teto - borda
    q, alfa = np.zeros((H, w, 3), np.float32), np.ones((H, w), bool)
    q[:teto] = faixa_larga(rgb, d["forro"][0], d["forro"][1], w, teto)
    if borda:
        q[teto:teto + borda] = reduzir(rgb[y0:y1][:, colunas], np.ones((y1 - y0, len(colunas)), bool), (w, borda))[0]
    teto_real, teto = teto, teto + borda
    if "papel" in d:
        y0, y1, a, b = d["papel"]
        col = a + (colunas - a) % (b - a)
        q[teto:teto + meio] = reduzir(rgb[y0:y1][:, col], np.ones((y1 - y0, len(col)), bool), (w, meio))[0]
    else:
        y0, y1 = d["faixa"]
        q[teto:teto + meio] = reduzir(rgb[y0:y1][:, colunas], np.ones((y1 - y0, len(colunas)), bool), (w, meio))[0]
    q[CHAO - baixo:CHAO], alfa[CHAO - baixo:CHAO] = reduzir(rgb[d["corte"]:piso][:, colunas], cheio[d["corte"]:piso][:, colunas], (w, baixo))
    q[CHAO:] = faixa_larga(rgb, *d["piso"], w, H - CHAO)
    salvar(RAIZ / nome / "sala.png", q, alfa, 176)
    print("  escala %.4f" % e)
    if nome != "escritorio":
        luz = np.zeros((H, w), bool)
        luz[:teto_real] = (q[:teto_real] @ np.array([.3, .59, .11])) > 218
        salvar(RAIZ / nome / "sala_luz.png", q, luz)


def retratos(pasta):
    """Os três quadros do diretor no tamanho da tela da TV (98x56). As laterais
    são completadas com o fundo espelhado para chegar a 16:9."""
    rgb, _ = ler(pasta / "diretoria_retratos.jpg")
    for nome, x0 in (("diretor_calado", 68), ("diretor_falando", 926), ("diretor_falha", 1785)):
        r = rgb[186:690, x0:x0 + 720]
        falta = (round(504 * 98 / 56) - 720) // 2
        r = np.concatenate([r[:, :falta][:, ::-1], r, r[:, -falta:][:, ::-1]], 1)
        q, a = reduzir(r, np.ones(r.shape[:2], bool), (98, 56))
        salvar(RAIZ / "diretoria" / f"{nome}.png", q, a)


if __name__ == "__main__":
    pasta = Path(sys.argv[1])
    for nome, d in SALAS.items():
        sala(nome, d, pasta)
    for arq, (nome, itens) in OBJETOS.items():
        rgb, cheio = ler(pasta / f"{arq}.jpg")
        for item, (x0, y0, x1, y1, e) in itens.items():
            salvar(RAIZ / nome / f"{item}.png", *reduzir(rgb[y0:y1, x0:x1], cheio[y0:y1, x0:x1], (round((x1 - x0) * e), round((y1 - y0) * e))))
    retratos(pasta)
