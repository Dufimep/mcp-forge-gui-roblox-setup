S=/tmp/claude-0/s/451803826324/scratchpad; cd $S/lean; mkdir -p $S/view/newG; rm -f $S/view/newG/*.json
python3 proto_g.py && python3 /home/user/guardian-rising/tools/ui48/world.py && python3 tools/sim/sim.py export | tail -1; T=55 tools/sim/off.sh gui $S/view/newG touch slim 2>&1 | tail -${L:-6} | cut -c1-400
python3 - <<'Q'
import json,glob
for f in glob.glob('/tmp/claude-0/s/451803826324/scratchpad/view/newG/*.json'):
    if f.endswith(('hub.json','fight.json')): continue
    d=json.load(open(f)); d['touch']=False; json.dump(d,open(f,'w'))
Q
cd $S/view; CLEAR=1 DPR=2 VPS=1 timeout 58 node gui.js 844 390 newG $(ls newG | grep json | sed 's/.json//' | tr '\n' ' ') | grep -v "small target\| ok$" | cut -c1-300
cat > $S/sheet3.py <<'P'
src=open('/tmp/claude-0/s/451803826324/scratchpad/sheet.py').read().split("R,G=")[0]; exec(src)
S_=comp
def comp(ui,bg):
    if not any(x in ui for x in ('s_guard','s_bag','s_quests','s_all')): return S_(ui,bg)
    b=Image.open(S+bg).convert('RGB').filter(ImageFilter.GaussianBlur(9)); b.save(S+'l70/_blur.png'); return S_(ui,'l70/_blur.png')
import os,sys
h,c='gB_walk.png','view/fly_fightb/f_fightb091.png'; Y=(236,229,216)
have=[x for x in (('lobby','s_hub',h),('bertarung','s_fight',c),('menu','s_all',h),('jendela Guardians','s_guard',h),('tas','s_bag',h),('jendela Quests','s_quests',h)) if os.path.exists(S+'view/newG/'+x[1]+'.png')]
sheet([(t,Y,'newG/'+u,b) for t,u,b in have],S+'g_all.png')
O='/home/user/guardian-rising/preview/'
L=[(t,Y,'newG/'+u,b) for t,u,b in have]
sheet(L[:3],O+'ui-gaya-baru-1-layar-dan-menu.png'); sheet(L[3:],O+'ui-gaya-baru-2-jendela.png')
P
$S/bl/bin/python $S/sheet3.py
