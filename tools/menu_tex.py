import sys; sys.argv=['x']
exec(open('/tmp/build/tex2.py').read().split('# ---------- mais posters')[0])
# Menu minimalista no estilo do cartaz "ESQUECEU-SE DE ALGUÉM?" (creme, preto, vermelho)
W,H=1920,1080
CREAM=(232,226,208); INK=(20,20,20); RED=(170,40,36)
im=Image.new("RGB",(W,H),CREAM); d=ImageDraw.Draw(im)
d.text((150,250),"GENISIS",fill=INK,font=cond(210))
d.text((150,465),"LOOP",fill=RED,font=cond(210))
d.text((156,720),"Esqueceu-se? Nós não.",fill=INK,font=serif(54))
logo(d,1560,470,190,INK,12)
d.text((1475,700),"MERIDIAN",fill=INK,font=sansb(30))
im=grime(im,0.03,0.045)
im.save("/tmp/gl/textures/menu/menu_bg.png")
