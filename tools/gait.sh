#!/bin/bash
# See how a body walks: gait.sh <carriage>_<idle|walk|run|fast|stop|jump|turn>[_<camera degrees>][:t0,t1,..] ...   (the player itself; BOTH=1 with the guardian)
S=/tmp/claude-0/s/451803826324/scratchpad; a=(); for x in "$@"; do case $x in *:*) a+=("ga:$x");; *) a+=("ga:$x:${AT:-0.05,0.1,0.15,0.2,0.25,0.3,0.35,0.4,0.45,0.5}");; esac; done; mkdir -p $S/vx/gait
[ -n "$BOTH" ] && export EXTRA=both
OUT=$S/vx/gait V=cam SIZE=${SIZE:-190x210} /home/user/guardian-rising/tools/fx.sh "${a[@]}"
cd $S/vx/gait; python3 - "${a[@]}" <<'P'
import sys,os
from PIL import Image
N=['-'.join(a.split(':')[:2])+'.png' for a in sys.argv[1:]];L=[Image.open(n) for n in N if os.path.exists(n)];w=max(i.width for i in L);S=Image.new('RGB',(w,sum(i.height for i in L)));y=0
for i in L:S.paste(i,(0,y));y+=i.height
S.save('all.png');print(S.size)
P
