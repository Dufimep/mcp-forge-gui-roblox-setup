# 4.7 in RuStudio's own Play: save protected first; open the new pages, press the claim, look, read errors, stop
from sel46 import *
import rs,os
def info(): s=tool('session_info',{}); return json.loads(s[s.index('{'):])
def pic(n):
    try: rs.call('screenshot',img=f'l76/{n}.png'); return os.path.exists(f'l76/{n}.png')
    except Exception as e: return repr(e)[:80]
k=info(); assert k['mode']=='edit' and not k['unsaved_changes'],k['mode']
t0=time.time()
try: tool('play',{})
except Exception as e: print('play',repr(e)[:80])
try:
    PR='''local P=game:GetService("Players") local s=game:GetService("ServerScriptService") for i=1,30 do local p=P:GetPlayers()[1] local h=s:FindFirstChild("StudioDebug",true) if p and h then local r=h:Invoke("protect",p) if r then return "PROTECTED" end end task.wait(.2) end return "no"'''
    for _ in range(6):
        try: r=c(PR,'server')
        except Exception as e: r=repr(e)
        print(round(time.time()-t0),'save',r[:80])
        if 'PROTECTED' in r: break
        time.sleep(2)
    else: raise SystemExit
    for i in range(10):
        time.sleep(2); w=c('local m=game:GetService("Players").LocalPlayer.PlayerGui:FindFirstChild("Menus") return tostring(m~=nil and m:FindFirstChild("Root")~=nil and m.Root:FindFirstChild("FreePearls")~=nil)')
        if 'true' in w: break
    print(round(time.time()-t0),'menus',w[:80]); time.sleep(3)
    TX='''local w=game:GetService("Players").LocalPlayer.PlayerGui.Menus.Root:FindFirstChild("%s") local o={} for _,d in w:GetDescendants() do if (d:IsA("TextLabel") or d:IsA("TextButton")) and d.Text~="" then local v,q=true,d while q and q~=w do if q:IsA("GuiObject") and not q.Visible then v=false break end q=q.Parent end if v then table.insert(o,d.Text) end end end return tostring(w.Visible).." | "..table.concat(o," / "):sub(1,420)'''
    OPEN='local M=require(game:GetService("Players").LocalPlayer.PlayerScripts.Client.Menus) M.Open("%s") return "open"'
    CALL='''local pg=game:GetService("Players").LocalPlayer.PlayerGui local g=game:GetService("GuiService") for _,b in pg:GetDescendants() do if b:IsA("GuiButton") and (b.Name=="%s") and b.AbsoluteSize.X>5 and not b:IsDescendantOf(pg.Menus) then b.Selectable=true g.SelectedObject=b return b:GetFullName() end end return "none"'''
    def go(n):
        r=c(CALL%n); tool('send_input',{'steps':[{'key':'Enter','hold':0.1}]}); time.sleep(1.2); return r
    print('admin',go('AdminButton')[:140])
    GIVE='''local pg=game:GetService("Players").LocalPlayer.PlayerGui local g=game:GetService("GuiService") local w=pg:FindFirstChild("AdminMenu") or pg.Menus.Root:FindFirstChild("Admin") if not w then return "no window" end for _,f in w:GetDescendants() do if f.Name=="Give" then local b=f:IsA("GuiButton") and f or f:FindFirstChildWhichIsA("GuiButton",true) if b then b.Selectable=true g.SelectedObject=b return b:GetFullName() end end end return "none"'''
    LOOK='''local me=game:GetService("Players").LocalPlayer local s=me.PlayerGui:FindFirstChild("Anew",true) if not s then return "no strip" end local o={} local q=s while q and q:IsA("GuiObject") do if not q.Visible then table.insert(o,"hidden:"..q.Name.."/"..q.Parent.Name) end q=q.Parent end return "window open="..tostring(me.PlayerGui.Menus.Root.Admin.Visible).." | selected="..tostring(game:GetService("GuiService").SelectedObject).." | "..table.concat(o,",").." | pos "..tostring(s.AbsolutePosition).." size "..tostring(s.AbsoluteSize).." window "..tostring(me.PlayerGui.Menus.Root.Admin.AbsolutePosition).." "..tostring(me.PlayerGui.Menus.Root.Admin.AbsoluteSize)'''
    print('after admin',c(LOOK)[:500])
    print('give',c(GIVE)[:160]); print('before key',c(LOOK)[:200]); tool('send_input',{'steps':[{'key':'Enter','hold':0.1}]}); time.sleep(1.5)
    print('after give',c(LOOK)[:500])
    print('pic',pic('admin50'))
    x=tool('read_output',{'levels':['error'],'limit':10}); [print('ERR',l['at'],l['text'][:220]) for l in json.loads(x[x.index('{'):])['lines']]
finally:
    try:
        x=tool('read_output',{'levels':['error'],'limit':5}); [print(l['at'],l['level'],l['text'][:220]) for l in json.loads(x[x.index('{'):])['lines']]
    except Exception as e: print(repr(e)[:80])
    try: print('stop',str(tool('stop',{}))[:40].replace('\n',' ')); time.sleep(2); print(info()['mode'])
    except Exception as e: print('stop?',repr(e)[:80])
