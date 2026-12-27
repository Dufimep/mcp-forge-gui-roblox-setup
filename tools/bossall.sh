#!/bin/bash
# One row per scene: bossall.sh "<scene> <scene> ..."  scene = kind_move_phase:t0,t1,..   two scenes side by side
cd /home/user/guardian-rising; SIZE=${SIZE:-320x180} tools/boss.sh "$@" >/dev/null
python3 - "$@" <<'P'
import sys
from PIL import Image
p='/tmp/claude-0/s/451803826324/scratchpad/vx/boss/';I=[]
for a in sys.argv[1:]:
    try:I.append(Image.open(f'{p}boss-{a.split(":")[0]}.png'))
    except Exception as e:print('missing',a)
w,h=max(i.width for i in I),I[0].height;r=(len(I)+1)//2;S=Image.new('RGB',(w*2,h*r))
for n,i in enumerate(I):S.paste(i,(n%2*w,n//2*h))
k=min(1,2000/S.width);S.resize((int(S.width*k),int(S.height*k))).save(p+'all.png');print(S.size)
P
