"""Modela o sedã prata do Rodgers (desenho próprio, sem marca, placa inventada).

    python3 tools/modelar_carro.py      # precisa de: pip install bpy numpy pillow

Gera assets/carro/seda_prata.glb, seda_cor.png (cor) e seda_materia.png
(R = quanto reflete, G = quanto brilha sozinho). Frente em -Z, chão em y = 0.
"""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

SAIDA = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "carro")
EIXOS, ARCO, RODA, MEIO_RODA = (-1.42, 1.33), 0.372, 0.338, 0.80


# ---------------------------------------------------------------- superfície

def curva(tab):
    """Hermite monotônica (não passa do ponto entre dois valores)."""
    x, y = np.array(tab, float).T
    h, d = np.diff(x), np.diff(y) / np.diff(x)
    m = np.zeros_like(y)
    m[0], m[-1] = d[0], d[-1]
    for i in range(1, len(x) - 1):
        if d[i - 1] * d[i] > 0:
            a, b = 2 * h[i] + h[i - 1], h[i] + 2 * h[i - 1]
            m[i] = (a + b) / (a / d[i - 1] + b / d[i])

    def f(q):
        q = np.clip(q, x[0], x[-1])
        i = np.clip(np.searchsorted(x, q) - 1, 0, len(h) - 1)
        t = (q - x[i]) / h[i]
        return (y[i] * (1 + 2 * t) * (1 - t) ** 2 + y[i + 1] * t * t * (3 - 2 * t)
                + h[i] * (m[i] * t * (1 - t) ** 2 - m[i + 1] * t * t * (1 - t)))
    return f


topo = curva([(-2.41, .60), (-2.40, .70), (-2.365, .78), (-2.28, .835), (-2.08, .885), (-1.7, .932), (-1.3, .965), (-1.0, .99), (-.9, 1.02), (-.55, 1.205), (-.2, 1.365), (.1, 1.43), (.45, 1.45), (.85, 1.425), (1.2, 1.335), (1.55, 1.19), (1.80, 1.085), (1.95, 1.062), (2.15, 1.055), (2.27, 1.04), (2.33, .97), (2.38, .83), (2.41, .66)])
baixo = curva([(-2.41, .50), (-2.40, .38), (-2.36, .27), (-2.2, .205), (-1.8, .18), (1.7, .18), (2.1, .215), (2.33, .27), (2.39, .40), (2.41, .56)])
cintura = curva([(-2.41, .56), (-2.40, .65), (-2.365, .725), (-2.28, .775), (-2.08, .835), (-1.7, .885), (-1.3, .912), (-.9, .93), (0, .955), (.8, .985), (1.5, 1.01), (1.95, 1.012), (2.2, .995), (2.29, .955), (2.36, .82), (2.41, .64)])
l_topo = curva([(-2.41, .60), (-2.3, .64), (-1.7, .70), (-1.0, .735), (-.6, .69), (-.15, .605), (.4, .585), (.9, .60), (1.3, .63), (1.75, .675), (2.2, .69), (2.41, .66)])
l_cintura = curva([(-2.41, .70), (-2.38, .735), (-2.25, .795), (-1.9, .848), (-1.2, .872), (0, .872), (1.0, .872), (1.7, .85), (2.1, .81), (2.3, .765), (2.41, .72)])
l_meio = curva([(-2.41, .72), (-2.38, .775), (-2.25, .848), (-1.95, .896), (-1.42, .918), (-.7, .905), (.4, .905), (1.33, .925), (1.95, .895), (2.25, .845), (2.38, .785), (2.41, .74)])
abaulado = curva([(-2.41, .0), (-2.2, .03), (-1.0, .04), (-.5, .055), (.4, .05), (1.2, .05), (1.8, .03), (2.41, .0)])
arco_frente = lambda z: .20 * np.clip((-1.75 - z) / .66, 0, 1) ** 1.6   # para-choque curvo visto de cima
arco_atras = lambda z: .15 * np.clip((z - 1.85) / .56, 0, 1) ** 1.6


def secao(z):
    """Meia seção, de cima (x=0) até embaixo (x=0): pontos de controle."""
    t, b, c = float(topo(z)), float(baixo(z)), float(cintura(z))
    e = t - float(abaulado(z))
    c = min(c, e - .004)
    lt, lc, lm = float(l_topo(z)), float(l_cintura(z)), float(l_meio(z))
    lt = min(lt, lc - .03)
    m = b + (c - b) * .60
    alto = np.clip((e - c) / .12, 0, 1)      # 1 onde há cabine, 0 no capô
    base = lc - .035 - .01 * alto
    k = np.clip((c - b) / .60, 0, 1)         # perto das pontas a seção é baixa: encolhe os vincos
    f = np.clip((2.25 - abs(z)) / .45, 0, 1)
    return [(0, t), (lt * .5, t - (t - e) * .22), (lt * .86, t - (t - e) * .72), (lt, e - .002), (lt + (base - lt) * .10, e - (e - c) * .16),
            (lt + (base - lt) * .56 + .012 * alto, e - (e - c) * .60), (base, c + .010 * alto), (lc, c - .006), (lm - .012, c - .085 * k), (lm - .004 * k, c - .118 * k), (lm - .022 * f, c - .185 * k),
            (lm - .010 * f, m - .02 * k), (lm - .024 * f, b + (m - b) * .50), (lm - .006 - .012 * (1 - f), b + (m - b) * .30), (lm - .045, b + (m - b) * .06), (lm - .12, b), (lm * .5, b), (0, b)]


POR = 4  # subdivisões entre pontos de controle

def anel(z):
    p = np.array(secao(z))
    n = len(p)
    q = np.vstack([2 * p[0] - p[1], p, 2 * p[-1] - p[-2]])
    out = []
    for i in range(n - 1):
        a, b, c, d = q[i], q[i + 1], q[i + 2], q[i + 3]
        for k in range(POR):
            t = k / POR
            # Catmull-Rom com tensão: as quinas do carro ficam firmes
            m1, m2 = (c - a) * .36, (d - b) * .36
            out.append(b * (1 + 2 * t) * (1 - t) ** 2 + m1 * t * (1 - t) ** 2 + c * t * t * (3 - 2 * t) - m2 * t * t * (1 - t))
    out.append(p[-1])
    r = np.array(out)
    x, y = r[:, 0], r[:, 1]
    zz = z + arco_frente(z) * (x / .9) ** 2 * 1.0 - arco_atras(z) * (x / .9) ** 2
    return np.stack([x, y, zz], 1)


ESTACOES = np.unique(np.concatenate([[-2.41, -2.407, -2.40, -2.388, -2.37, -2.345, -2.31, -2.265, -2.2, -2.12, -2.0], np.linspace(-1.9, 1.9, 48), [2.0, 2.09, 2.17, 2.23, 2.275, 2.305, 2.33, 2.355, 2.375, 2.392, 2.403, 2.41]]))
GRADE = np.array([anel(z) for z in ESTACOES])          # [estação, anel, xyz]
NI, NJ = GRADE.shape[:2]
passo = np.linalg.norm(np.diff(GRADE, axis=0), axis=2).max(1)
U = np.concatenate([[0], np.cumsum(passo)]); U /= U[-1]
passo = np.linalg.norm(np.diff(GRADE, axis=1), axis=2)[20:-20].mean(0) + .004
V = np.concatenate([[0], np.cumsum(passo)]); V /= V[-1]


# ---------------------------------------------------------------- pintura

LARG, ALT = 1536, 640         # pedaço da lataria no atlas
ATLAS = (1536, 768)
suave = lambda a, b, x: np.clip((x - a) / (b - a + 1e-9), 0, 1) ** 2 * (3 - 2 * np.clip((x - a) / (b - a + 1e-9), 0, 1))

def pintar():
    k = 2
    u, v = (np.arange(LARG * k) + .5) / (LARG * k), (np.arange(ALT * k) + .5) / (ALT * k)
    i, j = np.interp((u - .5 / LARG) * LARG / (LARG - 2), U, np.arange(NI)), np.interp((v - 1.5 / ALT) * ALT / (ALT - 3), V, np.arange(NJ))
    i0, j0 = np.clip(i.astype(int), 0, NI - 2), np.clip(j.astype(int), 0, NJ - 2)
    fi, fj = (i - i0)[None, :, None], (j - j0)[:, None, None]
    I, J = np.meshgrid(i0, j0)
    P = (GRADE[I, J] * (1 - fi) + GRADE[I + 1, J] * fi) * (1 - fj) + (GRADE[I, J + 1] * (1 - fi) + GRADE[I + 1, J + 1] * fi) * fj
    x, y, z = P[..., 0], P[..., 1], P[..., 2]
    zs = np.interp(i, np.arange(NI), ESTACOES)[None, :] + 0 * x       # z da estação, sem a curva do para-choque
    seg = (j / POR)[:, None] + 0 * x                                   # 0..3 topo, 3..6 lado da cabine, 6+ porta
    cor = np.empty(x.shape + (3,)); cor[:] = (.60, .625, .66)
    ref, luz = np.full(x.shape, .62), np.zeros(x.shape)
    px = .0045

    def por(m, c, r=None, l=None):
        nonlocal cor, ref, luz
        m = np.clip(m, 0, 1)
        cor = cor * (1 - m[..., None]) + np.array(c) * m[..., None] if not callable(c) else cor * (1 - m[..., None]) + c() * m[..., None]
        if r is not None: ref = ref * (1 - m) + r * m
        if l is not None: luz = luz * (1 - m) + l * m

    dentro = lambda *ds: suave(-px * .5, px * .5, np.minimum.reduce(ds))   # ds: distância (positivo = dentro)
    linha = lambda d, l=.0045: 1 - suave(l * .6, l * 1.4, np.abs(d))
    vinco = lambda m, f=.85: por(m * f, (.07, .075, .09), .1)
    topo_, lado_, porta = seg < 3.12, (seg >= 3.0) & (seg < 6.0), seg >= 6.0
    e_y, e_x = topo(zs) - abaulado(zs), np.minimum(l_topo(zs), l_cintura(zs) - .03)

    # leve sombra embaixo e poeira da chuva
    por(suave(.42, .20, y) * .35, (.32, .335, .36))
    # saia, para-choque e recortes escuros
    por(dentro(.255 - y, zs + 2.05, 1.95 - zs) * porta, (.10, .105, .12), .15)
    vinco(linha(y - .262) * (np.abs(zs) < 1.95))
    # portas
    baixo_porta = .315
    f_porta = (y > baixo_porta) & (seg > 5.9)
    vinco(linha(zs + .80 - .05 * suave(.55, .30, y)) * f_porta)
    vinco(linha(zs - .235) * f_porta)
    curva_tras = 1.20 - .27 * suave(.74, .36, y)
    vinco(linha(zs - curva_tras) * f_porta)
    vinco(linha(y - baixo_porta) * ((zs > -.75) & (zs < .95) & porta))
    # capô, para-choques e porta-malas
    vinco(linha(x - (e_x - .012)) * ((zs < -1.0) & (zs > -2.27) & (seg < 4.5)))
    vinco(linha(zs + 2.275, .005) * ((x < e_x - .01) & (seg < 3.2)))
    vinco(linha(zs + 2.02) * ((y < .70) & (y > .26) & (seg > 7)) * .8)
    vinco(linha(zs - 2.06) * ((y < .78) & (y > .26) & (seg > 7)) * .8)
    vinco(linha(x - (e_x - .02)) * ((zs > 1.84) & (y > .74)))
    vinco(linha(y - .735) * ((zs > 2.2) & (x < .66)))
    # vidros
    gl = (.035, .05, .07)
    lat = [y - (cintura(zs) + .028), (e_y - .040) - y, zs + 1.02 - (y - .93) * -.1, (1.46 - (y - 1.0) * 1.12) - zs]
    area = np.minimum.reduce(lat)
    por(dentro(area + .020) * lado_, (.80, .82, .86), .85)          # moldura cromada
    por(dentro(area + .006) * lado_, (.02, .02, .025), .25)
    por(dentro(area - .004) * lado_, gl, .95)
    por(dentro(area - .004, .052 - np.abs(zs - .235)) * lado_, (.018, .018, .022), .55)
    por(linha(zs - (1.12 - (y - 1.0) * .25), .007) * dentro(area) * lado_, (.018, .018, .022), .3)
    por(dentro(area - .004, .035 - np.abs(zs + .80 - 0)) * lado_, (.02, .02, .025), .4)
    pb = np.minimum.reduce([zs + .945, -.175 - zs, (e_x - .030) - x])
    por(dentro(pb + .012) * topo_, (.02, .02, .025), .25); por(dentro(pb - .012) * topo_, gl, .95)
    vt = np.minimum.reduce([zs - 1.06, 1.79 - zs, (e_x - .035) - x])
    por(dentro(vt + .012) * topo_, (.02, .02, .025), .25); por(dentro(vt - .012) * topo_, gl, .95)
    for q in np.linspace(1.16, 1.70, 9):                              # fios do desembaçador
        por(linha(zs - q, .0022) * (x < .52) * topo_ * .5, (.16, .10, .07))
    ts = np.minimum.reduce([zs - .0, .62 - zs, .43 - x])
    por(dentro(ts + .008) * topo_, (.02, .02, .025), .2); por(dentro(ts) * topo_, (.03, .035, .045), .9)
    vinco(linha(x - (e_x - .03), .006) * ((zs > -.12) & (zs < 1.02) & (seg < 4)))
    # limpadores
    for a, b in ((.02, .50), (.36, .66)):
        por(linha(zs + .955 - (x - a) * .10, .008) * ((x > a) & (x < b) & topo_), (.015, .015, .02), .1)

    # ---- frente (desenho próprio: colmeia escura larga e uma lâmina cromada em cima)
    fr = z < -1.75
    gr = np.minimum.reduce([y - (.515 + .05 * (x / .55) ** 2), .735 - y - .02 * (x / .5) ** 2, .52 - x + (y - .62) * .30])
    por(dentro(gr + .016) * fr, (.82, .84, .88), .9)
    por(dentro(gr) * fr, (.018, .019, .024), .15)
    malha = np.maximum(linha((x * 1.0 + y * 1.7) % .034 - .017, .0032), linha((x * 1.0 - y * 1.7) % .034 - .017, .0032))
    por(malha * dentro(gr - .004) * fr * .75, (.22, .23, .26), .5)
    por(dentro(gr, .010 - np.abs(y - .690)) * fr, (.82, .84, .88), .9)
    tomada = np.minimum.reduce([y - .285, .385 - y, .56 - x + (y - .33) * .8])
    por(dentro(tomada) * fr, (.02, .021, .026), .12)
    por(linha((y - .285) % .034 - .017, .004) * dentro(tomada - .006) * fr * .6, (.15, .155, .17), .3)
    nicho = np.minimum.reduce([x - .60 + (y - .34) * .5, .775 - x, y - .275, .415 - y - (x - .6) * .12])
    por(dentro(nicho) * fr, (.025, .026, .03), .15)
    neb = .040 - np.hypot(x - .665, y - .335)
    por(dentro(neb + .008) * fr, (.6, .62, .66), .8); por(dentro(neb) * fr, (.40, .43, .48), .9, .10)
    # farol: estreito perto da grade e subindo pelo para-lama
    vai = np.clip((x - .50) / .34, 0, 1.0) * .55 + np.clip((zs + 2.36) / .40, 0, 1) * .45
    farol = np.minimum.reduce([x - .555 - (y - .70) * .4, y - (.640 + .105 * vai), (.742 + .100 * vai) - y, -1.915 - zs])
    por(dentro(farol + .007) * fr, (.04, .04, .05), .3)
    por(dentro(farol) * fr, (.30, .33, .38), .95, .04)
    fundo = np.sin(x * 160) * .5 + .5
    por(dentro(farol - .014) * fundo * fr * .35, (.62, .66, .72))
    for cx, raio in ((.650, .038), (.745, .034)):
        cy = .690 + .105 * (np.clip((cx - .50) / .34, 0, 1) * .55) + .018
        d = np.hypot(x - cx, (y - cy))
        por(dentro(raio + .007 - d, farol) * fr, (.75, .78, .84), .9); por(dentro(raio - d, farol) * fr, (.10, .12, .16), 1.0)
        por(dentro(raio * .38 - np.hypot(x - cx + .010, y - cy - .010), farol) * fr, (.85, .90, 1.0), .9, .30)
    por(dentro(farol - .006, .010 - np.abs(y - (.655 + .105 * vai))) * fr, (.92, .95, 1.0), .6, .16)   # filete de LED
    por(dentro(farol - .010, zs + 2.10) * fr, (.88, .44, .08), .8, .12)
    por(dentro(.014 - np.abs(y - .47), .055 - np.abs(zs + 2.115)) * porta, (.85, .32, .05), .6, .15)

    # ---- traseira
    tr = z > 1.75
    volta = np.clip((2.36 - zs) / .34, 0, 1)
    lant = np.minimum.reduce([x - .43 + (y - .85) * .35, y - (.775 + .055 * volta), (.925 + .020 * volta) - y, zs - 2.03 - (.93 - y) * .35])
    por(dentro(lant + .008) * tr, (.05, .01, .015), .3)
    por(dentro(lant) * tr, (.42, .012, .022), .85, .30)
    por(dentro(lant - .018, .020 - np.abs(y - (.905 + .015 * volta - .0))) * tr, (1.0, .10, .08), .6, .55)
    por(dentro(lant - .018, .009 - np.abs(y - (.806 + .05 * volta))) * tr, (1.0, .10, .08), .6, .45)
    por(dentro(lant - .010, .055 - np.abs(x - .525), .021 - np.abs(y - .850)) * tr, (.78, .80, .84), .9, .15)
    por(linha((x * 1.0) % .022 - .011, .0018) * dentro(lant - .008) * tr * .35, (.16, .0, .01))
    por(dentro(.40 - x, .017 - np.abs(y - .895)) * tr, (.84, .86, .90), .95)
    nich = np.minimum.reduce([.30 - x, y - .672, .868 - y])
    por(dentro(nich) * tr, (.33, .345, .37), .35)
    por(linha(nich, .004) * tr * .7, (.10, .105, .12), .1)
    saia = np.minimum.reduce([.62 - x, .375 - y + .02 * (x / .6) ** 2])
    por(dentro(saia) * tr, (.03, .031, .036), .15)
    por(dentro(.012 - np.abs(y - .435), .10 - np.abs(x - .64)) * tr, (.65, .03, .04), .6, .25)
    # tampa do tanque
    por(linha(np.hypot(zs - 1.62, (y - .80)) - .075, .0035) * porta * .6, (.12, .125, .14), .1)

    def reduz(a):
        a = a.reshape(ALT, k, LARG, k, -1).mean((1, 3))
        return a
    return reduz(cor), reduz(ref[..., None])[..., 0], reduz(luz[..., None])[..., 0]


AMOSTRAS = {  # peças soltas: cor, reflexo, brilho
    "lata": ((.60, .625, .66), .62, 0), "cromo": ((.80, .82, .86), .9, 0), "pneu": ((.045, .045, .052), .04, 0), "aro": ((.15, .155, .18), .75, 0),
    "aro_claro": ((.17, .175, .20), .7, 0), "disco": ((.30, .31, .33), .5, 0), "fosco": ((.022, .022, .028), .06, 0), "vidro": ((.10, .13, .18), 1.0, 0), "arco": ((.012, .012, .016), 0, 0), "pisca": ((.9, .45, .08), .6, .15)}
CAIXA = {n: (8 + i * 40, ALT + 12) for i, n in enumerate(AMOSTRAS)}
PLACA = (520, ALT + 8, 330, 108)

def atlas():
    cor, ref, luz = pintar()
    A = np.zeros((ATLAS[1], ATLAS[0], 3)); M = np.zeros((ATLAS[1], ATLAS[0], 3))
    A[:ALT, :LARG], M[:ALT, :LARG, 0], M[:ALT, :LARG, 1] = cor, ref, luz
    for n, (c, r, l) in AMOSTRAS.items():
        x, y = CAIXA[n]
        A[y - 4:y + 36, x - 4:x + 36], M[y - 4:y + 36, x - 4:x + 36, 0], M[y - 4:y + 36, x - 4:x + 36, 1] = c, r, l
    x, y, w, h = PLACA
    p = Image.new("RGB", (w * 2, h * 2), (226, 228, 226)); d = ImageDraw.Draw(p)
    d.rectangle((0, 0, w * 2, 46), fill=(24, 60, 150))
    f = [q for q in ("/usr/share/fonts/truetype/dejavu/DejaVuSansCondensed-Bold.ttf", "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf") if os.path.exists(q)]
    g, m = (ImageFont.truetype(f[0], 150), ImageFont.truetype(f[0], 34)) if f else (ImageFont.load_default(150), ImageFont.load_default(34))
    d.text((w, 22), "NOVA AURORA", font=m, fill=(255, 255, 255), anchor="mm"); d.text((w, 134), "LGPD-18", font=g, fill=(18, 18, 24), anchor="mm")
    d.rounded_rectangle((2, 2, w * 2 - 3, h * 2 - 3), 16, outline=(30, 30, 36), width=7)
    A[y:y + h, x:x + w] = np.asarray(p.resize((w, h), Image.LANCZOS)) / 255; M[y:y + h, x:x + w, 0] = .12; M[y:y + h, x:x + w, 1] = .10
    os.makedirs(SAIDA, exist_ok=True)
    Image.fromarray((A.clip(0, 1) * 255).round().astype("uint8")).save(f"{SAIDA}/seda_cor.png", optimize=True)
    Image.fromarray((M.clip(0, 1) * 255).round().astype("uint8")).resize((ATLAS[0] // 2, ATLAS[1] // 2), Image.BOX).save(f"{SAIDA}/seda_materia.png", optimize=True)


# ---------------------------------------------------------------- malha

def lataria(leve, bmesh, B, uvb, ESC, VV):
    """A casca do carro, dos dois lados, já com a aba dos para-lamas."""
    an = list(range(0, NJ, 2 if leve else 1))
    es = [i for i in range(NI) if not leve or i in (0, NI - 1) or (i % 2 == 0 if 9 < i < NI - 10 else i % 3 != 1)]
    bm = bmesh.new(); uv = bm.loops.layers.uv.new("UVMap")
    vs = {}
    def vert(i, j, l):
        l = 1 if j in (0, NJ - 1) else l
        if (i, j, l) not in vs:
            p = GRADE[i, j]; vs[i, j, l] = bm.verts.new(B((p[0] * l, p[1], p[2])))
        return vs[i, j, l]
    for l in (1, -1):
        for i, i2 in zip(es, es[1:]):
            for j, j2 in zip(an, an[1:]):
                c = [(i, j), (i2, j), (i2, j2), (i, j2)]
                if l < 0: c = c[::-1]
                f = bm.faces.new([vert(a, b, l) for a, b in c]); f.smooth = True
                for lp, (a, b) in zip(f.loops, c): lp[uv].uv = uvb(.5 / LARG + U[a] * ESC, VV[b])
    for i in (0, NI - 1):       # fecha as pontas
        for n in range((len(an) - 1) // 2):
            a, a2, b2, b = an[n], an[n + 1], an[-2 - n], an[-1 - n]
            for l in (1, -1):
                q = [(i, a), (i, a2), (i, b2), (i, b)]
                pts = [vert(*k, l) for k in q]
                if len(set(pts)) < 3: continue
                pts = list(dict.fromkeys(pts))
                try: f = bm.faces.new(pts)
                except ValueError: continue
                f.smooth = True
                for lp in f.loops:
                    k = next(k for k in q if vert(*k, l) is lp.vert); lp[uv].uv = uvb(.5 / LARG + U[k[0]] * ESC, VV[k[1]])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    bm.normal_update()
    # aba do para-lama
    for v in bm.verts:
        for e in EIXOS:
            d = math.hypot(v.co.y + e, v.co.z - RODA)
            if abs(v.co.x) > .6 and v.co.z < .86:
                v.co.x += math.copysign(.026 * math.exp(-((d - ARCO - .015) / .075) ** 2), v.co.x)
    bm.normal_update()
    return bm


def modelar(leve=False, capo=False):
    """leve: menos faces, para o Modo leve; as normais continuam as da malha cheia."""
    import bpy, bmesh
    from mathutils import Matrix, Vector
    from mathutils.bvhtree import BVHTree
    from mathutils.geometry import barycentric_transform
    bpy.ops.wm.read_factory_settings(use_empty=True)
    B = lambda p: Vector((p[0], -p[2], p[1]))          # Godot -> Blender
    uvb = lambda u, v: (u * LARG / ATLAS[0], 1 - v * ALT / ATLAS[1])
    ESC = (LARG - 2) / LARG
    VV = 1.5 / ALT + V * (ALT - 3) / ALT

    # lataria inteira, dos dois lados
    lisas = {}
    for passo_leve in ((False, True) if leve else (False,)):
        lisas[passo_leve] = lataria(passo_leve, bmesh, B, uvb, ESC, VV)
    liso = lisas[False].copy(); bmesh.ops.triangulate(liso, faces=liso.faces); liso.normal_update(); liso.faces.ensure_lookup_table(); liso.verts.ensure_lookup_table()
    arvore = BVHTree.FromBMesh(liso)
    corpo = bpy.data.meshes.new("corpo"); lisas[leve].to_mesh(corpo)
    ob = bpy.data.objects.new("seda", corpo); bpy.context.collection.objects.link(ob)
    bpy.context.view_layer.objects.active = ob
    for e in EIXOS:
        for l in (1, -1):
            bpy.ops.mesh.primitive_cylinder_add(vertices=20 if leve else 40, radius=ARCO, depth=.62, location=(l * .88, -e, RODA), rotation=(0, math.pi / 2, 0))
            c = bpy.context.object
            m = ob.modifiers.new("arco", "BOOLEAN"); m.operation, m.object, m.solver = "DIFFERENCE", c, "EXACT"
            bpy.context.view_layer.objects.active = ob
            bpy.ops.object.modifier_apply(modifier=m.name)
            bpy.data.objects.remove(c)
    me = ob.data
    normais = {}
    bm = bmesh.new(); bm.from_mesh(me); uv = bm.loops.layers.uv.active
    bmesh.ops.triangulate(bm, faces=bm.faces)
    marca = {}
    def amostra(n, a=.5, b=.5):
        x, y = CAIXA[n]
        return ((x + 6 + a * 20) / ATLAS[0], 1 - (y + 6 + b * 20) / ATLAS[1])
    bm.faces.ensure_lookup_table(); bm.normal_update()
    lisos, partes = [], []
    for f in bm.faces:
        c = f.calc_center_median()
        d = min(math.hypot(c.y + e, c.z - RODA) for e in EIXOS)
        if abs(c.x) > .55 and d < ARCO + .002 and arvore.find_nearest(c)[3] > .0025 or (abs(abs(c.x) - .57) < .004 and d < ARCO + .002):
            for lp in f.loops: lp[uv].uv = amostra("arco")
            partes.append([(lp.vert.co.copy(), f.normal.copy(), lp[uv].uv.copy()) for lp in f.loops])
        else:
            tri = []
            for lp in f.loops:
                p, nn, idx, _ = arvore.find_nearest(lp.vert.co)
                t = liso.faces[idx]; a, b, c3 = (v.co for v in t.verts)
                w = barycentric_transform(p, a, b, c3, *(v.normal for v in t.verts)).normalized()
                if w.dot(f.normal) < -.2: w = f.normal.copy()
                tri.append((lp.vert.co.copy(), w, lp[uv].uv.copy()))
            lisos.append(tri)

    # peças soltas, já em coordenadas do jogo
    def poli(pts, nome, ns=None, uvs=None):
        q = [B(p) for p in pts]
        n = (q[1] - q[0]).cross(q[2] - q[0])
        if n.length < 1e-9 and len(q) > 3: n = (q[2] - q[0]).cross(q[3] - q[0])
        n = n.normalized() if n.length else Vector((0, 0, 1))
        nn = [B(k).normalized() for k in ns] if ns else [n] * len(q)
        t = uvs or [amostra(nome)] * len(q)
        for k in range(1, len(q) - 1):
            partes.append([(q[i], nn[i], Vector(t[i])) for i in (0, k, k + 1)])

    def torno(perfil, centro, lado, nome, n=28, nomes=None):
        """perfil: [(raio, x para fora)], do lado de fora para dentro."""
        cx, cy, cz = centro
        n = n * 4 // 7 if leve else n
        for s in range(len(perfil) - 1):
            (r0, a0), (r1, a1) = perfil[s], perfil[s + 1]
            nr, na = (a0 - a1), (r1 - r0)
            m = math.hypot(nr, na) or 1
            nr, na = nr / m, na / m
            for k in range(n):
                g0, g1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
                P = lambda r, a, g: (cx + lado * a, cy + math.sin(g) * r, cz + math.cos(g) * r)
                Nn = lambda g: (lado * na, math.sin(g) * nr, math.cos(g) * nr)
                q, w = [P(r0, a0, g0), P(r1, a1, g0), P(r1, a1, g1), P(r0, a0, g1)], [Nn(g0), Nn(g0), Nn(g1), Nn(g1)]
                if lado < 0: q, w = q[::-1], w[::-1]
                poli(q, (nomes or {}).get(s, nome), w)

    def bloco(c, t, nome, chanfro=.3, gira=None):
        """Caixa de quinas arredondadas (esfera achatada em potência)."""
        nu, nv = (8, 4) if leve else (12, 7)
        def pt(a, b):
            f = lambda q: math.copysign(abs(q) ** chanfro, q)
            d = (f(math.cos(b)) * f(math.cos(a)), f(math.sin(b)), f(math.cos(b)) * f(math.sin(a)))
            nn = (math.cos(b) * math.cos(a) / t[0], math.sin(b) / t[1], math.cos(b) * math.sin(a) / t[2])
            p = [d[k] * t[k] / 2 for k in range(3)]
            if gira: p, nn = gira(p), gira(nn)
            return [p[k] + c[k] for k in range(3)], nn
        for i in range(nu):
            for j in range(nv):
                cc = [(i, j), (i, j + 1), (i + 1, j + 1), (i + 1, j)]
                r = [pt(2 * math.pi * a / nu, -math.pi / 2 + math.pi * b / nv) for a, b in cc]
                poli([k[0] for k in r], nome, [k[1] for k in r])

    for e in EIXOS:
        for l in (1, -1):
            c = (l * MEIO_RODA, RODA, e)
            R = RODA
            torno([(.245, .085), (.262, .100), (.300, .103), (R - .012, .090), (R, .062), (R, -.062), (R - .015, -.09)], c, l, "pneu")
            torno([(.232, .060), (.240, .088), (.250, .092)][::1], c, l, "aro_claro")
            torno([(.236, -.02), (.232, .075)], c, l, "aro")
            torno([(.0, .012), (.155, .012), (.16, .0)], c, l, "disco")
            torno([(.0, -.022), (.24, -.022)], c, l, "fosco", 16)
            torno([(.0, .082), (.030, .080), (.042, .066), (.046, .02)], c, l, "aro", 16)
            for k in range(10):                        # raios
                g = 2 * math.pi * (k + .5) / 10
                rad, tan = (math.sin(g), math.cos(g)), (math.cos(g), -math.sin(g))
                P = lambda r, s, a: (c[0] + l * a, c[1] + rad[0] * r + tan[0] * s, c[2] + rad[1] * r + tan[1] * s)
                a, b = [(.035, .0115, .072), (.150, .0095, .080), (.238, .0145, .076)], []
                for (r0, w0, h0), (r1, w1, h1) in zip(a, a[1:]):
                    faixas = [(P(r0, -w0, h0 - .035), P(r1, -w1, h1 - .035), P(r1, -w1 * .7, h1), P(r0, -w0 * .7, h0), "aro"),
                              (P(r0, -w0 * .7, h0), P(r1, -w1 * .7, h1), P(r1, w1 * .7, h1), P(r0, w0 * .7, h0), "aro_claro"),
                              (P(r0, w0 * .7, h0), P(r1, w1 * .7, h1), P(r1, w1, h1 - .035), P(r0, w0, h0 - .035), "aro")]
                    for q0, q1, q2, q3, nm in faixas:
                        q = [q0, q1, q2, q3]
                        poli(q if l > 0 else q[::-1], nm)
    for l in (1, -1):
        # espelho: haste, casco e vidro
        bloco((l * .885, .985, -.735), (.12, .035, .07), "fosco", .5)
        incl = lambda p, l=l: (p[0], p[1], p[2] + l * p[0] * .28)
        bloco((l * 1.005, 1.035, -.735), (.205, .135, .125), "lata", .62, incl)
        poli([(l * (1.005 + s * .085), 1.035 + t * .050, -.735 + .064 + s * .085 * .28) for s, t in ((-l, -1), (l, -1), (l, 1), (-l, 1))], "vidro", [(0, .05, 1)] * 4)
        for z, w in ((.10, .895), (1.03, .893)):     # maçanetas
            bloco((l * (w - .010), .815, z), (.030, .030, .175), "lata", .5)
            bloco((l * (w - .024), .812, z), (.020, .056, .125), "fosco", .7)
        # ponteira do escapamento
        n = 16
        for k in range(n):
            g0, g1 = 2 * math.pi * k / n, 2 * math.pi * (k + 1) / n
            C = lambda r, g, z: (l * .47 + math.cos(g) * r * 1.35, .275 + math.sin(g) * r, z)
            D = lambda g: (math.cos(g), math.sin(g), 0)
            poli([C(.040, g0, 2.20), C(.040, g1, 2.20), C(.040, g1, 2.392), C(.040, g0, 2.392)], "cromo", [D(g0), D(g1), D(g1), D(g0)])
            poli([C(.040, g0, 2.392), C(.040, g1, 2.392), C(.033, g1, 2.392), C(.033, g0, 2.392)], "cromo", [(0, 0, 1)] * 4)
            poli([C(.033, g0, 2.40), C(.033, g1, 2.40), (l * .47, .275, 2.38)], "arco")
    bloco((0, 1.462, .93), (.035, .060, .17), "lata", .8, lambda p: (p[0], p[1], p[2] + p[1] * .9))
    if capo:  # capô levantado, com o motor à mostra (o carro enguiçado da fase 2)
        DE, ATE = 8, 22                      # estações do recorte
        tampa, resto = [], []
        for t in lisos:
            us_ = [u.x * ATLAS[0] / LARG for _, _, u in t]; vs_u = [(1 - u.y) * ATLAS[1] / ALT for _, _, u in t]
            den = lambda q: .5 / LARG + U[q] * ESC
            (tampa if min(us_) > den(DE) - 1e-4 and max(us_) < den(ATE) + 1e-4 and max(vs_u) < VV[3 * POR] + 1e-4 else resto).append(t)
        lisos[:] = resto
        eixo = B((0, float(topo(-1.0)) - .01, ESTACOES[ATE]))
        gira = Matrix.Rotation(math.radians(56), 3, "X")
        escuro = Vector(amostra("fosco"))
        for t in tampa:
            q = [(eixo + gira @ (p - eixo), gira @ n, u) for p, n, u in t]
            lisos.append(q)
            partes.append([(p - n * .018, -n, escuro) for p, n, u in q][::-1])      # forro
        # cofre do motor
        for x0, z0, x1, z1 in ((-.64, -2.14, .64, -2.14), (.64, -2.14, .70, -1.02), (.70, -1.02, -.70, -1.02), (-.70, -1.02, -.64, -2.14)):
            poli([(x0, .30, z0), (x1, .30, z1), (x1, .83 if z1 < -2 else .93, z1), (x0, .83 if z0 < -2 else .93, z0)], "arco")
        poli([(-.68, .46, -2.14), (.68, .46, -2.14), (.68, .46, -1.02), (-.68, .46, -1.02)], "arco")
        bloco((-.04, .70, -1.56), (.62, .26, .50), "aro_claro", .45)
        bloco((-.04, .835, -1.56), (.52, .07, .40), "fosco", .5)
        bloco((-.04, .872, -1.56), (.30, .02, .07), "cromo", .6)
        bloco((.47, .73, -1.24), (.22, .22, .28), "fosco", .25)                       # bateria
        for z in (-1.32, -1.16): bloco((.47, .855, z), (.04, .04, .04), "pisca" if z < -1.2 else "cromo", .6)
        bloco((-.50, .76, -1.26), (.18, .20, .24), "disco", .6)                        # água
        bloco((-.50, .875, -1.26), (.07, .04, .07), "pisca", .8)
        bloco((.0, .70, -2.04), (1.05, .22, .07), "disco", .3)                         # radiador
        bloco((.44, .74, -1.78), (.26, .20, .34), "aro", .7)                           # filtro
        for pts in ([(-.42, .74, -2.0), (-.44, .84, -1.84), (-.34, .84, -1.66)], [(.30, .80, -1.78), (.18, .87, -1.70), (.12, .84, -1.58)], [(-.48, .80, -1.38), (-.40, .88, -1.50), (-.28, .84, -1.56)]):
            for a, b in zip(pts, pts[1:]):
                a, b = Vector(a), Vector(b); t = (b - a).normalized(); u1 = t.cross(Vector((0, 1, 0))).normalized(); u2 = t.cross(u1)
                for k in range(7):
                    g0, g1 = 2 * math.pi * k / 7, 2 * math.pi * (k + 1) / 7
                    d0, d1 = u1 * math.cos(g0) + u2 * math.sin(g0), u1 * math.cos(g1) + u2 * math.sin(g1)
                    poli([a + d0 * .03, a + d1 * .03, b + d1 * .03, b + d0 * .03], "aro", [d0, d1, d1, d0])
        a, b = Vector((.60, .86, -1.95)), Vector((.52, 1.50, -1.62))                  # vareta
        for d, e in ((Vector((.008, 0, 0)), Vector((0, 0, .008))), (Vector((0, 0, .008)), Vector((-.008, 0, 0))), (Vector((-.008, 0, 0)), Vector((0, 0, -.008))), (Vector((0, 0, -.008)), Vector((.008, 0, 0)))):
            poli([a + d, a + e, b + e, b + d], "cromo")
    # placas
    x, y, w, h = PLACA
    cantos = [(x / ATLAS[0], 1 - (y + h) / ATLAS[1]), ((x + w) / ATLAS[0], 1 - (y + h) / ATLAS[1]), ((x + w) / ATLAS[0], 1 - y / ATLAS[1]), (x / ATLAS[0], 1 - y / ATLAS[1])]
    for z, s, cy, inc in ((2.432, 1, .772, -.05), (-2.432, -1, .450, 0)):
        q = [(s * a * .20, cy + b * .065, z + s * 0 + b * inc) for a, b in ((-1, -1), (1, -1), (1, 1), (-1, 1))]
        poli(q, "", None, cantos)
        poli([(p[0] * 1.03, p[1] + (.003 if i > 1 else -.003), p[2] - s * .006) for i, p in enumerate(q)], "fosco")

    # malha final com normais lisas
    todos = lisos + partes
    vs_, fs, ns, us = [], [], [], []
    idx = {}
    for t in todos:
        f = []
        for p, n, u in t:
            ch = (round(p.x, 5), round(p.y, 5), round(p.z, 5), round(n.x, 2), round(n.y, 2), round(n.z, 2), round(u[0], 4), round(u[1], 4))
            if ch not in idx:
                idx[ch] = len(vs_); vs_.append(p[:]); ns.append(n[:]); us.append(tuple(u))
            f.append(idx[ch])
        if len(set(f)) == 3: fs.append(f)
    fm = bpy.data.meshes.new("seda_prata"); fm.from_pydata(vs_, [], fs); fm.update()
    camada = fm.uv_layers.new(name="UVMap")
    for lp in fm.loops: camada.data[lp.index].uv = us[lp.vertex_index]
    fm.shade_smooth(); fm.normals_split_custom_set_from_vertices(ns)
    bpy.data.objects.remove(ob)
    fim = bpy.data.objects.new("seda_prata", fm); bpy.context.collection.objects.link(fim)
    print("leve" if leve else "cheia", "triângulos:", len(fs), "vértices:", len(vs_))
    bpy.ops.export_scene.gltf(filepath=f"{SAIDA}/seda_{'capo' if capo else 'leve' if leve else 'prata'}.glb", export_format="GLB", export_normals=True, export_texcoords=True, export_materials="NONE", export_yup=True)


if __name__ == "__main__":
    atlas()
    modelar()
    modelar(True)
    modelar(True, True)
