#!/bin/bash
# The draw at the Spirit Gate as the player sees it, 3D and interface together, offline.
# KIND=ult|own|st film.sh <id> <times>: the same for an ultimate, a technique, a strike
# film.sh <banner>_<k> <t1,t2,...>            -> contact sheet  $O/<banner>_<k>.png      (COLS=4)
# film.sh <banner>_<k> <from>-<to>@<fps>      -> film           $O/<banner>_<k>.mp4
S=/tmp/claude-0/s/451803826324/scratchpad; N=$1; O=${OUT:-$S/view/film}/$N; mkdir -p $O; W=${W:-640}; H=${H:-296}; cd /home/user/guardian-rising
[ -n "$NOEXPORT" ] || python3 tools/sim/sim.py export >/dev/null
T=$(python3 - "$2" <<'P'
import sys,re
a=sys.argv[1];m=re.match(r'([\d.]+)-([\d.]+)@(\d+)$',a)
print(','.join('%.3f'%(float(m[1])+i/int(m[3])) for i in range(int((float(m[2])-float(m[1]))*int(m[3])))) if m else a)
P
)
n=$(tr ',' '\n' <<< "$T" | wc -l); find $O -maxdepth 1 -name 'c_*' -delete; find $O -maxdepth 1 -name 'c.json' -delete
T=170 VP=${VP:-844x390} tools/sim/off.sh vfx ${KIND:-wish} $N $O/c.json "$T" "${ACTS:-}" "ui${EXTRA:+ $EXTRA}" ${TOUCH:+touch} > $O/log.txt 2>&1; grep -v "^PASS" $O/log.txt | tail -5 | cut -c1-300; [ -f $O/c.json ] || exit 1
P=${P:-3}; K=$(( (n+P-1)/P ))
for i in $(seq 0 $((P-1))); do a=$((i*K)); echo "[{\"out\":\"$O/c_$i.png\",\"shot\":\"$O/c.json\",\"views\":\"cam\",\"size\":\"${W}x${H}\",\"part\":[$a,$((a+K))]}]" > $O/c_j$i.json; (cd $S/view && node fx.js - $O/c_j$i.json) & done
(cd $S/view; R=${O#$S/view/}; CLEAR=1 DPR=$(python3 -c "print($W/844)") VPS=1 node gui.js 844 390 $R $(for i in $(seq 1 $n); do echo c_ui$i; done) | grep -v " ok\|^--\|tiny\|ERR.*null" | sort -u | head -8) & wait
$S/bl/bin/python - $O $n $K "${COLS:-4}" "$2" <<'P'
import sys,os,subprocess
from PIL import Image,ImageDraw
o,n,k,c,a=sys.argv[1],int(sys.argv[2]),int(sys.argv[3]),int(sys.argv[4]),sys.argv[5];F=[]
for i in range(n):
    p=f'{o}/c_{i//k}_cam{i}.png';b=Image.open(p).convert('RGBA');u=Image.open(f'{o}/c_ui{i+1}.png').convert('RGBA').resize(b.size,Image.LANCZOS);b.alpha_composite(u);F.append(b.convert('RGB'))
w,h=F[0].size
if '@' in a:
    for i,f in enumerate(F): f.crop((0,0,w//2*2,h//2*2)).save(f'{o}/c_f{i:04d}.png')
    subprocess.run(['ffmpeg','-v','error','-y','-framerate',a.split('@')[1],'-i',f'{o}/c_f%04d.png','-pix_fmt','yuv420p','-crf','20',o+'.mp4'],check=True)
    c=6;q=list(range(0,n,max(1,n//24)))[:24]
else: q=range(n)
t=a.split(',') if '@' not in a else ['%.2f'%(float(a.split('-')[0])+i/int(a.split('@')[1])) for i in range(n)]
s=Image.new('RGB',(w*c,h*-(-len(q)//c)))
for j,i in enumerate(q): ImageDraw.Draw(F[i]).text((6,4),t[i],fill='yellow');s.paste(F[i],(j%c*w,j//c*h))
s.save(o+'.png');print(o+'.png',s.size)
P
