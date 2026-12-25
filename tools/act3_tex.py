#!/usr/bin/env python3
"""Texturas do Ato 3 (Cidade Exterior): betão de cofragem, terrazzo, torres, ecrãs do Ledger, letreiros (4x8) e cartazes (4x2).
Uso: python3 tools/act3_tex.py [pasta_do_projeto]"""
import os, random, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter, ImageFont

P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
OUT = os.path.join(P, "textures", "act3")
os.makedirs(OUT, exist_ok=True)
random.seed(949)
BOLD, REG, SERIF, ITAL, MONO = "LiberationSans-Bold", "LiberationSans-Regular", "LiberationSerif-Bold", "LiberationSerif-Italic", "DejaVuSansMono-Bold"
WHITE, INK, RED, GREY, PALE = (222, 226, 226), (20, 23, 26), (176, 34, 32), (112, 120, 124), (190, 198, 200)


def font(name, size):
    for d in (os.path.join(P, "fonts"), "/usr/share/fonts/truetype/liberation", "/usr/share/fonts/truetype/dejavu"):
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
    x, anchor = (x0, "lm") if align == "left" else ((x0 + x1) / 2, "mm")
    d.multiline_text((x, (y0 + y1) / 2), text, font=f, fill=fill, anchor=anchor, spacing=2, align=align)


def cloud(size, scale, seed):
    """Manchas suaves que se repetem sem costura."""
    r = random.Random(seed)
    w, h = size
    nw, nh = max(2, w // scale), max(2, h // scale)
    n = Image.new("L", (nw, nh))
    n.putdata([r.randint(0, 255) for _ in range(nw * nh)])
    big = Image.new("L", (nw * 3, nh * 3))
    for i in range(3):
        for j in range(3):
            big.paste(n, (i * nw, j * nh))
    return big.resize((w * 3, h * 3), Image.BICUBIC).filter(ImageFilter.GaussianBlur(scale / 3)).crop((w, h, 2 * w, 2 * h))


def shade(im, k, lo):
    k = k.point(lambda v: lo + v * (255 - lo) // 255)
    return ImageChops.multiply(im.convert("RGB"), Image.merge("RGB", (k, k, k)))


def grain(im, amount=26):
    return shade(im, Image.effect_noise(im.size, 60), 255 - amount)


# ---------------------------------------------------------------- betão com as marcas das tábuas (cada tábua com o seu tom)
S = 512
base = Image.new("RGB", (S, S), (188, 192, 192))
d = ImageDraw.Draw(base)
for i in range(8):
    v = random.randint(-13, 11)
    d.rectangle((0, i * 64, S, i * 64 + 63), fill=(186 + v, 190 + v, 190 + v))
base = shade(base, cloud((S, S), 40, 1), 176)
veins = Image.effect_noise((S // 32, S), 90).resize((S, S), Image.BICUBIC)  # veio da madeira, ao longo da tábua
base = shade(base, veins, 222)
d = ImageDraw.Draw(base)
for i in range(8):
    y = i * 64
    d.line((0, y, S, y), fill=(108, 113, 114), width=2)
    d.line((0, y + 2, S, y + 2), fill=(206, 210, 210), width=1)
    x = (i * 197) % S
    d.line((x, y, x, y + 63), fill=(120, 125, 126), width=2)
for x in (96, 352):
    for y in (96, 352):
        d.ellipse((x - 9, y - 9, x + 9, y + 9), fill=(112, 116, 117))
        d.ellipse((x - 7, y - 6, x + 7, y + 8), fill=(70, 74, 76))
stain = Image.new("L", (S, S), 255)
sd = ImageDraw.Draw(stain)
for x in (96, 352):
    for y in (96, 352):
        sd.polygon([(x - 6, y), (x + 6, y), (x + 3, y + 130), (x - 2, y + 130)], fill=196)
grain(ImageChops.multiply(base, Image.merge("RGB", [stain.filter(ImageFilter.GaussianBlur(5))] * 3)), 30).save(os.path.join(OUT, "concrete_board.png"))

# terrazzo cinzento polido
im = Image.new("RGB", (S, S), (158, 164, 166))
d = ImageDraw.Draw(im)
for _ in range(2600):
    x, y, r = random.randint(0, S), random.randint(0, S), random.uniform(1, 5)
    c = random.choice([(206, 210, 210), (96, 102, 106), (128, 134, 138), (182, 186, 186), (62, 66, 70), (150, 92, 86)])
    pts = [(x + random.uniform(-r, r), y + random.uniform(-r, r)) for _ in range(5)]
    for ox in (-S, 0, S):
        for oy in (-S, 0, S):
            if -8 < x + ox < S + 8 and -8 < y + oy < S + 8:
                d.polygon([(px + ox, py + oy) for px, py in pts], fill=c)
d.rectangle((0, 0, S - 1, 1), fill=(84, 88, 90)); d.rectangle((0, 0, 1, S - 1), fill=(84, 88, 90))
grain(shade(im, cloud((S, S), 64, 2), 214), 16).save(os.path.join(OUT, "terrazzo.png"))

# lajes grandes da praça, molhadas
im = Image.new("RGB", (S, S), (136, 142, 144))
d = ImageDraw.Draw(im)
for i in range(2):
    for j in range(2):
        v = random.randint(-10, 10)
        d.rectangle((i * 256, j * 256, i * 256 + 255, j * 256 + 255), fill=(136 + v, 142 + v, 144 + v))
for k in (0, 256):
    d.rectangle((k, 0, k + 3, S), fill=(66, 70, 72)); d.rectangle((0, k, S, k + 3), fill=(66, 70, 72))
grain(shade(im, cloud((S, S), 50, 3), 150), 34).save(os.path.join(OUT, "slabs.png"))

# torres: grelha de janelas todas iguais, quase todas apagadas (cor e emissão)
W, H = 512, 512
col, emi = Image.new("RGB", (W, H), (150, 156, 158)), Image.new("RGB", (W, H), (0, 0, 0))
dc, de = ImageDraw.Draw(col), ImageDraw.Draw(emi)
for r in range(16):
    dc.rectangle((0, r * 32, W, r * 32 + 5), fill=(176, 181, 182)); dc.rectangle((0, r * 32 + 5, W, r * 32 + 8), fill=(92, 97, 99))
    for c in range(16):
        x, y = c * 32 + 7, r * 32 + 11
        dc.rectangle((x, y, x + 18, y + 16), fill=(44, 52, 58))
        if (r * 16 + c * 7) % 38 == 6 or random.random() < 0.05:
            tone = random.choice([(206, 228, 236), (168, 200, 214), (214, 214, 196)])
            dc.rectangle((x, y, x + 18, y + 16), fill=tone); de.rectangle((x, y, x + 18, y + 16), fill=tone)
            de.rectangle((x + 8, y + 5, x + 11, y + 16), fill=tuple(v // 4 for v in tone))  # alguém à janela, a olhar
grain(shade(col, cloud((W, H), 60, 4), 170), 24).save(os.path.join(OUT, "tower_color.png"))
emi.save(os.path.join(OUT, "tower_emission.png"))

# ---------------------------------------------------------------- ecrãs (atlas 2x2, 512x384 cada)
SW, SH = 512, 384
scr = Image.new("RGB", (SW * 2, SH * 2), (4, 8, 9))
CY, DIM, HOT = (150, 226, 226), (64, 112, 116), (236, 70, 56)


def screen(i, draw):
    im = Image.new("RGB", (SW, SH), (5, 13, 15))
    draw(ImageDraw.Draw(im))
    k = Image.new("L", (SW, SH), 255)
    kd = ImageDraw.Draw(k)
    for y in range(0, SH, 4):
        kd.line((0, y, SW, y), fill=170)
    scr.paste(ImageChops.multiply(im, Image.merge("RGB", (k, k, k))), ((i % 2) * SW, (i // 2) * SH))


def status(d):
    fit(d, (24, 18, SW - 24, 62), "ESTADO DO LEDGER", MONO, CY, 34, "left")
    d.line((24, 70, SW - 24, 70), fill=DIM, width=3)
    for k, (a, b, c) in enumerate([("INSTÂNCIAS SOMBRA", "8 214 903 117", CY), ("ORIGINAIS", "0", HOT), ("PRÓXIMA SINCRONIZAÇÃO", "06:47", CY), ("OBSERVADOR", "NENHUM", HOT)]):
        y = 92 + k * 70
        fit(d, (24, y, SW - 24, y + 24), a, MONO, DIM, 20, "left"); fit(d, (24, y + 24, SW - 24, y + 62), b, MONO, c, 34, "left")


def citymap(d):
    fit(d, (24, 14, SW - 24, 44), "VESPER  ·  SETOR 412", MONO, CY, 24, "left")
    r = random.Random(3)
    for i in range(12):
        for s in (0, 1):
            x = 28 + i * 38
            d.rectangle((x, 74 + s * 160, x + 30, 74 + s * 160 + r.randint(50, 96)), outline=DIM, width=2)
    d.rectangle((24, 184, SW - 24, 222), outline=CY, width=2)
    d.ellipse((270, 194, 288, 212), fill=HOT)
    d.line((60, 203, 262, 203), fill=HOT, width=2)
    fit(d, (24, 344, SW - 24, 374), "SUJEITO: MARSH, E.   DESVIO: 0,38 %", MONO, DIM, 20, "left")


def forecast(d):
    fit(d, (24, 14, SW - 24, 44), "O QUE ELE VAI FAZER A SEGUIR", MONO, CY, 24, "left")
    pts = [(24 + i * 6, 200 + int(60 * random.uniform(-1, 1) * (1 - i / 90))) for i in range(78)]
    d.line(pts, fill=CY, width=3)
    d.line((262, 60, 262, 330), fill=HOT, width=2)
    fit(d, (270, 60, SW - 20, 86), "AGORA", MONO, HOT, 20, "left"); fit(d, (24, 340, SW - 24, 372), "PRÓXIMOS 38 SEGUNDOS: CERTEZA 100 %", MONO, DIM, 20, "left")


def roster(d):
    fit(d, (24, 14, SW - 24, 44), "TURNO DA NOITE", MONO, CY, 26, "left")
    for k in range(9):
        n = [87, 112, 164, 203, 249, 288, 331, 379, 412][k]
        fit(d, (24, 60 + k * 34, SW - 24, 88 + k * 34), "OPERADOR %03d   MARSH, E.   %s" % (n, "PRESENTE" if n != 412 else "A OLHAR"), MONO, HOT if n == 412 else CY if k % 2 else DIM, 20, "left")


for i, f in enumerate((status, citymap, forecast, roster)):
    screen(i, f)
scr.save(os.path.join(OUT, "screens.png"))

# frente das estantes do Ledger: gavetas pretas com luzinhas (cor e emissão)
col, emi = Image.new("RGB", (256, 512), (17, 20, 22)), Image.new("RGB", (256, 512), (0, 0, 0))
dc, de = ImageDraw.Draw(col), ImageDraw.Draw(emi)
for r in range(16):
    y = r * 32
    dc.rectangle((4, y + 2, 251, y + 29), fill=(30, 34, 37)); dc.line((4, y + 2, 251, y + 2), fill=(66, 72, 76))
    dc.rectangle((12, y + 9, 58, y + 22), fill=(120, 126, 126)); dc.text((15, y + 9), "%03d" % (r * 26 + 6), font=font(MONO, 12), fill=INK)
    for c in range(14):
        if random.random() < 0.6:
            t = (110, 230, 226) if random.random() < 0.93 else (240, 60, 44)
            de.rectangle((76 + c * 12, y + 13, 80 + c * 12, y + 17), fill=t); dc.rectangle((76 + c * 12, y + 13, 80 + c * 12, y + 17), fill=t)
grain(col, 20).save(os.path.join(OUT, "ledger_front.png")); emi.save(os.path.join(OUT, "ledger_emission.png"))

# ---------------------------------------------------------------- letreiros
CW, CH = 256, 128
signs = Image.new("RGB", (CW * 4, CH * 8), GREY)


def text(main, sub="", fg=WHITE, bar=None, face=BOLD, subface=REG):
    def go(d):
        x = 22 if bar else 12
        if bar:
            d.rectangle((0, 0, 11, CH), fill=bar)
        fit(d, (x, 10, CW - 12, 82 if sub else CH - 12), main, face, fg, 60, "left")
        if sub:
            fit(d, (x, 86, CW - 12, 118), sub, subface, fg, 22, "left")
    return go


def plaque(d):
    d.rectangle((5, 5, CW - 6, CH - 6), outline=(112, 90, 50), width=2)
    fit(d, (14, 12, CW - 14, 56), "GENISIS", SERIF, (44, 34, 18), 40)
    fit(d, (14, 58, CW - 14, 90), "lançado no Dia 949 do Drift", SERIF, (44, 34, 18), 20)
    fit(d, (14, 92, CW - 14, 116), "para que ninguém ficasse sozinho", ITAL, (70, 54, 28), 17)


def arrow(main, right=True):
    def go(d):
        fit(d, (12, 12, CW - 78, CH - 12), main, BOLD, WHITE, 40, "left")
        x = CW - 62
        p = [(x, 54), (x + 26, 54), (x + 26, 38), (x + 50, 64), (x + 26, 90), (x + 26, 74), (x, 74)]
        d.polygon(p if right else [(2 * x + 50 - a, b) for a, b in p], fill=RED)
    return go


def badge(d):
    d.rectangle((0, 0, CW, 30), fill=RED)
    fit(d, (10, 2, CW - 10, 28), "MERIDIAN RECORDS", BOLD, WHITE, 22)
    face = Image.open(os.path.join(P, "textures", "faces", "face_male_01.png")).convert("L").resize((64, 78))
    d._image.paste(Image.merge("RGB", (face, face, face)), (14, 40))
    fit(d, (92, 36, CW - 10, 98), "87", BOLD, INK, 66)
    fit(d, (92, 98, CW - 10, 120), "VESPER", REG, INK, 20)


DARK, MID = (38, 43, 47), (92, 100, 104)
for i, (bg, fn) in enumerate([
        (DARK, text("OBSERVAÇÃO", "Turno da noite", bar=RED)), (DARK, text("LEDGER", "Só com crachá", bar=RED)), (DARK, text("REFEITÓRIO", "Aberto 38 minutos", bar=PALE)), (DARK, text("DORMITÓRIOS", "Operadores 001 a 412", bar=PALE)),
        (DARK, text("SUPERVISOR", "Aurel", bar=RED)), ((178, 150, 92), plaque), (WHITE, text("L1", "", INK)), (WHITE, text("L2", "", INK)),
        (DARK, arrow("Praça")), (DARK, arrow("Praça", False)), (DARK, arrow("Observação")), (DARK, arrow("Observação", False)),
        (WHITE, badge), (INK, text("EM DIRETO", "Câmara 412", (232, 60, 48))), (RED, text("SILÊNCIO", "Ele está a acordar")), (WHITE, text("412", "", INK)),
        (DARK, text("CIDADE\nEXTERIOR", "")), (MID, text("SETOR 4", "Residências", INK)), (MID, text("SETOR 1", "Observação", INK)), (WHITE, text("NÃO PARE", "A praça está a ver", RED)),
        (WHITE, text("SOPA", "a mesma", INK)), (WHITE, text("CHÁ", "sem açúcar", INK)), (DARK, text("SAÍDA", "não está atribuída", (240, 160, 70))), (DARK, text("CÂMARA\nLIGADA", "", (232, 60, 48))),
        (WHITE, text("87", "Aurel", INK)), (WHITE, text("411", "", INK)), (WHITE, text("413", "reservado", RED)), (DARK, text("L0: SEM\nOBSERVADOR", "", (232, 60, 48), face=MONO)),
        (DARK, text("ESTAÇÃO DE\nOBSERVAÇÃO", "")), (WHITE, text("06:47", "Sincronização", RED)), (INK, text("ESTÁS A VER", "ou a ser visto", (150, 226, 226), face=MONO)), (WHITE, text("Bloco 14", "", INK))]):
    im = Image.new("RGB", (CW, CH), bg)
    fn(ImageDraw.Draw(im))
    signs.paste(grain(shade(im, cloud((CW, CH), 16, 40 + i), 214), 20), ((i % 4) * CW, (i // 4) * CH))
signs.save(os.path.join(OUT, "signs_atlas.png"))

# ---------------------------------------------------------------- cartazes ao alto: em baixo, os mesmos depois da sincronização
PW, PH = 256, 384
posters = Image.new("RGB", (PW * 4, PH * 2), WHITE)


def eye(d, y, iris, lid=0):
    d.polygon([(28, y), (80, y - 44 + lid), (128, y - 56 + lid), (176, y - 44 + lid), (228, y), (176, y + 44), (128, y + 56), (80, y + 44)], fill=WHITE, outline=INK, width=5)
    d.ellipse((88, y - 40, 168, y + 40), fill=iris); d.ellipse((110, y - 18, 146, y + 18), fill=INK); d.ellipse((132, y - 20, 144, y - 8), fill=WHITE)


def p_eye(line, iris):
    def go(d):
        eye(d, 130, iris)
        fit(d, (16, 220, PW - 16, 320), line, BOLD, INK, 38, "left"); d.rectangle((16, 334, 76, 340), fill=RED); fit(d, (16, 346, PW - 16, 374), "Cidade Exterior", REG, INK, 18, "left")
    return go


def p_bed(line, sub):
    def go(d):
        for k in range(5):
            y = 40 + k * 40
            d.rectangle((40, y, PW - 40, y + 14), fill=INK if k != 2 else RED); d.ellipse((46, y - 15, 64, y + 3), fill=INK if k != 2 else RED)
        fit(d, (16, 246, PW - 16, 324), line, BOLD, INK, 34, "left"); fit(d, (16, 334, PW - 16, 372), sub, ITAL, INK, 20, "left")
    return go


def p_line(line, sub, n):
    def go(d):
        d.rectangle((0, 0, PW, PH), fill=RED)
        for k in range(9):
            x = 26 + (k % 3) * 74; y = 34 + (k // 3) * 66
            c = WHITE if k != n else INK
            d.ellipse((x + 14, y, x + 38, y + 24), fill=c); d.rectangle((x + 8, y + 28, x + 44, y + 54), fill=c)
        fit(d, (16, 244, PW - 16, 326), line, BOLD, WHITE, 36, "left"); fit(d, (16, 334, PW - 16, 372), sub, ITAL, WHITE, 20, "left")
    return go


def p_face(line, sub, cross):
    def go(d):
        face = Image.open(os.path.join(P, "textures", "faces", "face_male_01.png")).convert("L").resize((200, 226))
        d._image.paste(Image.merge("RGB", [face.point(lambda v: 255 if v > 118 else 190 if v > 84 else 40)] * 3), (28, 18))
        if cross:
            d.rectangle((28, 86, 228, 122), fill=RED)
        fit(d, (16, 254, PW - 16, 326), line, BOLD, INK, 34, "left"); fit(d, (16, 334, PW - 16, 372), sub, ITAL, RED, 20, "left")
    return go


for i, fn in enumerate([p_eye("OLHAR\nÉ CUIDAR.", (70, 96, 104)), p_bed("38 MINUTOS\nCHEGAM.", "Descanse em linha."), p_line("CADA UM\nNO SEU LUGAR.", "O turno nunca acaba.", 4), p_face("ELE CONTA\nCONSIGO.", "Sujeito 412", False),
                        p_eye("NÃO OLHES\nPARA TRÁS.", RED), p_bed("ESTA CAMA\nÉ A TUA.", "Já estás deitado."), p_line("FALTA UM.", "És tu.", 8), p_face("TU CONTAS\nCONNOSCO.", "Operador 412", True)]):
    im = Image.new("RGB", (PW, PH), WHITE)
    fn(ImageDraw.Draw(im))
    posters.paste(grain(shade(im, cloud((PW, PH), 24, 80 + i), 212), 22), ((i % 4) * PW, (i // 4) * PH))
posters.save(os.path.join(OUT, "posters.png"))
print("texturas do Ato 3:", len([f for f in os.listdir(OUT) if f.endswith(".png")]))
