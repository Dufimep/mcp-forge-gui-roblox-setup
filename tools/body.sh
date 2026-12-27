#!/bin/bash
# See the player's own moves offline: body.sh <move> ...   each at drawn-back, just before, on, and after the blow
S=/tmp/claude-0/s/451803826324/scratchpad; a=(); for x in "$@"; do case $x in *:*) a+=("$x");; *) a+=("ca:$x:${AT:-0.03,0.1,0.16,0.26,0.36,0.5}");; esac; done; mkdir -p $S/vx/body
OUT=$S/vx/body V=${V:-body} SIZE=${SIZE:-200x180} /home/user/guardian-rising/tools/fx.sh "${a[@]}"
cd $S/vx/body; python3 - "${a[@]}" <<'P'
import sys,os
from PIL import Image
N=['-'.join(a.split(':')[:2])+'.png' for a in sys.argv[1:]];L=[Image.open(n) for n in N if os.path.exists(n)];w=max(i.width for i in L);h=L[0].height;c=2 if len(L)>6 else 1;S=Image.new('RGB',(w*c,h*((len(L)+c-1)//c)))
for n,i in enumerate(L):S.paste(i,(n%c*w,n//c*h))
S.save('all.png');print(S.size)
P
