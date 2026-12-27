# Sync src/ into the open RuStudio place. Refuses to touch anything unless the place is in edit mode.
import sys,json,hashlib,pathlib,io,contextlib
sys.path.insert(0,'/tmp/claude-0/s/451803826324/scratchpad')
import rs
ROOT=pathlib.Path('/home/user/guardian-rising/src'); CACHE=pathlib.Path('/home/user/guardian-rising/tools/.pushed.json')
def raw(name,args):
    b=io.StringIO()
    with contextlib.redirect_stdout(b): rs.call(name,args)
    return b.getvalue()
def mode():
    return json.loads(raw('session_info',{}).split(' ',1)[1])['mode']
if __name__=='__main__':
    if mode()!='edit': sys.exit('place is not in edit mode; nothing pushed')
    old=json.loads(CACHE.read_text()) if CACHE.exists() and '--all' not in sys.argv else {}
    n=0;batch=[];size=0;new=dict(old)
    def flush():
        global batch,size
        if not batch: return
        code='''local HS=game:GetService("HttpService")
local out={}
for _,it in ipairs(HS:JSONDecode(%s)) do
 local parent=game:GetService(it.path[1])
 for i=2,#it.path-1 do local c=parent:FindFirstChild(it.path[i]) if not c then c=Instance.new("Folder") c.Name=it.path[i] c.Parent=parent end parent=c end
 local name=it.path[#it.path]
 local s=parent:FindFirstChild(name)
 if s and s.ClassName~=it.class then s:Destroy() s=nil end
 if not s then s=Instance.new(it.class) s.Name=name end
 s.Source=it.src s.Parent=parent
 out[#out+1]=name..":"..#s.Source
end
return table.concat(out," ")''' % lua(json.dumps(batch))
        r=raw('run_luau',{'code':code,'timeout':50}); print(r[:1500])
        if 'returned' not in r: sys.exit('push failed')
        batch=[];size=0
    def lua(s):
        k=0
        while ']'+'='*k+']' in s: k+=1
        return '['+'='*k+'[\n'+s+'\n]'+'='*k+']'
    for f in sorted(ROOT.rglob('*.luau')):
        t=f.read_text(); h=hashlib.sha1(t.encode()).hexdigest(); rel=str(f.relative_to(ROOT))
        if old.get(rel)==h: continue
        first,rest=t.split('\n',1)
        cls='LocalScript' if '(LocalScript)' in first else 'ModuleScript' if '(ModuleScript)' in first else 'Script'
        p=list(f.relative_to(ROOT).with_suffix('').parts)
        if p[0]=='StarterPlayer': pass
        batch.append({'path':p,'class':cls,'src':rest}); size+=len(rest); new[rel]=h; n+=1
        if size>150000: flush()
    flush(); CACHE.write_text(json.dumps(new)); print('pushed',n)
