# Build props + map inside the open place (edit mode only).
import sys;sys.path.insert(0,'/home/user/guardian-rising/tools')
import push
assert push.mode()=='edit'
what=sys.argv[1]
mods={'props':['Builder','Props'],'figures':['Builder','Figures'],'map':['MapBuilder']}[what]
main={'props':'Props','figures':'Figures','map':'MapBuilder'}[what]
call={'props':'.Build()','figures':'.Build()','map':'.Build()'}[what]
names=','.join('"%s"'%m for m in mods)
print(push.raw('run_luau',{'code':'''local T=game:GetService("ServerStorage").Tools
local ok,n=pcall(function()
 local tmp=Instance.new("Folder") tmp.Name="ToolsRun" tmp.Parent=game:GetService("ServerStorage")
 local f={} for _,k in ipairs({%s}) do f[k]=T[k]:Clone() f[k].Parent=tmp end
 local t0=os.clock()
 local ok2,r=pcall(function() return require(f.%s)%s end)
 tmp:Destroy()
 if not ok2 then error(r) end
 return tostring(r).." in "..string.format("%%.1fs",os.clock()-t0) end)
return ok,n'''%(names,main,call),'timeout':110}))
