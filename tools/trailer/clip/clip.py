# two vertical clips from the banner video (same models, islands and effects as the game): clip.py 1|2 (English: 1en|2en)
import subprocess,sys
from PIL import Image,ImageDraw,ImageFont
G='/home/user/guardian-rising/'; SRC=G+'trailer/Guardian_Rising_Banner_29detik.mp4'
F='/tmp/claude-0/s/451803826324/scratchpad/skills_read/SyphoDev-yt_roblox-ai-skills/skills/roblox-ui/references/fonts/Fredoka-Bold.ttf'
C={'1':('Klip_1_Guardian',['Guardian raksasa','bertarung di belakangmu'],[(4,5.5,800),(5.5,6.5,1250),(6.5,8.5,1090),(8.5,10,1000),(10,12,800)]),
   '2':('Klip_2_Bos',['Berani lawan bos','sebesar ini?'],[(17.5,18.5,990),(18.5,19.5,930),(19.5,20.5,700),(20.5,21.4,830),(12,13.5,1180),(13.5,15,770),(15,16,1060)])}
C['1en']=('Clip_1_Guardian_EN',['Giant guardians','fight behind you'],C['1'][2]); C['2en']=('Clip_2_Boss_EN',['Would you fight','a boss THIS big?'],C['2'][2])
name,hook,shots=C[sys.argv[1]]
o=Image.new('RGBA',(1080,1920)); d=ImageDraw.Draw(o)
for i,t in enumerate(hook): d.text((540,150+i*92),t,font=ImageFont.truetype(F,82),anchor='mm',fill='white',stroke_width=9,stroke_fill=(24,18,46))
d.text((540,1650),'Guardian Rising · free on Roblox' if 'en' in sys.argv[1] else 'Guardian Rising · gratis di Roblox',font=ImageFont.truetype(F,50),anchor='mm',fill=(255,214,92),stroke_width=7,stroke_fill=(24,18,46))
o.save(f'o{sys.argv[1]}.png')
f='';lab=''
for i,(a,b,x) in enumerate(shots):
    x=max(0,min(1160,x-380))
    f+=f"[0:v]trim={a}:{b},setpts=PTS-STARTPTS,crop=760:900:{x}:0,split[p{i}][q{i}];[q{i}]scale=1080:1920:force_original_aspect_ratio=increase,crop=1080:1920,boxblur=30:2,eq=brightness=-0.08[b{i}];[p{i}]scale=1080:1280:flags=lanczos,unsharp=5:5:0.5[m{i}];[b{i}][m{i}]overlay=0:290[v{i}];[0:a]atrim={a}:{b},asetpts=PTS-STARTPTS,afade=t=in:d=0.02[a{i}];"
    lab+=f'[v{i}][a{i}]'
n=len(shots);t=sum(b-a for a,b,_ in shots)
f+=lab+f"concat=n={n}:v=1:a=1[v][a];[v][1:v]overlay=0:0,fps=30,format=yuv420p,setsar=1[w];[2:v]scale=1106:1966,crop=1080:1920:x='13':y='46*(1-t/2.6)',fps=30,format=yuv420p,setsar=1[e];[3:a]atrim=24:26.6,asetpts=PTS-STARTPTS,afade=t=out:st=1.8:d=0.8[z];[w][a][e][z]concat=n=2:v=1:a=1[V][A];[A]loudnorm=I=-15:TP=-1.5[B]"
out=G+f'trailer/{name}.mp4'
subprocess.run(['ffmpeg','-v','error','-y','-i',SRC,'-i',f'o{sys.argv[1]}.png','-loop','1','-t','2.6','-framerate','30','-i',G+'assets/page/rilis_tegak.jpg','-i',SRC,'-filter_complex',f,'-map','[V]','-map','[B]','-c:v','libx264','-crf','18','-preset','medium','-c:a','aac','-b:a','192k','-ar','48000','-movflags','+faststart',out],check=True)
subprocess.run(['ffmpeg','-v','error','-y','-i',out,'-vf','fps=1,scale=216:-1,tile=7x2','-frames:v','1',f'c{sys.argv[1]}.jpg'],check=True)
print(name,subprocess.run(['ffprobe','-v','error','-show_entries','format=duration,size','-of','csv=p=0',out],capture_output=True,text=True).stdout.strip())
