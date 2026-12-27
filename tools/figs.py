import sys;sys.path.insert(0,'/home/user/guardian-rising/tools')
import push
assert push.mode()=='edit'
print(push.raw('run_luau',{'code':'''local T=game:GetService("ServerStorage").Tools
local ok,n=pcall(function()
 local tmp=Instance.new("Folder") tmp.Name="ToolsRun" tmp.Parent=game:GetService("ServerStorage")
 local f={} for _,k in ipairs({"Builder","Figures"}) do f[k]=T[k]:Clone() f[k].Parent=tmp end
 local r=require(f.Figures).Build() tmp:Destroy() return r end)
return ok,n''','timeout':50}))
