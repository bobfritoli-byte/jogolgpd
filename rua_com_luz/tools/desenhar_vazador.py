"""Vazador provisório da perseguição: a moto do detetive em outras cores, com
uma mochila aberta cheia de fichas. Troque assets/cenario/rua/moto_vazador.png
quando houver uma arte própria (mesmo tamanho, 92x84, olhando para a direita)."""
import colorsys
from pathlib import Path
from PIL import Image, ImageDraw

RUA = Path(__file__).resolve().parent.parent / "assets/cenario/rua"
im = Image.open(RUA / "moto_detetive.png").convert("RGBA")
px = im.load()
for y in range(im.height):
    for x in range(im.width):
        r, g, b, a = px[x, y]
        if a == 0:
            continue
        h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
        vermelho = s > .45 and (h < .06 or h > .93)
        if vermelho and x < 11 and 54 < y < 60:
            continue  # lanterna
        if vermelho and y > 40:
            h, s, v = .6, .2, v * .75
        elif vermelho:
            h, s, v = .6, .15, v * .5
        elif y <= 62 and .35 < h < .62 and s > .3:
            h, s, v = .78, .4, v * .8
        px[x, y] = tuple(round(c * 255) for c in colorsys.hsv_to_rgb(h, s, v)) + (a,)
d = ImageDraw.Draw(im)
borda = (16, 13, 24, 255)
for x, y, c in ((13, 24, 255), (18, 21, 235), (23, 25, 250)):  # fichas saindo
    d.rectangle((x, y, x + 7, y + 12), fill=(c, c, c - 15, 255), outline=(120, 125, 145, 255))
d.rectangle((11, 30, 31, 50), fill=(122, 84, 48, 255), outline=borda)
d.rectangle((12, 31, 30, 34), fill=(158, 112, 66, 255))
d.rectangle((14, 40, 27, 47), fill=(98, 66, 38, 255), outline=(66, 44, 28, 255))
im.save(RUA / "moto_vazador.png")
