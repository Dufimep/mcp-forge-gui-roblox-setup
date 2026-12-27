# shot.py out.png px py pz lx ly lz  -> set camera and screenshot
import sys;sys.path.insert(0,'/home/user/guardian-rising/tools')
import push,rs
out=sys.argv[1]; a=[float(x) for x in sys.argv[2:8]]
if a:
    print(push.raw('run_luau',{'code':'workspace.CurrentCamera.CameraType=Enum.CameraType.Fixed workspace.CurrentCamera.CFrame=CFrame.lookAt(Vector3.new(%f,%f,%f),Vector3.new(%f,%f,%f))'%tuple(a),'timeout':10})[:120])
rs.call('screenshot',{},img=out)
