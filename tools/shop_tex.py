#!/usr/bin/env python3
"""Texturas das lojas de Vesper: atlas de produtos (8x8), atlas de cartazes (4x2), chão e papel de parede.
Uso: python3 tools/shop_tex.py [pasta_do_projeto]"""
import os, random, sys
from PIL import Image, ImageDraw, ImageFilter, ImageFont, ImageChops

P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(P, "textures", "shops")
os.makedirs(OUT, exist_ok=True)
F = os.path.join(P, "fonts")
random.seed(647)


def font(name, size):
    for d in (F, "/usr/share/fonts/truetype/liberation", "/usr/share/fonts/truetype/dejavu"):
        p = os.path.join(d, name + ".ttf")
        if os.path.exists(p):
            return ImageFont.truetype(p, size)
    raise SystemExit("falta a fonte " + name)


BOLD, REG, SERIF, ITAL = "LiberationSans-Bold", "LiberationSans-Regular", "LiberationSerif-Bold", "LiberationSerif-Italic"


def fit(d, box, text, name, fill, big=60, anchor="mm"):
    """Escreve o texto no maior tamanho que caiba na largura e altura da caixa."""
    x0, y0, x1, y1 = box
    size = big
    while size > 6:
        f = font(name, size)
        b = d.multiline_textbbox((0, 0), text, font=f, spacing=2, align="center")
        if b[2] - b[0] <= x1 - x0 and b[3] - b[1] <= y1 - y0:
            break
        size -= 1
    d.multiline_text(((x0 + x1) / 2, (y0 + y1) / 2), text, font=f, fill=fill, anchor="mm", spacing=2, align="center")


def grime(im, amount=0.12, scale=8, seed=0):
    """Sujidade e grão, para as texturas não parecerem lisas."""
    r = random.Random(seed)
    w, h = im.size
    n = Image.new("L", (w // scale, h // scale))
    n.putdata([r.randint(0, 255) for _ in range(n.width * n.height)])
    n = n.resize((w, h), Image.BICUBIC).filter(ImageFilter.GaussianBlur(scale / 3))
    g = Image.effect_noise((w, h), 40)
    k = ImageChops.add(n.point(lambda v: int(v * 0.6)), g.point(lambda v: int(v * 0.4)))
    lo = int(255 * (1 - 2 * amount))
    k = k.point(lambda v: lo + v * (255 - lo) // 255)
    return ImageChops.multiply(im.convert("RGB"), Image.merge("RGB", (k, k, k)))


# ------------------------------------------------------------------ produtos
C = 128
atlas = Image.new("RGB", (C * 8, C * 8), (60, 58, 54))


def cell(c, r, bg):
    im = Image.new("RGB", (C, C), bg)
    return im, ImageDraw.Draw(im)


def put(c, r, im):
    atlas.paste(im, (c * C, r * C))


meds = [("SOMNOL", (30, 52, 104)), ("MEMORIL", (170, 40, 36)), ("HALCYON", (70, 120, 96)), ("AURORA", (214, 134, 40)),
        ("DORMIX", (74, 48, 110)), ("VITAL C", (226, 120, 30)), ("CALMANTE", (48, 116, 140)), ("TOSSEX", (120, 34, 60))]
for i, (n, col) in enumerate(meds):
    im, d = cell(i, 0, (232, 230, 220))
    d.rectangle((0, 0, C, 34), fill=col)
    d.rectangle((0, 100, C, 106), fill=col)
    fit(d, (6, 3, C - 6, 32), n, BOLD, (240, 236, 224), 28)
    d.text((8, 44), ["500 mg", "20 mg", "38 mg"][i % 3], font=font(REG, 17), fill=(50, 50, 50))
    d.text((8, 64), ["30 comprimidos", "12 cápsulas", "Xarope 200 ml"][i % 3], font=font(REG, 13), fill=(80, 80, 80))
    d.ellipse((92, 44, 118, 70), fill=col)
    d.text((8, 110), "Laboratórios Halcyon", font=font(REG, 11), fill=(90, 90, 90))
    put(i, 0, im)
for i, (n, col, bg) in enumerate([("ALGODÃO", (60, 110, 170), (225, 232, 238)), ("ÁLCOOL", (190, 40, 40), (238, 226, 170)), ("GAZE", (40, 120, 80), (236, 236, 230)),
        ("CREME\nMÃOS", (170, 90, 120), (240, 220, 226)), ("CHAMPÔ", (240, 236, 220), (60, 120, 90)), ("PENSOS", (240, 230, 210), (168, 60, 46)),
        ("SABÃO", (90, 60, 30), (226, 200, 140)), ("COLÍRIO", (240, 240, 240), (50, 90, 140))]):
    im, d = cell(i, 1, bg)
    fit(d, (8, 20, C - 8, 72), n, BOLD, col, 34)
    d.line((14, 84, C - 14, 84), fill=col, width=3)
    d.text((14, 92), "uso externo", font=font(REG, 13), fill=col)
    put(i, 1, im)
for i, (n, a, b) in enumerate([("VESPER", (168, 34, 30), (236, 228, 208)), ("NORTE", (28, 48, 92), (220, 220, 216)), ("MERIDIANO", (232, 222, 196), (30, 28, 28)),
        ("38", (24, 24, 24), (206, 160, 60)), ("DOCAS", (24, 78, 84), (222, 214, 190)), ("LUA", (60, 40, 84), (222, 206, 160)),
        ("CAMPO", (54, 96, 48), (232, 226, 200)), ("AZUL", (60, 110, 170), (240, 240, 236))]):
    im, d = cell(i, 2, a)
    d.polygon([(0, 128), (0, 74), (C, 44), (C, 128)], fill=b)
    fit(d, (8, 12, C - 8, 48), n, SERIF, b, 40)
    d.text((C / 2, 104), "20 cigarros", font=font(REG, 14), fill=a, anchor="mm")
    d.rectangle((3, 3, C - 4, C - 4), outline=(206, 176, 90), width=2)
    put(i, 2, im)
# garrafas: a célula inteira enrola-se à volta do cilindro
for i, (n, glass, lab, ink) in enumerate([("GIN", (150, 176, 164), (236, 232, 220), (30, 70, 60)), ("WHISKY", (126, 66, 20), (226, 206, 160), (60, 24, 10)),
        ("RUM", (70, 26, 14), (206, 172, 90), (40, 14, 8)), ("LICOR", (26, 68, 38), (230, 220, 190), (26, 60, 34)), ("VINHO", (26, 34, 22), (222, 214, 196), (110, 20, 26)),
        ("AGUARD.", (176, 178, 166), (180, 40, 34), (240, 230, 210)), ("VERMUTE", (92, 14, 18), (240, 226, 190), (100, 16, 18)), ("CERVEJA", (88, 46, 12), (228, 180, 60), (120, 24, 18))]):
    im, d = cell(i, 3, glass)
    for x in (10, 40, 74, 104):
        d.line((x, 0, x, C), fill=tuple(min(255, v + 40) for v in glass), width=4)
    for k in range(2):
        d.rectangle((k * 64 + 5, 40, k * 64 + 59, 104), fill=lab, outline=ink)
        fit(d, (k * 64 + 8, 44, k * 64 + 56, 72), n, SERIF, ink, 22)
        d.text((k * 64 + 32, 88), "VESPER", font=font(REG, 10), fill=ink, anchor="mm")
    put(i, 3, im)
for i, (n, a, b) in enumerate([("BRANCO\nTOTAL", (30, 80, 170), (244, 244, 244)), ("ESPUMA", (20, 130, 130), (250, 226, 90)), ("LIXÍVIA", (244, 220, 60), (30, 60, 140)), ("AMACIADOR", (236, 170, 190), (120, 40, 90)),
        ("NOVA\nCOLA", (170, 24, 26), (246, 240, 226)), ("BATATAS", (232, 170, 40), (150, 30, 20)), ("BOLACHAS", (120, 70, 34), (244, 226, 180)), ("CHÁ", (54, 90, 60), (236, 228, 200))]):
    im, d = cell(i, 4, a)
    d.ellipse((-20, 22, C + 20, 96), fill=b)
    fit(d, (10, 34, C - 10, 84), n, BOLD, a, 32)
    put(i, 4, im)
for i, (n, sub, a, b) in enumerate([("VESPER", "a cidade que não muda", (190, 40, 36), (232, 224, 200)), ("SONO", "durma. acorde. repita.", (26, 36, 72), (220, 200, 120)), ("CASA", "mais uma porta?", (200, 170, 120), (60, 40, 30)),
        ("MOTOR", "o carro de ontem", (40, 44, 48), (226, 90, 40)), ("ELA", "sorria na mesma", (206, 120, 130), (250, 240, 236)), ("RÁDIO", "106.47 FM", (40, 86, 84), (240, 226, 180)),
        ("CIÊNCIA", "tempestade solar", (220, 130, 40), (40, 26, 20)), ("PALAVRAS", "cruzadas n.º 412", (228, 226, 216), (40, 40, 40))]):
    im, d = cell(i, 5, a)
    fit(d, (6, 4, C - 6, 34), n, BOLD, b, 34)
    d.rectangle((14, 42, C - 14, 104), fill=tuple((x + y) // 2 for x, y in zip(a, b)))
    d.ellipse((46, 48, 82, 84), fill=b)
    d.pieslice((32, 78, 96, 130), 180, 360, fill=b)
    d.rectangle((0, 104, C, C), fill=a)
    fit(d, (6, 106, C - 6, 124), sub, REG, b, 14)
    put(i, 5, im)
for i in range(4):
    im, d = cell(i, 6, (214, 208, 190))
    fit(d, (4, 3, C - 4, 22), ["DIÁRIO DE VESPER", "A TARDE", "O PORTO", "DIÁRIO DE VESPER"][i], SERIF, (24, 24, 24), 20)
    d.line((4, 24, C - 4, 24), fill=(30, 30, 30))
    fit(d, (4, 27, C - 4, 52), ["TEMPESTADE SOLAR\nPREOCUPA", "CHUVA TODO O DIA", "NAVIO CONTINUA\nATRACADO", "TEMPESTADE SOLAR\nPREOCUPA"][i], BOLD, (24, 24, 24), 15)
    d.rectangle((6, 56, 62, 92), fill=(120, 116, 106))
    for y in range(58, 122, 5):
        d.line((68, y, C - 6 - (y * 7) % 11, y), fill=(110, 106, 98))
    for y in range(98, 122, 5):
        d.line((6, y, 62 - (y * 5) % 13, y), fill=(110, 106, 98))
    put(i, 6, im)
for i in range(4, 8):
    im, d = cell(i, 6, [(222, 170, 40), (60, 130, 170), (40, 40, 44), (232, 226, 210)][i - 4])
    if i == 4:
        fit(d, (6, 10, C - 6, 50), "LOTARIA", BOLD, (120, 20, 20), 28)
        fit(d, (6, 54, C - 6, 100), "00412", SERIF, (30, 20, 10), 40)
    elif i == 5:
        d.rectangle((0, 76, C, C), fill=(40, 70, 86)); d.polygon([(20, 76), (34, 40), (48, 76)], fill=(230, 226, 210)); d.rectangle((70, 54, 112, 76), fill=(150, 60, 40))
        fit(d, (6, 100, C - 6, 122), "Saudades do porto", ITAL, (240, 236, 220), 16)
    elif i == 6:
        fit(d, (10, 30, C - 10, 100), "06:47", BOLD, (210, 60, 40), 40)
    else:
        for y in range(16, 120, 12):
            d.line((10, y, C - 10, y), fill=(150, 160, 180))
    put(i, 6, im)
for i, col in enumerate([(196, 146, 80), (92, 52, 26), (238, 226, 196), (170, 32, 28), (40, 92, 60), (44, 66, 110), (24, 22, 22), (206, 200, 188)]):
    im, d = cell(i, 7, col)
    im = grime(im, 0.18, 8, i)
    if i in (0, 1):
        d = ImageDraw.Draw(im)
        for k in range(26):
            x, y = random.randint(0, C), random.randint(0, C)
            d.ellipse((x, y, x + 5, y + 3), fill=tuple(int(v * 0.75) for v in col))
    put(i, 7, im)
grime(atlas, 0.06, 6, 3).save(os.path.join(OUT, "goods_atlas.png"))

# ------------------------------------------------------------------ cartazes (4 x 2, 512 px)
S = 512
signs = Image.new("RGB", (S * 4, S * 2))


def lines(d, x0, x1, y, rows, f, fill, step):
    for a, b in rows:
        d.text((x0, y), a, font=f, fill=fill)
        if b:
            d.text((x1, y), b, font=f, fill=fill, anchor="ra")
        y += step


def sign(i, im):
    signs.paste(grime(im, 0.1, 32, 10 + i), ((i % 4) * S, (i // 4) * S))


im = Image.new("RGB", (S, S), (32, 40, 36)); d = ImageDraw.Draw(im)
fit(d, (40, 24, S - 40, 100), "Café Vesper", ITAL, (238, 230, 206), 64)
lines(d, 44, S - 44, 130, [("Café", "0,60"), ("Café duplo", "0,90"), ("Galão", "1,00"), ("Meia de leite", "1,00"), ("Pastel de nata", "1,10"), ("Torrada", "1,30"), ("Bolo de ontem", "0,47")], font(ITAL, 38), (226, 218, 196), 50)
sign(0, im)
im = Image.new("RGB", (S, S), (70, 20, 16)); d = ImageDraw.Draw(im)
d.rectangle((16, 16, S - 16, S - 16), outline=(206, 164, 80), width=8)
fit(d, (50, 60, S - 50, 220), "BAR", SERIF, (222, 182, 96), 170)
fit(d, (50, 230, S - 50, 300), "O ÚLTIMO TURNO", BOLD, (230, 214, 180), 50)
fit(d, (50, 330, S - 50, 460), "Fecha quando\nalguém sair.", ITAL, (230, 214, 180), 52)
sign(1, im)
im = Image.new("RGB", (S, S), (226, 232, 232)); d = ImageDraw.Draw(im)
d.rectangle((0, 0, S, 100), fill=(30, 90, 130))
fit(d, (20, 10, S - 20, 90), "LAVANDARIA", BOLD, (240, 240, 236), 70)
lines(d, 40, S - 40, 128, [("Lavar 38 min", "3,00"), ("Secar 38 min", "2,00"), ("Detergente", "0,50"), ("Nódoas", "volte ontem"), ("Fardas Meridian", "grátis")], font(REG, 36), (30, 50, 64), 56)
fit(d, (30, 420, S - 30, 500), "Não deixe roupa de outra pessoa.\nNão deixe outra pessoa.", BOLD, (170, 40, 36), 26)
sign(2, im)
im = Image.new("RGB", (S, S), (236, 234, 224)); d = ImageDraw.Draw(im)
d.rectangle((206, 40, 306, 300), fill=(34, 130, 80)); d.rectangle((126, 120, 386, 220), fill=(34, 130, 80))
fit(d, (30, 320, S - 30, 400), "Dormiu bem?", SERIF, (30, 60, 46), 70)
fit(d, (40, 410, S - 40, 480), "SOMNOL. Uma noite sem ontem.", REG, (60, 80, 70), 30)
sign(3, im)
im = Image.new("RGB", (S, S), (206, 180, 120)); d = ImageDraw.Draw(im)
d.ellipse((96, 40, 416, 360), fill=(168, 40, 34))
fit(d, (120, 130, 392, 270), "VESPER", SERIF, (240, 228, 200), 90)
fit(d, (30, 380, S - 30, 480), "O cigarro de quem espera.", ITAL, (60, 30, 20), 48)
sign(4, im)
im = Image.new("RGB", (S, S), (44, 34, 28)); d = ImageDraw.Draw(im)
d.rectangle((14, 14, S - 14, S - 14), outline=(190, 150, 80), width=6)
fit(d, (40, 40, S - 40, 150), "RELOJOARIA\nA HORA CERTA", SERIF, (222, 190, 120), 80)
lines(d, 50, S - 50, 190, [("Reparações", ""), ("Pilhas e correias", ""), ("Acertos à hora certa", ""), ("", ""), ("Pronto em", "38 s")], font(ITAL, 40), (228, 212, 176), 54)
sign(5, im)
im = Image.new("RGB", (S, S), (224, 218, 200)); d = ImageDraw.Draw(im)
fit(d, (20, 20, S - 20, 90), "O PORTO", SERIF, (20, 20, 20), 76)
d.line((20, 98, S - 20, 98), fill=(20, 20, 20), width=4)
fit(d, (20, 110, S - 20, 330), "NAVIO\nCONTINUA\nATRACADO", BOLD, (20, 20, 20), 80)
fit(d, (20, 360, S - 20, 480), "Autoridades: não há ninguém a bordo.\nNunca houve.", REG, (50, 50, 50), 28)
sign(6, im)
im = Image.new("RGB", (S, S), (200, 60, 44)); d = ImageDraw.Draw(im)
fit(d, (30, 50, S - 30, 250), "SORRIA", BOLD, (244, 234, 214), 130)
fit(d, (30, 270, S - 30, 460), "está a ser\nacompanhado", SERIF, (244, 234, 214), 72)
sign(7, im)
signs.save(os.path.join(OUT, "signs_atlas.png"))

# ------------------------------------------------------------------ chão e paredes
def tiles(name, a, b, n=4, size=512, gap=(60, 56, 50), seed=1):
    im = Image.new("RGB", (size, size), gap); d = ImageDraw.Draw(im); r = random.Random(seed); s = size // n
    for y in range(n):
        for x in range(n):
            c = a if (x + y) % 2 == 0 else b
            j = r.randint(-9, 9)
            d.rectangle((x * s + 1, y * s + 1, x * s + s - 2, y * s + s - 2), fill=tuple(max(0, min(255, v + j)) for v in c))
    for _ in range(26):
        x, y = r.randint(0, size), r.randint(0, size)
        d.line((x, y, x + r.randint(-40, 40), y + r.randint(-40, 40)), fill=tuple(int(v * 0.8) for v in a), width=1)
    grime(im, 0.16, 32, seed).save(os.path.join(OUT, name))


tiles("floor_cafe.png", (196, 184, 160), (92, 46, 38), seed=2)
tiles("floor_bar.png", (58, 40, 32), (30, 26, 26), seed=3)
tiles("floor_laundry.png", (168, 182, 178), (128, 150, 150), seed=4)
tiles("floor_pharmacy.png", (206, 208, 200), (190, 198, 190), seed=5)


def wallpaper(name, base, ink, kind, seed):
    im = Image.new("RGB", (512, 512), base); d = ImageDraw.Draw(im)
    if kind == "stripes":
        for x in range(0, 512, 64):
            d.rectangle((x, 0, x + 26, 512), fill=ink)
            d.line((x + 44, 0, x + 44, 512), fill=ink, width=2)
    else:
        for y in range(0, 512, 128):
            for x in range(0, 512, 128):
                ox = x + (64 if (y // 128) % 2 else 0)
                for dx in (0, -512):
                    cx, cy = ox + 32 + dx, y + 64
                    d.ellipse((cx - 20, cy - 40, cx + 20, cy + 40), outline=ink, width=4)
                    d.ellipse((cx - 8, cy - 18, cx + 8, cy + 18), fill=ink)
                    d.arc((cx - 46, cy - 30, cx - 6, cy + 30), 270, 90, fill=ink, width=3)
                    d.arc((cx + 6, cy - 30, cx + 46, cy + 30), 90, 270, fill=ink, width=3)
    im = im.filter(ImageFilter.GaussianBlur(0.8))
    d = ImageDraw.Draw(im); r = random.Random(seed)
    for _ in range(9):  # escorridos de humidade
        x = r.randint(0, 511); h = r.randint(60, 260)
        d.line((x, 0, x + r.randint(-3, 3), h), fill=tuple(int(v * 0.86) for v in base), width=r.randint(2, 7))
    grime(im, 0.2, 32, seed).save(os.path.join(OUT, name))


wallpaper("wall_cafe.png", (196, 170, 122), (176, 142, 92), "stripes", 21)
wallpaper("wall_bar.png", (58, 34, 30), (76, 44, 36), "damask", 22)
wallpaper("wall_clock.png", (96, 104, 82), (78, 86, 66), "damask", 23)
wallpaper("wall_tobacco.png", (150, 112, 66), (132, 94, 52), "stripes", 24)

# painel da máquina de lavar e da jukebox
im = Image.new("RGB", (512, 128), (206, 208, 204)); d = ImageDraw.Draw(im)
d.rectangle((14, 20, 150, 104), fill=(40, 60, 84)); fit(d, (22, 26, 142, 98), "38:00", BOLD, (240, 90, 60), 44)
for i in range(4):
    d.ellipse((180 + i * 50, 40, 216 + i * 50, 76), fill=(230, 230, 226), outline=(90, 90, 90), width=3)
    d.text((198 + i * 50, 92), ["frio", "40", "60", "90"][i], font=font(REG, 16), fill=(50, 50, 50), anchor="mm")
d.rectangle((410, 24, 490, 100), fill=(120, 122, 120)); d.rectangle((444, 40, 454, 84), fill=(20, 20, 20))
grime(im, 0.12, 16, 31).save(os.path.join(OUT, "washer_panel.png"))
im = Image.new("RGB", (256, 384), (60, 14, 12)); d = ImageDraw.Draw(im)
for i, c in enumerate([(230, 120, 30), (240, 190, 60), (200, 40, 50), (120, 40, 140)]):
    d.pieslice((10 + i * 14, 10 + i * 14, 246 - i * 14, 300), 180, 360, fill=c)
    d.rectangle((10 + i * 14, 150, 246 - i * 14, 374), fill=c)
d.rectangle((66, 100, 190, 230), fill=(20, 16, 20)); d.ellipse((84, 112, 172, 200), fill=(10, 10, 10), outline=(80, 80, 80), width=2); d.ellipse((118, 146, 138, 166), fill=(200, 50, 40))
for y in range(244, 366, 12):
    d.rectangle((68, y, 188, y + 6), fill=(236, 220, 180))
im.filter(ImageFilter.GaussianBlur(0.6)).save(os.path.join(OUT, "jukebox.png"))
print("texturas em", OUT)
