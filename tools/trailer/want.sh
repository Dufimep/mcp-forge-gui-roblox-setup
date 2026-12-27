#!/bin/bash
cd /tmp/claude-0/s/451803826324/scratchpad/tr; read a b c d e f g ui < <(python3 -c "
import sys;sys.path.insert(0,'.');import shots;s=shots.S['$1'];print(s['rec'],s['kind'],s['id'],s['t0'],s['t1'],s.get('fps',24),s.get('acts','') or '-','cine'+(',mob='+s['mob'] if s.get('mob') else '')+(',with='+s['with_'] if s.get('with_') else '')+s.get('ui',''))")
[ "$b" = merge ] && { IFS=: read x y z <<< $c; ./want.sh $x; ./want.sh $y; python3 merge.py $a $x $y $z; exit; }
[ -f rec/$a.json ] && [ "$(cat rec/$a.key 2>/dev/null)" = "$b $c $d $e $f $g $ui" ] && exit; [ "$g" = "-" ] && g=""; ./rec.sh $a $b $c $d $e $f "$g" $ui; [ -z "$g" ] && g="-"; echo "$b $c $d $e $f $g $ui" > rec/$a.key
if [ $b = boss ]; then python3 clean.py rec/$a.json; fi
