#!/bin/bash
# compile every script; report syntax errors
cd /home/user/guardian-rising/src
L=/tmp/claude-0/s/451803826324/scratchpad/luau
fail=0
for f in $(find . -name '*.luau'); do
  out=$($L/luau-compile --null "$f" 2>&1) || { echo "$out"|head -3; fail=1; }
done
[ $fail = 0 ] && echo "all compile"
