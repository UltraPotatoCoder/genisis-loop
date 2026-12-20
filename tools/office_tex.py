import numpy as np, random, math
from PIL import Image, ImageDraw, ImageFont, ImageFilter
OUT = "/tmp/gl/textures/office/"
rng = np.random.default_rng(412); random.seed(412)
F = "/usr/share/fonts/truetype/"
def font(name, size): return ImageFont.truetype(F + name, size)
sans = lambda s: font("dejavu/DejaVuSans.ttf", s)
sansb = lambda s: font("dejavu/DejaVuSans-Bold.ttf", s)
serif = lambda s: font("freefont/FreeSerif.ttf", s)
serifb = lambda s: font("freefont/FreeSerifBold.ttf", s)
mono = lambda s: font("dejavu/DejaVuSansMono.ttf", s)
hand = lambda s: font("freefont/FreeSerifItalic.ttf", s)
def noise(h, w, scale, amp=1.0):
    g = rng.normal(0, 1, (h // scale + 2, w // scale + 2))
    im = Image.fromarray(((g - g.min()) / (np.ptp(g) + 1e-6) * 255).astype(np.uint8)).resize((w + 2 * scale, h + 2 * scale), Image.BICUBIC)
    return (np.asarray(im, np.float32)[:h, :w] / 255.0 - 0.5) * amp
def save(a, name):
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).save(OUT + name)

# alcatifa: cinzento-azulado com pontinhos e manchas
c = np.array([0.30, 0.33, 0.38])
n = noise(256, 256, 1, 0.25) + noise(256, 256, 16, 0.12) + noise(256, 256, 64, 0.08)
save(c * (1 + n[..., None]), "carpet.png")
# teto falso: placas 60 cm com perfil metálico
T = 256; a = np.full((T, T, 3), 0.86) * (1 + noise(T, T, 1, 0.12)[..., None] + noise(T, T, 8, 0.06)[..., None])
holes = rng.integers(0, T, (900, 2)); 
for y, x in holes: a[y, x] *= 0.75
a[:4, :] = 0.62; a[-4:, :] = 0.62; a[:, :4] = 0.62; a[:, -4:] = 0.62
save(a, "ceiling_tiles.png")
# chão da receção: mosaico 40 cm bege/cinza
T = 256; a = np.zeros((T, T, 3)); base = np.array([0.72, 0.68, 0.6])
for i in range(2):
    for j in range(2):
        k = 1 + rng.uniform(-0.05, 0.05)
        a[i*128:(i+1)*128, j*128:(j+1)*128] = base * k
a *= (1 + noise(T, T, 4, 0.15)[..., None] + noise(T, T, 32, 0.08)[..., None])
for g in (0, 127, 128, 255): a[g, :] *= 0.55; a[:, g] *= 0.55
save(a, "lobby_tiles.png")
# parede pintada: verde-acinzentado de escritório antigo
T = 256; a = np.array([0.62, 0.66, 0.6]) * (1 + noise(T, T, 2, 0.06)[..., None] + noise(T, T, 48, 0.1)[..., None])
save(a, "office_wall.png")
# tampo laminado
W2, H2 = 512, 256; y, x = np.mgrid[0:H2, 0:W2].astype(np.float32)
g = np.sin((x + noise(H2, W2, 32, 40)) * 0.12) * 0.5 + 0.5
a = np.array([0.66, 0.55, 0.40]) * (0.85 + 0.15 * g[..., None]) * (1 + noise(H2, W2, 2, 0.06)[..., None])
save(a, "desk_laminate.png")

# ecrãs dos CRT: texto verde de terminal
lines_sets = [
 ["MERIDIAN LEDGER  v2.3.1", "TURNO: NOITE  06:47", "", "> SUJEITO 412 ......... SINC", "> MODELO PREVISTO: 38s", "> DESVIO: 0.003%", "> MEMORIAS INDEXADAS: 9.812.004", "", "ARQUIVAR? [S/N] _"],
 ["REGISTO DE MEMORIA #0412-B", "ORIGEM: VESPER / BLOCO 3", "ESTADO: ESTAVEL", "", "  ANO   EVENTO        CONF.", "  2031  MUDANCA CASA  0.41", "  2034  GENISIS       ----", "  ????  ----          ----", "", "ERRO: REGISTO NAO ENCONTRADO"],
 ["*** AVISO DO SISTEMA ***", "", "ELI, VAI PARA CASA.", "ELI, VAI PARA CASA.", "ELI, VAI PARA CASA.", "", "", "CARREGUE EM QUALQUER TECLA", "PARA CONTINUAR"],
 ["LEDGER > consultar marsh_e", "  nome .... MARSH, ELI", "  idade ... 34", "  funcao .. arquivista", "  iteracao  412", "  nota .... nao acordar", "", "LEDGER > _"],
]
for i, L in enumerate(lines_sets):
    im = Image.new("RGB", (320, 240), (4, 14, 6)); d = ImageDraw.Draw(im)
    f = mono(15)
    for k, t in enumerate(L):
        d.text((14, 12 + k * 22), t, font=f, fill=(90, 255, 120))
    a = np.asarray(im, np.float32) / 255
    a[::2] *= 0.72  # linhas de varrimento
    yy, xx = np.mgrid[0:240, 0:320]; vig = 1 - 0.45 * (((xx - 160) / 160) ** 2 + ((yy - 120) / 120) ** 2)
    a = a * vig[..., None] + np.array([0.0, 0.03, 0.01])
    Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.5)).save(OUT + f"crt_screen_{i}.png")

# teclado: teclas bege
im = Image.new("RGB", (256, 96), (186, 178, 160)); d = ImageDraw.Draw(im)
for r in range(5):
    for k in range(15):
        x0 = 6 + k * 16.4; y0 = 6 + r * 17
        d.rectangle([x0, y0, x0 + 13, y0 + 13], fill=(214, 207, 190), outline=(140, 132, 118))
im.save(OUT + "keyboard.png")

# quadros com esquemas eletrónicos (marcador azul/preto/vermelho em fundo branco)
def resistor(d, x, y, horiz, col):
    pts = [(x, y)]
    for i in range(6):
        if horiz: pts.append((x + 6 + i * 6, y + (-6 if i % 2 == 0 else 6)))
        else: pts.append((x + (-6 if i % 2 == 0 else 6), y + 6 + i * 6))
    pts.append((x + 42, y) if horiz else (x, y + 42))
    d.line(pts, fill=col, width=2)
def opamp(d, x, y, col):
    d.polygon([(x, y - 26), (x, y + 26), (x + 46, y)], outline=col)
    d.line([(x, y - 26), (x, y + 26), (x + 46, y), (x, y - 26)], fill=col, width=2)
    d.text((x + 4, y - 18), "-", fill=col, font=sans(14)); d.text((x + 4, y + 2), "+", fill=col, font=sans(14))
def cap(d, x, y, col):
    d.line([(x - 10, y), (x + 10, y)], fill=col, width=3); d.line([(x - 10, y + 7), (x + 10, y + 7)], fill=col, width=3)
def ground(d, x, y, col):
    for i, w in enumerate([12, 8, 4]): d.line([(x - w, y + i * 5), (x + w, y + i * 5)], fill=col, width=2)
def chip(d, x, y, w, h, label, col):
    d.rectangle([x, y, x + w, y + h], outline=col, width=2)
    for i in range(int(h // 14)):
        d.line([(x - 8, y + 8 + i * 14), (x, y + 8 + i * 14)], fill=col, width=2)
        d.line([(x + w, y + 8 + i * 14), (x + w + 8, y + 8 + i * 14)], fill=col, width=2)
    d.text((x + 6, y + h / 2 - 8), label, fill=col, font=hand(17))
boards = [
 ("BUFFER NEURAL — 38s", ["U1", "LEDGER-SYNC", "CLK 06:47"]),
 ("INTERFACE DE MEMÓRIA rev.C", ["MEM-IF", "ADC 24b", "ÂNCORA"]),
 ("SEAM DETECTOR (não ligar!)", ["DRIFT", "FILTRO", "412?"]),
]
for bi, (title, labels) in enumerate(boards):
    W, H = 768, 512
    im = Image.new("RGB", (W, H), (236, 238, 234)); d = ImageDraw.Draw(im)
    blue, black, red = (30, 50, 140), (25, 25, 30), (170, 30, 30)
    d.text((24, 16), title, fill=black, font=hand(32))
    d.line([(24, 56), (24 + len(title) * 14, 58)], fill=black, width=2)
    # traços e componentes
    for k in range(9):
        x = random.randint(40, W - 160); y = random.randint(90, H - 80)
        col = random.choice([blue, blue, black])
        kind = random.choice(["r", "r", "c", "op", "g"])
        if kind == "r": resistor(d, x, y, random.random() < 0.6, col); d.text((x + 8, y - 26), f"R{k} {random.choice(['10k','4k7','220','1M'])}", fill=col, font=hand(16))
        elif kind == "c": cap(d, x, y, col); d.text((x + 14, y - 8), f"C{k}", fill=col, font=hand(16))
        elif kind == "op": opamp(d, x, y, col)
        else: ground(d, x, y, col)
        x2 = x + random.choice([-1, 1]) * random.randint(40, 140); y2 = y + random.randint(-60, 60)
        d.line([(x, y), (x2, y), (x2, y2)], fill=col, width=2)
        d.ellipse([x2 - 3, y2 - 3, x2 + 3, y2 + 3], fill=col)
    chip(d, W - 230, 120, 110, 120, labels[0], black)
    chip(d, 120, 300, 120, 100, labels[1], blue)
    d.text((W - 300, H - 70), labels[2], fill=red, font=hand(30))
    d.ellipse([W - 320, H - 85, W - 130, H - 25], outline=red, width=3)
    d.line([(W - 360, 280), (W - 240, H - 90)], fill=red, width=3)
    d.text((40, H - 50), random.choice(["porque é que dá sempre 38?", "NÃO apagar — A.", "testar no turno da noite"]), fill=red, font=hand(22))
    a = np.asarray(im, np.float32) / 255 * (1 + noise(H, W, 64, 0.05)[..., None])
    save(a, f"board_schematic_{bi}.png")

# posters de memórias (marca Meridian Records)
def logo(d, cx, cy, r, col, width=4):
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=col, width=width)
    for k in (0.35, 0.7):
        d.ellipse([cx - r * k, cy - r, cx + r * k, cy + r], outline=col, width=max(1, width - 1))
    d.line([(cx, cy - r), (cx, cy + r)], fill=col, width=width)
    d.line([(cx - r, cy), (cx + r, cy)], fill=col, width=max(1, width - 2))
posters = [
 ((28, 40, 70), (226, 196, 120), "Guardamos o que importa.", "Cada memória, para sempre.", "photo"),
 ((120, 28, 30), (240, 225, 200), "O LEDGER lembra-se", "por si.", "brain"),
 ((22, 70, 66), (220, 235, 225), "Esqueceu-se?", "Nós não.", "eye"),
 ((210, 200, 175), (40, 40, 45), "38 SEGUNDOS", "à frente do amanhã.", "clock"),
]
for pi, (bg, fg, t1, t2, motif) in enumerate(posters):
    W, H = 384, 576
    im = Image.new("RGB", (W, H), bg); d = ImageDraw.Draw(im)
    cx, cy = W // 2, 230
    if motif == "photo":
        for k in range(3):
            ox, oy = -60 + k * 50, -40 + k * 25
            d.rectangle([cx + ox - 70, cy + oy - 55, cx + ox + 70, cy + oy + 55], fill=(235, 230, 215), outline=fg, width=3)
            d.rectangle([cx + ox - 58, cy + oy - 44, cx + ox + 58, cy + oy + 30], fill=tuple(int(v * 0.6) for v in fg))
            d.ellipse([cx + ox - 15, cy + oy - 30, cx + ox + 15, cy + oy], fill=bg)
    elif motif == "brain":
        for r in range(6):
            d.arc([cx - 110 + r * 12, cy - 90 + r * 10, cx + 110 - r * 12, cy + 90 - r * 10], 180 + r * 7, 360 - r * 5, fill=fg, width=4)
        for k in range(14):
            a = k / 14 * math.tau; d.line([(cx, cy), (cx + math.cos(a) * 130, cy + math.sin(a) * 100)], fill=fg, width=1)
        d.ellipse([cx - 14, cy - 14, cx + 14, cy + 14], fill=fg)
    elif motif == "eye":
        d.ellipse([cx - 130, cy - 60, cx + 130, cy + 60], outline=fg, width=6)
        d.ellipse([cx - 52, cy - 52, cx + 52, cy + 52], outline=fg, width=6)
        d.ellipse([cx - 22, cy - 22, cx + 22, cy + 22], fill=fg)
        logo(d, cx, cy, 52, fg, 2)
    else:
        d.ellipse([cx - 110, cy - 110, cx + 110, cy + 110], outline=fg, width=6)
        for k in range(12):
            a = k / 12 * math.tau; d.line([(cx + math.cos(a) * 92, cy + math.sin(a) * 92), (cx + math.cos(a) * 104, cy + math.sin(a) * 104)], fill=fg, width=4)
        d.line([(cx, cy), (cx + 0, cy - 80)], fill=fg, width=6)
        d.line([(cx, cy), (cx + 50, cy + 40)], fill=(180, 40, 30), width=3)
        d.text((cx - 20, cy + 30), "06:47", fill=fg, font=mono(14))
    def ctext(y, t, f):
        w = d.textlength(t, font=f); d.text(((W - w) / 2, y), t, fill=fg, font=f)
    ctext(390, t1, serifb(34 if len(t1) < 20 else 28)); ctext(436, t2, serif(28))
    logo(d, 60, H - 56, 20, fg, 3)
    d.text((92, H - 74), "MERIDIAN", fill=fg, font=sansb(20)); d.text((92, H - 50), "RECORDS", fill=fg, font=sans(16))
    a = np.asarray(im, np.float32) / 255 * (1 + noise(H, W, 2, 0.05)[..., None] + noise(H, W, 64, 0.08)[..., None])
    save(a, f"poster_memory_{pi}.png")

# logótipo da empresa (para a parede da receção e o letreiro)
W, H = 1024, 256
im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
logo(d, 128, 128, 96, (235, 238, 240, 255), 10)
d.text((262, 40), "MERIDIAN", fill=(235, 238, 240, 255), font=sansb(110))
d.text((268, 168), "R E C O R D S", fill=(235, 238, 240, 255), font=sans(56))
im.save(OUT + "meridian_logo.png")

# folha de plantas (cacho de folhas com alfa)
W, H = 256, 256
im = Image.new("RGBA", (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(im)
for k in range(26):
    x = random.randint(30, 226); y = random.randint(20, 236); L = random.randint(28, 54); ang = random.uniform(0, math.tau)
    g = random.randint(70, 130)
    pts = []
    for s in range(12):
        t = s / 11; w = math.sin(t * math.pi) * L * 0.32
        pts.append((t * L, w))
    pts += [(t, -w) for t, w in reversed(pts)]
    rot = [(x + px * math.cos(ang) - py * math.sin(ang), y + px * math.sin(ang) + py * math.cos(ang)) for px, py in pts]
    d.polygon(rot, fill=(25, g, 40, 255))
    d.line([rot[0], (x + L * math.cos(ang), y + L * math.sin(ang))], fill=(20, g - 30, 30, 255), width=1)
im.save(OUT + "plant_leaves.png")

# LEDs do servidor
W, H = 128, 256
im = Image.new("RGB", (W, H), (18, 18, 20)); d = ImageDraw.Draw(im)
for r in range(16):
    y = 6 + r * 16
    d.rectangle([4, y, W - 4, y + 12], fill=(32, 32, 36), outline=(50, 50, 55))
    for k in range(5):
        col = random.choice([(40, 255, 80), (40, 255, 80), (255, 170, 40), (60, 60, 60), (255, 40, 40)])
        d.rectangle([10 + k * 9, y + 4, 14 + k * 9, y + 8], fill=col)
    d.rectangle([70, y + 3, W - 10, y + 9], fill=(12, 12, 14))
im.save(OUT + "server_front.png")
# gavetas do arquivo
W, H = 128, 256
im = Image.new("RGB", (W, H), (120, 124, 128)); d = ImageDraw.Draw(im)
for r in range(4):
    y = 4 + r * 63
    d.rectangle([4, y, W - 4, y + 58], fill=(132, 136, 140), outline=(80, 82, 86), width=2)
    d.rectangle([48, y + 10, 80, y + 18], fill=(70, 72, 76)); d.rectangle([52, y + 24, 76, y + 34], fill=(230, 225, 205))
    d.text((54, y + 24), random.choice(["A-F", "G-L", "M-R", "S-Z", "412"]), fill=(30, 30, 30), font=mono(9))
im.save(OUT + "filing_cabinet.png")
print("ok")
