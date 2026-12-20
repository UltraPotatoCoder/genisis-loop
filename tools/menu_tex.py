import sys; sys.argv=['x']
exec(open('/tmp/build/tex2.py').read().split('# ---------- mais posters')[0])
W,H=1920,1080
NAVY=(28,40,70); GOLD=(226,196,120); CREAM=(240,235,220); GREY=(170,175,185)
im=Image.new("RGB",(W,H),NAVY); d=ImageDraw.Draw(im)
# globo grande à direita, cortado pela margem, em dourado muito escuro
big=Image.new("RGB",(W,H),NAVY); bd=ImageDraw.Draw(big)
logo(bd,1500,560,520,(64,70,88),14)
im=Image.blend(im,big,1.0); d=ImageDraw.Draw(im)
# linhas do Ledger, muito ténues, por trás do globo
for r in range(16):
    y=110+r*48
    d.text((1180,y),"%03d   E. MARSH   06:47   ✓"%(397+r) if r!=15 else "412   E. MARSH   06:47   ?",fill=(52,62,90) if r!=15 else (120,40,38),font=mono(26))
# moldura fina
d.rectangle([40,40,W-40,H-40],outline=(90,84,70),width=2)
d.rectangle([52,52,W-52,H-52],outline=(60,62,72),width=1)
# logótipo e cabeçalho
logo(d,215,215,95,GOLD,8)
d.text((345,150),"MERIDIAN RECORDS",fill=GOLD,font=sansb(46))
d.text((347,215),"apresenta",fill=GREY,font=serif(34))
# título
d.text((140,320),"GENISIS",fill=CREAM,font=cond(190))
d.text((150,515),"LOOP",fill=GOLD,font=cond(150))
d.text((150,690),"O seu passado, em boas mãos.",fill=CREAM,font=serif(48))
# rodapé
d.text((140,H-95),"Arquivo de memórias · desde 1987",fill=GREY,font=sans(26))
d.text((W-560,H-95),"Iteração 412 · Vesper",fill=(120,124,140),font=sans(26))
im=grime(im,0.035,0.10)
# vinheta
a=np.asarray(im,np.float32)
yy,xx=np.mgrid[0:H,0:W]; v=1-0.35*(((xx-W/2)/(W/2))**2+((yy-H/2)/(H/2))**2)
im=Image.fromarray((np.clip(a*v[...,None],0,255)).astype(np.uint8))
im.save("/tmp/gl/textures/menu/menu_bg.png")
