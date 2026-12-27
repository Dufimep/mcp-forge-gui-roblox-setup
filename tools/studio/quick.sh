#!/bin/bash
# quick.sh <base file> <script names...>: build, and send only these scripts to Studio
cd /home/user/guardian-rising && python3 tools/place.py | tail -1 && cd /tmp/claude-0/s/451803826324/scratchpad; L=lune/target/release/lune; R=/home/user/guardian-rising/GuardianRising.rbxl; B=$1; shift
$L run cmpold.luau $R > new_scripts.txt; $L run paths.luau $R > new_paths.txt; $L run dumpsrc.luau $R "$@"; python3 patch.py $B | cut -c1-160; python3 check_live.py live | cut -c1-300
