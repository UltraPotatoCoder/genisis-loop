#!/usr/bin/env python3
"""Texturas dos funcionários: cartão da Meridian e folha de relatório. Uso: office_people_tex.py [pasta_do_projeto]"""
import os, random, sys
from PIL import Image, ImageDraw, ImageFont
P = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(os.path.abspath(__file__)), "..")
B = os.path.join(P, "fonts/LiberationSans-Bold.ttf")
R = os.path.join(P, "fonts/LiberationSans-Regular.ttf")
random.seed(412)

im = Image.new("RGB", (128, 176), (226, 220, 200)); d = ImageDraw.Draw(im)
d.rectangle([0, 0, 128, 34], fill=(150, 36, 32))
d.text((64, 17), "MERIDIAN", font=ImageFont.truetype(B, 20), fill=(240, 232, 212), anchor="mm")
d.rectangle([34, 46, 94, 118], fill=(150, 150, 142))
d.ellipse([50, 54, 78, 86], fill=(74, 66, 60)); d.pieslice([40, 88, 88, 140], 180, 360, fill=(74, 66, 60))
d.rectangle([0, 119, 128, 124], fill=(226, 220, 200))
d.text((64, 136), "GENISIS", font=ImageFont.truetype(R, 15), fill=(60, 55, 50), anchor="mm")
for i in range(26):
    x = 18 + i * 3.6
    if random.random() < .7: d.rectangle([x, 150, x + random.choice([1, 2]), 167], fill=(30, 28, 26))
im.save(os.path.join(P, "textures/office/badge.png"))

im = Image.new("RGB", (256, 352), (222, 216, 196)); d = ImageDraw.Draw(im)
d.text((20, 18), "MERIDIAN RECORDS", font=ImageFont.truetype(B, 15), fill=(150, 36, 32))
d.text((20, 40), "Relatório de turno · GENISIS", font=ImageFont.truetype(R, 13), fill=(50, 46, 42))
d.line([20, 62, 236, 62], fill=(60, 55, 50), width=2)
y = 76
while y < 320:
    w = random.randint(120, 212)
    d.rectangle([20, y, 20 + w, y + 4], fill=(70, 66, 60) if random.random() > .12 else (20, 18, 18))
    y += 11 if random.random() > .15 else 24
im.save(os.path.join(P, "textures/office/report.png"))
