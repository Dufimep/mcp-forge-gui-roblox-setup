#!/bin/bash
# fxt.sh <kind:id:times> ...: large, player's view only (or V=player,side)
SIZE=${SIZE:-640x360} V=${V:-player} "$(dirname $0)/fx.sh" "$@"
