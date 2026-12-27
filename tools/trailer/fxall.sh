#!/bin/bash
cd /tmp/claude-0/s/451803826324/scratchpad/tr; for k in d1 g3 b2 g4 k2 k1 k3 b3 g8 p2 p5 g2 g6 b1 s1 p3 g1 g5 g7 k4 p4; do nice -n 14 node fxpass.js $k 1200x502 all >> fxall.txt 2>&1; done
