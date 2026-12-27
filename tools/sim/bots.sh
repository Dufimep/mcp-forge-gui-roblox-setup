#!/bin/bash
# several bot players at once, in short: bots.sh <minutes> ; prints when each clears islands, gets guardians, is reborn
cd /home/user/guardian-rising; O=/tmp/claude-0/s/451803826324/scratchpad/bots; mkdir -p $O; rm -f $O/*
i=0; for a in "0.9 x 7" "0.7 x 11" "0.45 x 5"; do i=$((i+1)); (T=${T:-170} tools/sim/off.sh bot $1 ${a%% *} noclient ${a#* } $WORLD > $O/$i.txt 2>&1) & done; wait
[ -n "$WORLD" ] && grep -h "ISLAND W\|END\|^rank" $O/*.txt | cut -c1-200
for f in $O/*.txt; do echo "== $f"; grep -o "^ *[0-9]*:[0-9]* ISLAND [0-9]* chi [^ ]* of advised [^ ]* rate/s [^ ]* rebirths [0-9]*\|falls [0-9]* souls.*\|END.*\|^rank.*\|^guardians.*\|START.*\|^earned.*\|^rebirths.*\|.*rror.*\|== bot.*" $f | paste -sd' ' | sed 's/ISLAND/\n&/g;s/of advised/=/g;s/rebirths/reb/g;s/END/\nEND/;s/guardians/\nguardians/;s/earned/\nearned/;s/START/\nSTART/;s/reb \([0-9]*@\)/\nreb \1/' | cut -c1-240; done
