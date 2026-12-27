#!/bin/bash
# rec.sh <name> <kind> <id> <from> <to> <fps> [acts]: records a moment of the game (24 pictures a second) to rec/<name>.json
S=/tmp/claude-0/s/451803826324/scratchpad; cd /home/user/guardian-rising
T=$(python3 -c "
a,b,f=float('$4'),float('$5'),float('$6');print(','.join('%.4f'%(a+i/f) for i in range(int(round((b-a)*f)))))")
T=170 VP=844x354 tools/sim/off.sh vfx $2 $3 $S/tr/rec/$1.json "$T" "${7:-}" ${8:-cine} > $S/tr/rec/$1.txt 2>&1; tail -1 $S/tr/rec/$1.txt | cut -c1-200
