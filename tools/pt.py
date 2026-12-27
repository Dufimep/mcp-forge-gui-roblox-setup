# Play-test helpers. start() refuses unless the place is in edit mode, and protects the save first.
import sys,json;sys.path.insert(0,'/home/user/guardian-rising/tools')
import push,rs
def lu(code,target='server',timeout=25):
    r=push.raw('run_luau',{'code':code,'target':target,'timeout':timeout})
    try:
        d=json.loads(r.split(' ',1)[1]); out=d.get('returned'); o=d.get('output')
        return out if not o else {'ret':out,'out':o[:12]}
    except Exception: return r[:1500]
def log(limit=60,levels=('warn','error')):
    return push.raw('read_output',{'levels':list(levels),'limit':limit})[:6000]
def start():
    assert push.mode()=='edit','a Play session is already running'
    print(push.raw('play',{})[:300])
    print('protect:',lu('''local P=game:GetService("Players") local h=game:GetService("ServerScriptService").Server:WaitForChild("StudioDebug",10)
if not h then return "no hook" end
for i=1,60 do local p=P:GetPlayers()[1] if p then local r=h:Invoke("protect",p) if r~="no profile" then return p.Name~="" and r end end task.wait(.25) end return "timeout"'''))
def stop(): print(push.raw('stop',{})[:200])
