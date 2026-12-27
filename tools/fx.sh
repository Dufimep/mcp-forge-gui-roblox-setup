#!/bin/bash
# See effects offline. fx.sh <kind:id:times[:acts]> ...   e.g. fx.sh tech:heaven_bolt:-0.5,0,0.15,0.4,0.9
# Records them in the simulator (4 at a time), then draws one contact sheet each: player's view above, side view below.
S=/tmp/claude-0/s/451803826324/scratchpad; O=${OUT:-$S/vx/cur}; mkdir -p $O; cd /home/user/guardian-rising; python3 tools/sim/sim.py export >/dev/null
printf '%s\n' "$@" | xargs -P 4 -I{} bash -c 'IFS=: read -r k id t a <<< "{}"; T=100 VP=1280x720 tools/sim/off.sh vfx $k $id '$O'/$k-$id.json "$t" "${a:-}" ${EXTRA:+"$EXTRA"} > '$O'/$k-$id.txt 2>&1 || true; grep -v "^PASS" '$O'/$k-$id.txt | tail -4 | cut -c1-300'
python3 - "$O" "${V:-player,side}" "${SIZE:-480x270}" "$@" <<'PY'
import sys,json,os
o,v,s=sys.argv[1:4];n=0;L=[[] for _ in range(3)]
for a in sys.argv[4:]:
    k,i=a.split(':')[:2];f=f'{o}/{k}-{i}'
    if os.path.exists(f+'.json'):L[n%3].append(dict(out=f+'.png',shot=f+'.json',views=v,size=s));n+=1
for i,l in enumerate(L):json.dump(l,open(f'{o}/jobs{i}.json','w'))
PY
for i in 0 1 2; do [ "$(cat $O/jobs$i.json)" = "[]" ] || (cd $S/view && node fx.js - $O/jobs$i.json) & done; wait
for a in "$@"; do IFS=: read -r k id _ <<< "$a"; [ -f $O/$k-$id.png.json ] && python3 $S/view/fxsheet.py $O/$k-$id.png; done; true
