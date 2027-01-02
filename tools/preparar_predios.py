#!/usr/bin/env python3
"""Prepara as fachadas geradas por IA para a rua.

Recorta o fundo magenta, reduz para a resolução do jogo (640x360), limita a
paleta e separa as janelas acesas em outra imagem (<nome>_luz.png), que o jogo
desenha sem escurecer. No fim, imprime os números usados em scripts/Rua.gd.

Uso: python tools/preparar_predios.py PASTA_COM_OS_ORIGINAIS   (ramen.jpg, bar.jpg...)
Precisa de: pip install pillow numpy
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageFilter, ImageOps

SAIDA = Path(__file__).resolve().parent.parent / "assets/cenario/rua"
ALTURA_MAX = 296  # da base do prédio até o alto da tela

# larg: largura da imagem em que as medidas abaixo foram tiradas
# corpo: esquerda e direita da parede; base: linha do chão; escala: medida -> jogo
# vitrines: áreas de luz fria (as de luz quente são achadas pela cor)
PREDIOS = {
    "ramen": dict(larg=1632, corpo=(238, 1396), base=2107, escala=.225),
    "mercearia": dict(larg=1608, corpo=(269, 1339), base=2067, escala=.225),
    "telao": dict(larg=2044, corpo=(316, 1728), base=1640, escala=.2125, vitrines=[(405, 1358, 972, 1566)]),
    "celular": dict(larg=1792, corpo=(296, 1497), base=1903, escala=.225, vitrines=[(376, 1590, 840, 1830), (945, 1590, 1137, 1888), (1158, 1590, 1416, 1830)]),
    "beco": dict(larg=1531, corpo=(330, 1531), base=2172, escala=.16),
    "bar": dict(larg=1848, corpo=(376, 1472), base=1872, escala=.225),
    "cambio": dict(larg=2072, corpo=(284, 1789), base=1593, escala=.21),
    "clinica": dict(larg=2520, corpo=(160, 2361), base=1317, escala=.24, vitrines=[(246, 448, 2274, 580), (246, 736, 2274, 868), (246, 1024, 1456, 1306), (1678, 1024, 2274, 1278)]),
    # residenciais; "noite" escurece paredes que vieram com cor de dia e
    # "quente" (vermelho mínimo, vermelho - azul) separa janela acesa de parede clara
    "tijolo": dict(larg=1608, corpo=(57, 1551), base=2035, escala=.2, quente=(150, 48)),
    "cortico": dict(larg=1608, corpo=(80, 1528), base=2030, escala=.2),
    "popular": dict(larg=1932, corpo=(95, 1838), base=1700, escala=.27, noite=(.6, .62, .74), quente=(222, 88)),
    "sobrados": dict(larg=2576, corpo=(289, 2287), base=1304, escala=.255, noite=(.58, .6, .72), quente=(222, 88)),
    "condominio": dict(larg=1932, corpo=(95, 1838), base=1667, escala=.285, noite=(.52, .56, .7), quente=(205, 55)),
}


def finalizar(q: np.ndarray, cores=112) -> Image.Image:
    """Realça de leve e limita a paleta."""
    img = Image.fromarray(q.astype(np.uint8)).filter(ImageFilter.UnsharpMask(1, 70, 0))
    return img.quantize(cores, method=Image.MAXCOVERAGE, kmeans=12, dither=Image.NONE).convert("RGB")


def achar_fundo(rgb: np.ndarray) -> np.ndarray:
    """Máscara do magenta, com 2 px a mais, onde o JPEG o mistura com o contorno."""
    r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
    fundo = (np.minimum(r, b) - g > 60) & (np.abs(r - b) < 90)
    return np.asarray(Image.fromarray((fundo * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))) > 0


def preparar(nome: str, origem: Path, d: dict) -> None:
    im = ImageOps.exif_transpose(Image.open(origem)).convert("RGB")
    k = im.width / d["larg"]
    rgb = np.asarray(im).astype(np.float32)
    fundo = achar_fundo(rgb).copy()
    x0, x1 = (int(v * k) for v in d["corpo"])
    base = int(d["base"] * k)
    # o traço de chão que passa dos lados do prédio
    fundo[base - int(9 * k):, :max(0, x0 - int(12 * k))] = True
    fundo[base - int(9 * k):, x1 + int(12 * k):] = True

    if nome == "beco":
        e, dr = x0, x1
    else:
        colunas = np.where((~fundo[:base]).any(0))[0]
        e, dr = colunas[0], colunas[-1] + 1
    linhas = np.where((~fundo[:base]).any(1))[0]
    esc = d["escala"] / k
    topo = max(linhas[0], int(base - ALTURA_MAX / esc))
    tam = (round((dr - e) * esc), min(ALTURA_MAX, round((base - topo) * esc)))

    a = (~fundo).astype(np.float32)[topo:base, e:dr]
    c = rgb[topo:base, e:dr] * a[..., None]
    red = lambda m: np.asarray(Image.fromarray(m).resize(tam, Image.BOX))
    af = red(a)
    cor = np.stack([red(c[..., i]) for i in range(3)], -1) / np.maximum(af, .01)[..., None]
    alfa = af > .5
    q = np.clip(cor, 0, 255).astype(int)  # cor antes de realçar, usada para achar as luzes
    img = finalizar(q)
    p = np.asarray(img).astype(int)
    Image.fromarray(np.dstack([p, alfa * 255]).astype(np.uint8)).save(SAIDA / f"{nome}.png", optimize=True)

    minimo = 95 if nome == "beco" else 150
    quente = (q[..., 0] > minimo) & (q[..., 1] > minimo * .66) & (q[..., 0] - q[..., 2] > minimo * .32)
    if "quente" in d:
        quente = (q[..., 0] > d["quente"][0]) & (q[..., 0] - q[..., 2] > d["quente"][1]) & (q[..., 1] > q[..., 0] * .67)
    if nome in ("clinica",):
        quente[:] = False
    luz = quente
    lum = q @ np.array([.3, .59, .11])
    for vx0, vy0, vx1, vy1 in d.get("vitrines", []):
        m = np.zeros_like(alfa)
        conv = lambda v, o: max(0, round((v * k - o) * esc))
        m[conv(vy0, topo):conv(vy1, topo), conv(vx0, e):conv(vx1, e)] = True
        luz = luz | (m & (lum > (150 if nome == "clinica" else 70)))
    luz &= alfa
    # tira riscos soltos: fica só quem tem pelo menos 5 dos 9 vizinhos acesos
    v = np.pad(luz.astype(int), 1)
    soma = sum(v[1 + i:v.shape[0] - 1 + i, 1 + j:v.shape[1] - 1 + j] for i in (-1, 0, 1) for j in (-1, 0, 1))
    luz &= soma >= 5
    if "noite" in d:
        escura = np.where(luz[..., None], p, p * np.array(d["noite"]))
        Image.fromarray(np.dstack([escura, alfa * 255]).astype(np.uint8)).save(SAIDA / f"{nome}.png", optimize=True)
    Image.fromarray(np.dstack([p, luz * 235]).astype(np.uint8)).save(SAIDA / f"{nome}_luz.png", optimize=True)
    print(f'"{nome}": largura {round((x1 - x0) * esc)}, sobra {round((x0 - e) * esc)}, imagem {tam}')


def vazador(origem: Path) -> None:
    """A moto do vazador, na escala da do detetive (capacete de 17 px)."""
    im = ImageOps.exif_transpose(Image.open(origem)).convert("RGB")
    rgb = np.asarray(im).astype(np.float32)
    a = (~achar_fundo(rgb)).astype(np.float32)
    ys, xs = np.where(a > 0)
    a = a[ys.min():ys.max() + 1, xs.min():xs.max() + 1]
    c = rgb[ys.min():ys.max() + 1, xs.min():xs.max() + 1] * a[..., None]
    tam = (99, round(99 * a.shape[0] / a.shape[1]))
    red = lambda m: np.asarray(Image.fromarray(m).resize(tam, Image.BOX))
    af = red(a)
    q = np.stack([red(c[..., i]) for i in range(3)], -1) / np.maximum(af, .01)[..., None]
    q = np.clip(q * 1.35 + 6, 0, 255)  # clareia: ela é preta e roda no asfalto escuro
    Image.fromarray(np.dstack([np.asarray(finalizar(q, 48)), (af > .42) * 255]).astype(np.uint8)).save(SAIDA / "moto_vazador.png", optimize=True)
    print("moto_vazador", tam)


if __name__ == "__main__":
    SAIDA.mkdir(parents=True, exist_ok=True)
    pasta = Path(sys.argv[1])
    for nome, d in PREDIOS.items():
        achados = [p for p in pasta.glob(nome + ".*")]
        if achados:
            preparar(nome, achados[0], d)
    for p in pasta.glob("vazador.*"):
        vazador(p)
