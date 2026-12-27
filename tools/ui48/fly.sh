# fly.sh <spot> <frames>: the improved world from a drifting camera, 1266x585, into view/fly_<spot>/ (four at a time)
S=/tmp/claude-0/s/451803826324/scratchpad; cd $S/lean; cp /home/user/guardian-rising/tools/sim/tests/{rec,mapview}.luau tools/sim/tests/; mkdir -p $S/view/fly_$1
T=110 VP=1280x720 tools/sim/off.sh mapview $S/view/fly_$1.json fly:$1:$2 people | cut -c1-300
cd $S/view; python3 - $1 <<'P'
import json,sys
n=sys.argv[1];F=json.load(open(f'fly_{n}.json'))['frames']
for k in range(4): json.dump({'frames':F[k::4]},open(f'fly_{n}_{k}.json','w'))
P
for k in 0 1 2 3; do node map.js fly_$1_$k.json fly_$1/f.png 1266x585 & done; wait; echo "done $1 $(ls fly_$1 | grep -c '_[a-z]*[0-9]*.png')" > $S/fly_$1.done; rm -f fly_$1_?.json fly_$1.json
