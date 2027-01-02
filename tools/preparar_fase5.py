"""Objetos das Fases 5 e 6 do Modo História (uso: python3 tools/preparar_fase5.py)."""
import pathlib
from math import sin
from PIL import Image, ImageDraw

S = pathlib.Path(__file__).resolve().parent.parent / "assets" / "historia"
PAPEL, TINTA, BORDA = (238, 232, 212, 255), (92, 96, 120, 255), (34, 30, 44, 255)
ROXO, VERM, OURO = (150, 90, 210, 255), (214, 70, 84, 255), (236, 190, 80, 255)


def tela(w, h):
    im = Image.new("RGBA", (w, h))
    return im, ImageDraw.Draw(im)


def linhas(d, x0, x1, ys, cor=TINTA):
    for y in ys:
        d.line((x0, y, x1 - y % 3, y), fill=cor)


im, d = tela(18, 14)  # capa do disco, com o número 1
d.rectangle((0, 0, 17, 13), fill=(240, 236, 224, 255), outline=BORDA); d.ellipse((6, 2, 15, 11), fill=(50, 54, 74, 255)); d.ellipse((9, 5, 12, 8), fill=ROXO); d.line((3, 4, 3, 10), fill=VERM); d.point((2, 5), fill=VERM); im.save(S / "faixa.png")
im, d = tela(14, 18)  # texto da exposição
d.rectangle((0, 0, 13, 17), fill=(56, 50, 106, 255), outline=BORDA); d.rectangle((2, 2, 11, 5), fill=OURO); linhas(d, 2, 12, (8, 10, 12, 14), (230, 230, 245, 255)); im.save(S / "exposicao.png")
im, d = tela(20, 14)  # a onda de som
d.rectangle((0, 0, 19, 13), fill=(30, 24, 48, 255), outline=ROXO)
for x in range(2, 18):
    a = 1 + int(abs(sin(x * 1.1) * sin(x * 0.4)) * 5)
    d.line((x, 6 - a // 2, x, 7 + a // 2), fill=(226, 180, 255, 255))
im.save(S / "onda.png")
im, d = tela(15, 18)  # termo assinado, com a estrela
d.rectangle((0, 0, 14, 17), fill=PAPEL, outline=BORDA); linhas(d, 2, 13, (3, 5, 7, 9)); d.line((3, 14, 8, 13), fill=(60, 70, 160, 255))
for p in ((11, 12), (10, 13), (11, 13), (12, 13), (11, 14)):
    d.point(p, fill=ROXO)
im.save(S / "termo.png")
im, d = tela(18, 15)  # tela de acessos
d.rectangle((0, 0, 17, 14), fill=(20, 34, 52, 255), outline=(150, 156, 170, 255)); linhas(d, 2, 15, (3, 9, 11), (140, 190, 230, 255)); d.rectangle((2, 5, 15, 7), fill=VERM); im.save(S / "acessos.png")
im, d = tela(18, 13)  # pedido, com carimbo
d.rectangle((0, 0, 17, 12), fill=(246, 244, 250, 255), outline=BORDA); linhas(d, 2, 11, (3, 5, 7, 9)); d.ellipse((11, 5, 16, 10), outline=ROXO); d.point((13, 7), fill=ROXO); im.save(S / "pedido.png")
im, d = tela(12, 17)  # crachá da torre
d.line((3, 0, 5, 4), fill=ROXO); d.line((8, 0, 6, 4), fill=ROXO); d.rectangle((0, 4, 11, 16), fill=(240, 240, 250, 255), outline=BORDA); d.line((6, 6, 6, 12), fill=TINTA); d.rectangle((4, 7, 8, 8), fill=TINTA); linhas(d, 2, 10, (14,), VERM); im.save(S / "cracha_torre.png")
im, d = tela(12, 18)  # telefone tocando
d.rounded_rectangle((1, 1, 10, 16), 2, fill=(40, 44, 60, 255), outline=BORDA); d.rectangle((3, 3, 8, 12), fill=ROXO); d.ellipse((4, 6, 7, 9), fill=(250, 240, 255, 255)); d.point((5, 14), fill=(200, 200, 210, 255)); im.save(S / "ligacao.png")
im, d = tela(16, 18)  # escala da tenda, na prancheta
d.rectangle((0, 1, 15, 17), fill=(140, 96, 60, 255), outline=BORDA); d.rectangle((2, 3, 13, 15), fill=PAPEL); d.rectangle((5, 0, 10, 2), fill=(170, 176, 190, 255))
for y in (5, 8, 11, 14):
    d.rectangle((3, y, 4, y + 1), fill=ROXO); d.line((6, y, 12, y), fill=TINTA)
im.save(S / "escala.png")
im, d = tela(17, 14)  # envelope com a ficha
d.rectangle((0, 2, 16, 13), fill=(232, 214, 244, 255), outline=BORDA); d.line((0, 2, 8, 8), fill=ROXO); d.line((16, 2, 8, 8), fill=ROXO); d.ellipse((5, 5, 11, 11), fill=(190, 150, 84, 255), outline=(110, 80, 40, 255)); d.line((8, 6, 8, 10), fill=(110, 80, 40, 255)); im.save(S / "ficha.png")
im, d = tela(19, 15)  # foto do baile
d.rectangle((0, 0, 18, 14), fill=(250, 250, 246, 255), outline=BORDA); d.rectangle((2, 2, 16, 11), fill=(60, 40, 70, 255)); d.rectangle((3, 3, 8, 7), fill=(230, 180, 90, 255)); d.ellipse((10, 3, 13, 6), fill=(90, 60, 44, 255)); d.rectangle((9, 7, 14, 11), fill=ROXO); d.rectangle((14, 4, 15, 6), fill=(200, 230, 255, 255)); im.save(S / "baile.png")
im, d = tela(14, 18)  # folheto dos planos
d.rectangle((0, 0, 13, 17), fill=(244, 234, 255, 255), outline=ROXO); d.ellipse((3, 2, 10, 9), fill=ROXO)
for x in range(4, 10):
    d.line((x, 5 - x % 3, x, 6 + x % 3), fill=(255, 255, 255, 255))
linhas(d, 2, 12, (11, 13)); d.rectangle((3, 15, 10, 16), fill=VERM); im.save(S / "planos.png")
im, d = tela(18, 15)  # tela do servidor
d.rectangle((0, 0, 17, 14), fill=(8, 30, 20, 255), outline=(150, 156, 170, 255)); linhas(d, 2, 15, (3, 5, 7), (90, 255, 140, 255)); d.rectangle((2, 9, 9, 11), fill=VERM); im.save(S / "servidor.png")
