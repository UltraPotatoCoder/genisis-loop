"""A cara do Eli para cartazes e crachás: a textura do jogo com o cabelo dele por cima (no jogo o cabelo é uma malha)."""
import os
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))


def eli_face(w, h):
    """Imagem em tons de cinzento, w x h, com o mesmo corte de cabelo do modelo."""
    s = 4
    face = Image.open(os.path.join(HERE, "..", "textures", "faces", "man_3.png")).convert("L")
    im = Image.new("L", (100 * s, 118 * s), 176)
    im.paste(face.resize((76 * s, 96 * s), Image.BICUBIC), (12 * s, 16 * s))
    d = ImageDraw.Draw(im)
    d.polygon([(x * s, y * s) for x, y in [(0, 118), (0, 0), (100, 0), (100, 118), (62, 118), (76, 100), (86, 74), (88, 44), (84, 32), (16, 32), (12, 44), (14, 74), (24, 100), (38, 118)]], fill=176)
    d.polygon([(x * s, y * s) for x, y in [(10, 62), (6, 36), (14, 16), (32, 5), (50, 2), (68, 5), (86, 16), (94, 36), (90, 62), (85, 58), (82, 37), (72, 34), (28, 34), (18, 37), (15, 58)]], fill=30)
    return im.resize((w, h), Image.LANCZOS)
