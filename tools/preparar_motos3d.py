"""Recorta as poses de costas (reto, curva, extra) usadas na perseguição 3D.

Cada pose vira um PNG de 124x200 com a roda no centro da base, para trocar de
pose sem a moto pular. Uso: python3 tools/preparar_motos3d.py <pasta_originais>
"""
import sys
from pathlib import Path
import numpy as np
from PIL import Image
from preparar_predios import achar_fundo

SAIDA = Path(__file__).resolve().parent.parent / "assets/perseguicao3d"
E = 1 / 6
LARG, ALT = 124, 210
# pose: (corte x0, x1, centro da roda no chão)
POSES = {
    "detetive": {"reto": (100, 830, 452), "curva": (860, 1700, 1482), "punho": (1780, 2480, 2123)},
    "vazador": {"reto": (150, 860, 504), "curva": (880, 1680, 1486), "olha": (1720, 2430, 2071)},
}
BASE = 1351
LARGURA = {"curva": 190}

SAIDA.mkdir(parents=True, exist_ok=True)
for quem, poses in POSES.items():
    rgb = np.asarray(Image.open(Path(sys.argv[1]) / f"costas_{quem}.jpg").convert("RGB")).astype(np.float32)
    a = (~achar_fundo(rgb)).astype(np.float32)
    # some com o rosado que o JPEG deixa na borda
    sujo = (np.minimum(rgb[..., 0], rgb[..., 2]) - rgb[..., 1] > 55)
    a[sujo] = 0
    for nome, (x0, x1, meio) in poses.items():
        larg = LARGURA.get(nome, LARG)
        lado = round(larg / E / 2)
        topo = BASE - round(ALT / E)
        px = np.zeros((round(ALT / E), lado * 2, 4), np.float32)
        for y in range(px.shape[0]):
            if y + topo < 0:
                continue
            de, ate = max(x0, meio - lado), min(x1, meio + lado)
            m = a[y + topo, de:ate]
            px[y, de - meio + lado:ate - meio + lado, :3] = rgb[y + topo, de:ate] * m[:, None]
            px[y, de - meio + lado:ate - meio + lado, 3] = m
        red = np.stack([np.asarray(Image.fromarray(px[..., i]).resize((larg, ALT), Image.BOX)) for i in range(4)], -1)
        cor = red[..., :3] / np.maximum(red[..., 3:], .01)
        cor = np.clip(cor * 1.12 + 5, 0, 255)
        im = Image.fromarray(np.dstack([cor, (red[..., 3] > .5) * 255]).astype(np.uint8))
        im.save(SAIDA / f"{quem}_{nome}.png", optimize=True)
        print(quem, nome, im.size)
