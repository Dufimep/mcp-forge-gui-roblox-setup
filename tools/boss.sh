#!/bin/bash
# See bosses fight offline: boss.sh <kind_move_phase:t0,t1,...> ...   move: a move, intro, short, phase, fall, break, act.<pose>.<s>
S=/tmp/claude-0/s/451803826324/scratchpad; a=(); for x in "$@"; do a+=("boss:$x"); done; mkdir -p $S/vx/boss; rm -f $S/vx/boss/*
OUT=$S/vx/boss V=${V:-cam} SIZE=${SIZE:-400x225} /home/user/guardian-rising/tools/fx.sh "${a[@]}" | grep -v " emits$"
cd $S/vx/boss; python3 - "$@" <<'P'
import sys,os
from PIL import Image
L=[Image.open(f'boss-{a.split(":")[0]}.png') for a in sys.argv[1:] if os.path.exists(f'boss-{a.split(":")[0]}.png')];w=max(i.width for i in L);S=Image.new('RGB',(w,sum(i.height for i in L)));y=0
for i in L:S.paste(i,(0,y));y+=i.height
S.save('all.png');print(S.size)
P
