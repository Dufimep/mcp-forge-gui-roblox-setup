import wave,numpy as np,subprocess,json
from pocketsphinx import Decoder
subprocess.run('ffmpeg -v error -y -i vo/all.wav -ar 16000 vo/16.wav',shell=True)
a=np.frombuffer(wave.open('vo/16.wav').readframes(10**9),np.int16)
SEG=[(0,5.16),(7.26,13.8),(15.04,18.58),(19.74,24.48),(25.73,29.48),(30.45,34.33),(35.24,39.61),(40.54,42.39),(43.45,49.77),(50.66,51.77),(52.70,55.04),(55.73,57.58),(58.51,60.37)]
TX="before the first sunrise there was only a single thread of light|from that thread the guardians were woven one to stand behind every soul|for a thousand years the realms knew no night|then the one who wore the last halo let the sun go out|the sky tore open the dead kings woke|and one by one the guardians fell silent|but one thread never broke it has been waiting for you|now rise|fifteen realms hang in the broken sky every one of them has a king who will not kneel|make them kneel|and when the last halo burns again|even the gods will look up|guardian rising".split('|')
d=Decoder(samprate=16000)
for (x,y),t in zip(SEG,TX):
    q=a[max(0,int((x-.15)*16000)):int((y+.2)*16000)].tobytes();d.start_utt();d.process_raw(q,full_utt=True);d.end_utt();print('%5.2f'%(y-x),'|',d.hyp().hypstr if d.hyp() else None,'|',t)
