# renders the frames of one film in four parts
S=/tmp/claude-0/s/451803826324/scratchpad; cd $S/view; d=$1; N=$(ls $d | grep -c '^f.*json')
for k in 0 1 2 3; do (CLEAR=1 DPR=1.5 VPS=1 node gui.js 844 390 $d $(ls $d | grep '^f.*json' | sed 's/.json//' | awk -v k=$k -v n=$N 'int((NR-1)*4/n)==k') > $S/reel_$d$k.log 2>&1) & done; wait; echo done $d $(ls $d | grep -c png) of $N > $S/reel_$d.done
