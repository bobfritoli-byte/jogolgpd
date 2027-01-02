"""Objetos da Fase 4 do Modo História (uso: python3 tools/preparar_fase4.py)."""
import pathlib
from PIL import Image, ImageDraw

S = pathlib.Path(__file__).resolve().parent.parent / "assets" / "historia"
PAPEL, TINTA, BORDA = (238, 232, 212, 255), (92, 96, 120, 255), (34, 30, 44, 255)


def tela(w, h):
    im = Image.new("RGBA", (w, h))
    return im, ImageDraw.Draw(im)


def linhas(d, x0, x1, ys, cor=TINTA):
    for y in ys:
        d.line((x0, y, x1 - y % 3, y), fill=cor)


im, d = tela(19, 14)  # convite de papel caro
d.rectangle((0, 0, 18, 13), fill=(250, 244, 226, 255), outline=(190, 150, 70, 255)); d.rectangle((2, 2, 16, 11), outline=(220, 186, 110, 255)); linhas(d, 5, 13, (5, 7, 9)); im.save(S / "convite.png")
im, d = tela(14, 18)  # tablet com a ficha
d.rectangle((0, 0, 13, 17), fill=(30, 34, 46, 255), outline=BORDA); d.rectangle((2, 2, 11, 14), fill=(226, 240, 255, 255)); linhas(d, 3, 10, (4, 6)); d.rectangle((3, 8, 10, 11), fill=(230, 90, 110, 255)); im.save(S / "cadastro.png")
im, d = tela(18, 15)  # catálogo aberto
d.polygon([(0, 2), (8, 0), (8, 13), (0, 14)], fill=PAPEL, outline=BORDA); d.polygon([(17, 2), (9, 0), (9, 13), (17, 14)], fill=(250, 244, 226, 255), outline=BORDA)
d.rectangle((2, 4, 6, 8), fill=(70, 110, 170, 255)); linhas(d, 11, 16, (4, 6, 8, 10)); im.save(S / "catalogo.png")
im, d = tela(16, 16)  # disco com duas etiquetas
d.ellipse((0, 0, 15, 15), fill=(50, 54, 74, 255), outline=BORDA); d.rectangle((3, 5, 12, 10), fill=(240, 226, 180, 255)); d.polygon([(5, 4), (14, 5), (13, 9), (4, 8)], fill=(250, 250, 250, 255), outline=(200, 60, 80, 255)); im.save(S / "disco.png")
im, d = tela(18, 14)  # tela da máquina
d.rectangle((0, 0, 17, 13), fill=(8, 30, 32, 255), outline=(150, 156, 170, 255))
for x in range(2, 16):
    a = 1 + (x * 7 + x * x) % 5
    d.line((x, 6 - a // 2, x, 6 + a // 2), fill=(90, 255, 215, 255))
d.line((3, 11, 13, 11), fill=(90, 255, 215, 255)); im.save(S / "teste.png")
im, d = tela(18, 11)  # cartão de visita
d.rectangle((0, 0, 17, 10), fill=(240, 244, 255, 255), outline=BORDA); d.rectangle((2, 2, 5, 5), fill=(60, 90, 170, 255)); linhas(d, 7, 16, (3, 5)); d.line((3, 8, 14, 8), fill=(200, 60, 80, 255)); im.save(S / "cartao.png")
im, d = tela(16, 10)  # chave do carro
d.ellipse((0, 1, 7, 8), fill=(40, 42, 54, 255), outline=BORDA); d.ellipse((2, 3, 5, 6), fill=(150, 156, 170, 255)); d.rectangle((7, 4, 15, 5), fill=(210, 190, 120, 255)); d.rectangle((12, 6, 13, 7), fill=(210, 190, 120, 255)); im.save(S / "motorista.png")
im, d = tela(16, 16)  # jabuticabas
for x, y in ((1, 7), (8, 8), (4, 2)):
    d.ellipse((x, y, x + 6, y + 6), fill=(54, 24, 74, 255), outline=(26, 10, 38, 255)); d.point((x + 2, y + 2), fill=(200, 170, 230, 255))
d.line((7, 2, 11, 0), fill=(70, 130, 60, 255)); im.save(S / "palavra.png")
