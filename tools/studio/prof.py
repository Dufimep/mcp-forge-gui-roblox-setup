import rs,json,sys
sys.path.insert(0,'/home/user/guardian-rising/tools')
import push
def tool(n,a,to=55):
    r_,b=rs.post({"jsonrpc":"2.0","id":2,"method":"tools/call","params":{"name":n,"arguments":a}})
    t=b.decode()
    if not t.lstrip().startswith("{"): t=[l[5:].strip() for l in t.splitlines() if l.startswith("data:") and '"id":2' in l][-1]
    return "".join(c.get("text","") for c in json.loads(t)["result"]["content"])
def lu(code,target='client'): return tool('run_luau',{'code':code,'target':target,'timeout':20})
def cap(tag,s=1.6):
    x=tool('capture_profile',{'seconds':s,'top':40,'spikes':0,'scripts':False});j=json.loads(x[x.index('{'):x.rindex('}')+1])
    g={k['name']:round(k['self_ms_per_frame'],1) for k in j['scopes'] if k['name'].startswith('gpu')}
    c={k['name']:round(k['mean']) for k in j['counters'] if k['name'] in('scene draw calls','scene triangles','shadow draw calls','shadow triangles','lights')}
    print(tag,'fps',round(j['frames']['render']['per_second'],1),'gpu ms',round(j['frames']['gpu']['mean_ms'],1),dict(sorted(g.items(),key=lambda a:-a[1])[:6]),c,flush=True)
