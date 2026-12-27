from PIL import Image,ImageDraw,ImageFont,ImageFilter
import glob
S='/tmp/claude-0/s/451803826324/scratchpad/'
f=[x for x in glob.glob('/usr/share/fonts/**/*.ttf',recursive=True) if x.endswith('LiberationSans-Bold.ttf') or x.endswith('DejaVuSans-Bold.ttf')][0]
def comp(ui,bg):
    b=Image.open(S+bg).convert('RGB'); W,H=1688,780
    k=max(W/b.width,H/b.height); b=b.resize((int(b.width*k)+1,int(b.height*k)+1),Image.LANCZOS)
    x=(b.width-W)//2; b=b.crop((x,0,x+W,H)).filter(ImageFilter.GaussianBlur(1.2)).convert('RGBA')
    b.alpha_composite(Image.open(S+'view/'+ui+'.png').convert('RGBA')); return b.convert('RGB')
def sheet(rows,out):
    W,H=1688,780; T=74; c=Image.new('RGB',(W,len(rows)*(H+T)),(16,19,34)); d=ImageDraw.Draw(c)
    for i,(t,col,ui,bg) in enumerate(rows):
        y=i*(H+T); d.text((26,y+16),t,font=ImageFont.truetype(f,38),fill=col); c.paste(comp(ui,bg),(0,y+T))
    c.save(out)
R,G=(255,120,120),(120,230,150); O='/home/user/guardian-rising/preview/'; h,c='l70/hub.png','l70/combo5_00.png'
sheet([('SEKARANG  -  lobby',R,'old/s_hub',h),('CONTOH BARU  -  lobby',G,'new/s_hub',h)],O+'ui-ringkas-1-lobby.png')
sheet([('SEKARANG  -  bertarung',R,'old/s_fight',c),('CONTOH BARU  -  bertarung',G,'new/s_fight',c)],O+'ui-ringkas-2-bertarung.png')
sheet([('SEKARANG  -  jendela Guardians',R,'old/s_guard',h),('CONTOH BARU  -  jendela Guardians',G,'new/s_guard',h),('CONTOH BARU  -  tombol Menu, semua jadi satu',G,'new/s_all',h)],O+'ui-ringkas-3-menu.png')
sheet([('CONTOH BARU  -  habis tiap wave: pilih 1 dari 3',G,'new/s_boon',c)],O+'ui-ringkas-4-pilih-1-dari-3.png')
