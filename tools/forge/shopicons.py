"""Pictures for the Robux products (512 x 512), sculpted and lit in Blender: shopicons.py <key> ...  -> assets/shop/<key>.png"""
import sys, os, math, json; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, bpy
from mathutils import Vector, Matrix
from PIL import Image, ImageDraw, ImageFont, ImageFilter
import scenes as K
S = '/tmp/claude-0/s/451803826324/scratchpad'; OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'assets', 'shop'); os.makedirs(OUT, exist_ok=True)
FONT = os.environ.get('FONT'); PX = 768; pi = math.pi
lin = lambda c: tuple((x / 255) ** 2.2 for x in c)
def cm(c, rough=.35, metal=0., emit=0., coat=0., glass=0., edge=None):
    m = bpy.data.materials.new('c'); m.use_nodes = True; t = m.node_tree; b = t.nodes['Principled BSDF']; b.inputs['Base Color'].default_value = (*lin(c), 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    b.inputs['Coat Weight'].default_value = coat; b.inputs['Transmission Weight'].default_value = glass
    if emit: b.inputs['Emission Color'].default_value = (*lin(c), 1); b.inputs['Emission Strength'].default_value = emit
    if edge: # another hue where the surface turns away: mother-of-pearl
        w = t.nodes.new('ShaderNodeLayerWeight'); w.inputs[0].default_value = .45; r = t.nodes.new('ShaderNodeValToRGB'); r.color_ramp.elements[0].color = (*lin(c), 1); r.color_ramp.elements[0].position = .15; r.color_ramp.elements[1].color = (*lin(edge), 1); r.color_ramp.elements[1].position = .95; q = r.color_ramp.elements.new(.42); q.color = (*lin((255, 214, 244)), 1); q = r.color_ramp.elements.new(.68); q.color = (*lin((150, 214, 255)), 1)
        t.links.new(r.outputs[0], b.inputs['Emission Color'])
        t.links.new(w.outputs['Facing'], r.inputs[0]); t.links.new(r.outputs[0], b.inputs['Base Color'])
    return m
def ball(p, r, m, seg=48):
    bpy.ops.mesh.primitive_uv_sphere_add(segments=seg, ring_count=seg // 2, radius=r, location=p); o = bpy.context.object; o.data.polygons.foreach_set('use_smooth', [True] * len(o.data.polygons)); o.data.materials.append(m); return o
def lathe(prof, m, at=(0, 0, 0), seg=64, rot=None, smooth=True):
    V = []; F = []; n = len(prof)
    for i in range(seg):
        a = i / seg * 2 * pi; V += [(math.cos(a) * r, math.sin(a) * r, z) for r, z in prof]
    for i in range(seg):
        for j in range(n - 1): a, b = i * n + j, ((i + 1) % seg) * n + j; F.append((a, b, b + 1, a + 1))
    o = K.put(K.mesh('l', V, F, m, smooth)); M = Matrix.Translation(at)
    if rot is not None: M = M @ rot
    o.matrix_world = M; return o
def box(size, at, m, rot=None, bev=.06):
    bpy.ops.mesh.primitive_cube_add(size=1); o = bpy.context.object; o.scale = size; bpy.ops.object.transform_apply(location=False, rotation=False, scale=True); o.data.materials.append(m)
    b = o.modifiers.new('b', 'BEVEL'); b.width = bev; b.segments = 4; o.matrix_world = Matrix.Translation(at) @ (rot or Matrix()); return o
def tube(P, r, m, res=10):
    c = bpy.data.curves.new('t', 'CURVE'); c.dimensions = '3D'; c.bevel_depth = r; c.bevel_resolution = 6; c.resolution_u = res; s = c.splines.new('NURBS'); s.points.add(len(P) - 1)
    for q, p in zip(s.points, P): q.co = (*p[:3], 1); q.radius = p[3] if len(p) > 3 else 1
    s.use_endpoint_u = True; s.order_u = 4; c.use_fill_caps = True; c.materials.append(m); return K.put(c)
PEARL = lambda: cm((255, 250, 246), .14, 0, .22, 1., edge=(134, 96, 255))
GOLD = lambda: cm((255, 206, 92), .24, .85, .10)
def heap(n, r=.5):
    """a cone of pearls, layer on layer"""
    g = np.random.default_rng(n); m = PEARL(); gold = GOLD(); L = []; k = 0; z = r
    if n == 3: L = [(-.86, .1, .8), (.62, -.55, .5), (.35, .75, .55)]; [ball(p, q, m) for p, q in zip(L, (.8, .5, .55))]; return L
    if n == 4: L = [(-.62, -.36, .6), (.62, -.36, .6), (0, .72, .6), (0, 0, 1.62)]; [ball(p, .62, m) for p in L]; return L
    # a heap as spheres really lie: every layer in the hollows of the one below, m = pearls from the middle to the edge
    q = {11: 1, 40: 2, 100: 3}[n]; H = lambda ox, oy, R: [(x, y) for i in range(-6, 7) for j in range(-6, 7) for x, y in [((i + j * .5) * 2 * r + ox, j * 3 ** .5 * r + oy)] if math.hypot(x, y) <= R]
    R = q * 2 * r + .02; z = r; k = 0
    while True:
        o = [(0, 0), (0, 2 * r / 3 ** .5), (0, 4 * r / 3 ** .5)][k % 3]; l = H(*o, R)
        if not l: break
        L += [(x, y, z) for x, y in l]; z += 2 * r * (2 / 3) ** .5; R -= r * 1.05; k += 1
        if R < 0: break
    top = max(L, key=lambda p: p[2])
    for p in L: ball(p, r * .995, m, 32)
    return L
def figure(path, h, mats=None, yaw=0.):
    """one of the game's own figures, from what the sculptor wrote"""
    d = json.load(open(f'{S}/m3/out/{path}.json')); V, F, C, E = [], [], [], []; J = {}
    for j in d['joints']: J[j['n']] = np.array(j['p'], float)
    for x in d['meshes']:
        n = len(V); mid = np.array(x['mid']); g = x['m'] == 'glow'; v = np.array([q[:9] for q in x['v']], float); p = v[:, :3] / 1000 + mid; V += [(-a, c, b) for a, b, c in p]; fs = x['f'] if isinstance(x['f'][0], list) else [x['f'][i:i + 3] for i in range(0, len(x['f']), 3)]; F += [tuple(i + n for i in f[::-1]) for f in fs]
        base = np.array([int(str(x['col'])[k:k + 2], 16) for k in (0, 2, 4)]) / 255 if isinstance(x['col'], str) and len(x['col']) == 6 else np.array(x['col'] if isinstance(x['col'], list) else [1, 1, 1], float)
        if base.max() > 1.01: base = base / 255
        c = np.clip(v[:, 6:9] / 100, 0, 1); C += [tuple((c_ * (base if g else 1)) ** 2.2) for c_ in c]; E += [1. if g else 0.] * len(fs)
    V = np.array(V); lo, hi = V.min(0), V.max(0); k = h / (hi[2] - lo[2]); V = (V - [(lo[0] + hi[0]) / 2, (lo[1] + hi[1]) / 2, lo[2]]) * k
    me = K.mesh('f', V, F, None, False); a = me.color_attributes.new('Col', 'FLOAT_COLOR', 'POINT'); a.data.foreach_set('color', np.hstack([np.array(C), np.ones((len(C), 1))]).ravel().astype(np.float32))
    for e in (0, 1):
        m = bpy.data.materials.new('v'); m.use_nodes = True; t = m.node_tree; b = t.nodes['Principled BSDF']; q = t.nodes.new('ShaderNodeVertexColor'); q.layer_name = 'Col'; t.links.new(q.outputs[0], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .42
        if e: t.links.new(q.outputs[0], b.inputs['Emission Color']); b.inputs['Emission Strength'].default_value = 1.6
        me.materials.append(m)
    me.polygons.foreach_set('material_index', [int(e) for e in E]); o = K.put(me); o.matrix_world = Matrix.Rotation(yaw, 4, 'Z'); return o
def flask(c, at=(0, 0, 0), k=1.):
    P = [(0, .05), (.75, .05), (1.02, .3), (1.12, .8), (1.0, 1.35), (.62, 1.8), (.34, 2.05), (.32, 2.6), (.42, 2.68), (.42, 2.78), (.30, 2.8)]; sm = lambda P, n=40: [(float(np.interp(t, np.linspace(0, 1, len(P)), [p[0] for p in P])), float(np.interp(t, np.linspace(0, 1, len(P)), [p[1] for p in P]))) for t in np.linspace(0, 1, n)]
    from scipy.interpolate import PchipInterpolator as I
    t = np.linspace(0, 1, len(P)); x = np.linspace(0, 1, 60); r = np.clip(I(t, [p[0] for p in P])(x), 0, 9); z = I(t, [p[1] for p in P])(x); M = Matrix.Scale(k, 4)
    lathe(list(zip(r, z)), cm((225, 240, 255), .03, 0, 0, .3, 1.), at, rot=M); liq = [(a * .9, b * .96 + .05) for a, b in zip(r, z) if b < 1.55]; lathe(liq + [(0, liq[-1][1])], cm(c, .25, 0, 1.5, .5), at, rot=M)
    lathe([(0, 2.62), (.27, 2.62), (.31, 3.1), (0, 3.14)], cm((176, 112, 66), .8), at, rot=M); lathe([(.36, 2.02), (.42, 2.06), (.42, 2.18), (.36, 2.22)], GOLD(), at, rot=M)
    for i in range(7): g = np.random.default_rng(i); ball(Vector(at) + Vector((g.uniform(-.55, .55), -.75 + g.uniform(-.1, .1), .4 + g.uniform(0, .9))) * k, g.uniform(.04, .1) * k, cm((255, 255, 255), .1, 0, 1.2), 16)
def coin(at, rot=Matrix(), r=.9):
    g = GOLD(); lathe([(0, -.09), (r, -.09), (r * 1.02, -.04), (r * 1.02, .04), (r, .09), (r * .84, .09), (r * .82, .045), (0, .045)], g, at, rot=rot); P = [(math.sin(i / 10 * 2 * pi) * (r * .52 if i % 2 == 0 else r * .22), math.cos(i / 10 * 2 * pi) * (r * .52 if i % 2 == 0 else r * .22)) for i in range(10)]
    me = K.mesh('s', [(x, y, .04) for x, y in P] + [(0, 0, .15)], [(i, 10, (i + 1) % 10) for i in range(10)], g, False); o = K.put(me); o.matrix_world = Matrix.Translation(at) @ rot
def stage(at=(0, -9, 3.6), to=(0, 0, 1.3), fov=30, key=900, hue=(120, 150, 255)):
    s = K.fresh(PX, PX, True); s.cycles.samples = 22; s.view_settings.view_transform = 'AgX'; s.view_settings.look = 'AgX - Punchy'; s.view_settings.exposure = .55; s.world.node_tree.nodes['Background'].inputs[0].default_value = (.55, .62, .9, 1); s.world.node_tree.nodes['Background'].inputs[1].default_value = .55
    K.cam(at, to, fov); K.lamp('AREA', (-5, -6, 8), key, 4, to, (1, .95, .86)); K.lamp('AREA', (6, 3, 5), key * 1.1, 3, to, tuple(x / 255 for x in hue)); K.lamp('AREA', (-5, 4, 2), key * .6, 3, to, tuple(x / 255 for x in hue)); return s
def token(n):
    """the Spirit Seal card, fanned"""
    im = Image.open(S + '/view/spr/vfx_film_token.png').convert('RGBA'); im = im.crop(im.getbbox()); h = {1: 610, 5: 470, 9: 430}[n]; im = im.resize((int(im.width * h / im.height), h), Image.LANCZOS); c = Image.new('RGBA', (PX, PX))
    for i in range(n):
        a = 0 if n == 1 else (i / (n - 1) - .5); q = im.rotate(-a * (74 if n == 5 else 104) - (6 if n == 1 else 0), expand=True, resample=Image.BICUBIC); x = PX / 2 + math.sin(a * (1.29 if n == 5 else 1.8)) * 250 - q.width / 2; y = PX * .52 - math.cos(a * (1.29 if n == 5 else 1.8)) * (90 if n > 1 else 0) + (70 if n > 1 else 0) - q.height / 2
        sh = Image.new('RGBA', (PX, PX)); sh.paste((10, 4, 40, 150), (int(x) + 8, int(y) + 14), q); c = Image.alpha_composite(c, sh.filter(ImageFilter.GaussianBlur(9))); l = Image.new('RGBA', (PX, PX)); l.paste(q, (int(x), int(y)), q); c = Image.alpha_composite(c, l)
    return c
def back(c, seed=1):
    y, x = np.mgrid[0:PX, 0:PX] / (PX - 1) * 2 - 1; r = np.hypot(x, y); a = np.arctan2(y, x); c = np.array(c) / 255; lum = c @ [.21, .72, .07]; c = c * min(1, .62 / max(lum, .01)) ** .6; deep = np.array([.055, .035, .16]) + c * .10; mid = c * .62 + .02
    t = np.clip(r / 1.25, 0, 1)[..., None] ** .8; im = mid * (1 - t) + deep * t; g = np.random.default_rng(seed); ray = np.zeros_like(r)
    for i in range(14): d = np.abs(np.angle(np.exp(1j * (a - i / 14 * 2 * pi - .1)))); ray += np.clip(1 - d / .105, 0, 1) ** .7
    im = im + (c * .5 + .06)[None, None] * (ray * np.clip(1.1 - r, 0, 1) * .75)[..., None]; im = im + (c * .5 + .5) * (np.exp(-(r / .42) ** 2) * .55)[..., None]
    for _ in range(26): # stars
        px, py = g.uniform(-.95, .95, 2)
        if math.hypot(px, py) < .55: continue
        s = g.uniform(.008, .022); d = np.abs(x - px) * np.abs(y - py) / s ** 2 * 6 + np.hypot(x - px, y - py) / s * .55; im = im + np.exp(-d)[..., None] * (c * .3 + .7)
    return np.clip(im, 0, 1)
def word(im, t, at, size, c=(255, 255, 255)):
    f = ImageFont.truetype(FONT, size); d = ImageDraw.Draw(im); w = max(6, size // 9); d.text((at[0], at[1] + size * .05), t, font=f, fill=(14, 8, 40), stroke_width=w, stroke_fill=(14, 8, 40), anchor='mm'); d.text(at, t, font=f, fill=c, stroke_width=w, stroke_fill=(14, 8, 40), anchor='mm'); return im
def done(key, c, front=None, words=()):
    if front is None:
        s = bpy.context.scene; p = f'{S}/_shop_{key}.png'; s.render.filepath = p; bpy.ops.render.render(write_still=True); front = Image.open(p).convert('RGBA'); os.remove(p)
    b = Image.fromarray((back(c, len(key)) * 255).astype(np.uint8)).convert('RGBA'); al = front.getchannel('A'); sh = Image.new('RGBA', (PX, PX), (8, 4, 30, 0)); sh.putalpha(al.filter(ImageFilter.GaussianBlur(16)).point(lambda v: int(v * .55))); m = Image.new('RGBA', (PX, PX)); m.paste(sh, (0, 14)); b = Image.alpha_composite(b, m)
    gl = Image.new('RGBA', (PX, PX), (255, 255, 255, 0)); gl.putalpha(al.filter(ImageFilter.GaussianBlur(5)).point(lambda v: int(v * .55))); b = Image.alpha_composite(b, gl); b = Image.alpha_composite(b, front)
    bl = np.asarray(b.convert('RGB')).astype(float) / 255; hot = np.clip(bl - .72, 0, 1); from scipy.ndimage import gaussian_filter as gf; bl = np.clip(bl + gf(hot, (14, 14, 0)) * 1.1, 0, 1); b = Image.fromarray((bl * 255).astype(np.uint8))
    for t, at, size, col in words: word(b, t, at, size, col)
    b.resize((512, 512), Image.LANCZOS).save(f'{OUT}/{key}.png', optimize=True); print(key, flush=True)
P_ = (150, 120, 255); W = (255, 255, 255); Y = (255, 224, 110)
def pearls(key, n, dist, z):
    stage((0, -dist, dist * .42), (0, 0, z), 30); heap(n); done(key, P_)
def scroll(at=(0, 0, 0)):
    pa = cm((250, 226, 176), .8); g = GOLD(); X = Matrix.Rotation(pi / 2, 4, 'Y'); box((2.3, .06, 2.7), Vector(at) + Vector((0, 0, 1.75)), pa, bev=.02)
    for z in (.35, 3.15):
        lathe([(0, -1.3), (.27, -1.3), (.27, 1.3), (0, 1.3)], cm((226, 190, 130), .8), Vector(at) + Vector((0, 0, z)), rot=X)
        for s in (-1, 1): lathe([(0, 0), (.36, 0), (.36, .16), (.2, .22), (.2, .42), (0, .46)], g, Vector(at) + Vector((s * 1.28, 0, z)), rot=Matrix.Rotation(s * pi / 2, 4, 'Y'))
    for i in range(3): box((1.5 - .35 * (i == 2), .03, .09), Vector(at) + Vector((-.1 * (i == 2), -.05, 2.62 - i * .3)), cm((120, 70, 60), .8), bev=.01)
def go(k):
    if k == 'pearls500': pearls(k, 3, 6.6, .72)
    elif k == 'pearls1100': pearls(k, 4, 7.6, 1.05)
    elif k == 'pearls3000': pearls(k, 11, 7.6, 1.0)
    elif k == 'pearls6500': pearls(k, 40, 11.4, 1.45)
    elif k == 'pearls14000': pearls(k, 100, 14.8, 1.95)
    elif k == 'pearls30000':
        stage((0, -19, 7), (0, 0, 2.7), 30, 1700); heap(100); g = GOLD(); n = 40; tube([(math.sin(a) * 4.2, 2.6, 3.3 - math.cos(a) * 4.2, max(.02, math.sin((i / n) * pi) ** .8)) for i, a in enumerate(np.linspace(-2.45, 2.45, n + 1))], .62, g); ball((0, -.1, 4.35), .95, PEARL()); done(k, P_)
    elif k == 'seals1': done(k, (190, 130, 255), token(1))
    elif k == 'seals10': done(k, (190, 130, 255), token(5), [('x10', (590, 650), 170, Y)])
    elif k == 'seals55': done(k, (190, 130, 255), token(9), [('x55', (590, 650), 170, Y)])
    elif k == 'blessing':
        stage((0, -9, 2.4), (0, 0, 1.75), 28); g = GOLD(); n = 40; tube([(math.sin(a) * 1.65, 0, 1.75 - math.cos(a) * 1.65, max(.02, math.sin((i / n) * pi) ** .8)) for i, a in enumerate(np.linspace(-2.35, 2.35, n + 1))], .42, g); ball((0, -.1, 1.95), .82, PEARL()); [ball((math.sin(a) * 2.3, .2, 1.8 + math.cos(a) * 2.0), .12, PEARL(), 24) for a in (-.7, -.25, .25, .7)]; done(k, (120, 140, 255))
    elif k == 'starter':
        stage((2.2, -8.4, 4.6), (0, 0, 1.2), 32); r = cm((226, 40, 70), .4, 0, 0, .4); g = GOLD(); box((2.5, 2.5, 1.9), (0, 0, .95), r); box((2.75, 2.75, .5), (0, 0, 2.1), r); box((.5, 2.8, .54), (0, 0, 2.1), g); box((2.8, .5, .54), (0, 0, 2.1), g); box((.46, 2.56, 1.92), (0, 0, .95), g); box((2.56, .46, 1.92), (0, 0, .95), g)
        for s in (-1, 1): tube([(0, 0, 2.35), (s * .5, 0, 3.1), (s * 1.25, 0, 3.15), (s * 1.2, 0, 2.55), (0, 0, 2.4)], .15, g)
        ball((0, 0, 2.5), .24, g); m = PEARL(); [ball(p, q, m, 32) for p, q in (((-1.9, -1.2, .45), .45), ((-1.35, -1.85, .32), .32), ((1.9, -1.2, .4), .4), ((.6, -2.0, .3), .3))]; done(k, (255, 190, 80))
    elif k == 'limited': stage((-1.6, -8.4, 2.9), (0, 0, 1.75), 32, hue=(255, 120, 170)); scroll(); lathe([(0, .16), (.42, .14), (.52, .05), (.5, 0)], cm((214, 24, 60), .35, 0, 0, .5), (0, -.05, 1.35), rot=Matrix.Rotation(pi / 2, 4, 'X'), seg=18); coin((0, -.2, 1.35), Matrix.Rotation(pi / 2, 4, 'X'), .3); done(k, (255, 90, 140), None, [('LIMITED', (384, 688), 104, Y)])
    elif k == 'sovereign': stage((-1.0, -9, 5.0), (0, 0, 4.7), 26, 1500, (255, 170, 80)); figure('Guardians.eclipse', 6.4, yaw=.12); done(k, (255, 170, 60))
    elif k == 'chi': stage((0, -9, 2.6), (0, 0, 1.55), 27); flask((60, 170, 255)); done(k, (90, 190, 255), None, [('x2', (586, 520), 220, W), ('FOREVER', (384, 696), 92, Y)])
    elif k == 'chi1h': stage((0, -9, 2.6), (0, 0, 1.55), 27); flask((60, 170, 255)); done(k, (60, 130, 220), None, [('x2', (586, 520), 220, W), ('1 HOUR', (384, 696), 92, (150, 226, 255))])
    elif k in ('coins', 'coins1h'):
        stage((.6, -9, 4.2), (0, 0, 1.3), 30, hue=(255, 200, 120)); g = np.random.default_rng(3)
        for q, n in ((-1.25, 6), (.35, 10 if k == 'coins' else 7), (1.7, 4)): [coin((q + g.uniform(-.05, .05), g.uniform(-.05, .05) + (.5 if q > 1 or q < -1 else 0), .1 + i * .2), Matrix.Rotation(g.uniform(0, 6), 4, 'Z')) for i in range(n)]
        coin((-.75, -1.5, .92), Matrix.Rotation(1.25, 4, 'X') @ Matrix.Rotation(.2, 4, 'Y')); coin((.95, -1.7, .1)); done(k, (255, 196, 70), None, [('x2', (586, 520), 220, W), ('FOREVER' if k == 'coins' else '1 HOUR', (384, 696), 92, Y)])
    elif k == 'slot': stage((-1.2, -8.6, 3.0), (0, 0, 1.6), 30, hue=(120, 255, 170)); figure('Summons.panda', 3.0, yaw=.35); lathe([(0, 0), (2.0, 0), (2.1, -.1), (1.9, -.3), (0, -.3)], GOLD(), (0, 0, 0)); done(k, (90, 220, 140), None, [('+1', (600, 610), 240, W)])
    elif k == 'rest':
        stage((0, -9, 2.6), (0, 0, 1.75), 27); g = GOLD(); [lathe([(0, z), (1.15, z), (1.22, z + .1), (1.15, z + .26), (0, z + .26)], g) for z in (0, 3.24)]; [tube([(math.cos(a) * 1.0, math.sin(a) * 1.0, .2), (math.cos(a) * 1.0, math.sin(a) * 1.0, 1.2), (math.cos(a) * 1.0, math.sin(a) * 1.0, 2.3), (math.cos(a) * 1.0, math.sin(a) * 1.0, 3.3)], .07, g) for a in (.5, 2.6, 4.7)]
        R = lambda z: .10 + .78 * abs(math.sin((z - 1.75) / 1.5 * pi / 2)) ** .85; Z = np.linspace(.26, 3.24, 60); lathe([(R(z), z) for z in Z], cm((225, 240, 255), .02, 0, 0, .3, 1.)); sand = cm((110, 170, 255), .6, 0, 1.2); lathe([(R(z) * .92, z) for z in np.linspace(.28, 1.05, 16)] + [(0, 1.25)], sand); lathe([(.02, 1.72)] + [(R(z) * .9, z) for z in np.linspace(1.85, 2.35, 12)] + [(0, 2.35)], sand); done(k, (110, 140, 255), None, [('24H', (570, 630), 190, W)])
    elif k == 'vip':
        stage((0, -9, 3.6), (0, 0, 1.45), 28, hue=(255, 190, 120)); g = GOLD(); n = 10; V = []; F = []; seg = 80
        for i in range(seg):
            a = i / seg * 2 * pi; h = 1.0 + 1.15 * (abs(((i / seg * 5) % 1) * 2 - 1)) ** 1.3; r = 1.45 + .32 * (h / 2.1); V += [(math.cos(a) * 1.45, math.sin(a) * 1.45, 0), (math.cos(a) * r, math.sin(a) * r, h), (math.cos(a) * (r - .12), math.sin(a) * (r - .12), h), (math.cos(a) * 1.3, math.sin(a) * 1.3, 0)]
        for i in range(seg):
            for j in range(4): a, b = i * 4 + j, ((i + 1) % seg) * 4 + j; c, d = ((i + 1) % seg) * 4 + (j + 1) % 4, i * 4 + (j + 1) % 4; F.append((a, b, c, d))
        K.put(K.mesh('crown', V, F, g)).matrix_world = Matrix.Rotation(pi * .1, 4, 'Z') @ Matrix.Translation((0, 0, .35)); lathe([(1.5, .15), (1.62, .3), (1.62, .55), (1.5, .7)], g); gm = [cm(c, .08, 0, .6, 1.) for c in ((255, 40, 80), (60, 150, 255), (60, 230, 140))]
        for i in range(10): a = i / 10 * 2 * pi + pi * .1 - pi / 2; ball((math.cos(a) * 1.62, math.sin(a) * 1.62, .43), .15, gm[i % 3], 12)
        for i in range(5): a = i / 5 * 2 * pi + pi * .1; ball((math.cos(a) * 1.8, math.sin(a) * 1.8, 2.6), .17, PEARL(), 24)
        done(k, (255, 150, 60), None, [('VIP', (384, 676), 190, W)])
if __name__ == '__main__':
    for k in sys.argv[1:]: go(k)
