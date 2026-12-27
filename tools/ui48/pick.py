import subprocess,numpy as np,os
from PIL import Image,ImageDraw,ImageFont,ImageFilter
S='/tmp/claude-0/s/451803826324/scratchpad/';W_=S+'snd_web/';R=44100
M=W_+'material/sounds/%s.wav';K=W_+'kenney_if/addons/kenney_interface_sounds/%s.wav';Z=W_+'sk/%s.mp3'
P=[
 ('A','Google (aplikasi HP)',dict(press=M%'ui_tap-variant-01',menu=M%'navigation_forward-selection-minimal',page=M%'navigation_transition-right',tab=M%'navigation_hover-tap',card=M%'ui_tap-variant-03',guard=M%'navigation_forward-selection',close=M%'navigation_backward-selection-minimal')),
 ('B','Pop gelembung asli',dict(press=Z%'clean-mouth-pop',menu=Z%'pop-lip-cork',page=Z%'bubble-1',tab=Z%'mouth-bubble-pop-2',card=Z%'crisp-mouth-pop',guard=Z%'waterdrop-ui-click',close=Z%'low-bubble-pop')),
 ('C','Klik tombol asli (saklar, keyboard)',dict(press=Z%'soft-keyboard-click',menu=Z%'soft-light-switch-click',page=Z%'bamboo-swing-transition',tab=Z%'crisp-block-click',card=Z%'crisp-block-click',guard=Z%'magic-potion-cork-pop',close=Z%'soft-light-switch-click')),
 ('D','Kenney (sering dipakai game)',dict(press=K%'drop_003',menu=K%'maximize_008',page=K%'switch_007',tab=K%'select_006',card=K%'drop_002',guard=K%'confirmation_001',close=K%'minimize_008'))]
SEQ=[('press','Pencet tombol','s_hub',.55),('press','Pencet tombol','s_hub',.55),('press','Pencet tombol','s_hub',.7),('menu','Buka menu','s_all',1.),('page','Buka jendela','s_quests',1.),('tab','Pindah tab','s_quests',.55),('tab','Pindah tab','s_quests',.7),('guard','Ganti guardian','s_guard',1.),('card','Pilih barang','s_bag',.55),('card','Pilih barang','s_bag',.7),('close','Tutup','s_hub',1.1)]
def load(f):
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-ar',str(R),'-f','f32le','-'],capture_output=True).stdout,np.float32).astype(float);k=np.argmax(np.abs(x)>np.abs(x).max()*.03);x=x[max(0,k-60):][:int(.9*R)].copy();x[-600:]*=np.linspace(1,0,600)
    e=np.sqrt(np.convolve(x**2,np.ones(1300)/1300,'same').max());return np.clip(x*.16/e,-.9,.9) # equally loud over 30 ms
F=lambda n:ImageFont.truetype(S+'view/node_modules/@fontsource/nunito/files/nunito-latin-800-normal.woff',n)
if __name__=='__main__':
    B=Image.open(S+'gB_walk.png').convert('RGB').resize((1266,585));Bb=B.filter(ImageFilter.GaussianBlur(8));I={}
    for n in {q[2] for q in SEQ}: o=(B if n=='s_hub' else Bb).convert('RGBA');o.alpha_composite(Image.open(S+f'view/newG/{n}.png').convert('RGBA').resize((1266,585)));I[n]=o.convert('RGB')
    L=[];a=[];t=0;os.makedirs(S+'pick',exist_ok=True)
    for k,name,m in P:
        for i,(s,label,pic,d) in enumerate([(None,'','s_hub',1.3)]+SEQ):
            im=Image.new('RGB',(1266,720),(52,34,108));im.paste(I[pic],(0,0));D=ImageDraw.Draw(im)
            D.rounded_rectangle((24,604,112,692),24,fill=(255,86,96));D.text((68,648),k,font=F(60),fill='white',anchor='mm');D.text((136,630),name,font=F(34),fill='white',anchor='lm')
            if label: D.text((136,674),label,font=F(28),fill=(255,206,58),anchor='lm')
            f=S+f'pick/{k}{i:02d}.png';im.save(f);L.append(f"file '{f}'\nduration {d}")
            z=np.zeros(int(d*R));x=load(m[s]) if s else np.zeros(1);a.append((t,x));t+=d
    out=np.zeros(int(t*R)+R)
    for at,x in a: q=int(at*R);out[q:q+len(x)]+=x
    open(S+'pick/l.txt','w').write('\n'.join(L)+f"\nfile '{f}'\n");out[:int(t*R)].astype(np.float32).tofile(S+'pick/a.f32')
    subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',S+'pick/l.txt','-f','f32le','-ar',str(R),'-ac','1','-i',S+'pick/a.f32','-vf','fps=30,format=yuv420p','-c:v','libx264','-crf','21','-c:a','aac','-b:a','192k','-shortest','/home/user/guardian-rising/preview/pilih-suara-tombol.mp4'],check=True);print(t)
