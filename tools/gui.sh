#!/bin/bash
# renders the interface on a phone (844x390) and a PC (1280x720): gui.sh <windows...>
export VPS=${VPS-1}; L="$*"
L="${L/newui/hud2 talismans lootcard wave bossbar broken goaldone Relics Guardians Awaken Admin5 Admin6 Realms Season1 Season2 Season3}"
L="${L/knight/kn_hud kn_wrath kn_rest kn_list kn_awaken kn_awaken5}"
L="${L/forge/hudforge forge1 forge2 forge3 forge4 forge5 forge6 awakenmats matfly}"
L="${L/party/partycard partywin1 partyask partyjoined partycall partywin2 partyfight partylift partydown partymarks}"
L="${L/page/page_a page_b page_c page_d banner1 banner2 banner3 banner4 banner5 odds5}"
L="${L/gate/gatehud banner1 odds1 banner2 odds2 banner3 banner4 banner5 pearls history store store0 draw1 draw2 draw10 mark}"
L="${L/duelgame/duelwin1 duelwin2 duelwin3 duelvs duelgo duelfight duelko duelend duelask}"; V=/tmp/claude-0/s/451803826324/scratchpad/view; mkdir -p $V/ph $V/pc; cd /home/user/guardian-rising; python3 tools/sim/sim.py export >/dev/null
(VP=844x390 tools/sim/off.sh gui $V/ph touch "$@" | grep -v "^PASS"; cd $V; timeout 170 node gui.js 844 390 ph $L) > $V/ph/log.txt 2>&1 &
[ -z "$PHONE" ] && (VP=1280x720 tools/sim/off.sh gui $V/pc pc "$@" | grep -v "^PASS"; cd $V; timeout 170 node gui.js 1280 720 pc $L) > $V/pc/log.txt 2>&1 &
wait; echo "PHONE"; cat $V/ph/log.txt; [ -z "$PHONE" ] && { echo "PC"; cat $V/pc/log.txt; }
