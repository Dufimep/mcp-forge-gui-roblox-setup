#!/bin/bash
# Close-ups of boss poses: poses.sh <kind> "<act.seconds> ..."
cd /home/user/guardian-rising; L=(); for a in $2; do L+=("$(python3 -c "
a='$a';s=float(a.split('.',1)[1])
print('$1_act.'+a+':'+','.join('%.2f'%x for x in (s*.35,s*.7,s*.97,s+.06,s+.16,s+.35)))")"); done
SIZE=230x200 tools/bossall.sh "${L[@]}"
