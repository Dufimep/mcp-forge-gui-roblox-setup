# the score: 138 s, 120 bpm (a beat is half a second, a bar two), D minor.  score.py -> snd/stem_*.mid
import mido,random
R=random.Random(5);N=dict(C=0,D=2,E=4,F=5,G=7,A=9,B=11)
def n(s):
    k=N[s[0]];i=1
    while s[i] in '#b': k+=1 if s[i]=='#' else -1;i+=1
    return k+12*(int(s[i:])+1)
CH=dict(Dm=('D','F','A'),Bb=('Bb','D','F'),F=('F','A','C'),C=('C','E','G'),Gm=('G','Bb','D'),A=('A','C#','E'),Eb=('Eb','G','Bb'),D=('D','F#','A'),Asus=('A','D','E'),Em=('E','G','B'),Cm=('C','Eb','G'),Am=('A','C','E'),G=('G','B','D'),B=('B','D#','F#'),Csus=('C','F','G'))
T={} # stem -> list of (start beat, length, note, velocity, channel)
PR=dict(strings=[(0,48),(1,49),(2,45),(3,44),(4,42),(5,40)],brass=[(0,60),(1,61),(2,56),(3,57),(4,58)],choir=[(0,52),(1,53),(2,91),(3,54)],keys=[(0,0),(1,46),(2,8),(3,14),(4,107),(5,77),(6,11),(7,47)],synth=[(0,30),(1,38),(2,87),(3,95),(4,29)])
def P(stem,ch,b,l,note,v): T.setdefault(stem,[]).append((b,l,n(note) if isinstance(note,str) else note,max(1,min(127,int(v))),ch))
def chord(stem,ch,b,l,name,oct,v,inv=0,low=False):
    q=[n(x+str(oct)) for x in CH[name]];q=[x+12 if x<q[0] else x for x in q]
    for i in range(inv): q[i]+=12
    for x in q: P(stem,ch,b+R.uniform(0,.02),l,x,v)
    if low: P(stem,ch,b,l,q[0]-12,v)
def root(name,oct): return n(CH[name][0]+str(oct))
TH=[[('D4',1.5),('A4',.5),('A4',2)],[('G4',.5),('F4',.5),('D4',1),('F4',2)],[('C4',1),('F4',.5),('G4',.5),('A4',2)],[('G4',1),('E4',1),('C4',1),('E4',1)],[('D4',1.5),('A4',.5),('D5',2)],[('C5',.5),('Bb4',.5),('A4',1),('F4',2)],[('G4',1),('A4',1),('Bb4',1),('D5',1)],[('C#5',3),('A4',1)]]
HA=['Dm','Bb','F','C','Dm','Bb','Gm','A']
def theme(stem,ch,b0,bars,v,tr=0,first=0):
    for k in range(bars):
        b=b0+k*4
        for x,l in TH[(first+k)%8]: P(stem,ch,b,l*.97,n(x)+tr,v+(6 if l>=2 else 0));b+=l
def arp(stem,ch,b0,name,beats,oct,v,step=.5,pat=(0,1,2,3,2,1)):
    q=[n(x+str(oct)) for x in CH[name]];q=[x+12 if x<q[0] else x for x in q];q=q+[q[0]+12,q[1]+12]
    for i in range(int(beats/step)): P(stem,ch,b0+i*step,step*1.6,q[pat[i%len(pat)]],v+R.randint(-5,5)+(8 if i%4==0 else 0))
def ost(stem,ch,b0,name,beats,oct,v,step=.5): # driving low strings
    r=root(name,oct);third=n(CH[name][1]+str(oct));third+=12 if third<r else 0;fifth=n(CH[name][2]+str(oct));fifth+=12 if fifth<r else 0;pt=(r,r,r+12,r,third,r,fifth,r) if step==.5 else (r,r,r+12,r,r,fifth,r,r,r+12,r,r,third,r,r,fifth,r)
    for i in range(int(beats/step)): P(stem,ch,b0+i*step,step*.7,pt[i%len(pt)],v+(16 if i%(4 if step<.5 else 2)==0 else -6))
s=lambda sec:sec*2 # seconds -> beats
# A 0-8: one thread of light
P('strings',0,0,16.5,'D2',34);P('strings',0,0,16.5,'A2',26);P('choir',2,0,16,'D3',44);P('choir',0,8,8.5,'A3',34);P('choir',0,8,8.5,'D4',30)
for b,x in((1,'D6'),(2.5,'A5'),(4,'F6'),(5.5,'E6'),(7,'A5'),(8,'D6'),(9.5,'F6'),(10.5,'A6'),(12,'G6'),(13.5,'E6'),(15,'C6')): P('keys',2,b,3,x,56+R.randint(-6,6));P('keys',1,b,3,n(x)-12,44)
# B 8-16: the guardians are woven
for k,c in enumerate(('Dm','Bb','F','C')):
    b=16+k*4;chord('strings',0,b,4.1,c,3,44+k*5,low=True);arp('keys',1,b,c,4,4,52+k*3);chord('choir',0,b,4.1,c,4,34+k*5)
for b,l,x in((16,3,'A4'),(19,1,'G4'),(20,2,'F4'),(22,2,'D4'),(24,3,'C5'),(27,1,'A4'),(28,2,'G4'),(30,2,'E4')): P('strings',5,b,l,x,66)
P('keys',7,16,1,'D2',70);P('keys',7,24,1,'F2',66)
# C 16-24: the golden age
for k,c in enumerate(('Bb','F','C','Dm')):
    b=32+k*4;chord('strings',0,b,4.1,c,4,66,low=True);chord('strings',1,b,4.1,c,3,60);arp('keys',1,b,c,4,5,60,.25,(0,1,2,3,4,3,2,1));chord('choir',0,b,4.1,c,4,58);P('strings',4,b,4,root(c,2),66);chord('brass',0,b,4,c,3,46)
for b,l,x in((32,1.5,'D4'),(33.5,.5,'F4'),(34,2,'Bb4'),(36,1,'A4'),(37,1,'G4'),(38,2,'F4'),(40,1.5,'E4'),(41.5,.5,'G4'),(42,2,'C5'),(44,4,'D5')): P('brass',0,b,l,x,74);P('strings',0,b,l,n(x)+12,64)
for b in(32,40): P('keys',3,b,4,'D4',50)
# D 24-32: the sun goes out
for k,c in enumerate(('Dm','Eb','Dm','A')):
    b=48+k*4;chord('strings',3,b,4.05,c,3,58+k*6);chord('strings',3,b,4.05,c,4,42+k*6);P('strings',4,b,4,root(c,1)+12,82);P('brass',2,b+.0,3.4,root(c,2),70+k*5) if k else None;chord('choir',1,b,4,c,3,48+k*7)
    for i in range(4): P('keys',7,b+i,1,root(c,1)+12,60+k*8)
for b,x in((50,'Ab4'),(54,'G4'),(58,'F4'),(62,'C#5')): P('strings',5,b,1.8,x,60)
P('brass',1,48,3.5,'D2',108);P('brass',2,48,3.5,'D1',110)
# E 32-40: the war
for k,c in enumerate(('Dm','Bb','Gm','A')):
    b=64+k*4;ost('strings',2,b,c,4,2,96,.25);ost('strings',0,b,c,4,3,82,.5);chord('brass',1,b,1.4,c,3,100);chord('brass',1,b+1.5,.4,c,3,96);chord('brass',1,b+2,1.6,c,3,98);P('brass',2,b,3.8,root(c,1)+12,104);chord('choir',1,b,3.9,c,4,92);chord('choir',0,b,3.9,c,3,88)
theme('brass',0,64,4,92,0,4);theme('strings',1,64,4,84,12,4)
# F 40-46: silence of the guardians
P('strings',0,80,12,'D2',40);P('choir',2,80,12,'D3',40)
for b,l,x in((80.5,1.5,'A4'),(82,1,'G4'),(83,2.6,'F4'),(86,1,'E4'),(87,3,'D4'),(90,2,'C#4')): P('keys',0,b,l+1,x,54);P('keys',0,b,l+1,n(x)-12,38);P('strings',5,b,l,x,42)
# G 46-56: the last thread
P('strings',4,92,20,'D2',58);P('strings',0,92,20,'D2',44);P('choir',2,92,20,'D3',50)
for b,l,x in((93,2,'D5'),(95,.5,'F5'),(95.5,2.5,'E5'),(98.5,.5,'C5'),(99,3,'D5')): P('keys',5,b,l,x,78)
for k,c in enumerate(('Dm','Bb')): chord('strings',3,102+k*4,4.1,c,3,44+k*12)
chord('strings',3,110,2,'A',3,74);chord('choir',0,102,4,'Dm',4,40);chord('choir',0,106,4,'Bb',4,54);chord('choir',0,110,2,'A',4,70)
for i in range(20): P('keys',7,102+i*.5,.6,'D2' if i%4 else 'A1',40+i*3)
# H 56-60: rise
for k,c in enumerate(('Dm','A')):
    chord('strings',3,112+k*3.5,3.4,c,4,70+k*20);chord('strings',0,112+k*3.5,3.4,c,3,70+k*20);chord('choir',1,112+k*3.5,3.4,c,4,70+k*24);P('brass',2,112+k*3.5,3.4,root(c,1)+12,80+k*20);chord('brass',0,112+k*3.5,3.4,c,3,64+k*22)
for i in range(28): P('strings',2,112+i*.25,.2,n('D4')+(0,2,3,5,7,8,10,11)[min(7,i//4)]+(12 if i%2 else 0),60+i*2)
# I 60-82: the realms
for k in range(11):
    c=HA[k%8];b=120+k*4;ost('strings',2,b,c,4,2,88,.5);arp('strings',0,b,c,4,4,60,.5,(0,2,3,2));chord('strings',1,b,4.05,c,3,76,low=True);chord('choir',0,b,4.05,c,4,78);chord('brass',1,b,3.9,c,3,66);P('brass',4,b,3.8,root(c,1)+12,90);P('strings',4,b,3.8,root(c,1)+12,90)
theme('brass',0,120,11,100);theme('brass',0,120,11,90,-12);theme('strings',1,136,7,82,12,4);theme('brass',3,152,3,92,0,0)
for b in range(120,164,16): P('keys',3,b,6,'D5',84)
# J 82-108: the fight (thirteen bars)
J=['Dm','Dm','Bb','C','Dm','Dm','Bb','A','Gm','Bb','C','A','A']
for k,c in enumerate(J):
    b=164+k*4;ost('strings',2,b,c,4,2,104,.25);ost('strings',0,b,c,4,3,92,.25);r=root(c,2)
    for x,l in((0,.45),(.75,.3),(1.5,.45),(2,.3),(2.75,.3),(3.25,.6)): P('synth',0,b+x,l,r,96);P('synth',0,b+x,l,r+7,92);P('synth',1,b+x,l,r-12,100)
    chord('brass',1,b,.8,c,3,108);chord('brass',1,b+1.5,.45,c,3,100);chord('brass',1,b+2.75,.9,c,4,100);P('brass',2,b,1.6,root(c,1)+12,112)
    if k>=4: chord('choir',1,b,3.9,c,4,84+k)
    if k>=8: chord('choir',0,b,3.9,c,5,70)
for k in(4,5,6,7): theme('brass',3,164+k*4,1,92,0,k)
for i,x in enumerate(('D5','F5','E5','A4','D5','G5','F5','E5','D5','C#5','E5','G5','A5','G5','F5','E5')): P('strings',1,196+i,.9,x,94);P('brass',3,196+i,.9,n(x)-12,86)
# K 108-122: the last halo burns (seven bars, a tone higher)
KH=['Em','C','G','D','Em','C','B']
for k,c in enumerate(KH):
    b=216+k*4;ost('strings',2,b,c,4,2,110,.25);chord('strings',1,b,4.05,c,4,100,low=True);chord('choir',0,b,4.05,c,4,112);chord('choir',1,b,4.05,c,5,96);chord('brass',1,b,3.9,c,3,100);P('brass',4,b,3.8,root(c,1)+12,112);r=root(c,2)
    for x,l in((0,1.4),(1.5,.45),(2,1.9)): P('synth',0,b+x,l,r,92);P('synth',0,b+x,l,r+7,88);P('synth',1,b+x,l,r-12,100)
theme('brass',0,216,4,118,2,0);theme('brass',3,216,4,112,2,0);theme('strings',0,216,4,108,14,0)
for b,l,x in((232,1.5,'E5'),(233.5,.5,'B5'),(234,2,'E6'),(236,1,'D6'),(237,1,'B5'),(238,2,'G5'),(240,1,'F#5'),(241,1,'A5'),(242,2,'D#6')): P('strings',0,b,l,x,112);P('brass',3,b,l,n(x)-12,112);P('brass',0,b,l,n(x)-24,112)
# L 122-128: faces
for k,c in enumerate(('Dm','Bb','C')):
    b=244+k*4;ost('strings',2,b,c,4,2,84,.5);chord('strings',0,b,4,c,4,66);arp('keys',0,b,c,4,4,84,.5,(0,2,3,2,4,2,3,2));chord('choir',0,b,4,c,4,60+k*12);P('strings',4,b,4,root(c,1)+12,80);chord('brass',0,b,4,c,3,54+k*16)
# M 128-138: the name
for st,ch,o,v in(('strings',0,4,104),('strings',1,3,100),('choir',0,4,112),('choir',1,5,86),('brass',1,3,108),('brass',0,4,90)): chord(st,ch,256,7,'D',o,v)
P('brass',2,256,6,'D1',118);P('strings',4,256,9,'D1',110);P('strings',4,256,9,'D2',100);P('keys',3,256,10,'D5',100);P('keys',3,256,10,'A4',84);P('choir',2,256,18,'D3',60)
for b,x in((262,'A5'),(263.5,'D6'),(265,'F#6'),(266.5,'E6'),(268,'A5'),(269.5,'D6')): P('keys',2,b,4,x,62);P('keys',1,b,4,n(x)-12,50)
for stem,L in T.items():
    m=mido.MidiFile(ticks_per_beat=480);t=mido.MidiTrack();m.tracks.append(t);t.append(mido.MetaMessage('set_tempo',tempo=500000))
    ev=[]
    for ch,p in PR[stem]: t.append(mido.Message('program_change',channel=ch,program=p));t.append(mido.Message('control_change',channel=ch,control=91,value=60));t.append(mido.Message('control_change',channel=ch,control=10,value={0:44,1:84,2:52,3:76,4:64,5:60,6:70,7:64}[ch]))
    for b,l,x,v,ch in L: ev.append((b*480,1,mido.Message('note_on',channel=ch,note=x,velocity=v)));ev.append(((b+l)*480,0,mido.Message('note_off',channel=ch,note=x)))
    ev.sort(key=lambda e:(e[0],e[1]));now=0
    for at,_,msg in ev: at=int(max(0,at));t.append(msg.copy(time=at-now));now=at
    m.save('snd/stem_%s.mid'%stem);print(stem,len(L))
