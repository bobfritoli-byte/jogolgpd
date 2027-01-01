"""Objetos da Fase 3 do Modo História (uso: python3 tools/preparar_fase3.py)."""
import pathlib
from PIL import Image, ImageDraw

S = pathlib.Path(__file__).resolve().parent.parent / "assets" / "historia"
PAPEL, TINTA, BORDA = (238, 232, 212, 255), (92, 96, 120, 255), (34, 30, 44, 255)


def tela(w, h):
    im = Image.new("RGBA", (w, h))
    return im, ImageDraw.Draw(im)


def papel(nome, w, h, faixa=None, linhas=4, cor=PAPEL, tinta=TINTA):
    im, d = tela(w, h)
    d.rectangle((0, 0, w - 1, h - 1), fill=cor, outline=BORDA)
    if faixa:
        d.rectangle((1, 1, w - 2, 3), fill=faixa)
    for i in range(linhas):
        y = 6 + i * 3
        if y < h - 2:
            d.line((3, y, w - 4 - (i * 5) % 4, y), fill=tinta)
    im.save(S / f"{nome}.png")


papel("vaga", 15, 19, (200, 70, 50, 255), 4, (255, 236, 150, 255))
papel("curriculo", 14, 18, (70, 100, 170, 255), 5)
papel("roteiro", 14, 17, (190, 60, 110, 255), 4, (250, 240, 226, 255))
papel("voz", 14, 18, None, 4)
im = Image.open(S / "voz.png"); d = ImageDraw.Draw(im)  # contrato assinado
d.line([(3, 15), (5, 13), (6, 15), (8, 13), (10, 15)], fill=(40, 70, 190, 255)); im.save(S / "voz.png")
papel("armario", 17, 10, (190, 40, 40, 255), 2, (244, 244, 240, 255))
im, d = tela(20, 15)  # página da internet
d.rectangle((0, 0, 19, 14), fill=(236, 244, 255, 255), outline=BORDA); d.rectangle((1, 1, 18, 3), fill=(60, 100, 190, 255))
d.point([(16, 2), (14, 2)], fill=(255, 255, 255, 255)); d.rectangle((3, 6, 8, 11), fill=(245, 150, 70, 255)); d.line((10, 7, 16, 7), fill=TINTA); d.line((10, 9, 15, 9), fill=TINTA); d.line((10, 11, 16, 11), fill=TINTA)
im.save(S / "site.png")
im, d = tela(18, 14)  # tela verde de programa
d.rectangle((0, 0, 17, 13), fill=(10, 34, 20, 255), outline=(190, 180, 150, 255))
for i, (a, b) in enumerate(((3, 11), (5, 14), (3, 9), (5, 13))):
    d.line((a, 3 + i * 2, b, 3 + i * 2), fill=(90, 255, 130, 255))
im.save(S / "codigo.png")
im, d = tela(18, 12)  # fita com a gravação
d.rectangle((0, 0, 17, 11), fill=(50, 54, 70, 255), outline=BORDA); d.rectangle((2, 2, 15, 6), fill=(240, 226, 180, 255))
for x in (5, 12):
    d.ellipse((x - 1, 3, x + 1, 5), fill=(50, 54, 70, 255))
d.line((4, 9, 13, 9), fill=(150, 156, 176, 255)); im.save(S / "gravacao.png")
im, d = tela(18, 14)  # livro de visitas
d.rectangle((0, 1, 17, 13), fill=(150, 60, 120, 255), outline=BORDA); d.rectangle((2, 2, 8, 11), fill=PAPEL); d.rectangle((9, 2, 15, 11), fill=PAPEL)
for y in (4, 6, 8):
    d.line((3, y, 7, y), fill=TINTA); d.line((10, y, 14, y), fill=TINTA)
im.save(S / "visitas.png")
im, d = tela(18, 16)  # três discos
for i, c in enumerate(((90, 96, 120), (120, 126, 150), (160, 166, 190))):
    d.rectangle((i * 2, 8 - i * 4 + 0, 13 + i * 2, 15 - i * 4), fill=c + (255,), outline=BORDA); d.line((3 + i * 2, 11 - i * 4, 9 + i * 2, 11 - i * 4), fill=(250, 230, 150, 255))
im.save(S / "vozes.png")
