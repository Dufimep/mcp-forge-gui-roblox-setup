"""The sounds of the buttons, from real recordings (assets/ui_sounds/SOURCES.md): presses.py <A|B|C|D> [press=D tab=C ...]
-> GuardianRisingAudio3.ogg + Shared/SoundPack3.luau. Then tools/cloudaudio.py 3 uploads it (ask first)."""
import subprocess,sys,glob,os,re,numpy as np
ROOT=os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))));R=44100
NAME=dict(press='click',menu='open',page='page',tab='tab',card='card',guard='guard',close='shut') # what the game calls them
def load(f):
    x=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f,'-ac','1','-ar',str(R),'-f','f32le','-'],capture_output=True,check=True).stdout,np.float32).astype(float)
    k=np.argmax(np.abs(x)>np.abs(x).max()*.03);x=x[max(0,k-60):][:int(.9*R)].copy();x[-600:]*=np.linspace(1,0,600) # starts at once, ends within a second
    e=np.sqrt(np.convolve(x**2,np.ones(1300)/1300,'same').max());return np.clip(x*.16/e,-.9,.9) # equally loud over 30 ms
if __name__=='__main__':
    kit=sys.argv[1];own=dict(a.split('=') for a in sys.argv[2:]);at=.1;gap=np.zeros(int(.1*R));parts=[gap];rows=[];used={}
    for k,n in NAME.items():
        used[k]=own.get(k,kit);x=load(glob.glob(f'{ROOT}/assets/ui_sounds/{used[k]}/{k}.*')[0]);rows.append('\t%s = { %.3f, %.3f },'%(n,at,len(x)/R));parts+=[x,gap];at+=len(x)/R+.1
    y=np.concatenate(parts);ogg=ROOT+'/GuardianRisingAudio3.ogg'
    subprocess.run(['ffmpeg','-y','-v','error','-f','f32le','-ar',str(R),'-ac','1','-i','-','-map_metadata','-1','-fflags','+bitexact','-c:a','libvorbis','-q:a','7',ogg],input=y.astype(np.float32).tobytes(),check=True)
    open(ROOT+'/src/ReplicatedStorage/Shared/SoundPack3.luau','w').write('\n'.join(['-- ReplicatedStorage.Shared.SoundPack3 (ModuleScript)','-- Made by tools/ui48/presses.py '+' '.join(sys.argv[1:])+': the sounds of the buttons, in the third sound file (Updates.SoundFile3).','return { seconds = %.2f, clips = {'%(len(y)/R),*rows,'} }',''])) 
    print(round(len(y)/R,2),'s',os.path.getsize(ogg)//1024,'KB',used,'| Google has to be credited' if 'A' in used.values() else '')
