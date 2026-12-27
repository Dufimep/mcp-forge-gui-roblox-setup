#!/bin/bash
# LEAN=<folder>: another copy of the game.  See places on the map offline: map.sh <out.png> <spot,spot,...>   spots: hub hubfar bamboo ember storm moon celestial titan duel
S=/tmp/claude-0/s/451803826324/scratchpad; cd ${LEAN:-/home/user/guardian-rising}; python3 tools/sim/sim.py export >/dev/null
T=100 VP=1280x720 tools/sim/off.sh mapview $S/view/mapview_$$.json "$2" ${PEOPLE:+people} | grep -v "^PASS"; cd $S/view && node map.js mapview_$$.json "$1" ${SIZE:-850x478} && python3 msheet.py "$1"; rm -f $S/view/mapview_$$.json
