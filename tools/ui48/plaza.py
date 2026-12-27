"""The lobby's plaza, painted: one quarter (it is laid four times), 1024 x 1024 for 84 studs, in the colours of the screens: ink, coral, gold, cream."""
import sys,subprocess,io;sys.path.insert(0,'/home/user/guardian-rising/tools/forge')
import floors as F;from math import pi,sin,cos
import numpy as np;from PIL import Image
F.C,F.U=1024,2048/168;C,U,P,mix,W,K=F.C,F.U,F.P,F.mix,F.W,F.K
s=F.Art(11);cream,sand,ink,blue,coral,gold,pink=(250,236,212),(232,208,176),(52,40,128),(70,120,226),(250,104,96),(255,200,84),(255,176,196)
s.disc(84,mix(ink,K,.35));s.course(81.2,83.8,120,[mix(ink,W,.12),mix(ink,W,.2)]);s.ring(80.0,81.0,gold);s.ring(80.3,80.6,mix(gold,W,.6))
rows=[(74.6,80),(69.2,74.6),(63.8,69.2)]
for k,(a,b) in enumerate(rows): s.course(a,b,76-4*k,[cream,mix(cream,sand,.55),mix(cream,W,.4),mix(cream,sand,.25)],off=k*.5,var=.06)
def blossom(r,a,q,c): # five petals with a notch, a gold heart
    x,y=P(r,a)
    for i in range(5):
        t=a+i*2*pi/5;L=lambda d,e:(x+d*q*U*sin(t+e),y-d*q*U*cos(t+e));p=[L(.12,0),L(.62,-.5),L(1,-.3),L(.86,0),L(1,.3),L(.62,.5)];m='M%.1f %.1fC%.1f %.1f %.1f %.1f %.1f %.1fL%.1f %.1f'%(*p[0],*L(.5,-.75),*L(.95,-.55),*p[2],*p[3]);m+='L%.1f %.1fC%.1f %.1f %.1f %.1f %.1f %.1fZ'%(*p[4],*L(.95,.55),*L(.5,.75),*p[0]);s.path(m,mix(c,W,.12*(i%3)),mix(c,K,.42),2.2)
    s.disc(q*.2,gold,(r,a),st=mix(gold,K,.5),w=2)
s.around(24,lambda a,i:s.leaf(a,65+3*(i%3),69+3*(i%3),1.1,[pink,coral,mix(pink,W,.4)][i%3],None,.05,vein=False),.35)
s.ring(62.4,63.8,ink);s.ring(62.8,63.3,gold)
s.disc(62.4,mix(ink,blue,.3)) # the sea of clouds: scales of waves that grow paler inwards
for row in range(5):
    r=61.8-row*2.7;m=48
    for i in range(m):
        a=(i+.5*(row%2))/m*2*pi;x,y=P(r-1,a)
        for q,c in((4.05*r/61.8,mix(cream,W,.5)),(3.55*r/61.8,mix(ink,blue,.35+.14*row)),(2.6*r/61.8,mix(cream,W,.5)),(2.15*r/61.8,mix(blue,W,.12+.1*row)),(1.2*r/61.8,mix(cream,W,.5))): R=q*U;s.o.append(f'<path d="M{x-R:.1f} {y:.1f}A{R:.1f} {R:.1f} 0 0 1 {x+R:.1f} {y:.1f}Z" fill="{F.hx(c)}" transform="rotate({a*180/pi:.1f} {x:.1f} {y:.1f})"/>')
s.disc(48.4,ink);s.ring(47.2,48.0,gold);s.disc(46.6,cream)
s.around(32,lambda a,i:s.poly([P(33,a-.075),P(33,a+.075),P(46 if i%2 else 43.2,a)],coral if i%2 else mix(coral,gold,.75),mix(coral,K,.4),2.5)) # the sun round the monument
s.disc(35.2,ink);s.ring(34.2,35.0,gold)
s.around(8,lambda a,i:(s.disc(7.6,mix(cream,W,.5),(56,a),st=ink,w=9),s.disc(6.6,mix(blue,W,.16) if i%2 else coral,(56,a),st=gold,w=5),blossom(56,a,5.6,mix(pink,W,.45) if i%2==0 else mix(pink,W,.2))),.5)
d='/tmp/claude-0/s/451803826324/scratchpad/plaza.html';open(d,'w').write(f'<body style="margin:0;background:#000"><svg width="1024" height="1024" viewBox="0 0 2048 2048">{"".join(s.o)}</svg>')
subprocess.run(['node','-e',F.SHOT.replace('deviceScaleFactor:2','deviceScaleFactor:4'),d],check=True) # 4096 for the whole circle
im=Image.open(d+'.png').convert('RGB').crop((2048,0,4096,2048)).resize((1024,1024),Image.LANCZOS);im=np.asarray(im).astype(float) # the quarter up and to the right of the middle
g=np.random.default_rng(3);f=np.zeros((1024,1024))
for k,a in((5,.35),(13,.3),(40,.2)): n=np.asarray(Image.fromarray((g.random((k,k))*255).astype('uint8')).resize((1024,1024),Image.BICUBIC))/255-.5;f+=(n+n.T[::-1,::-1])/2*a
y,x=np.mgrid[:1024,:1024];r=np.hypot(x+.5,1023.5-y)/1024*84;a=np.clip((83.8-r)*12,0,1)*np.clip((r-31)*12,0,1)*255;k=1+f*.3+np.asarray(Image.fromarray((g.random((512,512))*255).astype('uint8')).resize((1024,1024)))/255*.05-.025
im=np.clip(im*k[...,None],0,255);o='/home/user/guardian-rising/assets/floors/plaza.png';Image.fromarray(np.dstack([im,a]).astype('uint8'),'RGBA').save(o)
q=Image.open(o);w=Image.new('RGBA',(2048,2048));[w.alpha_composite(q.rotate(-90*i),((1-(i//2))*1024,(1 if i in(1,2) else 0)*1024)) for i in range(4)];w.resize((900,900)).convert('RGB').save('/tmp/claude-0/s/451803826324/scratchpad/plaza.jpg')
