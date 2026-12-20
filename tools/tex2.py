import numpy as np, random, math, sys
sys.path.insert(0,'/tmp/build')
from PIL import Image, ImageDraw, ImageFont, ImageFilter
rng = np.random.default_rng(77); random.seed(77)
F = "/usr/share/fonts/truetype/"
def font(name, size): return ImageFont.truetype(F + name, size)
sans = lambda s: font("dejavu/DejaVuSans.ttf", s)
sansb = lambda s: font("dejavu/DejaVuSans-Bold.ttf", s)
cond = lambda s: font("liberation/LiberationSans-Bold.ttf", s)
serif = lambda s: font("freefont/FreeSerif.ttf", s)
serifb = lambda s: font("freefont/FreeSerifBold.ttf", s)
mono = lambda s: font("dejavu/DejaVuSansMono.ttf", s)
monob = lambda s: font("dejavu/DejaVuSansMono-Bold.ttf", s)
def noise(h, w, scale, amp=1.0):
    g = rng.normal(0, 1, (h // scale + 2, w // scale + 2))
    im = Image.fromarray(((g - g.min()) / (np.ptp(g) + 1e-6) * 255).astype(np.uint8)).resize((w + 2 * scale, h + 2 * scale), Image.BICUBIC)
    return (np.asarray(im, np.float32)[:h, :w] / 255.0 - 0.5) * amp
def grime(im, a1=0.05, a2=0.08):
    W,H=im.size
    a = np.asarray(im.convert('RGB'), np.float32) / 255 * (1 + noise(H, W, 2, a1)[..., None] + noise(H, W, 64, a2)[..., None])
    return Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8))
def logo(d, cx, cy, r, col, width=4):
    d.ellipse([cx - r, cy - r, cx + r, cy + r], outline=col, width=width)
    for k in (0.35, 0.7):
        d.ellipse([cx - r * k, cy - r, cx + r * k, cy + r], outline=col, width=max(1, width - 1))
    d.line([(cx, cy - r), (cx, cy + r)], fill=col, width=width)
    d.line([(cx - r, cy), (cx + r, cy)], fill=col, width=max(1, width - 2))
def ctext(d, W, y, t, f, col):
    w = d.textlength(t, font=f); d.text(((W - w) / 2, y), t, fill=col, font=f)
OFF="/tmp/gl/textures/office/"; ADS="/tmp/gl/textures/ads/"; SL="/tmp/gl/textures/slides/"

# ---------- mais posters Meridian (4..7) ----------
more = [
 ((18, 18, 22), (230, 200, 120), "Durma descansado.", "O seu dia fica connosco.", "moon"),
 ((235, 228, 210), (120, 28, 30), "AMANHÃ", "é igual a hoje. Garantido.", "loop"),
 ((40, 60, 48), (230, 225, 190), "Lembrar é um serviço.", "Esquecer também.", "ledger"),
 ((60, 30, 70), (240, 220, 230), "Já se lembrou", "de nós hoje?", "spiral"),
]
for pi, (bg, fg, t1, t2, motif) in enumerate(more, start=4):
    W, H = 384, 576
    im = Image.new("RGB", (W, H), bg); d = ImageDraw.Draw(im); cx, cy = W // 2, 230
    if motif == "moon":
        d.ellipse([cx-90,cy-90,cx+90,cy+90], fill=fg); d.ellipse([cx-50,cy-110,cx+130,cy+70], fill=bg)
        for k in range(30):
            x,y=random.randint(20,W-20),random.randint(30,330); d.point((x,y),fill=fg); d.point((x+1,y),fill=fg)
    elif motif == "loop":
        for r in range(5):
            d.arc([cx-120+r*14,cy-80+r*10,cx-10-r*4,cy+80-r*10],0,360,fill=fg,width=3)
            d.arc([cx+10+r*4,cy-80+r*10,cx+120-r*14,cy+80-r*10],0,360,fill=fg,width=3)
        d.text((cx-30,cy+95),"06:47",fill=fg,font=monob(22))
    elif motif == "ledger":
        for r in range(9):
            y=cy-110+r*26; d.line([(cx-110,y),(cx+110,y)],fill=fg,width=2)
            d.text((cx-105,y+4),"%03d  E.M.  06:47  ✓"%(404+r) if r!=8 else "412  E.M.  06:47  ?",fill=fg,font=mono(14))
        d.rectangle([cx-118,cy-118,cx+118,cy+122],outline=fg,width=4)
    else:
        pts=[]
        for k in range(400):
            a=k*0.12; r=4+k*0.32; pts.append((cx+math.cos(a)*r,cy+math.sin(a)*r*0.9))
        d.line(pts,fill=fg,width=3)
    ctext(d,W,390,t1,serifb(34 if len(t1)<20 else 28),fg); ctext(d,W,436,t2,serif(26),fg)
    logo(d, 60, H-56, 20, fg, 3)
    d.text((92,H-74),"MERIDIAN",fill=fg,font=sansb(20)); d.text((92,H-50),"RECORDS",fill=fg,font=sans(16))
    grime(im).save(OFF+f"poster_memory_{pi}.png")

# ---------- casa de banho, cozinha, lounge ----------
def tiles(W, ts, base, grout, var=0.04, name=None, check=None):
    a=np.zeros((W,W,3),np.float32)+np.array(base,np.float32)/255
    n=W//ts
    for i in range(n):
        for j in range(n):
            c=np.array(check if (check and (i+j)%2) else base,np.float32)/255*(1+rng.normal(0,var))
            a[i*ts:(i+1)*ts,j*ts:(j+1)*ts]=c
    g=np.array(grout,np.float32)/255
    for k in range(0,W,ts):
        a[k:k+2,:]=g; a[:,k:k+2]=g
    a*=1+noise(W,W,32,0.10)[...,None]
    Image.fromarray((np.clip(a,0,1)*255).astype(np.uint8)).save(OFF+name)
tiles(256,32,(218,222,216),(150,150,140),name="bath_wall.png")
tiles(256,64,(70,74,78),(40,40,40),name="bath_floor.png",check=(190,190,182))
tiles(256,64,(176,160,120),(120,104,80),var=0.06,name="kitchen_floor.png",check=(150,120,90))
# tapete do lounge
W=256; im=Image.new("RGB",(W,W),(110,40,36)); d=ImageDraw.Draw(im)
for k in range(5): d.rectangle([12+k*10,12+k*10,W-13-k*10,W-13-k*10],outline=(200,160,90) if k%2==0 else (60,24,22),width=4)
logo(d,W//2,W//2,48,(200,160,90),4)
grime(im,0.12,0.1).save(OFF+"rug.png")
# máquina de venda
W,H=256,512; im=Image.new("RGB",(W,H),(30,32,40)); d=ImageDraw.Draw(im)
d.rectangle([14,14,180,400],fill=(15,18,22)); cols=[(200,40,40),(240,200,40),(40,120,200),(60,170,80),(230,120,40),(200,200,200)]
for r in range(6):
    y=28+r*62; d.line([(18,y+48),(176,y+48)],fill=(120,120,130),width=3)
    for c in range(5):
        x=24+c*31; col=random.choice(cols); d.rectangle([x,y+6,x+22,y+46],fill=col); d.rectangle([x+3,y+12,x+19,y+20],fill=(240,240,230))
        d.text((x+2,y+50),f"{chr(65+r)}{c+1}",fill=(200,200,200),font=mono(9))
d.rectangle([190,30,244,150],fill=(20,60,30)); d.text((196,40),"INSIRA",fill=(120,240,120),font=monob(11)); d.text((196,58),"MOEDAS",fill=(120,240,120),font=monob(11))
for k in range(12): d.rectangle([196+(k%3)*16,170+(k//3)*22,208+(k%3)*16,186+(k//3)*22],fill=(170,170,175))
d.rectangle([20,420,176,490],fill=(10,10,12)); d.text((40,445),"EMPURRE",fill=(150,150,150),font=sansb(16))
d.text((192,440),"NOVA",fill=(230,60,50),font=cond(22)); d.text((190,466),"COLA",fill=(230,60,50),font=cond(22))
grime(im,0.05,0.06).save(OFF+"vending_front.png")
# livros da estante
W,H=256,256; im=Image.new("RGB",(W,H),(50,36,24)); d=ImageDraw.Draw(im)
for shelf in range(4):
    x=4; y0=shelf*64
    while x<W-8:
        w=random.randint(7,16); h=random.randint(40,58); col=random.choice([(120,30,30),(30,50,90),(40,80,50),(160,140,100),(90,70,50),(30,30,30),(150,100,40),(200,190,170)])
        d.rectangle([x,y0+62-h,x+w-1,y0+61],fill=col); d.line([(x+2,y0+66-h),(x+w-3,y0+66-h)],fill=(220,200,140),width=1); x+=w+1
    d.rectangle([0,y0+62,W,y0+63],fill=(30,20,12))
im.save(OFF+"books.png")

# ---------- slides da apresentação (1024x576) ----------
SW,SH=1024,576
NAVY=(18,28,48); CREAM=(236,230,214); TEAL=(30,130,120); RED=(170,40,36)
def slide(i, bg=CREAM, fg=NAVY):
    im=Image.new("RGB",(SW,SH),bg); d=ImageDraw.Draw(im)
    d.rectangle([0,SH-40,SW,SH],fill=NAVY if bg!=NAVY else (10,16,28))
    logo(d,34,SH-20,13,CREAM,2); d.text((56,SH-31),"MERIDIAN RECORDS  ·  Uso interno  ·  Turno da noite",fill=CREAM,font=sans(16))
    d.text((SW-70,SH-31),f"{i+1}/9",fill=CREAM,font=sans(16))
    return im,d
def title(d,t,fg=NAVY): d.text((60,44),t,fill=fg,font=sansb(46)); d.line([(60,110),(SW-60,110)],fill=TEAL,width=4)
out=[]
im,d=slide(0,NAVY,CREAM); logo(d,SW//2,190,90,CREAM,6)
ctext(d,SW,310,"MERIDIAN RECORDS",sansb(58),CREAM); ctext(d,SW,390,"Apresentação trimestral  —  T3",sans(32),CREAM); ctext(d,SW,440,"Departamento de Arquivo Noturno",serif(28),(180,190,200)); out.append(im)
im,d=slide(1); title(d,"O LEDGER")
d.text((60,130),"Cada memória guardada. Cada dia, igual ao anterior.",fill=NAVY,font=serif(30))
steps=["Recolha","Indexação","LEDGER","Reprodução"]
for k,s in enumerate(steps):
    x=70+k*235; d.rounded_rectangle([x,260,x+190,370],18,fill=TEAL if s=="LEDGER" else (210,205,190),outline=NAVY,width=3)
    ctext_w=d.textlength(s,font=sansb(26)); d.text((x+95-ctext_w/2,298),s,fill=CREAM if s=="LEDGER" else NAVY,font=sansb(26))
    if k<3: d.polygon([(x+198,305),(x+228,315),(x+198,325)],fill=NAVY)
d.text((70,410),"Reprodução contínua: o cliente acorda sempre às 06:47.",fill=NAVY,font=sans(24)); out.append(im)
im,d=slide(2); title(d,"Memórias arquivadas (milhões)")
vals=[212,268,331,412]; 
for k,v in enumerate(vals):
    x=150+k*200; h=v*0.85; d.rectangle([x,480-h,x+120,480],fill=TEAL if k<3 else RED); d.text((x+30,450-h),str(v),fill=NAVY,font=sansb(28)); d.text((x+40,490),f"T{k+1}",fill=NAVY,font=sans(24))
d.line([(120,480),(950,480)],fill=NAVY,width=3); out.append(im)
im,d=slide(3); title(d,"Taxa de retenção")
pts=[(100+k*45, 420-(1-math.exp(-k*0.5))*230 + random.uniform(-6,6)) for k in range(11)]
d.line(pts,fill=TEAL,width=6)
for p in pts: d.ellipse([p[0]-7,p[1]-7,p[0]+7,p[1]+7],fill=NAVY)
d.text((600,150),"99,97 %",fill=RED,font=sansb(72)); d.text((600,240),"dos dias são lembrados",fill=NAVY,font=sans(26)); d.text((600,275),"exatamente como aconteceram.",fill=NAVY,font=sans(26)); out.append(im)
im,d=slide(4); title(d,"Iterações ativas")
ctext(d,SW,150,"412",sansb(200),NAVY); ctext(d,SW,390,"Estado:  ESTÁVEL",sansb(36),TEAL)
ctext(d,SW,445,"(1 anomalia em observação — E. MARSH, arquivista)",serif(24),RED); out.append(im)
im,d=slide(5); title(d,"Protocolo 06:47")
for k,t in enumerate(["1.  Despertar.","2.  Boletim da rádio.","3.  Chuva (38 segundos).","4.  Turno. Arquivo. Silêncio.","5.  Repetir."]):
    d.text((90,150+k*62),t,fill=NAVY if k<4 else RED,font=sansb(34) if k==4 else sans(34))
d.ellipse([700,170,920,390],outline=NAVY,width=6); d.line([(810,280),(810,200)],fill=NAVY,width=7); d.line([(810,280),(860,320)],fill=RED,width=5); out.append(im)
im,d=slide(6); title(d,"O Drift  —  desvios por turno")
for k in range(70):
    x=100+k*11; y=430-random.gauss(0,18)-max(0,k-55)**1.6
    d.ellipse([x-4,y-4,x+4,y+4],fill=TEAL if k<56 else RED)
d.line([(90,430),(900,430)],fill=NAVY,width=2); d.text((560,140),"Não é motivo de alarme.",fill=NAVY,font=serifb(32)); out.append(im)
im,d=slide(7,(10,12,14),(200,30,30))
ctext(d,SW,180,"GENISIS",monob(130),(200,30,30))
for y in range(0,SH-40,4): d.line([(0,y),(SW,y)],fill=(0,0,0),width=1)
ctext(d,SW,380,"nota .... não acordar",mono(34),(120,220,120))
a=np.asarray(im).copy()
for k in range(14):
    y=random.randint(0,SH-60); h=random.randint(3,14); s=random.randint(-60,60); a[y:y+h]=np.roll(a[y:y+h],s,axis=1)
im=Image.fromarray(a); out.append(im)
im,d=slide(8,NAVY,CREAM); logo(d,SW//2,170,70,CREAM,5)
ctext(d,SW,280,"Obrigado.",serifb(64),CREAM); ctext(d,SW,380,"Enquanto alguém estiver a ver,",serif(32),(200,205,210)); ctext(d,SW,425,"está tudo bem.",serif(32),(200,205,210)); out.append(im)
for k,im in enumerate(out): im.save(SL+f"slide_{k}.png")

# ---------- publicidade da cidade ----------
def billboard(name, bg, draw):
    W,H=768,384; im=Image.new("RGB",(W,H),bg); d=ImageDraw.Draw(im); draw(im,d,W,H); grime(im,0.04,0.12).save(ADS+name)
def bb_meridian1(im,d,W,H):
    logo(d,150,190,110,(226,196,120),8); d.text((290,90),"MERIDIAN RECORDS",fill=(226,196,120),font=sansb(40))
    d.text((300,170),"O seu passado,",fill=(240,235,220),font=serif(44)); d.text((300,225),"em boas mãos.",fill=(240,235,220),font=serif(44))
    d.text((300,305),"Arquivo de memórias · desde 1987",fill=(170,175,185),font=sans(22))
def bb_meridian2(im,d,W,H):
    d.text((40,60),"ESQUECEU-SE",fill=(20,20,20),font=cond(78)); d.text((40,150),"DE ALGUÉM?",fill=(170,40,36),font=cond(78))
    d.text((40,260),"O LEDGER não se esquece.",fill=(20,20,20),font=serif(34)); logo(d,640,190,90,(20,20,20),7)
def bb_cola(im,d,W,H):
    for k in range(8): d.ellipse([590+k*6,40+k*30,750-k*6,90+k*30],outline=(255,255,255),width=2)
    d.rounded_rectangle([620,60,720,340],30,fill=(160,20,20),outline=(250,250,250),width=4); d.text((633,180),"NOVA",fill=(255,255,255),font=cond(30))
    d.text((40,70),"NOVA COLA",fill=(255,255,255),font=cond(84)); d.text((44,190),"Fresca como no primeiro dia.",fill=(255,230,200),font=serif(36)); d.text((44,250),"Todos os dias.",fill=(255,230,200),font=serifb(36))
def bb_somnol(im,d,W,H):
    for k in range(60): x,y=random.randint(0,W),random.randint(0,H); d.point((x,y),fill=(200,200,255))
    d.ellipse([560,60,700,200],fill=(230,230,200)); d.ellipse([530,40,670,180],fill=(26,30,70))
    d.text((40,80),"SOMNOL",fill=(220,225,255),font=sansb(84)); d.text((44,190),"Durma sem sonhar.",fill=(180,190,240),font=serif(40)); d.text((44,300),"Medicamento não sujeito a receita médica. Leia o folheto.",fill=(120,130,170),font=sans(16))
def bb_cafe(im,d,W,H):
    d.ellipse([470,90,690,310],fill=(240,230,210)); d.ellipse([500,120,660,280],fill=(70,40,20)); d.arc([660,160,740,240],270,90,fill=(240,230,210),width=16)
    for k in range(3): d.arc([520+k*40,20,560+k*40,100],180,360,fill=(255,250,240),width=4)
    d.text((40,70),"Café Aurora",fill=(60,30,10),font=serifb(70)); d.text((44,170),"Acorde às 06:47.",fill=(110,60,20),font=serif(40)); d.text((44,230),"Sempre à mesma hora.",fill=(110,60,20),font=serif(40))
def bb_radio(im,d,W,H):
    for k in range(10): d.arc([520-k*22,120-k*22,600+k*22,200+k*22],300,60,fill=(255,200,40),width=4)
    d.text((40,70),"RÁDIO VESPER",fill=(255,200,40),font=cond(70)); d.text((40,160),"94.7 FM",fill=(255,255,255),font=sansb(64)); d.text((44,262),"Previsão: chuva. Amanhã: chuva.",fill=(220,220,220),font=serif(30))
def bb_halcyon(im,d,W,H):
    d.polygon([(600,320),(680,120),(760,320)],fill=(240,240,240)); d.rectangle([620,250,740,320],fill=(30,90,140))
    d.text((40,80),"Seguros HALCYON",fill=(255,255,255),font=sansb(56)); d.text((44,170),"Porque nada muda...",fill=(200,225,255),font=serif(40)); d.text((44,230),"até mudar.",fill=(255,255,255),font=serifb(40))
billboard("bb_meridian_0.png",(28,40,70),bb_meridian1)
billboard("bb_meridian_1.png",(232,226,208),bb_meridian2)
billboard("bb_novacola.png",(180,28,28),bb_cola)
billboard("bb_somnol.png",(22,26,58),bb_somnol)
billboard("bb_aurora.png",(236,206,150),bb_cafe)
billboard("bb_radio.png",(30,30,34),bb_radio)
billboard("bb_halcyon.png",(30,90,140),bb_halcyon)
# mupis (retrato)
def mupi(name,bg,draw):
    W,H=384,640; im=Image.new("RGB",(W,H),bg); d=ImageDraw.Draw(im); draw(im,d,W,H); grime(im,0.04,0.08).save(ADS+name)
def m_bus(im,d,W,H):
    d.rounded_rectangle([40,120,344,320],24,fill=(240,200,40)); 
    for k in range(4): d.rectangle([60+k*70,150,110+k*70,210],fill=(40,60,80))
    d.ellipse([80,290,140,350],fill=(20,20,20)); d.ellipse([250,290,310,350],fill=(20,20,20))
    ctext(d,W,390,"Linha 38",sansb(54),(255,255,255)); ctext(d,W,460,"Sempre a horas.",serif(32),(230,230,230)); ctext(d,W,560,"TRANSPORTES DE VESPER",sansb(20),(240,200,40))
def m_cola(im,d,W,H):
    d.rounded_rectangle([132,80,252,420],40,fill=(255,255,255)); d.rounded_rectangle([140,88,244,412],36,fill=(160,20,20)); d.text((150,230),"NOVA",fill=(255,255,255),font=cond(34))
    ctext(d,W,460,"NOVA COLA",cond(56),(255,255,255)); ctext(d,W,540,"O sabor de ontem.",serif(30),(255,220,200))
def m_somnol(im,d,W,H):
    d.ellipse([110,100,270,260],fill=(230,230,200)); d.ellipse([80,80,240,240],fill=bg_somnol)
    ctext(d,W,330,"SOMNOL",sansb(64),(220,225,255)); ctext(d,W,420,"Durma",serif(36),(180,190,240)); ctext(d,W,465,"sem sonhar.",serif(36),(180,190,240))
bg_somnol=(22,26,58)
mupi("mupi_bus.png",(30,60,110),m_bus)
mupi("mupi_novacola.png",(180,28,28),m_cola)
mupi("mupi_somnol.png",bg_somnol,m_somnol)
print("ok")
