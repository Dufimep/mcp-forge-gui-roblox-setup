#!/bin/bash
# strip.sh <u,u,...> <shots...>: records if needed and shows some pictures of every shot, small
S=/tmp/claude-0/s/451803826324/scratchpad; cd $S/tr; U=$1; shift; W=${W:-480}; H=${H:-202}
for n in "$@"; do ./want.sh $n; ../bl/bin/python -u play.py $n $U $W $H 3 2>&1 | grep "rror\|Segm\|line\|frames of" | grep -v CUEW; node fxpass.js $n ${W}x$H $U | grep -v "effect frames"; done; ../bl/bin/python strip.py $W $H $(tr ',' '\n' <<< $U | wc -l) "$@"
