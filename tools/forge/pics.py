"""Saves the game's own pictures (effect films, stills, Pearl, Seal, star) as Image assets on the owner's own Roblox account
through the open Studio, edit mode only. Resumable: pics.json keeps name -> asset id. pics.py <seconds> [names]   pics.py --size   pics.py --write"""
import sys, os, json, time, base64, re
S = '/tmp/claude-0/s/451803826324/scratchpad'; sys.path[:0] = [S, S + '/py_zstd', S + '/snd/py']
import numpy as np, zstandard
from PIL import Image
HERE = os.path.dirname(os.path.abspath(__file__)); H = HERE + '/pics.json'; DONE = json.load(open(H)) if os.path.exists(H) else {}
ICONS = HERE + '/../../src/ReplicatedStorage/Shared/Icons.luau'
NAMES = {}; name = lambda f: NAMES.get(f) or os.path.basename(f)[:-4]
def wanted():
    """placeholder id -> picture, from the viewer's list (the ids the source holds until the real ones are known)"""
    ids = json.load(open(S + '/view/spr/ids.json')); src = open(ICONS).read(); r = {}
    for k, v in ids.items():
        big = v.startswith(('floor_', 'sky_')) # skies and arena floors travel as JPEG and are unpacked over there
        if big and len(k) == 10 and k in src: # a placeholder, not a picture that is there already
            r[k] = os.path.realpath(HERE + ('/../../assets/floors/%s.png' % v[6:] if v[0] == 'f' else '/../../assets/skies/%s.jpg' % v[4:])); NAMES[r[k]] = v
        if big: continue
        if re.match('9[0-9]00000',k) and k in src: r[k] = os.path.realpath(f'{S}/view/spr/vfx_{v}.png') if os.path.exists(f'{S}/view/spr/vfx_{v}.png') else f"{S}/films/{v.replace('film_', '')}.png"
    return r
FILMS = 'boom dust flame smoke wisp pillar strike tornado claw eclipse petals fissure slash crescent cut arcs splash vortex implode star crystal aura wave stream bubble inkburst talons rend ribbon inkpillar blackhole thornring starcrack eyes im_lines im_ring im_crown im_slash im_crack im_rain'.split()
def packed(path):
    if path in NAMES:
        if path.endswith('.jpg'): im = Image.open(path); d = open(path, 'rb').read()
        else:
            import io; im = Image.open(path).convert('RGB'); o = io.BytesIO(); im.save(o, 'JPEG', quality=90, subsampling=0); d = o.getvalue()
        return *im.size, base64.b64encode(d).decode()
    a = np.asarray(Image.open(path).convert('RGBA')).copy(); h, w = a.shape[:2]; assert max(h, w) <= 1024, path
    # what cannot be seen is not sent: 6 bits of light, clear corners all alike
    a[..., :3] = np.minimum(255, (a[..., :3].astype(int) + 2) // 4 * 4); a[..., 3] = np.where(a[..., 3] < 3, 0, np.minimum(255, (a[..., 3].astype(int) + 1) // 3 * 3))
    # films keep their grey beyond the edge (films.py grows it), or their small versions would get dark rims
    n = os.path.basename(path)[:-4]
    if n not in FILMS and not n.startswith('vfx_wish_'): a[a[..., 3] == 0] = 0
    return w, h, base64.b64encode(zstandard.ZstdCompressor(level=19).compress(a.tobytes())).decode()
PUT = '''if game:GetService("RunService"):IsRunning() then return "RUNNING" end
local SS=game:GetService("ServerStorage") local f=SS:FindFirstChild("GR_Staging") or Instance.new("Folder") f.Name="GR_Staging" f.Parent=SS
local v=f:FindFirstChild("%s") or Instance.new("StringValue") v.Name="%s" v.Value="%s" v.Parent=f return "ok "..#v.Value'''
SAVE = open(HERE + '/jpeg.luau').read().replace('%', '%%') + '''if game:GetService("RunService"):IsRunning() then return "RUNNING" end
local AS,ES=game:GetService("AssetService"),game:GetService("EncodingService") local f=game:GetService("ServerStorage").GR_Staging
local list=game:GetService("HttpService"):JSONDecode([==[%s]==]) local out,left,t0={},#list,os.clock()
for _,d in ipairs(list) do task.spawn(function()
 local ok,why=pcall(function()
  local t={} for i=1,d.n do t[i]=f:FindFirstChild("pic_"..d.name.."_"..i).Value end
  local raw=ES:Base64Decode(buffer.fromstring(table.concat(t)))
  if d.j then raw=jpeg(raw,function() task.wait() end)
   if d.j=="disc" then for y=0,d.h-1 do for x=0,d.w-1 do local r=math.sqrt((x-511.5)^2+(y-511.5)^2)/16 local o=(y*d.w+x)*4 if r>31.8 then buffer.writeu8(raw,o+3,math.clamp((31.9-r)*16,0,1)*255//1) end end end end
  else raw=ES:DecompressBuffer(raw,Enum.CompressionAlgorithm.Zstd) end assert(buffer.len(raw)==d.w*d.h*4,"length "..buffer.len(raw))
  local size=Vector2.new(d.w,d.h) local img=AS:CreateEditableImage({Size=size}) img:WritePixelsBuffer(Vector2.zero,size,raw)
  local res,id=AS:CreateAssetAsync(img,Enum.AssetType.Image,{Name="GR_"..d.name,Description="Guardian Rising picture"}) pcall(function() img:Destroy() end)
  if res==Enum.CreateAssetResult.Success then out[d.name]=id for i=1,d.n do f:FindFirstChild("pic_"..d.name.."_"..i):Destroy() end else out[d.name]=tostring(res).." "..tostring(id) end
 end) if not ok then out[d.name]=tostring(why) end left-=1 end) end
while left>0 and os.clock()-t0<100 do task.wait(0.05) end
return "J"..game:GetService("HttpService"):JSONEncode(out)'''
def main():
    todo = {k: v for k, v in wanted().items() if k not in DONE}
    if sys.argv[1] == '--size':
        for k, v in todo.items(): w, h, b = packed(v); print(k, name(v), w, h, len(b) // 1024, 'KB')
        return
    if sys.argv[1] == '--write':
        s = open(ICONS).read(); n = 0
        for k, v in DONE.items(): n += s.count(k); s = s.replace(k, str(v))
        v = S + '/view/spr/ids.json'; ids = json.load(open(v)); ids.update({str(DONE[k]): n for k, n in list(ids.items()) if k in DONE}); json.dump(ids, open(v, 'w'))
        open(ICONS, 'w').write(s); print(n, 'ids written; placeholders left:', len(re.findall(r'"9\d00000\d{3}"', s))); return
    import send
    from concurrent.futures import ThreadPoolExecutor
    t0 = time.time(); names = sys.argv[2:]; L = [(k, v) for k, v in todo.items() if not names or name(v) in names or name(v).split('_')[0] in names]
    while L and time.time() - t0 < float(sys.argv[1]):
        batch, L = L[:4], L[4:]; t = time.time(); jobs = []
        with ThreadPoolExecutor(3) as pool:
            def one(kv):
                w, h, b = packed(kv[1]); return kv[0], name(kv[1]), w, h, [b[i:i + 190000] for i in range(0, len(b), 190000)]
            made = list(pool.map(one, batch)); puts = [(f'pic_{n}_{i}', p) for k, n, w, h, ps in made for i, p in enumerate(ps, 1)]
            back = list(pool.map(lambda q: send.raw('run_luau', {'code': PUT % (q[0], q[0], q[1]), 'timeout': 30}), puts))
        wrong = [o[:200] for o in back if 'ok ' not in o]
        if wrong: print('stopped', wrong[0]); return
        t1 = time.time(); o = send.raw('run_luau', {'code': SAVE % json.dumps([dict(name=n, n=len(ps), w=w, h=h, j=n.startswith('sky_') and 'full' or n.startswith('floor_') and 'disc' or None) for k, n, w, h, ps in made]), 'timeout': 110})
        try: d = json.loads(json.loads(o)['returned'][0][1:])
        except Exception: print('unreadable', o[:300]); return
        for k, n, *_ in made:
            if isinstance(d.get(n), (int, float)) and d[n] > 1e6: DONE[k] = int(d[n])
            else: print('refused', n, str(d.get(n))[:200])
        json.dump(DONE, open(H, 'w')); print([m[1] for m in made], f'sent {t1 - t:.0f}s saved {time.time() - t1:.0f}s', flush=True)
    print('saved', len(DONE), 'left', len([k for k in wanted() if k not in DONE]))
if __name__ == '__main__': main()
