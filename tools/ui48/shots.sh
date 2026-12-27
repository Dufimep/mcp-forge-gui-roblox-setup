#!/bin/bash
# shots.sh <touch|pc> <outdir> <windows...>: pictures over the new world, sheets of them in $S/sh_<outdir>.jpg
S=/tmp/claude-0/s/451803826324/scratchpad; m=$1; d=$2; shift 2; V=$S/view; mkdir -p $V/$d; rm -f $V/$d/*.json $V/$d/*.png
cd /home/user/guardian-rising; [ $m = touch ] && z="844 390" || z="1280 720"
VP=${z/ /x} T=110 tools/sim/off.sh gui $V/$d $m "$@" 2>&1 | grep -v "^PASS" | cut -c1-300 | tail -8
cd $V; CLEAR=1 VPS=1 DPR=1.5 timeout 110 node gui.js $z $d $(ls $d | grep json | sed 's/.json//') 2>&1 | grep -v " ok$\|small target" | cut -c1-200 | head -20
$S/bl/bin/python - $d <<'P'
import sys,glob,os
from PIL import Image,ImageDraw,ImageFilter
S='/tmp/claude-0/s/451803826324/scratchpad/';d=sys.argv[1];F=sorted(glob.glob(S+f'view/{d}/*.png'),key=os.path.getmtime)
B=Image.open(S+'l70/walk.jpg').convert('RGB');n=len(F)
if n:
    w,h=Image.open(F[0]).size;W=760;H=round(W*h/w);c=2;R=Image.new('RGB',(W*c+10,(H+24)*((n+c-1)//c)),(20,20,30));D=ImageDraw.Draw(R);b=B.resize((round(h*B.width/B.height),h)).crop((0,0,w,h)) if h*B.width/B.height>=w else B.resize((w,round(w*B.height/B.width))).crop((0,0,w,h))
    for i,f in enumerate(F):
        im=Image.open(f).convert('RGBA');bb=b.filter(ImageFilter.GaussianBlur(9)) if 'hud' not in f else b
        o=bb.convert('RGBA');o.alpha_composite(im);R.paste(o.convert('RGB').resize((W,H)),(i%c*(W+10),i//c*(H+24)+24));D.text((i%c*(W+10)+6,i//c*(H+24)+4),os.path.basename(f),fill=(255,255,255))
    R.save(S+f'sh_{d}.jpg',quality=88)
P
