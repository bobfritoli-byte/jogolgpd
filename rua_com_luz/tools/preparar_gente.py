"""Prepara as pessoas do Modo História a partir da Microsoft Rocketbox (licença MIT).

Uso: python3 tools/preparar_gente.py <pasta do clone microsoft/microsoft-rocketbox>
Precisa de: pip install bpy numpy pillow   (testado com bpy 5.2)

Para cada pessoa: junta as peças numa malha só, alivia os polígonos, reúne as
texturas num atlas de 1024 px e grava assets/gente/<nome>.glb e <nome>.png. As
animações ficam no primeiro homem e na primeira mulher; os outros reaproveitam,
porque o esqueleto é o mesmo.
"""
import glob, json, math, pathlib, sys
import bpy, numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter
from mathutils import Matrix, Vector, Quaternion

RB = pathlib.Path(sys.argv[1]) / "Assets"
SAIDA = pathlib.Path(__file__).resolve().parent.parent / "assets" / "gente"
SAIDA.mkdir(exist_ok=True)
SO = sys.argv[2:]
ROSTO = ["Eye", "Lip", "Tongue", "Mouth", "Masseter", "Caninus", "Cheek", "Eyebrow", "Nose", "MJaw"]


# ---------------------------------------------------------------- texturas

def hsv(a):
    r, g, b = a[..., 0], a[..., 1], a[..., 2]
    mx, mn = a[..., :3].max(-1), a[..., :3].min(-1)
    d = mx - mn + 1e-6
    h = np.where(mx == r, (g - b) / d % 6, np.where(mx == g, (b - r) / d + 2, (r - g) / d + 4)) * 60
    return h, d / (mx + 1e-6), mx


def tinta(a, mascara, cor, ganho=1.0, base=0.0):
    """Troca a cor onde a máscara manda, guardando as dobras do tecido."""
    v = a[..., :3].max(-1, keepdims=True)
    novo = np.clip((base + v * ganho) * np.array(cor), 0, 1)
    m = np.clip(mascara, 0, 1)[..., None]
    a[..., :3] = a[..., :3] * (1 - m) + novo * m
    return a


def grade(a):
    n = a.shape[0]
    y, x = np.mgrid[0:n, 0:a.shape[1]] / n
    return x, y


def macio(m, raio):
    im = Image.fromarray((np.clip(m, 0, 1) * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(raio))
    return np.asarray(im) / 255.0


def tex_detetive(p, a):
    h, s, v = hsv(a)
    if p == "body":
        x, y = grade(a)
        maos = (y > 0.835) & ((x < 0.225) | (x > 0.775))
        gravata = (y > 0.872) & (x > 0.355) & (x < 0.645) & (v < 0.68)
        azul = (h > 185) & (h < 235) & (s > 0.13) & (v > 0.3) & ~gravata
        calca = (v <= 0.36) & ~gravata & ~azul & ~maos
        casaco = ~(maos | gravata | azul | calca)
        tinta(a, macio(casaco, 0.6), (0.165, 0.265, 0.275), 1.05)
        tinta(a, macio(azul, 0.6), (0.20, 0.20, 0.24), 0.95)
        tinta(a, gravata.astype(float), (0.33, 0.08, 0.10), 0.35, 0.55)
        tinta(a, maos.astype(float), (0.16, 0.13, 0.13), 1.1)      # luvas
        tinta(a, calca.astype(float), (0.9, 0.92, 1.1), 1.35, 0.05)
        # vinco escuro na barra e na gola, para o casaco não ficar liso
        a[..., :3] *= (0.86 + 0.14 * macio(casaco & (v > 0.7), 5))[..., None]
    if p == "head":
        x, y = grade(a)
        fio = cabelo_branco(a)
        topo = macio((y < 0.112) | ((y < 0.2) & ((x < 0.34) | (x > 0.67))), 6)
        reps = int(np.ceil(a.shape[0] / fio.shape[0]))
        cheio = np.tile(fio, (reps, reps, 1))[: a.shape[0], : a.shape[1]]
        a[..., :3] = a[..., :3] * (1 - topo[..., None]) + cheio * topo[..., None]
        lado = macio((s < 0.38) & (y < 0.44) & (y > 0.05) & ((x < 0.32) | (x > 0.68)), 2)[..., None]
        a[..., :3] = np.clip(a[..., :3] * (1 - lado) + (a[..., :3].mean(-1, keepdims=True) * 1.12 + 0.1) * lado, 0, 1)
    if p == "opacity":
        cz = a[..., :3].mean(-1, keepdims=True)
        a[..., :3] = np.clip(cz * 1.25 + 0.14, 0, 1)
    return a


def cabelo_branco(a):
    """Um quadradinho de cabelo grisalho que se repete sem emenda."""
    n = a.shape[0]
    q = a[int(0.17 * n):int(0.30 * n), int(0.05 * n):int(0.24 * n), :3].mean(-1)
    q = np.asarray(Image.fromarray((q * 255).astype("uint8")).resize((128, 128), Image.LANCZOS)) / 255.0
    q = np.clip((q - q.mean()) * 1.5 + 0.66, 0.2, 1)
    q = np.concatenate([np.concatenate([q, q[:, ::-1]], 1), np.concatenate([q[::-1], q[::-1, ::-1]], 1)], 0)
    return np.stack([q * 0.97, q * 0.985, q], -1)


def tex_lourdes(p, a):
    if p not in ("opacity", "head"):
        return a
    cz = np.clip(a[..., :3].mean(-1, keepdims=True) * 1.1 + 0.12, 0, 1) * np.array([0.90, 0.95, 1.0])
    if p == "opacity":
        a[..., :3] = cz
        return a
    n = a.shape[0]
    x, y = grade(a)
    pele = Image.new("L", (n, n), 0)
    pts = [(.42, .145), (.5, .13), (.6, .15), (.65, .22), (.69, .31), (.79, .31), (.80, .5), (1, .5), (1, .72), (.6, .72), (.44, .80), (.33, .72), (0, .62), (0, .5), (.18, .5), (.21, .31), (.27, .29), (.32, .2)]
    ImageDraw.Draw(pele).polygon([(u * n, w * n) for u, w in pts], fill=255)
    fora = ((x < 0.13) & (y > 0.6)) | ((x < 0.2) & (y > 0.77)) | ((x < 0.34) & (y > 0.85))
    cabelo = macio((np.asarray(pele) < 128) & ~fora, 2)[..., None]
    # rugas: o relevo fino da pele do senhor, que usa o mesmo desenho de rosto
    f = glob.glob(str(RB / "Avatars/Adults/Male_Adult_03/Textures/m004_head_color.tga"))[0]
    velho = np.asarray(Image.open(f).convert("L").resize((n, n), Image.LANCZOS)) / 255.0
    ruga = velho - macio(velho, n / 60)
    olho = np.minimum(((x - 0.432) / 0.036) ** 2 + ((y - 0.28) / 0.02) ** 2, ((x - 0.568) / 0.036) ** 2 + ((y - 0.28) / 0.02) ** 2) < 1
    boca = ((x - 0.5) / 0.06) ** 2 + ((y - 0.405) / 0.03) ** 2 < 1
    onde = macio((((x - 0.5) / 0.19) ** 2 + ((y - 0.32) / 0.2) ** 2 < 1) & ~olho & ~boca, 5)
    a[..., :3] = np.clip(a[..., :3] + (ruga * 1.5 * onde)[..., None], 0, 1)
    m = macio(boca, 3)[..., None] * 0.55
    a[..., :3] = a[..., :3] * (1 - m) + np.array([0.70, 0.50, 0.45]) * a[..., :3].max(-1, keepdims=True) * 1.15 * m
    a[..., :3] = a[..., :3] * (1 - cabelo) + cz * cabelo
    return a


def tex_capuz(p, a):
    h, s, v = hsv(a)
    if p == "head":
        a[..., :3] = np.clip(a[..., :3].mean(-1, keepdims=True) * 0.22, 0, 1) * np.array([0.9, 0.85, 1.0])
        return a
    x, y = grade(a)
    maos = (y > 0.83) & ((x < 0.23) | (x > 0.77))
    tinta(a, np.clip((v - 0.16) / 0.12, 0, 1) * ~maos, (0.27, 0.25, 0.32), 0.95)
    return tinta(a, maos.astype(float), (0.14, 0.13, 0.16), 1.0)


def tex_zaira(p, a):
    h, s, v = hsv(a)
    x, y = grade(a)
    if p == "body":
        pele = (h < 40) & (v > 0.42) & (s < 0.62)
        ouro = (h > 38) & (h < 60) & (s > 0.5) & (v > 0.35)
        tinta(a, macio(~pele & ~ouro, 0.6), (0.50, 0.22, 0.68), 1.5, 0.05)
    if p == "head":  # batom escuro e sombra nos olhos
        boca = macio(((x - 0.5) / 0.05) ** 2 + ((y - 0.408) / 0.02) ** 2 < 1, 1.5)[..., None] * 0.6
        a[..., :3] = a[..., :3] * (1 - boca) + np.array([0.45, 0.08, 0.16]) * boca
        olho = macio(np.minimum(((x - 0.43) / 0.05) ** 2, ((x - 0.565) / 0.05) ** 2) + ((y - 0.268) / 0.022) ** 2 < 1, 3)[..., None] * 0.45
        a[..., :3] = a[..., :3] * (1 - olho) + np.array([0.30, 0.13, 0.38]) * olho
    return a


def tex_rodgers(p, a):
    """O criador do jogo: cabelo preto, barba curta, polo azul-marinho e jeans claro."""
    h, s, v = hsv(a)
    x, y = grade(a)
    if p == "body":
        sapato = (y > 0.69) & (((x > 0.225) & (x < 0.42)) | ((x > 0.58) & (x < 0.775))) & (s > 0.32) & (v < 0.62)
        manga = (y > 0.43) & (y < 0.61) & ((x < 0.31) | (x > 0.69)) & (v < 0.36)
        polo = ((x > 0.322) & (x < 0.678) & (v < 0.4) & ~sapato) | manga
        botao = (x > 0.455) & (x < 0.52) & (y > 0.55) & (y < 0.8)
        jeans = (y < 0.47) & ((x < 0.31) | (x > 0.69)) & (h > 180) & (h < 240)
        # apaga os botões
        a[..., :3] = np.where((botao & (v > 0.24))[..., None], np.array([0.17, 0.17, 0.15]), a[..., :3])
        tinta(a, macio(polo | botao, 0.6), (0.125, 0.17, 0.33), 1.5, 0.12)
        tinta(a, macio(jeans, 0.8), (0.74, 0.84, 0.96), 1.15, 0.2)
        tinta(a, macio(sapato, 0.6), (0.10, 0.10, 0.12), 1.1, 0.2)
        return a
    # cabelo e sobrancelha
    n = a.shape[0]
    cabelo = macio((y < 0.45) & ((s > 0.42) | (v < 0.42)) & (v < 0.66) & ((y < 0.15) | (x < 0.35) | (x > 0.65)) & ~((y > 0.30) & (x > 0.2) & (x < 0.8)), 2)
    tinta(a, cabelo, (0.17, 0.145, 0.14), 0.95, 0.02)
    sobr = Image.new("L", (n, n), 0)
    d = ImageDraw.Draw(sobr)
    for l in (-1, 1):
        d.line([((0.5 + l * u) * n, w * n) for u, w in ((0.038, 0.262), (0.075, 0.246), (0.108, 0.262))], fill=255, width=max(2, int(n * 0.012)), joint="curve")
    m = macio(np.asarray(sobr) / 255, n / 300)[..., None] * 0.7
    a[..., :3] = a[..., :3] * (1 - m) + np.array([0.13, 0.10, 0.09]) * m
    iris = ((x - 0.2615) ** 2 + (y - 0.931) ** 2) ** 0.5 < 0.018
    tinta(a, macio(iris & (v > 0.2), 1), (0.42, 0.27, 0.17), 1.0)
    # franja mais baixa e cheia que a do modelo
    fr = Image.new("L", (n, n), 0)
    pts = [(.30, 0), (.70, 0), (.70, .20), (.655, .235), (.638, .178), (.60, .158), (.55, .163), (.50, .152), (.45, .160), (.40, .156), (.362, .178), (.345, .235), (.30, .20)]
    ImageDraw.Draw(fr).polygon([(u * n, w * n) for u, w in pts], fill=255)
    fios = np.random.RandomState(4).rand(n, n)
    fios = np.asarray(Image.fromarray((fios * 255).astype("uint8")).resize((n, max(1, n // 14)), Image.BOX).resize((n, n), Image.BILINEAR)) / 255.0
    m = macio(np.asarray(fr) / 255, n / 170)[..., None]
    a[..., :3] = a[..., :3] * (1 - m) + np.array([0.115, 0.095, 0.09]) * (0.55 + 0.9 * fios[..., None]) * m
    # barba por fazer, mais fechada no queixo
    b = Image.new("L", (n, n), 0)
    pts = [(.262, .285), (.292, .285), (.325, .375), (.395, .432), (.438, .405), (.448, .378), (.5, .366), (.552, .378), (.562, .405), (.605, .432), (.675, .375), (.708, .285), (.738, .285), (.715, .43), (.61, .505), (.5, .522), (.39, .505), (.285, .43)]
    ImageDraw.Draw(b).polygon([(u * n, w * n) for u, w in pts], fill=255)
    boca = ((x - 0.5) / 0.054) ** 2 + ((y - 0.406) / 0.021) ** 2 < 1
    b = macio((np.asarray(b) > 128) & ~boca, n / 110)
    grao = np.random.RandomState(8).rand(n, n)
    fio = 0.62 + 0.20 * np.clip((y - 0.38) / 0.1, 0, 1) - 0.22 * (grao > 0.55)
    m = (b * fio)[..., None]
    a[..., :3] = a[..., :3] * (1 - m) + np.array([0.13, 0.095, 0.085]) * m
    return a


def tex_corrente(p, a):
    """O capanga: camisa de estampa berrante aberta sobre a regata, corrente de ouro e calça mostarda."""
    h, s, v = hsv(a)
    x, y = grade(a)
    n = a.shape[0]
    if p == "head":
        cab = macio((v < 0.34) & (y < 0.45), 2)
        return tinta(a, cab, (0.16, 0.13, 0.13), 1.0, 0.02)
    if p != "body":
        return a
    G = 4
    est = Image.new("RGB", (n * G, n * G), (96, 44, 132))
    d = ImageDraw.Draw(est)
    sorteio = np.random.RandomState(12)
    for k in range(260):        # folhagem e flores, em três cores
        cx, cy = sorteio.rand(2) * n * G
        cor = [(255, 138, 46), (190, 222, 60), (255, 226, 150)][k % 3]
        r, g0 = (0.030 + 0.016 * sorteio.rand()) * n * G, sorteio.rand() * 6.28
        for q in range(5):
            g = g0 + q * 6.28 / 5
            fx, fy = cx + math.cos(g) * r * 0.62, cy + math.sin(g) * r * 0.62
            d.ellipse((fx - r * 0.42, fy - r * 0.42, fx + r * 0.42, fy + r * 0.42), fill=cor)
        d.ellipse((cx - r * 0.25, cy - r * 0.25, cx + r * 0.25, cy + r * 0.25), fill=(96, 44, 132))
    est = np.asarray(est.resize((n, n), Image.LANCZOS)) / 255.0
    torso = (x > 0.322) & (x < 0.678) & (y > 0.03) & (y < 0.89)
    manga = (y > 0.43) & (y < 0.585) & ((x < 0.31) | (x > 0.69)) & (v < 0.30)
    luz = np.asarray(Image.fromarray((np.clip(v, 0, 1) * 255).astype("uint8")).filter(ImageFilter.GaussianBlur(1))) / 255.0
    dobra = np.clip(0.66 + luz * 2.0, 0.6, 1.12)[..., None]
    m = macio(torso | manga, 0.5)[..., None]
    a[..., :3] = a[..., :3] * (1 - m) + np.clip(est * dobra, 0, 1) * m
    meia = 0.040 + 0.055 * np.clip((y - 0.50) / 0.36, 0, 1)
    regata = torso & (y > 0.475) & (np.abs(x - 0.5) < meia)
    m = macio(regata, 0.6)[..., None]
    a[..., :3] = a[..., :3] * (1 - m) + np.clip(np.array([0.96, 0.95, 0.92]) * dobra, 0, 1) * m
    beira = torso & (y > 0.475) & (np.abs(np.abs(x - 0.5) - meia) < 0.006)
    a[..., :3] = np.where(beira[..., None], a[..., :3] * 0.45, a[..., :3])
    cinto = torso & (y > 0.835)
    jeans = (y < 0.47) & ((x < 0.31) | (x > 0.69)) & ~manga
    tinta(a, macio(jeans, 0.8), (0.98, 0.76, 0.22), 1.25, 0.16)
    # letreiro tatuado some; no lugar, manchas de cor
    pele = (y > 0.585) & (y < 0.83) & ((x < 0.27) | (x > 0.73)) & (v > 0.35) | ((y > 0.72) & (y < 0.84) & (x > 0.08) & (x < 0.14))
    a[..., :3] = np.where((pele & (v < 0.62))[..., None], np.array([0.88, 0.66, 0.50]), a[..., :3])
    folha = Image.fromarray((np.clip(a, 0, 1) * 255).astype("uint8")).resize((n * G, n * G), Image.LANCZOS)
    d = ImageDraw.Draw(folha)
    P = lambda u, w: (u * n * G, w * n * G)
    for u, w, r, cor in ((.10, .66, .028, (60, 96, 170)), (.17, .70, .022, (200, 70, 80)), (.12, .75, .022, (60, 140, 90)), (.19, .63, .018, (226, 160, 50)), (.86, .65, .026, (200, 70, 80)), (.80, .71, .024, (60, 96, 170)), (.88, .74, .020, (226, 160, 50))):
        d.polygon([P(u + math.cos(k * 1.257 + w * 9) * r * (1.0 if k % 2 else 0.7), w + math.sin(k * 1.257 + w * 9) * r) for k in range(5)], fill=cor + (255,))
    for larg, cor in ((0.020, (120, 78, 14)), (0.014, (236, 184, 52)), (0.005, (255, 240, 168))):   # corrente
        d.line([P(.452, .505), P(.470, .560), P(.5, .605), P(.530, .560), P(.548, .505)], fill=cor + (255,), width=int(larg * n * G), joint="curve")
    d.rounded_rectangle(P(.470, .600) + P(.530, .640), int(.008 * n * G), fill=(236, 184, 52, 255), outline=(120, 78, 14, 255), width=6)
    f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", int(.034 * n * G))
    d.text(P(.5, .620), "NA", font=f, fill=(96, 56, 8, 255), anchor="mm")
    d.rectangle(P(.455, .845) + P(.545, .880), fill=(236, 184, 52, 255), outline=(120, 78, 14, 255), width=6)
    return np.asarray(folha.resize((n, n), Image.LANCZOS)).astype(float) / 255


def tex_botelho(p, a):
    """O chefe dos robôs: camisa encardida com mancha de café, gravata de código verde e coroa de cabelo."""
    h, s, v = hsv(a)
    x, y = grade(a)
    n = a.shape[0]
    if p == "head":
        # cabelo só dos lados e atrás; o alto fica liso e brilhante
        lado = (y > 0.10) & (y < 0.40) & ((x < 0.33) | (x > 0.66)) & ~((y > 0.28) & (((x > 0.185) & (x < 0.34)) | ((x > 0.66) & (x < 0.82))))
        fios = np.random.RandomState(5).rand(n, n)
        fios = np.asarray(Image.fromarray((fios * 255).astype("uint8")).resize((n, max(1, n // 12)), Image.BOX).resize((n, n), Image.BILINEAR)) / 255.0
        m = macio(lado, n / 60)[..., None] * 0.9
        a[..., :3] = a[..., :3] * (1 - m) + np.array([0.20, 0.13, 0.09]) * (0.6 + 0.8 * fios[..., None]) * m
        # cavanhaque e olheira de quem não dorme
        b = Image.new("L", (n, n), 0)
        d = ImageDraw.Draw(b)
        d.polygon([(u * n, w * n) for u, w in ((.438, .385), (.5, .372), (.562, .385), (.572, .43), (.55, .485), (.5, .498), (.45, .485), (.428, .43))], fill=255)
        boca = ((x - 0.5) / 0.055) ** 2 + ((y - 0.406) / 0.016) ** 2 < 1
        m = macio((np.asarray(b) > 128) & ~boca, n / 120)[..., None] * (0.5 + 0.35 * (np.random.RandomState(6).rand(n, n) > 0.4))[..., None]
        a[..., :3] = a[..., :3] * (1 - m) + np.array([0.18, 0.12, 0.09]) * m
        olheira = np.minimum(((x - 0.43) / 0.032) ** 2, ((x - 0.57) / 0.032) ** 2) + ((y - 0.307) / 0.011) ** 2 < 1
        m = macio(olheira, n / 130)[..., None] * 0.4
        a[..., :3] = a[..., :3] * (1 - m) + np.array([0.42, 0.26, 0.30]) * m
        return a
    if p != "body":
        return a
    camisa = (s < 0.13) & (v > 0.42) & (y < 0.845) & (y > 0.08) & ~((y < 0.46) & ((x < 0.32) | (x > 0.68)))
    tinta(a, macio(camisa, 0.6), (0.93, 0.90, 0.77), 1.02)
    for cx, cy, r, f in ((.44, .70, .022, .55), (.455, .735, .013, .5), (.56, .64, .010, .45), (.15, .66, .014, .4)):  # café e molho
        d2 = (((x - cx) / r) ** 2 + ((y - cy) / r) ** 2) ** 0.5 + 0.25 * np.sin(np.arctan2(y - cy, x - cx) * 5)
        m = (macio(d2 < 1, 1) * f * camisa)[..., None]
        a[..., :3] = a[..., :3] * (1 - m) + np.array([0.45, 0.26, 0.12]) * m
    gravata = (y > 0.84) & (x > 0.365) & (x < np.where(y > 0.9, 0.605, 0.642))
    letra = (np.random.RandomState(9).rand(n, n) > 0.55) & ((np.arange(n)[:, None] // max(1, n // 128)) % 3 > 0)
    chuva = np.repeat(np.repeat(letra[::4, ::4], 4, 0), 4, 1)[:n, :n]
    a[..., :3] = np.where(gravata[..., None], np.where(chuva[..., None], np.array([0.25, 0.85, 0.40]), np.array([0.05, 0.11, 0.08])) * (0.7 + 0.4 * v[..., None]), a[..., :3])
    return a


def tex_suelen(p, a):
    """A recepcionista: boca cheia e brilhante, cílios, sobrancelha desenhada, blush e mecha rosa no aplique."""
    x, y = grade(a)
    n = a.shape[0]
    if p == "opacity":  # os cílios postiços ficam mais grossos, e uma mecha do aplique é rosa
        mecha = (y > 0.50) & (y < 0.75) & (x < 0.56)
        return tinta(a, macio(mecha, 2) * 0.9, (1.0, 0.42, 0.72), 1.05)
    if p != "head":
        return a
    im = Image.new("L", (n * 2, n * 2), 0)
    d = ImageDraw.Draw(im)
    P = lambda l: [(u * n * 2, w * n * 2) for u, w in l]
    d.polygon(P([(.447, .405), (.475, .386), (.49, .380), (.5, .385), (.51, .380), (.525, .386), (.553, .405), (.530, .430), (.5, .441), (.470, .430)]), fill=255)
    boca = macio(np.asarray(im.resize((n, n), Image.LANCZOS)) / 255, n / 400)[..., None]
    brilho = np.exp(-(((x - 0.49) / 0.022) ** 2 + ((y - 0.421) / 0.005) ** 2))[..., None]
    luz = a[..., :3].max(-1, keepdims=True)
    a[..., :3] = a[..., :3] * (1 - boca) + np.clip(np.array([0.93, 0.20, 0.44]) * (0.35 + 0.85 * luz) + brilho * 0.55, 0, 1) * boca
    m = macio((((x - 0.5) / 0.05) ** 2 < 1) & (np.abs(y - 0.4065 - 0.0015 * np.cos((x - 0.5) * 90)) < 0.0022), n / 600)[..., None] * 0.7
    a[..., :3] = a[..., :3] * (1 - m) + np.array([0.35, 0.05, 0.14]) * m
    im = Image.new("L", (n * 2, n * 2), 0)
    d = ImageDraw.Draw(im)
    for l in (-1, 1):  # sobrancelha e delineado
        d.line(P([(0.5 + l * u, w) for u, w in ((0.036, 0.256), (0.07, 0.240), (0.112, 0.252))]), fill=230, width=int(n * 0.017), joint="curve")
        d.line(P([(0.5 + l * u, w) for u, w in ((0.045, 0.283), (0.068, 0.268), (0.098, 0.278), (0.122, 0.262))]), fill=255, width=int(n * 0.012), joint="curve")
    m = macio(np.asarray(im.resize((n, n), Image.LANCZOS)) / 255, n / 400)[..., None] * 0.9
    a[..., :3] = a[..., :3] * (1 - m) + np.array([0.13, 0.08, 0.08]) * m
    sombra = np.exp(-(np.minimum(((x - 0.43) / 0.05) ** 2, ((x - 0.57) / 0.05) ** 2) + ((y - 0.262) / 0.014) ** 2))[..., None] * 0.5
    a[..., :3] = a[..., :3] * (1 - sombra) + np.array([0.62, 0.34, 0.62]) * sombra
    blush = np.exp(-(np.minimum(((x - 0.37) / 0.045) ** 2, ((x - 0.63) / 0.045) ** 2) + ((y - 0.365) / 0.03) ** 2))[..., None] * 0.4
    a[..., :3] = a[..., :3] * (1 - blush) + np.array([0.95, 0.45, 0.45]) * blush
    return a


def tex_norberto(p, a):
    """O homem do cartaz: cabelo grisalho impecável, pele de quem viaja no inverno e gravata vinho."""
    h, s, v = hsv(a)
    x, y = grade(a)
    n = a.shape[0]
    if p == "opacity":
        a[..., :3] = np.clip(a[..., :3].mean(-1, keepdims=True) * 2.2 + 0.40, 0, 1) * np.array([0.97, 0.98, 1.0])
        return a
    if p == "head":
        cabelo = macio((v < 0.40) & (y < 0.45) & ~((y > 0.24) & (x > 0.36) & (x < 0.64) & (y > 0.27)), 1.5)
        cz = np.clip(a[..., :3].mean(-1, keepdims=True) * 2.6 + 0.30, 0, 1) * np.array([0.97, 0.98, 1.0])
        # as rugas vêm do relevo fino da pele de um senhor, que usa o mesmo desenho de rosto
        f = glob.glob(str(RB / "Avatars/Adults/Male_Adult_03/Textures/m004_head_color.tga"))[0]
        velho = np.asarray(Image.open(f).convert("L").resize((n, n), Image.LANCZOS)) / 255.0
        olho = np.minimum(((x - 0.432) / 0.036) ** 2 + ((y - 0.28) / 0.02) ** 2, ((x - 0.568) / 0.036) ** 2 + ((y - 0.28) / 0.02) ** 2) < 1
        onde = macio((((x - 0.5) / 0.17) ** 2 + ((y - 0.32) / 0.17) ** 2 < 1) & ~olho, 5)
        a[..., :3] = np.clip(a[..., :3] + ((velho - macio(velho, n / 60)) * 1.3 * onde)[..., None], 0, 1)
        a[..., :3] = a[..., :3] * (1 - cabelo[..., None]) + cz * cabelo[..., None]
        return a
    if p == "body":
        gravata = (s > 0.10) & (v > 0.3) & (x > 0.36) & (x < 0.64) & (y > 0.82)
        tinta(a, macio(gravata, 0.6), (0.62, 0.10, 0.20), 1.1, 0.1)
    return a


def tex_violeta(p, a):
    """Convidada do leilão: o vestido fica violeta."""
    h, s, v = hsv(a)
    x, y = grade(a)
    if p == "body":
        pano = ~((h < 40) & (s > 0.30) & (v > 0.40))
        tinta(a, macio(pano, 0.6), (0.50, 0.22, 0.70), 1.5, 0.08)
    return a


GENTE = {
    "rodgers": {"corpo": "Male_Adult_11", "tex": tex_rodgers, "rodgers": True},
    "zaira": {"corpo": "Female_Adult_11", "tex": tex_zaira},
    "detetive": {"corpo": "Medical_Male_03", "cabeca": "Male_Adult_03", "tex": tex_detetive, "sem": ["stetoskop"], "cachecol": True, "anima": "m"},
    "tiao": {"corpo": "Male_Adult_12"},
    "capuz": {"corpo": "Male_Adult_18", "tex": tex_capuz},
    "pedestre_b": {"corpo": "Male_Adult_07"},
    "lourdes": {"corpo": "Business_Female_02", "tex": tex_lourdes, "anima": "f"},
    "celia": {"corpo": "Business_Female_03"},
    "pedestre_a": {"corpo": "Female_Adult_09"},
    # figurantes: textura menor e corpo mais leve
    "nestor": {"corpo": "Male_Adult_14", "leve": True},
    "beto": {"corpo": "Male_Adult_06", "leve": True},
    "ivone": {"corpo": "Female_Adult_15", "leve": True},
    "carla": {"corpo": "Female_Adult_03", "leve": True},
    "garcom": {"corpo": "Male_Adult_20", "leve": True},
    "pedestre_c": {"corpo": "Male_Adult_17", "leve": True},
    "pedestre_d": {"corpo": "Female_Adult_12", "leve": True},
    # fase 2
    "gerente": {"corpo": "Business_Male_04", "leve": True},
    "jeferson": {"corpo": "Delivery_Male_01", "leve": True},
    "vigia": {"corpo": "Security_Male_01", "sem": ["equipment"], "leve": True},
    "corrente": {"corpo": "Male_Adult_09", "cabeca": "Male_Adult_08", "tex": tex_corrente},
    "cida": {"corpo": "Female_Adult_08", "leve": True},
    "ajudante_a": {"corpo": "Male_Child_01", "leve": True},
    "ajudante_b": {"corpo": "Female_Child_01", "leve": True},
    # fase 3
    "botelho": {"corpo": "Business_Male_07", "tex": tex_botelho, "barriga": 1.0},
    "suelen": {"corpo": "Female_Adult_05", "cabeca": "Female_Party_01", "tex": tex_suelen, "boca": 1.0},
    "neide": {"corpo": "Female_Adult_13", "leve": True},
    "wellington": {"corpo": "Male_Adult_01", "leve": True},
    "priscila": {"corpo": "Female_Adult_17", "leve": True},
    "gilberto": {"corpo": "Male_Adult_13", "leve": True},
    "anselmo": {"corpo": "Male_Adult_05", "leve": True},
    # fase 4
    "norberto": {"corpo": "Business_Male_03", "tex": tex_norberto},
    "couto": {"corpo": "Business_Male_02", "leve": True},
    "porteiro": {"corpo": "Business_Male_06", "leve": True},
    "helena": {"corpo": "Business_Female_01", "leve": True},
    "violeta": {"corpo": "Female_Party_02", "tex": tex_violeta, "leve": True},
    # fase 5
    "amina": {"corpo": "Female_Adult_10", "leve": True},
    "irene": {"corpo": "Female_Adult_14", "leve": True},
    "ademir": {"corpo": "Male_Adult_10", "leve": True},
    "davi": {"corpo": "Male_Adult_04", "leve": True},
}
## nome: (arquivo da base, quadros, fps, ciclo?, arquivo do tronco para cima ou None)
ANIMA = {
    "m": {
        "parado": ("m_idle_breathe_01", None, 15, True, None),
        "olhar": ("m_idle_look_around_01", None, 15, False, None),
        "andar": ("m_walk_fast_01", None, 30, True, None),
        "correr": ("m_run_neutral_01", None, 30, True, None),
        "agachar": ("m_crouch_in", (1, 118), 15, False, None),
        "levantar": ("m_crouch_out", (6, 100), 15, False, None),
        "pegar": ("m_documents_take", None, 15, False, None),
        "falar": ("m_gestic_talk_neutral_01", (1, 420), 12, True, None),
        "pensar": ("m_sit_chair_gestic_thoughtful", (60, 260), 12, True, None),
        "celular": ("m_sit_chair_breathe_01", (1, 180), 12, True, "m_cell_phone_textmessage"),
        "sentado_fala": ("m_sit_chair_breathe_01", (1, 330), 12, True, "m_gestic_talk_neutral_02"),
        "papo": ("m_sit_chair_breathe_01", (1, 240), 10, True, "m_gestic_talk_relaxed_01"),
        "rindo": ("m_sit_chair_breathe_01", (1, 200), 12, True, "m_gestic_laugh_low"),
        "bebendo": ("m_sit_chair_breathe_01", (1, 200), 12, True, "m_drink_drinking"),
        "mesa": ("m_sit_table_idle_neutral_01", (1, 260), 12, True, None),
    },
    "f": {
        "parado": ("f_idle_breathe_01", None, 15, True, None),
        "andar": ("f_walk_neutral_01", None, 30, True, None),
        "falar": ("f_gestic_talk_neutral_01", (1, 420), 12, True, None),
        "sentado": ("f_sit_chair_breathe_01", (1, 240), 12, True, None),
        "sentado_fala": ("f_sit_chair_breathe_01", (1, 330), 12, True, "f_gestic_talk_sad_01"),
        "papo": ("f_sit_chair_breathe_01", (1, 240), 10, True, "f_gestic_talk_relaxed_01"),
        "rindo": ("f_sit_chair_breathe_01", (1, 200), 12, True, "f_gestic_laugh_low"),
        "bebendo": ("f_sit_chair_breathe_01", (1, 200), 12, True, "f_drink_drinking"),
        "mesa": ("f_sit_table_idle_neutral_01", (1, 260), 12, True, None),
    },
}


def importar(arq):
    antes = set(bpy.data.objects)
    bpy.ops.import_scene.fbx(filepath=str(arq))
    return [o for o in bpy.data.objects if o not in antes]


def avatar(nome):
    pasta = glob.glob(str(RB / f"Avatars/*/{nome}"))[0]
    obs = importar(f"{pasta}/Export/{nome}.fbx")
    arm = [o for o in obs if o.type == "ARMATURE"][0]
    malha = [o for o in obs if o.type == "MESH"][0]
    return pasta, arm, malha


def so_materiais(malha, quais, manter):
    """Apaga as faces dos materiais citados (ou guarda só elas)."""
    ids = {i for i, m in enumerate(malha.data.materials) if any(q in m.name for q in quais)}
    import bmesh
    bm = bmesh.new()
    bm.from_mesh(malha.data)
    bmesh.ops.delete(bm, geom=[f for f in bm.faces if (f.material_index in ids) != manter], context="FACES")
    bm.to_mesh(malha.data)
    bm.free()


def carregar(pasta, material, tam):
    fs = glob.glob(f"{pasta}/Textures/{material}_color.tga") + glob.glob(f"{pasta}/Textures/{material}_opacity_color.tga")
    im = Image.open(fs[0]).convert("RGBA")
    if "opacity" not in fs[0]:
        im.putalpha(255)
    else:  # espalha a cor pela parte vazia, para não aparecer beirada escura
        a = np.asarray(im).astype(float)
        cor = a[a[..., 3] > 128][:, :3].mean(0) if (a[..., 3] > 128).any() else np.zeros(3)
        a[a[..., 3] < 20, :3] = cor
        im = Image.fromarray(a.astype("uint8"))
    return im.resize(tam, Image.LANCZOS)


CAIXAS = {"body": (0, 0, 512, 512), "head": (512, 0, 512, 512), "opacity": (0, 512, 512, 512), "glasses": (512, 512, 256, 128), "cabelo": (512, 768, 256, 256), "extra": (768, 512, 256, 256)}


def montar(nome):
    d = GENTE[nome]
    bpy.ops.wm.read_factory_settings(use_empty=True)
    pasta, arm, malha = avatar(d["corpo"])
    fontes = {m.name: pasta for m in malha.data.materials}
    for b in arm.data.bones:  # as crianças vêm com outro prefixo
        if b.name.startswith("Bip02"):
            velho = b.name
            b.name = "Bip01" + velho[5:]
            if velho in malha.vertex_groups:
                malha.vertex_groups[velho].name = b.name
    if d.get("sem"):
        so_materiais(malha, d["sem"], False)
    if d.get("cabeca"):
        so_materiais(malha, ["_head", "_opacity"], False)
        pasta2, arm2, malha2 = avatar(d["cabeca"])
        so_materiais(malha2, ["_body"], False)
        fontes.update({m.name: pasta2 for m in malha2.data.materials})
        bpy.ops.object.select_all(action="DESELECT")
        malha2.select_set(True)
        malha.select_set(True)
        bpy.context.view_layer.objects.active = malha
        bpy.ops.object.join()
        bpy.data.objects.remove(arm2)
    if nome == "detetive":
        vestir_detetive(malha)
    me = malha.data
    # atlas e coordenadas novas
    atlas = Image.new("RGBA", (1024, 1024), (40, 40, 48, 255))
    atlas.paste((0, 0, 0, 0), (0, 512, 512, 1024))
    uv = me.uv_layers.active.data
    usados = {p.material_index for p in me.polygons}
    lugar = {}
    for i, m in enumerate(me.materials):
        if i not in usados:
            continue
        tipo = next(t for t in ("glasses", "opacity", "head", "body") if t in m.name)
        x, y, w, h = CAIXAS[tipo]
        im = carregar(fontes[m.name], m.name, (w, h))
        a = np.asarray(im).astype(float) / 255
        if d.get("tex"):
            a = d["tex"](tipo, a.copy())
            if nome == "detetive" and tipo == "head":
                fio = Image.fromarray((np.clip(cabelo_branco(np.asarray(im).astype(float) / 255), 0, 1) * 255).astype("uint8"))
                atlas.paste(fio, CAIXAS["cabelo"][:2])
                lugar["cabelo"] = CAIXAS["cabelo"]
        atlas.paste(Image.fromarray((np.clip(a, 0, 1) * 255).astype("uint8")), (x, y))
        lugar[i] = (x, y, w, h)
    volume = me.attributes.get("volume")
    for p in me.polygons:
        peruca = volume and volume.data[p.index].value
        x, y, w, h = lugar["cabelo"] if peruca else lugar[p.material_index]
        cu = sum(uv[l].uv[0] for l in p.loop_indices) / len(p.loop_indices)
        cv = sum(uv[l].uv[1] for l in p.loop_indices) / len(p.loop_indices)
        for l in p.loop_indices:
            u, v = uv[l].uv[0] - math.floor(cu), uv[l].uv[1] - math.floor(cv)
            u, v = min(max(u, 0.002), 0.998), min(max(v, 0.002), 0.998)
            uv[l].uv = ((x + u * w) / 1024, 1 - (y + (1 - v) * h) / 1024)
    # alivia a roupa; rosto e cabelo ficam inteiros
    corpo = {i for i, m in enumerate(me.materials) if "body" in m.name}
    grupo = malha.vertex_groups.new(name="_alivia")
    vs = {v for p in me.polygons if p.material_index in corpo for v in p.vertices}
    grupo.add(list(vs), 1.0, "REPLACE")
    bpy.context.view_layer.objects.active = malha
    mod = malha.modifiers.new("dec", "DECIMATE")
    mod.ratio, mod.vertex_group, mod.vertex_group_factor = 0.62, "_alivia", 1.0
    while malha.modifiers[0] != mod:
        bpy.ops.object.modifier_move_up(modifier="dec")
    bpy.ops.object.modifier_apply(modifier="dec")
    malha.vertex_groups.remove(malha.vertex_groups["_alivia"])
    if d.get("leve"):  # mais uma passada leve, no corpo todo
        mod = malha.modifiers.new("dec2", "DECIMATE")
        mod.ratio = 0.72
        while malha.modifiers[0] != mod:
            bpy.ops.object.modifier_move_up(modifier="dec2")
        bpy.ops.object.modifier_apply(modifier="dec2")
    # transforma tudo em metros
    bpy.context.view_layer.update()
    mundo = malha.matrix_world.copy()
    malha.parent = None
    malha.matrix_world = mundo
    bpy.ops.object.select_all(action="DESELECT")
    for o in (arm, malha):
        o.select_set(True)
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.transform_apply(location=True, rotation=True, scale=True)
    if arm.animation_data:
        arm.animation_data_clear()
    if d.get("rodgers"):
        vestir_rodgers(arm, malha, atlas)
    if d.get("boca"):
        encher_boca(malha, d["boca"])
    if d.get("barriga"):
        engordar(malha, d["barriga"])
    if d.get("cachecol"):
        cachecol(arm, malha, atlas)
    mat = bpy.data.materials.new("gente")
    malha.data.materials.clear()
    malha.data.materials.append(mat)
    for p in malha.data.polygons:
        p.material_index = 0
        p.use_smooth = True
    malha.parent = arm
    for m in malha.modifiers:
        if m.type == "ARMATURE":
            m.object = arm
    arm.name, malha.name = "Esqueleto", "Corpo"
    print(nome, "triangulos", sum(len(p.vertices) - 2 for p in malha.data.polygons))
    if d.get("anima"):
        animar(arm, ANIMA[d["anima"]])
    for act in list(bpy.data.actions):  # sobras da importação
        if act.name not in ANIMA.get(d.get("anima"), {}):
            bpy.data.actions.remove(act)
    while malha.data.color_attributes:
        malha.data.color_attributes.remove(malha.data.color_attributes[0])
    bpy.ops.export_scene.gltf(filepath=str(SAIDA / f"{nome}.glb"), export_format="GLB", export_yup=True,
        export_animations=bool(d.get("anima")), export_animation_mode="ACTIONS", export_force_sampling=False, export_optimize_animation_size=True,
        export_materials="NONE", export_tangents=False, export_morph=False, export_influence_nb=4, export_def_bones=False)
    if d.get("leve"):
        atlas = atlas.resize((512, 512), Image.LANCZOS)
    atlas.save(SAIDA / f"{nome}.png")
    cfg = SAIDA / f"{nome}.png.import"  # comprimida com perda e com mipmaps: fica leve na web
    if not cfg.exists():
        cfg.write_text('[remap]\n\nimporter="texture"\ntype="CompressedTexture2D"\n\n[params]\n\ncompress/mode=1\ncompress/lossy_quality=0.78\nmipmaps/generate=true\nprocess/fix_alpha_border=true\ndetect_3d/compress_to=0\n')


# ---------------------------------------------------------------- roupa do detetive

def vestir_detetive(malha):
    """Tira o crachá de médico, alonga o jaleco até virar sobretudo e dá volume ao cabelo."""
    import bmesh
    W = malha.matrix_world.copy()
    I = W.inverted()
    nomes = [m.name for m in malha.data.materials]
    bm = bmesh.new()
    bm.from_mesh(malha.data)
    uv = bm.loops.layers.uv.active
    volume = bm.faces.layers.int.new("volume")

    def centro(f):
        k = len(f.loops)
        return sum(l[uv].uv[0] for l in f.loops) / k, 1 - sum(l[uv].uv[1] for l in f.loops) / k
    corpo = [f for f in bm.faces if "body" in nomes[f.material_index]]
    lixo = []
    for f in corpo:
        u, v = centro(f)
        c = W @ f.calc_center_median()
        if v > 0.9 and not 0.36 < u < 0.64 and 0.9 < c.z < 1.46 and abs(c.x) < 0.22:
            lixo.append(f)
    bmesh.ops.delete(bm, geom=lixo, context="FACES")
    # barra
    aba = set()
    for f in bm.faces:
        if "body" in nomes[f.material_index]:
            u, v = centro(f)
            if 0.27 < u < 0.73 and (v < 0.2 or 0.6 < v < 0.885) and 0.6 < (W @ f.calc_center_median()).z < 1.0:
                aba.update(f.verts)
    for q in aba:
        c = W @ q.co
        if c.z < 0.95:
            k = (0.95 - c.z) / 0.29
            c.z = 0.95 - (0.95 - c.z) * 1.72
            c.x *= 1 + 0.14 * k
            c.y = 0.0 + (c.y - 0.0) * (1 + 0.16 * k)
            q.co = I @ c
    # cabelo: uma casca sobre o couro cabeludo, mais grossa no meio
    couro = []
    for f in bm.faces:
        if "_head" in nomes[f.material_index]:
            u, v = centro(f)
            c = W @ f.calc_center_median()
            if c.z > 1.6 and v < 0.6 and (v < 0.108 or (v < 0.235 and (u < 0.3 or u > 0.7))):
                couro.append(f)
    dentro = set(couro)
    borda = {q for f in couro for q in f.verts if any(g not in dentro for g in q.link_faces)}
    meio = sum(((W @ f.calc_center_median()) for f in couro), Vector()) / len(couro)
    novo = bmesh.ops.duplicate(bm, geom=couro + list({q for f in couro for q in f.verts}) + list({e for f in couro for e in f.edges}))
    mapa = {o: n for o, n in novo["vert_map"].items() if isinstance(o, bmesh.types.BMVert)}
    for o, n in mapa.items():
        if o in borda or n in borda:
            continue
        c = W @ n.co
        fora = (c - Vector((0, 0.0, 1.66))).normalized()
        frente = max(0.0, min(1.0, (-c.y + 0.0) / 0.08))
        n.co = I @ (c + fora * (0.013 + 0.007 * frente) + Vector((0, 0, 0.004)))
    for f in novo["geom"]:
        if isinstance(f, bmesh.types.BMFace):
            f[volume] = 1
            u0, v0 = centro(f)
            for l in f.loops:
                u, v = l[uv].uv
                l[uv].uv = (u * 2.4, v * 2.4)
    bm.to_mesh(malha.data)
    bm.free()


def encher_boca(malha, quanto):
    """Lábios mais cheios: afasta do centro da boca e empurra para a frente (-Y)."""
    nomes = {g.index: g.name for g in malha.vertex_groups}
    def peso(v):
        return sum(g.weight for g in v.groups if "Lip" in nomes[g.group] or "MouthCorner" in nomes[g.group]) / (sum(g.weight for g in v.groups) or 1)
    frente = [v for v in malha.data.vertices if peso(v) > 0.55]
    y0 = min(v.co.y for v in frente)
    frente = [v for v in frente if v.co.y < y0 + 0.022]
    meio = sum(v.co.z for v in frente) / len(frente)
    for v in frente:
        k = (peso(v) - 0.55) / 0.45 * max(0.0, 1 - abs(v.co.x) / 0.032) * quanto
        v.co.y -= 0.0065 * k
        v.co.z += (0.0032 if v.co.z > meio else -0.0042) * k
    malha.data.update()


def engordar(malha, quanto):
    """Mais corpo no tronco, nas coxas e nos braços, pelo peso de cada osso. A frente é -Y."""
    nomes = {g.index: g.name for g in malha.vertex_groups}
    for v in malha.data.vertices:
        t = sum(g.weight for g in v.groups) or 1
        peso = lambda *ks: sum(g.weight for g in v.groups if any(k in nomes[g.group] for k in ks)) / t
        tronco, coxa, cab = peso("Spine", "Pelvis"), peso("Thigh"), peso("Head", *ROSTO)
        c = v.co
        if tronco > 0:
            b = math.exp(-((c.z - 1.06) / 0.19) ** 2)
            c.x *= 1 + tronco * quanto * (0.06 + 0.13 * b)
            c.y = 0.01 + (c.y - 0.01) * (1 + tronco * quanto * (0.08 + (0.42 if c.y < 0 else 0.14) * b))
        if coxa > 0:
            c.y = 0.01 + (c.y - 0.01) * (1 + 0.12 * coxa * quanto)
        if cab > 0.5 and c.z < 1.66:
            c.x *= 1 + 0.09 * quanto
    malha.data.update()


# ---------------------------------------------------------------- o criador

def vestir_rodgers(arm, malha, atlas):
    """Corpo mais forte, óculos, mochila, cordão e crachá. A frente é -Y."""
    import bmesh
    from mathutils.bvhtree import BVHTree
    x0, y0, w, h = CAIXAS["extra"]
    folha = Image.new("RGBA", (256, 256), (22, 20, 24, 255))      # 0,0: armação preta
    d = ImageDraw.Draw(folha)
    d.rectangle((64, 0, 127, 63), fill=(38, 39, 43, 255))         # mochila
    for i in range(0, 64, 16):
        d.line((64, i, 127, i), fill=(33, 34, 38, 255))
    d.rectangle((128, 0, 191, 63), fill=(58, 62, 168, 255))       # cordão
    d.rectangle((192, 0, 255, 63), fill=(205, 208, 212, 255))     # metal
    d.rectangle((0, 64, 127, 255), fill=(246, 246, 242, 255))     # crachá
    for i, c in enumerate([(240, 150, 50), (250, 215, 60), (130, 190, 70), (60, 160, 215)]):
        d.rectangle((14 + i * 26, 78, 36 + i * 26, 92), fill=c + (255,))
    d.rectangle((14, 110, 112, 128), fill=(45, 45, 60, 255))
    for i in range(4):
        d.rectangle((14, 142 + i * 14, 104 - i * 13, 147 + i * 14), fill=(150, 152, 165, 255))
    d.rectangle((0, 226, 127, 255), fill=(244, 176, 60, 255))
    atlas.paste(folha, (x0, y0))
    COR = {"preto": (8, 8, 48, 48), "mochila": (70, 6, 50, 50), "cordao": (136, 8, 48, 48), "metal": (200, 8, 48, 48), "cracha": (0, 64, 128, 192)}

    gi = lambda: {g.name: g.index for g in malha.vertex_groups}
    # corpo: alarga conforme o peso dos ossos do tronco
    nomes = {g.index: g.name for g in malha.vertex_groups}
    for v in malha.data.vertices:
        t = sum(g.weight for g in v.groups) or 1
        tronco = sum(g.weight for g in v.groups if any(k in nomes[g.group] for k in ("Spine", "Pelvis"))) / t
        coxa = sum(g.weight for g in v.groups if "Thigh" in nomes[g.group]) / t
        cab = sum(g.weight for g in v.groups if nomes[g.group].startswith("Bip01") and any(k in nomes[g.group] for k in ["Head"] + ROSTO)) / t
        c = v.co
        if tronco > 0:
            barriga = math.exp(-((c.z - 1.10) / 0.17) ** 2)
            c.x *= 1 + tronco * (0.07 + 0.07 * barriga)
            c.y = 0.01 + (c.y - 0.01) * (1 + tronco * (0.09 + (0.24 if c.y < 0 else 0.10) * barriga))
        if coxa > 0:
            c.y = 0.01 + (c.y - 0.01) * (1 + 0.07 * coxa)
        if cab > 0.5:  # rosto um pouco mais cheio
            c.x *= 1.085 if c.z < 1.68 else 1.04
    malha.data.update()
    olhos = {l: arm.data.bones[f"Bip01 {l}Eye"].head_local.copy() for l in "RL"}
    bm = bmesh.new()
    bm.from_mesh(malha.data)
    camada = bm.loops.layers.uv.active
    peso = bm.verts.layers.deform.verify()
    g = gi()
    bvh = BVHTree.FromBMesh(bm)

    def vert(c, pesos):
        v = bm.verts.new(c)
        for n, k in pesos.items():
            v[peso][g[n]] = k
        return v

    def face(vs, cor, cantos=None):
        f = bm.faces.new(vs)
        x, y, lw, lh = COR[cor]
        for i, l in enumerate(f.loops):
            u, q = (cantos[i] if cantos else ((0.1, 0.1), (0.9, 0.1), (0.9, 0.9), (0.1, 0.9))[i % 4])
            l[camada].uv = ((x0 + x + u * lw) / 1024, 1 - (y0 + y + q * lh) / 1024)
        return f

    def tubo(pontos, raio, cor, pesos, fecha=False, lados=5):
        aneis = []
        n = len(pontos)
        for i, p in enumerate(pontos):
            a = pontos[(i - 1) % n] if (fecha or i > 0) else p
            b = pontos[(i + 1) % n] if (fecha or i < n - 1) else p
            t = (b - a).normalized()
            u = t.cross(Vector((0, 1, 0)) if abs(t.y) < 0.9 else Vector((0, 0, 1))).normalized()
            q = t.cross(u)
            aneis.append([vert(p + (u * math.cos(k * 2 * math.pi / lados) + q * math.sin(k * 2 * math.pi / lados)) * raio, pesos) for k in range(lados)])
        for i in range(n if fecha else n - 1):
            for k in range(lados):
                face((aneis[i][k], aneis[(i + 1) % n][k], aneis[(i + 1) % n][(k + 1) % lados], aneis[i][(k + 1) % lados]), cor)

    def fita(pontos, larg, alto, cor, pesos):
        """pontos: [(posição na pele, normal, direção da largura)]"""
        aneis = []
        for c, nrm, lado in pontos:
            aneis.append([vert(c - lado * larg / 2 + nrm * 0.002, pesos), vert(c - lado * larg / 2 + nrm * alto, pesos), vert(c + lado * larg / 2 + nrm * alto, pesos), vert(c + lado * larg / 2 + nrm * 0.002, pesos)])
        for i in range(len(aneis) - 1):
            for k in range(4):
                face((aneis[i][k], aneis[i + 1][k], aneis[i + 1][(k + 1) % 4], aneis[i][(k + 1) % 4]), cor)

    # óculos: dois aros redondos, ponte e hastes
    testa = {"Bip01 Head": 1.0}
    frente = {}
    for l, o in olhos.items():
        s = 1 if o.x > 0 else -1
        cx = s * max(abs(o.x) * 1.05, 0.031)
        toca = bvh.ray_cast(Vector((cx, -0.5, o.z - 0.004)), Vector((0, 1, 0)))[0]
        cy = toca.y - 0.017
        frente[s] = (cx, cy, o.z - 0.003)
        aro = [Vector((cx + math.cos(k * math.pi / 8) * 0.0265, cy + abs(math.cos(k * math.pi / 8)) * 0.004 * (1 if math.cos(k * math.pi / 8) * s > 0 else 0), o.z - 0.003 + math.sin(k * math.pi / 8) * 0.0235)) for k in range(16)]
        tubo(aro, 0.0019, "preto", testa, True)
        tubo([Vector((cx + s * 0.0265, cy + 0.004, o.z + 0.004)), Vector((s * 0.076, cy + 0.03, o.z + 0.006)), Vector((s * 0.082, cy + 0.105, o.z + 0.004))], 0.0019, "preto", testa)
    tubo([Vector((-(frente[1][0] - 0.026), frente[1][1], frente[1][2] + 0.005)), Vector((0, frente[1][1] - 0.003, frente[1][2] + 0.008)), Vector((frente[1][0] - 0.026, frente[1][1], frente[1][2] + 0.005))], 0.0019, "preto", testa)

    costas = {"Bip01 Spine2": 1.0}
    pele = lambda o, para: bvh.ray_cast(Vector(o), Vector(para))
    # alças: peito, ombro e costas
    for s in (-1, 1):
        pts = []
        for i in range(9):
            z = 1.17 + i * 0.033
            x = s * (0.150 - 0.030 * (i / 8))
            c, nn, _, _ = pele((x, -0.6, z), (0, 1, 0))
            pts.append((c, nn, Vector((1, 0, 0))))
        for y in (-0.045, 0.0, 0.045):
            c, nn, _, _ = pele((s * 0.112, y, 1.75), (0, 0, -1))
            pts.append((c, nn, Vector((1, 0, 0))))
        for i in range(5):
            c, nn, _, _ = pele((s * 0.112, 0.6, 1.43 - i * 0.04), (0, -1, 0))
            pts.append((c, nn, Vector((1, 0, 0))))
        fita(pts, 0.058, 0.012, "mochila", costas)
        b = pts[0][0]
        lado = pele((s * 0.6, 0.05, 1.12), (-s, 0, 0))[0]
        tubo([b + Vector((0, -0.006, 0)), Vector((lado.x + s * 0.008, (b.y + 0.05) / 2, 1.13)), Vector((lado.x + s * 0.004, 0.09, 1.10))], 0.009, "mochila", {"Bip01 Spine1": 1.0} if "Bip01 Spine1" in g else costas)
    # bolsa
    fundo = pele((0, 0.8, 1.30), (0, -1, 0))[0].y
    L, A, P = 0.155, 0.225, 0.15
    corte = [(-1, 0.75), (-0.8, 1), (0.8, 1), (1, 0.75), (1, 0), (-1, 0)]
    an = []
    for z, esc in ((-1.0, 0.82), (-0.9, 1.0), (0.55, 1.0), (0.85, 0.9), (1.0, 0.62)):
        an.append([vert((x * L * (0.5 + esc / 2), fundo - 0.005 + y * P * esc, 1.27 + z * A), costas) for x, y in corte])
    for i in range(len(an) - 1):
        for k in range(6):
            face((an[i][k], an[i][(k + 1) % 6], an[i + 1][(k + 1) % 6], an[i + 1][k]), "mochila")
    for a in (an[0], an[-1]):
        face(a, "mochila", [(0.1, 0.1), (0.5, 0.1), (0.9, 0.1), (0.9, 0.9), (0.5, 0.9), (0.1, 0.9)])
    # cordão e crachá
    fim = pele((0, -0.6, 1.17), (0, 1, 0))[0]
    for s in (-1, 1):
        pts = []
        for i in range(11):
            t = i / 10
            c, nn, _, _ = pele((s * 0.078 * (1 - t) ** 0.8, -0.6, 1.475 - t * 0.305), (0, 1, 0))
            pts.append((c, nn, Vector((1, 0, 0.25 * s)).normalized()))
        fita(pts, 0.017, 0.008, "cordao", costas)
    y = min(fim.y, pele((0, -0.6, 1.08), (0, 1, 0))[0].y) - 0.014
    tubo([Vector((0, fim.y - 0.006, 1.172)), Vector((0, y, 1.145))], 0.006, "metal", costas)
    q = [(-0.043, 1.14), (0.043, 1.14), (0.043, 1.02), (-0.043, 1.02)]
    for dy, ordem in ((0.0, (0, 3, 2, 1)), (0.004, (0, 1, 2, 3))):
        vs = [vert((q[k][0], y + dy, q[k][1]), costas) for k in ordem]
        face(vs, "cracha", [((q[k][0] + 0.043) / 0.086, (1.14 - q[k][1]) / 0.12) for k in ordem])
    novas = [f for f in bm.faces if f.index == -1 or f.verts[0].index == -1]
    bmesh.ops.recalc_face_normals(bm, faces=[f for f in novas if len(f.verts) == 4 and False] or novas)
    bm.to_mesh(malha.data)
    bm.free()


# ---------------------------------------------------------------- cachecol

def cachecol(arm, malha, atlas):
    """Duas voltas no pescoço e duas pontas nas costas, com ossos próprios."""
    import bmesh
    im = np.zeros((256, 256, 4))
    yy, xx = np.mgrid[0:256, 0:256]
    ponto = 0.78 + 0.16 * np.sin(xx * 0.8) * np.sin(yy * 0.55 + (xx // 8 % 2) * 1.6) + 0.10 * np.sin(xx * 0.2)
    ponto *= 0.94 + 0.12 * np.random.RandomState(3).rand(256, 256)
    im[..., :3] = np.clip(ponto[..., None] * np.array([0.72, 0.13, 0.15]), 0, 1)
    im[..., 3] = 1
    x0, y0, w, h = CAIXAS["extra"]
    atlas.paste(Image.fromarray((im * 255).astype("uint8")), (x0, y0))
    bpy.context.view_layer.objects.active = arm
    bpy.ops.object.mode_set(mode="EDIT")
    eb = arm.data.edit_bones
    ps = [Vector((-0.03, 0.105, 1.50)), Vector((-0.03, 0.165, 1.27)), Vector((-0.03, 0.17, 1.06))]
    for i in range(2):
        b = eb.new(f"Ponta{i + 1}")
        b.head, b.tail = ps[i], ps[i + 1]
        b.parent = eb["Bip01 Spine2"] if i == 0 else eb["Ponta1"]
        b.roll = 0
    bpy.ops.object.mode_set(mode="OBJECT")
    for g in ("Ponta1", "Ponta2"):
        malha.vertex_groups.new(name=g)
    bm = bmesh.new()
    bm.from_mesh(malha.data)
    camada = bm.loops.layers.uv.active
    peso = bm.verts.layers.deform.verify()
    gi = {g.name: g.index for g in malha.vertex_groups}

    def cor(f, uvs):
        for l, (u, v) in zip(f.loops, uvs):
            l[camada].uv = ((x0 + 3 + (u % 1.0001) * (w - 6)) / 1024, 1 - (y0 + 3 + (v % 1.0001) * (h - 6)) / 1024)

    def volta(cx, cy, cz, rx, ry, gr, alto, incl, giro):
        N, K, an = 20, 8, []
        for i in range(N):
            t = 2 * math.pi * i / N
            onda = 1 + 0.05 * math.sin(3 * t + giro)
            c = Vector((cx + math.sin(t) * rx * onda, cy - math.cos(t) * ry * onda, cz - math.cos(t) * incl + 0.006 * math.sin(4 * t + giro)))
            fora = Vector((math.sin(t), -math.cos(t), 0))
            anel = []
            for k in range(K):
                q = 2 * math.pi * k / K
                v = bm.verts.new(c + fora * math.cos(q) * gr + Vector((0, 0, math.sin(q) * alto)))
                v[peso][gi["Bip01 Spine2"]] = 0.55
                v[peso][gi["Bip01 Neck"]] = 0.45
                anel.append(v)
            an.append(anel)
        for i in range(N):
            for k in range(K):
                j, m = (i + 1) % N, (k + 1) % K
                f = bm.faces.new((an[i][k], an[j][k], an[j][m], an[i][m]))
                cor(f, [(i / N * 0.99, k / K * 0.99), ((i + 1) / N * 0.99, k / K * 0.99), ((i + 1) / N * 0.99, (k + 1) / K * 0.99), (i / N * 0.99, (k + 1) / K * 0.99)])

    def ponta(x, comp, larg, prof):
        M, an = 8, []
        for i in range(M + 1):
            t = i / M
            z = 1.515 - comp * t
            y = 0.10 + prof + 0.07 * min(1, t * 2.2)
            l = larg * (0.62 + 0.38 * min(1, t * 2.5)) / 2
            anel = []
            for dx, dy in ((-l, 0.0), (0, -0.012), (l, 0.0), (l, 0.014), (0, 0.022), (-l, 0.014)):
                v = bm.verts.new((x + dx, y + dy, z))
                s = min(1, max(0, (1.50 - z) / 0.05))
                p2 = min(1, max(0, (1.32 - z) / 0.12))
                for g, q in (("Bip01 Spine2", 1 - s), ("Ponta1", s * (1 - p2)), ("Ponta2", s * p2)):
                    if q > 0.001:
                        v[peso][gi[g]] = q
                anel.append(v)
            an.append(anel)
        for i in range(M):
            for k in range(6):
                m = (k + 1) % 6
                f = bm.faces.new((an[i][k], an[i][m], an[i + 1][m], an[i + 1][k]))
                cor(f, [(k / 6 * 0.99, i / M * 0.99), ((k + 1) / 6 * 0.99, i / M * 0.99), ((k + 1) / 6 * 0.99, (i + 1) / M * 0.99), (k / 6 * 0.99, (i + 1) / M * 0.99)])
        f = bm.faces.new(an[-1])
        cor(f, [(0, 0), (0.5, 0), (0.9, 0), (0.9, 0.1), (0.5, 0.1), (0, 0.1)])

    volta(0, 0.028, 1.505, 0.098, 0.098, 0.032, 0.036, 0.022, 0.0)
    volta(0, 0.022, 1.548, 0.082, 0.086, 0.028, 0.030, 0.016, 2.0)
    ponta(-0.045, 0.47, 0.10, 0.012)
    ponta(0.03, 0.36, 0.10, 0.0)
    novos = [f for f in bm.faces if f.verts[0].index == -1 or f.index == -1]
    bmesh.ops.recalc_face_normals(bm, faces=novos)
    bm.to_mesh(malha.data)
    bm.free()


# ---------------------------------------------------------------- animações

def lado_de_cima(nome):
    return any(p in nome for p in ("Spine", "Neck", "Head", "Clavicle", "Arm", "Forearm", "Hand", "Finger"))


def ler(arq, quadros, fps):
    """Rotação de cada osso e posição do quadril, no mundo, sem o deslocamento."""
    f = glob.glob(str(RB / f"Animations/*/{arq}.max.fbx"))[0]
    obs = importar(f)
    a = [o for o in obs if o.type == "ARMATURE"][0]
    guia = [o for o in obs if "MotionExtraction" in o.name][0]
    ini, fim = map(int, a.animation_data.action.frame_range)
    if quadros:
        ini, fim = max(ini, quadros[0]), min(fim, quadros[1])
    n = max(1, round((fim - ini) / 30 * fps))
    r = []
    for i in range(n + 1):
        fr = ini + (fim - ini) * i / n
        bpy.context.scene.frame_set(int(fr), subframe=fr - int(fr))
        dg = guia.matrix_world.translation.copy()
        rot = {b.name: (a.matrix_world @ b.matrix).to_quaternion() for b in a.pose.bones if not b.name.endswith("Nub")}
        q = a.matrix_world @ a.pose.bones["Bip01 Pelvis"].head - Vector((dg.x, dg.y, 0))
        pes = [(a.matrix_world @ a.pose.bones[f"Bip01 {l} Foot"].head).y - dg.y for l in "LR"]
        r.append((rot, q, dg, pes))
    for o in obs:
        bpy.data.objects.remove(o)
    return r, (fim - ini) / 30


def animar(arm, lista):
    ossos = [b for b in arm.data.bones if b.name.startswith("Bip01") and not any(k in b.name for k in ROSTO)]
    repouso = {b.name: (b.parent.matrix_local.inverted() @ b.matrix_local if b.parent else b.matrix_local).to_quaternion() for b in arm.data.bones}
    quadril = arm.data.bones["Bip01 Pelvis"].matrix_local
    info = {}
    bpy.context.preferences.edit.keyframe_new_interpolation_type = "LINEAR"
    for nome, (base, quadros, fps, ciclo, cima) in lista.items():
        r, dur = ler(base, quadros, fps)
        if cima:
            r2, _ = ler(cima, quadros, fps)
            n = min(len(r), len(r2))
            r = [({k: (r2[i][0][k] if lado_de_cima(k) else r[i][0][k]) for k in r[i][0]}, *r[i][1:]) for i in range(n)]
        n = len(r)
        locais = []
        for rot, pos, _, _ in r:
            l = {b.name: ((rot[b.parent.name] if b.parent else Quaternion()) @ repouso[b.name]).inverted() @ rot[b.name] for b in ossos}
            locais.append((l, quadril.inverted() @ pos))
        if ciclo:  # o fim encontra o começo, sem tranco
            m = min(max(2, fps // 2), n // 4) if (quadros or cima) else 1
            for i in range(m):
                k = (i + 1) / m
                l, p = locais[n - m + i]
                for b in l:
                    l[b] = l[b].slerp(locais[0][0][b] if l[b].dot(locais[0][0][b]) >= 0 else -locais[0][0][b], k)
                locais[n - m + i] = (l, p.lerp(locais[0][1], k))
        act = bpy.data.actions.new(nome)
        arm.animation_data_create()
        arm.animation_data.action = act
        for b in arm.pose.bones:
            b.rotation_mode = "QUATERNION"
        antes = {}
        for i, (l, p) in enumerate(locais):
            fr = i * 30 / fps
            for b, q in l.items():
                if b in antes and antes[b].dot(q) < 0:
                    q = -q
                antes[b] = q
                arm.pose.bones[b].rotation_quaternion = q
                arm.pose.bones[b].keyframe_insert("rotation_quaternion", frame=fr)
            arm.pose.bones["Bip01 Pelvis"].location = p
            arm.pose.bones["Bip01 Pelvis"].keyframe_insert("location", frame=fr)
        for cb in (c for ly in act.layers for st in ly.strips for c in st.channelbags):
            for fc in cb.fcurves:
                for kp in fc.keyframe_points:
                    kp.interpolation = "LINEAR"
        act.use_fake_user = True
        anda = (r[-1][2] - r[0][2]).length
        info[nome] = {"dur": round(dur, 3), "metros": round(anda, 3), "ciclo": ciclo}
        if nome in ("andar", "correr"):  # em que parte do ciclo cada pé encosta
            for j, lado in enumerate(("esq", "dir")):
                z = [x[3][j] for x in r[:-1]]
                toque = min(range(len(z)), key=lambda i: z[i]) + 1  # o pé mais à frente vai encostar
                info[nome][lado] = round(toque / len(z) % 1, 3)
        print("  ", nome, info[nome], len(locais), "quadros")
    arm.animation_data.action = None
    for b in arm.pose.bones:
        b.rotation_quaternion = Quaternion()
        b.location = Vector()
    sexo = "f" if "sentado" in lista else "m"
    (SAIDA / f"passos_{sexo}.json").write_text(json.dumps(info, indent=1))


for quem in GENTE:
    if not SO or quem in SO:
        montar(quem)
(SAIDA / "LICENCA.txt").write_text("Pessoas: Microsoft Rocketbox Avatar Library (malhas, texturas e animacoes), modificadas para este jogo.\nhttps://github.com/microsoft/Microsoft-Rocketbox\n\n" + (RB.parent / "LICENSE.md").read_text())
