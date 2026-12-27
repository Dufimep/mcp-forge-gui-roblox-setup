#!/bin/bash
# See motion offline: mo.sh <Folder_name_how:t0,t1,...> ...   how: walk1 idle act.strike1 attack cast hit die fly
S=/tmp/claude-0/s/451803826324/scratchpad; a=(); for x in "$@"; do a+=("mo:$x"); done; mkdir -p $S/vx/mo
OUT=$S/vx/mo V=${V:-mo} SIZE=${SIZE:-300x240} /home/user/guardian-rising/tools/fx.sh "${a[@]}"
cd $S/vx/mo; python3 - "$@" <<'P'
import sys,os
from PIL import Image
L=[Image.open(f'mo-{a.split(":")[0]}.png') for a in sys.argv[1:] if os.path.exists(f'mo-{a.split(":")[0]}.png')];w=max(i.width for i in L);S=Image.new('RGB',(w,sum(i.height for i in L)));y=0
for i in L:S.paste(i,(0,y));y+=i.height
S.save('all.png');print(S.size)
P
