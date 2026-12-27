#!/bin/bash
# offline test run: off.sh <test> [args]
case " $* " in *" touch "*) export VP=${VP:-844x390};; esac
exec timeout ${T:-55} /tmp/claude-0/s/451803826324/scratchpad/lune/target/release/lune run /home/user/guardian-rising/tools/sim/host "$@"
