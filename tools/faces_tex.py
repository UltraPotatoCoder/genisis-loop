#!/usr/bin/env python3
"""Caras dos NPCs: recorta as fotos de textures/new/faces/ (fora do git), endireita-as pelos olhos, estica-as para
encherem a frente da cabeça low-poly e reduz tudo a 32x32 com poucas cores, como uma textura de PS2.

À volta da cara fica a cor média da pele. O canto da imagem é essa cor, e tools/face_book.gd usa-a no resto do corpo.
Para juntar uma cara: põe a foto na pasta, mede os pontos na imagem original e acrescenta uma linha a FACES.

    python3 tools/faces_tex.py [tamanho]
"""
import glob, io, math, os, sys
import numpy as np
from PIL import Image, ImageCms, ImageFilter, ImageOps

P = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SIZE = int(sys.argv[1]) if len(sys.argv) > 1 else 32
COLORS = 32
EYES_V, CHIN_V = 0.45, 0.95   # onde ficam os olhos e o queixo na textura (iguais em todas)
WIDTH = 0.92                  # largura da cara na textura

# nome: olho esquerdo, olho direito, queixo (y), lados da cara (x), largura em que os pontos foram medidos
FACES = {
    "man_1": ((437, 121), (489, 120), 208, (410, 524), 933),
    "man_2": ((477, 168), (560, 167), 342, (420, 598), 913),
    "man_3": ((400, 145), (454, 143), 245, (370, 487), 829),
    "man_4": ((391, 154), (448, 155), 267, (357, 481), 823),
    "girl_1": ((1144, 386), (1275, 391), 610, (1072, 1333), 2352),
    "girl_2": ((1039, 341), (1160, 340), 567, (982, 1240), 2352),
    "girl_3": ((1138, 378), (1256, 369), 570, (1085, 1312), 2352),
    "girl_4": ((460, 157), (521, 151), 250, (436, 560), 835),
}


def photo(name):
    im = ImageOps.exif_transpose(Image.open(glob.glob(os.path.join(P, "textures/new/faces", name + ".*"))[0]))
    icc = im.info.get("icc_profile")
    im = im.convert("RGB")
    if icc:
        im = ImageCms.profileToProfile(im, ImageCms.ImageCmsProfile(io.BytesIO(icc)), ImageCms.createProfile("sRGB"))
    return im


def make(name, size=SIZE, path=None):
    el, er, chin, (x0, x1), ref = FACES[name]
    im = photo(name)
    k = im.width / ref
    tilt = math.atan2(er[1] - el[1], er[0] - el[0])
    ex = np.array([math.cos(tilt), math.sin(tilt)])
    ey = np.array([-ex[1], ex[0]])
    eye_y = (el[1] + er[1]) / 2
    w = (x1 - x0) / WIDTH                          # píxeis da foto por largura da textura
    h = (chin - eye_y) / (CHIN_V - EYES_V)
    mid = np.array([(x0 + x1) / 2, eye_y + ((x0 + x1) - (el[0] + er[0])) / 2 * math.tan(tilt)])
    big = 512
    o = (mid - ex * w * 0.5 - ey * h * EYES_V) * k
    a, b = ex * w / big * k, ey * h / big * k
    if max(w, h) * k > big * 1.5:                 # as fotos grandes são reduzidas antes, para não ficarem serrilhadas
        f = max(w, h) * k / big
        im = im.resize((round(im.width / f), round(im.height / f)), Image.LANCZOS)
        o, a, b = o / f, a / f, b / f
    face = im.transform((big, big), Image.AFFINE, (a[0], b[0], o[0], a[1], b[1], o[1]), Image.BICUBIC)

    px = np.asarray(face, np.float32)
    v, u = np.mgrid[0:big, 0:big] / big
    # pele: testa e maçãs do rosto, longe do cabelo, da barba e da boca
    spots = (((u - 0.5) / 0.16) ** 2 + ((v - 0.29) / 0.05) ** 2 < 1) | ((np.abs(np.abs(u - 0.5) - 0.24) < 0.07) & (np.abs(v - 0.61) < 0.05))
    skin = np.median(px[spots], axis=0)
    # contorno da cara: em baixo segue o queixo, em cima a linha do cabelo
    ry = np.where(v > 0.56, 0.41, 0.42)
    d = np.sqrt(np.abs((u - 0.5) / 0.45) ** 2.3 + np.abs((v - 0.56) / ry) ** 2.3)
    m = np.clip((1.0 - d) / 0.16, 0, 1)
    m = (m * m * (3 - 2 * m))[..., None]
    px = skin + (px - skin) * m
    out = Image.fromarray(px.clip(0, 255).astype(np.uint8)).resize((size, size), Image.BOX)
    out = out.filter(ImageFilter.UnsharpMask(0.8, 70, 0))
    out = out.quantize(COLORS if size <= SIZE else 48, Image.MEDIANCUT, dither=Image.NONE).convert("RGB")
    # o rebordo tem de ser exatamente a cor da pele
    q = np.array(out)
    s = np.asarray(Image.fromarray((m[..., 0] * 255).astype(np.uint8)).resize((size, size), Image.BOX))
    q[s < 6] = skin.astype(np.uint8)
    Image.fromarray(q).save(path or os.path.join(P, "textures/faces", name + ".png"))
    print(name, "pele", tuple(int(c) for c in skin))
    return Image.fromarray(q)


if __name__ == "__main__":
    for n in FACES:
        make(n)
    make("man_3", 64, os.path.join(P, "tools/eli_face.png"))  # maior, para os cartazes e o crachá (tools/eli_face.py)
