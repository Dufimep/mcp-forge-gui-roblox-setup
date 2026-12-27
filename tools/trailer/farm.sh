#!/bin/bash
# renders the jobs of queue.txt one after the other; new lines may be added while it runs
cd /tmp/claude-0/s/451803826324/scratchpad/tr; touch queue.txt done.txt; n=1
while true; do l=$(sed -n ${n}p queue.txt); [ -z "$l" ] && { [ -f stop ] && exit; sleep 3; continue; }; n=$((n+1)); [ "${l:0:1}" = "#" ] && continue; t=$(date +%s); nice -n 12 ../bl/bin/python -u $l > farm_last.txt 2>&1; echo "$l :: exit $? $(( $(date +%s)-t ))s $(grep -v 'Fra:\|Saved\|CUEW' farm_last.txt | tail -1 | cut -c1-160)" >> done.txt; done
