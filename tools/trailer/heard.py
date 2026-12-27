import numpy as np,soundfile as sf
from scipy import signal
from pocketsphinx import Decoder
x,_=sf.read('snd/final.wav');y=signal.resample_poly(x.mean(1),1,3);y=np.int16(np.clip(y*1.3,-1,1)*32767);d=Decoder(samprate=16000)
VO=[(2,5.2),(9,6.6),(17,3.6),(25,4.8),(33,3.8),(40,3.9),(48,4.4),(57,1.9),(63,6.4),(75,1.15),(109,2.4),(119.6,1.9),(130,1.9)]
for a,l in VO: d.start_utt();d.process_raw(y[int((a-.15)*16000):int((a+l+.15)*16000)].tobytes(),full_utt=True);d.end_utt();print(a,'|',d.hyp().hypstr if d.hyp() else None)
