"""Saves meshes from out/ as Mesh assets on the owner's own Roblox account through the open Studio (edit mode only).
Resumable: manifest.json keeps mesh key -> asset id. send.py <seconds> [KB per call] [name filter]"""
import sys,json,glob,os,time
S='/tmp/claude-0/s/451803826324/scratchpad';sys.path.insert(0,S)
import rs
H='/home/user/guardian-rising/tools/forge/manifest.json';M=json.load(open(H)) if os.path.exists(H) else {}
OUT=os.environ.get('FORGE_OUT',S+'/m3/out')
def raw(n,a):
    r,b=rs.post({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":n,"arguments":a}});t=b.decode()
    if not t.lstrip().startswith("{"): t=[l[5:].strip() for l in t.splitlines() if l.startswith("data:") and '"id":2' in l][-1]
    d=json.loads(t)
    if "error" in d: raise RuntimeError(str(d["error"])[:300])
    return "\n".join(c.get("text","") for c in d["result"]["content"])
LUA='''if game:GetService("RunService"):IsRunning() then return "RUNNING" end
local AS=game:GetService("AssetService") local list=game:GetService("HttpService"):JSONDecode([==[%s]==]) local out={} local left=#list local t0=os.clock()
for _,d in ipairs(list) do task.spawn(function()
 local ok,why=pcall(function()
  local em=AS:CreateEditableMesh() local V,N,C,ck,nk={},{},{},{},{} local v=d.v local bad=0
  for i=1,#v//9 do local o=(i-1)*9
   V[i]=em:AddVertex(Vector3.new(v[o+1]/1000,v[o+2]/1000,v[o+3]/1000))
   local n=v[o+4]..","..v[o+5]..","..v[o+6] nk[n]=nk[n] or em:AddNormal(Vector3.new(v[o+4],v[o+5],v[o+6]).Unit) N[i]=nk[n]
   local k=v[o+7]..","..v[o+8]..","..v[o+9] ck[k]=ck[k] or em:AddColor(Color3.new(v[o+7]/100,v[o+8]/100,v[o+9]/100),1) C[i]=ck[k] end
  local f=d.f for i=1,#f,3 do local a,b,c=f[i]+1,f[i+1]+1,f[i+2]+1 local ok,t=pcall(em.AddTriangle,em,V[a],V[b],V[c]) if ok and t then em:SetFaceNormals(t,{N[a],N[b],N[c]}) em:SetFaceColors(t,{C[a],C[b],C[c]}) else bad+=1 end end
  local res,id=AS:CreateAssetAsync(em,Enum.AssetType.Mesh,{Name=d.n,Description="Guardian Rising model part"})
  pcall(function() em:Destroy() end)
  out[d.k]=res==Enum.CreateAssetResult.Success and {id,bad} or {0,tostring(res)}
 end)
 if not ok then out[d.k]={0,tostring(why)} end
 left-=1 end) end
while left>0 and os.clock()-t0<42 do task.wait(0.05) end
return "T"..math.floor((os.clock()-t0)*10)/10 .." "..game:GetService("HttpService"):JSONEncode(out)'''
def todo(flt=None):
    seen=set();r=[]
    for p in sorted(glob.glob(OUT+'/*.json')):
        e=json.load(open(p))
        if flt and flt not in p: continue
        for m in e['meshes']:
            if m['key'] in M or m['key'] in seen: continue
            seen.add(m['key']);r.append(dict(k=m['key'],n=f"GR_{e['folder']}_{e['name']}_{m['j']}"[:48],v=[x for q in m['v'] for x in q],f=m['f']))
    return r
def run(seconds,kb=260,flt=None):
    t0=time.time();T=todo(flt);print('left',len(T));bad=0
    while T and time.time()-t0<seconds:
        batch=[];size=0
        while T and (not batch or size+len(json.dumps(T[0]))<kb*1000) and len(batch)<14: x=T.pop(0);batch.append(x);size+=len(json.dumps(x))
        t=time.time()
        try: o=raw('run_luau',{'code':LUA%json.dumps(batch,separators=(',',':')),'timeout':50})
        except Exception as e: print('call failed',str(e)[:200]);bad+=1;time.sleep(3);T=batch+T;kb=max(60,kb*.6)
        else:
            try: d=json.loads(json.loads(o)['returned'][0].split(' ',1)[1])
            except Exception: print('unreadable',o[:400]);bad+=1;T=batch+T
            else:
                n=0
                for q,v in d.items():
                    if v[0]: M[q]=v[0];n+=1
                    else: print('refused',q,str(v[1])[:160]);bad+=1
                    if v[0] and v[1]: print('dropped triangles',q,v[1])
                json.dump(M,open(H,'w'),separators=(',',':'));print(f'{n}/{len(batch)} in {time.time()-t:.1f}s ({size//1000} KB)')
                T=[x for x in batch if x['k'] not in M]+T if n<len(batch) and bad<4 else T
        if bad>=4: print('stopping after repeated trouble');break
    print('saved',len(M),'left',len(T))
if __name__=='__main__': run(float(sys.argv[1]),float(sys.argv[2]) if len(sys.argv)>2 else 260,sys.argv[3] if len(sys.argv)>3 else None)
