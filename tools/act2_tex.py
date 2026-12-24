#!/usr/bin/env python3
"""Texturas do Ato 2: letreiros (atlas 4x8), cartazes, contentores, ferrugem, azulejo do metro, hospital e gavetas da morgue.
Uso: python3 tools/act2_tex.py [pasta_do_projeto]"""
import math, os, random, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(P, "textures", "act2")
os.makedirs(OUT, exist_ok=True)
F = os.path.join(P, "fonts")
random.seed(411)
BOLD, REG, SERIF, ITAL = "LiberationSans-Bold", "LiberationSans-Regular", "LiberationSerif-Bold", "LiberationSerif-Italic"
CREAM, INK, RED = (232, 226, 208), (22, 22, 22), (170, 40, 36)


def font(name, size):
    for d in (F, "/usr/share/fonts/truetype/liberation", "/usr/share/fonts/truetype/dejavu"):
        p = os.path.join(d, name + ".ttf")
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise SystemExit("falta a fonte " + name)


def fit(d, box, text, name, fill, big=60, align="center"):
    x0, y0, x1, y1 = box
    size = big
    while size > 6:
        f = font(name, size)
        b = d.multiline_textbbox((0, 0), text, font=f, spacing=2, align=align)
        if b[2] - b[0] <= x1 - x0 and b[3] - b[1] <= y1 - y0:
            break
        size -= 1
    if align == "left":
        d.multiline_text((x0, (y0 + y1) / 2), text, font=f, fill=fill, anchor="lm", spacing=2, align=align)
    else:
        d.multiline_text(((x0 + x1) / 2, (y0 + y1) / 2), text, font=f, fill=fill, anchor="mm", spacing=2, align=align)


def grime(im, amount=0.12, scale=8, seed=0):
    """Sujidade que se repete sem costura (o ruído dá a volta) e grão."""
    r = random.Random(seed)
    w, h = im.size
    nw, nh = w // scale, h // scale
    n = Image.new("L", (nw, nh))
    n.putdata([r.randint(0, 255) for _ in range(nw * nh)])
    big = Image.new("L", (nw * 3, nh * 3))
    for i in range(3):
        for j in range(3):
            big.paste(n, (i * nw, j * nh))
    big = big.resize((w * 3, h * 3), Image.BICUBIC).filter(ImageFilter.GaussianBlur(scale / 3)).crop((w, h, 2 * w, 2 * h))
    g = Image.effect_noise((w, h), 40)
    k = ImageChops.add(big.point(lambda v: int(v * 0.6)), g.point(lambda v: int(v * 0.4)))
    lo = int(255 * (1 - 2 * amount))
    k = k.point(lambda v: lo + v * (255 - lo) // 255)
    return ImageChops.multiply(im.convert("RGB"), Image.merge("RGB", (k, k, k)))


# ------------------------------------------------------------------ letreiros
W, H = 256, 128
signs = Image.new("RGB", (W * 4, H * 8), (40, 40, 40))


def sign(i, bg, draw, dirt=0.1):
    im = Image.new("RGB", (W, H), bg)
    draw(ImageDraw.Draw(im))
    signs.paste(grime(im, dirt, 8, i), ((i % 4) * W, (i // 4) * H))


def text(main, sub="", fg=CREAM, bar=None, face=BOLD, subface=REG):
    def go(d):
        if bar:
            d.rectangle((0, 0, 12, H), fill=bar)
        x = 22 if bar else 10
        fit(d, (x, 12, W - 10, 80 if sub else H - 12), main, face, fg, 64)
        if sub:
            fit(d, (x, 86, W - 10, 116), sub, subface, fg, 24)
    return go


GREEN, NAVY, STEEL, YEL = (32, 70, 60), (24, 38, 66), (74, 80, 84), (210, 168, 44)


def cross(d):
    text("HOSPITAL\nCENTRAL", "de Vesper", CREAM)(d)
    d.rectangle((14, 86, 40, 112), fill=RED)
    d.rectangle((24, 89, 30, 109), fill=CREAM); d.rectangle((17, 96, 37, 102), fill=CREAM)


def metro(d):
    d.ellipse((20, 14, 120, 114), fill=RED)
    d.text((70, 64), "M", font=font(BOLD, 84), fill=CREAM, anchor="mm")
    fit(d, (128, 30, W - 8, 80), "METRO", BOLD, CREAM, 40)
    fit(d, (128, 82, W - 8, 108), "Linha 3", REG, CREAM, 22)


def danger(d):
    for x in range(-H, W + H, 32):
        d.polygon([(x, H), (x + 16, H), (x + 16 + H, 0), (x + H, 0)], fill=INK)
    d.rectangle((20, 24, W - 20, H - 24), fill=YEL)
    fit(d, (28, 28, W - 28, H - 28), "PERIGO", BOLD, INK, 60)


def meridian(main, sub):
    def go(d):
        d.rectangle((6, 6, W - 7, H - 7), outline=INK, width=3)
        fit(d, (14, 12, W - 14, 44), "MERIDIAN RECORDS", BOLD, RED, 26)
        fit(d, (14, 46, W - 14, 88), main, BOLD, INK, 40)
        fit(d, (14, 90, W - 14, 116), sub, REG, INK, 20)
    return go


def arrow(d):
    fit(d, (12, 20, 150, 108), "SAÍDA", BOLD, CREAM, 50)
    d.polygon([(168, 54), (204, 54), (204, 32), (242, 64), (204, 96), (204, 74), (168, 74)], fill=CREAM)


for i, (bg, fn) in enumerate([
        (GREEN, cross), (RED, text("URGÊNCIAS")), (GREEN, text("ENFERMARIA", "Camas 1 a 8", bar=CREAM)), (STEEL, text("MORGUE", "Cave  ·  só pessoal", bar=RED)),
        (CREAM, text("Dr. H. REED", "Neurologia", INK, face=SERIF, subface=ITAL)), (CREAM, text("SALA DE CALMA", "um programa Meridian", INK, RED, SERIF, ITAL)), (GREEN, text("RECEÇÃO")), (STEEL, text("ELEVADOR", "Piso 0  ·  Cave")),
        (INK, metro), (NAVY, text("PORTO DE\nVESPER")), (NAVY, text("CAIS 14", "Cargas e descargas")), (STEEL, text("ARMAZÉM 14", "Meridian Records", bar=YEL)),
        ((200, 186, 150), meridian("CARGA 411", "unidades  ·  manter frio")), ((200, 186, 150), meridian("BLOCO 14", "processos  ·  não abrir")), (YEL, danger), (CREAM, text("É PROIBIDO\nOLHAR PARA\nA ÁGUA", "", RED)),
        (NAVY, text("BLOCO 14", "Linha 3", face=BOLD)), (GREEN, arrow), (YEL, text("L3", "", INK)), (INK, text("SEM SERVIÇO", "última ligação 06:47", (240, 150, 40))),
        (STEEL, text("DEPÓSITO", "411 gavetas", bar=RED)), (CREAM, text("VISITAS", "das 06:47 às 06:47", INK)), (CREAM, text("SILÊNCIO", "alguém está a ver", INK, RED)), (NAVY, text("TELEFONE", "0647")),
        ((58, 20, 18), text("AURORA", "VESPER", face=SERIF)), ((30, 34, 38), text("GENISIS", "14", face=SERIF)), ((120, 118, 110), text("MRDN 041 1412", "4 1 2", INK)), (INK, text("NÃO PARE", "Continue a andar", CREAM)),
        (INK, text("VOLTE ATRÁS", "", CREAM)), ((186, 190, 186), text("VISITANTE\n412", "", INK)), (INK, text("CÂMARA 412", "EM DIRETO", (220, 60, 50))), ((14, 18, 16), text("A VER", "observador atribuído", (120, 220, 150)))]):
    sign(i, bg, fn)
signs.save(os.path.join(OUT, "signs_atlas.png"))

# ------------------------------------------------------------------ cartazes ao alto (4x1)
PW, PH = 256, 384
posters = Image.new("RGB", (PW * 4, PH), CREAM)


def poster(i, bg, draw):
    im = Image.new("RGB", (PW, PH), bg)
    draw(ImageDraw.Draw(im))
    posters.paste(grime(im, 0.12, 12, 60 + i), (i * PW, 0))


def calm(d):
    d.ellipse((38, 40, 218, 220), fill=(214, 134, 60)); d.rectangle((0, 150, PW, 230), fill=(48, 92, 96))
    for y in range(156, 230, 12):
        d.line((70 + (y % 5) * 6, y, 190 - (y % 7) * 5, y), fill=(214, 150, 90), width=3)
    fit(d, (14, 244, PW - 14, 316), "FECHE OS OLHOS.\nNÓS VEMOS POR SI.", BOLD, INK, 30)
    fit(d, (14, 326, PW - 14, 370), "Salas de Calma\nMeridian Saúde", ITAL, RED, 20)


def hands(d):
    fit(d, (14, 20, PW - 14, 120), "LAVE\nAS MÃOS", BOLD, CREAM, 60)
    for k in range(5):
        d.rounded_rectangle((78 + k * 20, 150 + abs(k - 2) * 12, 94 + k * 20, 250), 8, fill=CREAM)
    d.rounded_rectangle((76, 220, 178, 306), 20, fill=CREAM)
    fit(d, (14, 322, PW - 14, 366), "O que não sair\nnunca lá esteve.", ITAL, CREAM, 22)


def linemap(d):
    fit(d, (14, 14, PW - 14, 50), "LINHA 3", BOLD, INK, 34)
    d.line((60, 74, 60, 350), fill=YEL, width=10)
    for k, s in enumerate(["Avenida", "Bloco 14", "Porto", "Bloco 14", "Hospital", "Bloco 14"]):
        y = 84 + k * 50
        d.ellipse((48, y - 12, 72, y + 12), fill=CREAM, outline=INK, width=4)
        d.text((88, y), s, font=font(BOLD if s == "Bloco 14" else REG, 22), fill=RED if s == "Bloco 14" else INK, anchor="lm")


def missing(d):
    fit(d, (14, 12, PW - 14, 60), "VIU ESTE HOMEM?", BOLD, RED, 30)
    face = Image.open(os.path.join(P, "textures", "faces", "face_male_01.png")).convert("L").resize((170, 200))
    d._image.paste(Image.merge("RGB", (face.point(lambda v: int(v * .95)), face.point(lambda v: int(v * .9)), face.point(lambda v: int(v * .78)))), (43, 68))
    fit(d, (14, 276, PW - 14, 312), "ELI MARSH, 34 anos", BOLD, INK, 24)
    fit(d, (14, 314, PW - 14, 372), "Visto pela última vez\nhoje, às 06:47.", REG, INK, 20)


poster(0, CREAM, calm); poster(1, (40, 92, 92), hands); poster(2, CREAM, linemap); poster(3, (222, 214, 192), missing)
posters.save(os.path.join(OUT, "posters.png"))

# ------------------------------------------------------------------ superfícies que se repetem
im = Image.new("RGB", (256, 256)); d = ImageDraw.Draw(im)  # chapa ondulada dos contentores (cinzento, pinta-se no material)
for x in range(256):
    a = (x % 32) / 32
    v = 150 + (60 if 0.1 < a < 0.45 else 20 if 0.55 < a < 0.95 else -40 if a < 0.55 else 90)
    d.line((x, 0, x, 255), fill=(v, v, v))
for _ in range(46):
    x, y = random.randint(0, 255), random.randint(0, 200)
    l = random.randint(8, 60)
    d.line((x, y, x, y + l), fill=(150, 96, 62), width=random.randint(1, 3))
grime(im, 0.18, 16, 3).save(os.path.join(OUT, "container.png"))

r = random.Random(9); im = Image.new("RGB", (256, 256), (104, 58, 36)); d = ImageDraw.Draw(im)  # ferrugem
for _ in range(520):
    x, y, s = r.randint(-10, 256), r.randint(-10, 256), r.randint(2, 22)
    c = r.choice([(126, 70, 38), (86, 46, 32), (146, 88, 46), (70, 52, 46), (112, 62, 40)])
    for ox in (-256, 0, 256):
        for oy in (-256, 0, 256):
            d.ellipse((x + ox, y + oy, x + ox + s, y + oy + s * 0.8), fill=c)
grime(im.filter(ImageFilter.GaussianBlur(1.2)), 0.25, 8, 4).save(os.path.join(OUT, "rust.png"))


def tiles(name, n, a, b, grout, gap, seed, dirt=0.12, bevel=True):
    im = Image.new("RGB", (256, 256), grout); d = ImageDraw.Draw(im); r = random.Random(seed); s = 256 // n
    for i in range(n):
        for j in range(n):
            c = a if (i + j) % 2 == 0 else b
            k = r.randint(-9, 9)
            c = tuple(max(0, min(255, v + k)) for v in c)
            box = (i * s + gap, j * s + gap, (i + 1) * s - 1, (j + 1) * s - 1)
            d.rectangle(box, fill=c)
            if bevel:
                d.line((box[0], box[1], box[2], box[1]), fill=tuple(min(255, v + 18) for v in c))
                d.line((box[0], box[3], box[2], box[3]), fill=tuple(max(0, v - 26) for v in c))
    grime(im, dirt, 16, seed).save(os.path.join(OUT, name))


tiles("metro_tile.png", 8, (206, 200, 180), (206, 200, 180), (92, 86, 74), 2, 1, 0.2)
tiles("floor_hospital.png", 4, (176, 184, 170), (122, 142, 132), (96, 104, 98), 1, 2, 0.12, False)
tiles("wall_hospital.png", 8, (150, 178, 164), (150, 178, 164), (104, 122, 112), 2, 5, 0.12)
tiles("floor_morgue.png", 16, (196, 200, 196), (190, 194, 190), (110, 116, 114), 2, 6, 0.16)

im = Image.new("RGB", (256, 192), (152, 158, 160)); d = ImageDraw.Draw(im)  # gaveta de aço da morgue
for y in range(192):
    v = r.randint(-7, 7); d.line((0, y, 255, y), fill=(150 + v, 156 + v, 158 + v))
d.rectangle((0, 0, 255, 191), outline=(52, 56, 58), width=5)
d.rectangle((9, 9, 246, 182), outline=(188, 194, 196), width=2)
d.rectangle((70, 126, 186, 146), fill=(66, 70, 72)); d.rectangle((74, 122, 182, 136), fill=(206, 210, 212))
d.rectangle((66, 36, 190, 104), fill=(70, 72, 72)); d.rectangle((70, 40, 186, 100), fill=(226, 220, 200))
d.text((128, 54), "MARSH, ELI", font=font(BOLD, 17), fill=INK, anchor="mm")
grime(im, 0.1, 8, 7).save(os.path.join(OUT, "drawer.png"))
im = Image.new("L", (320, 48), 0); d = ImageDraw.Draw(im)  # algarismos para o número de cada gaveta
for k in range(10):
    d.text((k * 32 + 16, 25), str(k), font=font(BOLD, 46), fill=255, anchor="mm")
im.save(os.path.join(OUT, "digits.png"))

im = Image.new("RGB", (512, 256), (8, 10, 12)); d = ImageDraw.Draw(im)  # radiografias no negatoscópio
for k in range(2):
    x = 128 + k * 256
    d.rectangle((x - 118, 8, x + 118, 248), fill=(16, 26, 34))
    if k == 0:
        d.ellipse((x - 70, 24, x + 70, 180), fill=(120, 150, 164)); d.ellipse((x - 56, 38, x + 56, 160), fill=(58, 84, 98))
        d.rectangle((x - 36, 160, x + 36, 214), fill=(120, 150, 164))
        for s in (-1, 1):
            d.ellipse((x + s * 28 - 18, 92, x + s * 28 + 18, 124), fill=(14, 22, 30))
        for q in range(7):
            d.rectangle((x - 33 + q * 10, 176, x - 27 + q * 10, 196), fill=(190, 208, 214))
    else:
        d.rectangle((x - 8, 16, x + 8, 240), fill=(150, 176, 188))
        for q in range(8):
            y = 40 + q * 22
            for s in (-1, 1):
                d.arc((x - 84 if s < 0 else x - 60, y - 26, x + 60 if s < 0 else x + 84, y + 50), 180 if s < 0 else 270, 270 if s < 0 else 360, fill=(120, 150, 164), width=6)
im = im.filter(ImageFilter.GaussianBlur(2)); d = ImageDraw.Draw(im)
d.text((20, 20), "MARSH E.  411", font=font(REG, 14), fill=(200, 214, 220)); d.text((276, 20), "MARSH E.  412", font=font(REG, 14), fill=(200, 214, 220))
im.save(os.path.join(OUT, "xray.png"))
print("texturas do Ato 2:", len([f for f in os.listdir(OUT) if f.endswith(".png")]))
