import json,time
from prof import tool
def c(q,t='client'):
    r=tool('run_luau',{'code':q,'target':t,'timeout':8}); return ' '.join(r[r.index('returned')+10:][:500].split()) if 'returned' in r else r[:300]
ST='''local pg=game:GetService("Players").LocalPlayer.PlayerGui local w=pg.Menus.Root.Forge local s=pg:FindFirstChild("Smithy") return "window "..tostring(w.Visible).." desk "..tostring(pg.ForgeDesk.Enabled).." smithy "..tostring(s and s.DisplayOrder).." cam "..workspace.CurrentCamera.CameraType.Name'''
PRESS='''local pg=game:GetService("Players").LocalPlayer.PlayerGui local g=game:GetService("GuiService") for _,b in pg.%s:GetDescendants() do if b:IsA("GuiButton") and b.Name=="%s" and b.AbsoluteSize.X>5 then b.Selectable=true g.SelectedObject=b return "ok" end end return "none"'''
def press(where,name,wait=1.1):
    r=c(PRESS%(where,name)); tool('send_input',{'steps':[{'key':'Enter','hold':0.1}]}); time.sleep(wait); return r
def pad(): 
    c('local h=game:GetService("Players").LocalPlayer.Character h:PivotTo(h:GetPivot()+Vector3.new(40,3,0)) return 1'); time.sleep(1.3)
    c('local h=game:GetService("Players").LocalPlayer.Character h:PivotTo(CFrame.new(workspace.Map.BossArea.RelicPad.Position+Vector3.new(0,4,0))) return 1'); time.sleep(3)
W='''local pg=game:GetService("Players").LocalPlayer.PlayerGui local g=pg:FindFirstChild("Coach") local b=g and g.Root:FindFirstChild("Bubble",true) local t={} if b then for _,l in b:GetDescendants() do if l:IsA("TextLabel") and l.Text~="" and l.Visible then table.insert(t,l.Text) end end end local vis=b~=nil local q=b while q and q:IsA("GuiObject") do vis=vis and q.Visible q=q.Parent end local kids={} for _,k in g.Root:GetChildren() do table.insert(kids,k.Name..":"..(k:IsA("GuiObject") and tostring(k.Visible) or "-")) end local p=game:GetService("Players").LocalPlayer.Character:GetPivot().Position return "shown "..tostring(vis).." en "..tostring(g.Enabled).." pos "..tostring(b.AbsolutePosition).." ["..table.concat(t," / ").."] at "..math.floor(p.X)..","..math.floor(p.Y)..","..math.floor(p.Z).." "..table.concat(kids," ")'''
WALK='''local P=require(game.ReplicatedStorage.Shared.Tutorial) local c=game:GetService("Players").LocalPlayer.Character local to=P.Isle+P.Spots.%s+Vector3.new(0,4,0) for i=1,40 do local f=c:GetPivot().Position local v=(to-f)*Vector3.new(1,0,1) if v.Magnitude<2 then break end c:PivotTo(CFrame.new(f+v.Unit*math.min(3,v.Magnitude))*c:GetPivot().Rotation) task.wait(.05) end return "walked"'''
