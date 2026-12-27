#!/bin/bash
# wait.sh <seconds> <word>: ends when done.txt/done2.txt hold the word, or after the time
cd /tmp/claude-0/s/451803826324/scratchpad/tr; e=$((SECONDS+$1)); while [ $SECONDS -lt $e ]; do cat done.txt done2.txt | grep -q "$2" && break; sleep 4; done; tail -n 3 done.txt | cut -c1-80; tail -n 4 done2.txt | cut -c1-80; for k in m5 m1 m2 w9 astro evo gods g3 d1 b2 g4 k2 g8 k1; do echo -n "$k $(ls f/$k 2>/dev/null | wc -l) "; done; date +%T
