#!/bin/bash
# still.sh <u> <shots...>: records if needed and shows one picture of every shot, small
S=/tmp/claude-0/s/451803826324/scratchpad; cd $S/tr; U=$1; shift
for n in "$@"; do python3 -c "
import sys;sys.path.insert(0,'$S/tr');import shots;s=shots.S['$n'];print(s['rec'],s['kind'],s['id'],s['t0'],s['t1'],s.get('fps',24),s.get('acts','') or '-',s.get('ui','cine'))" | while read a b c d e f g ui; do [ -f rec/$a.json ] && [ "$(cat rec/$a.key 2>/dev/null)" = "$b $c $d $e $f $g $ui" ] || { [ "$g" = "-" ] && g2="" || g2=$g; ./rec.sh $a $b $c $d $e $f "$g2" $ui; echo "$b $c $d $e $f $g $ui" > rec/$a.key; }; done
nice -n -5 ../bl/bin/python -u play.py $n $U 800 336 5 2>&1 | grep "rror\|Segm\|line\|frames of" | grep -v CUEW; node fxpass.js $n 800x336 $U; ../bl/bin/python one.py $n $U; done
