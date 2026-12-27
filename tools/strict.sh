#!/bin/bash
# Strict-mode copy of the project; prints only errors that usually mean a real bug.
S=/tmp/claude-0/s/451803826324/scratchpad/lsp; L=$S; rm -rf $S/strict; mkdir -p $S/strict
cp -r /home/user/guardian-rising/src $S/strict/src; cp /home/user/guardian-rising/sourcemap.json $S/strict/
cd $S/strict; find src -name '*.luau' -print0 | xargs -0 sed -i '1s/^/--!strict\n/'
$L/bin/luau-lsp analyze --definitions=@roblox=$L/globalTypes.d.luau --sourcemap=sourcemap.json --no-strict-dm-types src > $S/strict.txt 2>&1
grep "TypeError\|UnknownGlobal" $S/strict.txt | grep -v "LocalUnused" > $S/strict_err.txt
wc -l < $S/strict_err.txt
