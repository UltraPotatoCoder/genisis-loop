from PIL import Image, ImageDraw, ImageFont, ImageFilter
import math, random
S=512; C=S/2
def face(path, bg, ink, accent, label, sub, roman=False, seed=1):
    random.seed(seed)
    im=Image.new('RGB',(S,S),bg); d=ImageDraw.Draw(im)
    # leve sujidade / amarelado nas bordas
    for r in range(256,180,-2):
        k=(256-r)/76
        col=tuple(int(c*(1-0.10*(1-k))) for c in bg)
        d.ellipse([C-r,C-r,C+r,C+r],fill=col)
    d.ellipse([C-180,C-180,C+180,C+180],fill=bg)
    for i in range(60):
        a=math.radians(i*6); big=i%5==0
        r0=228 if big else 238; r1=250
        w=7 if big else 3
        d.line([C+r0*math.sin(a),C-r0*math.cos(a),C+r1*math.sin(a),C-r1*math.cos(a)],fill=ink,width=w)
    f=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSerif-Bold.ttf',54 if not roman else 44)
    rom=['XII','I','II','III','IIII','V','VI','VII','VIII','IX','X','XI']
    for h in range(12):
        a=math.radians(h*30); t=rom[h] if roman else str(12 if h==0 else h)
        x=C+190*math.sin(a); y=C-190*math.cos(a)
        d.text((x,y),t,font=f,fill=ink,anchor='mm')
    fs=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',26)
    d.text((C,C-82),label,font=fs,fill=accent,anchor='mm')
    fs2=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',17)
    d.text((C,C+86),sub,font=fs2,fill=ink,anchor='mm')
    # manchas
    ov=Image.new('L',(S,S),0); od=ImageDraw.Draw(ov)
    for _ in range(40):
        x,y=random.randint(40,470),random.randint(40,470); r=random.randint(4,22)
        od.ellipse([x-r,y-r,x+r,y+r],fill=random.randint(8,22))
    ov=ov.filter(ImageFilter.GaussianBlur(8))
    im=Image.composite(Image.new('RGB',(S,S),(120,100,60)),im,ov)
    im.save(path)
face('/tmp/gl/textures/clocks/face_home.png',(232,224,200),(30,28,26),(140,30,25),'VESPER','QUARTZ',seed=3)
face('/tmp/gl/textures/clocks/face_meridian.png',(236,238,234),(24,30,34),(20,110,105),'MERIDIAN','RECORDS',seed=7)
face('/tmp/gl/textures/clocks/face_station.png',(240,236,226),(20,20,20),(160,120,30),'','',roman=True,seed=11)
