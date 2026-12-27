cd /tmp/claude-0/s/451803826324/scratchpad/tr; export CRF=17 PRE=medium
nice -n 8 ../bl/bin/python edit.py part 0 264 enc/p0.mp4
nice -n 8 ../bl/bin/python edit.py part 384 1200 enc/p2.mp4
nice -n 8 ../bl/bin/python edit.py part 1200 1968 enc/p3.mp4
