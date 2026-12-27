# Upload the simulator + patched copies of src into ServerStorage.SimRun (edit mode) and run test chunks in it.
import sys,re,json,pathlib;sys.path.insert(0,'/home/user/guardian-rising/tools')

R=pathlib.Path('/home/user/guardian-rising/src'); D=pathlib.Path('/home/user/guardian-rising/tools/sim')
HEAD='local SIM = require(game:GetService("ServerStorage").SimRun.Sim) local game, task, os, Instance, warn = SIM.game, SIM.task, SIM.os, SIM.Instance, SIM.warn'
EV='Activated|MouseButton1Down|MouseButton1Up|InputBegan|InputEnded|MouseEnter|MouseLeave|Died|FocusLost'
def patch(t):
    t=t.split('\n',1)[1]
    t=t.replace('workspace:GetServerTimeNow()','SIM.time()')
    t=re.sub(r'(\b[\w.]+)\.(%s):(Connect|Once)\('%EV,lambda m:m.group(0) if m.group(1) in('UserInputService','UIS') else 'SIM.on(%s, "%s"):%s('%m.groups(),t)
    t=re.sub(r'\.Parent = player$','.Parent = SIM.host(player)',t,flags=re.M)
    return HEAD+'\n'+t
def lua(s):
    k=0
    while ']'+'='*k+']' in s: k+=1
    return '['+'='*k+'[\n'+s+'\n]'+'='*k+']'
def collect():
    items=[]
    for f in sorted(R.rglob('*.luau')):
        p=list(f.relative_to(R).with_suffix('').parts)
        if p[:2]==['ReplicatedStorage','Shared']: q=p[1:]
        elif p[:2]==['ServerScriptService','Server']: q=p[2:]
        elif p[:2]==['StarterPlayer','StarterPlayerScripts']: q=p[2:]
        elif p[0]=='ReplicatedFirst': q=['First']+p[1:]
        else: continue
        t=patch(f.read_text())
        if q[-1] in('Main','ClientMain') or q[0]=='First': t+='\nreturn true\n'
        items.append((q,t))
    return items
def export(path=None):
    import os
    path=path or os.environ.get('SIMPACK','/tmp/claude-0/s/451803826324/scratchpad/patched.json')
    open(path,'w').write(json.dumps(collect()))
def upload():
    import push
    assert push.mode()=='edit'
    items=[(['Sim'],(D/'Sim.luau').read_text())]+collect()
    batch=[];n=0;first=True
    def flush():
        nonlocal batch,n,first
        code='''local SS=game:GetService("ServerStorage") %s
local root=SS:FindFirstChild("SimRun") or Instance.new("Folder") root.Name="SimRun" root.Parent=SS
for _,it in ipairs(game:GetService("HttpService"):JSONDecode(%s)) do local p=root for i=1,#it[1]-1 do local c=p:FindFirstChild(it[1][i]) if not c then c=Instance.new("Folder") c.Name=it[1][i] c.Parent=p end p=c end
 local m=Instance.new("ModuleScript") m.Name=it[1][#it[1]] m.Source=it[2] m.Parent=p end return #root:GetDescendants()'''%('local o=SS:FindFirstChild("SimRun") if o then o:Destroy() end' if first else '',lua(json.dumps(batch)))
        r=push.raw('run_luau',{'code':code,'timeout':40}); assert 'returned' in r,r[:600]
        first=False;batch=[];n=0
    for q,t in items:
        batch.append([q,t]);n+=len(t)
        if n>200000: flush()
    if batch: flush()
def run(code,timeout=50):
    import push
    r=push.raw('run_luau',{'code':'local Sim=require(game:GetService("ServerStorage").SimRun.Sim)\n'+code,'timeout':timeout})
    try: d=json.loads(r.split(' ',1)[1])
    except Exception: return r[:3000]
    if 'returned' in d and not d.get('output'): return d['returned']
    return d
def show(x):
    if isinstance(x,list):
        for i in x:
            if isinstance(i,(list,dict)): print(json.dumps(i,indent=0,ensure_ascii=False)[:5500])
            else: print(i)
    else: print(json.dumps(x,ensure_ascii=False)[:4000])
BOOT='''
Sim.snapshot() Sim.me=Sim.make("Tester",7001) Sim.Players.LocalPlayer=Sim.me
local ok,e=pcall(function() local co=Sim.task.spawn(function() require(game:GetService("ServerStorage").SimRun.Main) end) end)
Sim.join(Sim.me,Vector3.new(0,4,30)) Sim.run(0.5,8)
Sim.task.spawn(function() require(game:GetService("ServerStorage").SimRun.ClientMain) end)
local ran=Sim.run(3,25)
return ok,e,"ran "..ran.." frames avg ms "..Sim.frameSum/Sim.frames*1000 .." max "..Sim.frameMax*1000,Sim.report(true)'''
if __name__=='__main__' and 'export' in sys.argv: export()
elif __name__=='__main__':
    upload(); print('uploaded'); show(run(BOOT))
