import json,base64,time,sys
sys.path.insert(0,'/home/user/guardian-rising/tools')
from lu import lu
import push
assert push.mode()=='edit','not in edit mode'
L=json.load(open('live/list.json'));t=time.time()
print(lu('''local s=game:GetService("ServerStorage") local o=s:FindFirstChild("GR_Staging") if o then o:Destroy() end o=Instance.new("Folder") o.Name="GR_Staging"
for _,p in ipairs(game:GetService("HttpService"):JSONDecode([==[%s]==])) do local at=o for w in string.gmatch(p,"[^/]+") do local c=at:FindFirstChild(w) if not c then c=Instance.new("Folder") c.Name=w c.Parent=at end at=c end end
o.Parent=s return "staging"'''%json.dumps(L['folders'])))
bad=[]
def send(l):
    b=base64.b64encode(open(f"live/{l['file']}.rbxm",'rb').read()).decode()
    r=lu('''local E,S=game:GetService("EncodingService"),game:GetService("SerializationService")
local o=game:GetService("ServerStorage").GR_Staging local at=o for w in string.gmatch("%s","[^/]+") do local c=at:FindFirstChild(w) if not c then c=Instance.new("Folder") c.Name=w c.Parent=at end at=c end
local list=S:DeserializeInstancesAsync(E:Base64Decode(buffer.fromstring("%s"))) local n=0
for _,i in ipairs(list) do n+=1+#i:GetDescendants() i.Parent=at end return #list,n'''%(l['path'],b))
    ok=r==[l['items'],l['count']];
    if not ok: bad.append((l,r))
from concurrent.futures import ThreadPoolExecutor as P
with P(4) as x: list(x.map(send,L['list']))
print('sent',len(L['list']),'wrong',[(l['file'],str(r)[:120]) for l,r in bad],round(time.time()-t,1),'s')
if bad: sys.exit(1)
