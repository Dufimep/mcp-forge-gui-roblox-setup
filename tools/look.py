# look.py <folder> <spacing> <perRow> <height> <out.png> [yaw]: line up models far from the map and photograph them
import sys,json,base64
sys.path.insert(0,'/home/user/guardian-rising/tools')
import push,rs
folder,sp,per,h,out=sys.argv[1],float(sys.argv[2]),int(sys.argv[3]),float(sys.argv[4]),sys.argv[5]
only=sys.argv[6] if len(sys.argv)>6 else ''
yaw=float(sys.argv[7]) if len(sys.argv)>7 else 0
assert push.mode()=='edit'
r=push.raw('run_luau',{'code':f'''
local old=workspace:FindFirstChild("LookBook") if old then old:Destroy() end
local F=Instance.new("Folder") F.Name="LookBook" F.Parent=workspace
local base=Vector3.new(0,600,-3000)
local list={{}}
local src=game:GetService("ReplicatedStorage").Assets
for part in string.gmatch("{folder}","[^/]+") do src=src:FindFirstChild(part) or game:GetService("ServerStorage"):FindFirstChild(part) end
for _,m in ipairs(src:GetChildren()) do if "{only}"=="" or string.find(",{only},",","..m.Name..",",1,true) then list[#list+1]=m end end
table.sort(list,function(a,b) return a.Name<b.Name end)
local rows=math.ceil(#list/{per})
local names={{}}
for i,m in ipairs(list) do
 local c=m:Clone()
 local hh=c:GetAttribute("Height") or select(2,c:GetBoundingBox()).Y
 c:ScaleTo({h}/hh)
 local col=(i-1)%{per} local row=math.floor((i-1)/{per})
 local n=math.min({per},#list-row*{per})
 c:PivotTo(CFrame.new(base+Vector3.new(((col-(n-1)/2))*-{sp},(rows-1-row)*{sp}*1.05,0))*CFrame.Angles(0,math.rad({yaw}),0))
 c.Parent=F
 names[#names+1]=m.Name
end
local wall=Instance.new("Part") wall.Anchored=true wall.Size=Vector3.new(2000,2000,1) wall.CFrame=CFrame.new(base+Vector3.new(0,0,120)) wall.Color=Color3.fromRGB(96,112,150) wall.Material=Enum.Material.SmoothPlastic wall.Parent=F
local W=math.min({per},#list)*{sp} local H=rows*{sp}*1.05
local mid=base+Vector3.new(0,(rows-1)*{sp}*1.05/2+{h}*0.5,0)
local fov=30
local d=math.max(H/2/math.tan(math.rad(fov/2)), W/2/math.tan(math.rad(fov/2))/1.9)*1.06
local cam=workspace.CurrentCamera cam.CameraType=Enum.CameraType.Scriptable cam.FieldOfView=fov
cam.CFrame=CFrame.lookAt(mid+Vector3.new(0,H*0.05,-d),mid) cam.Focus=CFrame.new(mid)
task.wait(0.3)
return table.concat(names," ")''','timeout':30})
print(r[:600])
rs.call('screenshot',{},img=out)
