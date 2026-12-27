"""Renders the pictures of the draw at the Spirit Gate with Blender (Cycles): scenes.py <name> ...   -> <out>/<name>.png
Everything is grey light plus alpha; the game gives it its colour. Q=<samples> PX=<size> for quick looks."""
import sys, os, math; sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import numpy as np, bpy
from mathutils import Vector, Matrix, noise as mn
OUT = os.environ.get('WISH', '/tmp/claude-0/s/451803826324/scratchpad/wish'); Q = int(os.environ.get('Q', 48)); PX = int(os.environ.get('PX', 1024))
pi = math.pi
def fresh(w=None, h=None, clear=True, exposure=0.):
    bpy.ops.wm.read_factory_settings(use_empty=True); s = bpy.context.scene; s.render.engine = 'CYCLES'; c = s.cycles
    c.device = 'CPU'; c.samples = Q; c.use_denoising = True; c.max_bounces = 5; c.diffuse_bounces = 3; c.transparent_max_bounces = 12; c.caustics_reflective = c.caustics_refractive = False
    s.render.threads_mode = 'FIXED'; s.render.threads = int(os.environ.get('CORES', 4))
    s.render.resolution_x, s.render.resolution_y = w or PX, h or PX; s.render.film_transparent = clear; s.view_settings.view_transform = 'Standard'; s.view_settings.exposure = exposure
    s.render.image_settings.file_format = 'PNG'; s.render.image_settings.color_mode = 'RGBA'; s.render.image_settings.color_depth = '16'
    s.world = bpy.data.worlds.new('w'); s.world.use_nodes = True; s.world.node_tree.nodes['Background'].inputs[1].default_value = 0; return s
def cam(at, to, fov=60, roll=0, ortho=None):
    d = bpy.data.cameras.new('c'); o = bpy.data.objects.new('c', d); bpy.context.collection.objects.link(o); o.location = at
    q = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y'); o.rotation_euler = (q.to_matrix() @ Matrix.Rotation(roll, 3, 'Z')).to_euler()
    d.angle = math.radians(fov); d.clip_end = 5000
    if ortho: d.type = 'ORTHO'; d.ortho_scale = ortho
    bpy.context.scene.camera = o; return o
def lamp(kind, at, power, size=1., to=None, color=(1, 1, 1), **k):
    d = bpy.data.lights.new('l', kind); d.energy = power; d.color = color
    if kind == 'AREA': d.size = size
    elif kind == 'SUN': d.angle = size
    else: d.shadow_soft_size = size
    for a, b in k.items(): setattr(d, a, b)
    o = bpy.data.objects.new('l', d); o.location = at; bpy.context.collection.objects.link(o)
    if to is not None: o.rotation_euler = (Vector(to) - Vector(at)).to_track_quat('-Z', 'Y').to_euler()
    return o
def mat(base=.8, rough=.9, trans=0., emit=0., metal=0., name='m'):
    m = bpy.data.materials.new(name); m.use_nodes = True; t = m.node_tree; t.nodes.clear(); out = t.nodes.new('ShaderNodeOutputMaterial')
    b = t.nodes.new('ShaderNodeBsdfPrincipled'); b.inputs['Base Color'].default_value = (base,) * 3 + (1,); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal
    if 'Specular IOR Level' in b.inputs: b.inputs['Specular IOR Level'].default_value = .1 if metal == 0 and rough > .6 else .5
    if emit: b.inputs['Emission Color'].default_value = (1, 1, 1, 1); b.inputs['Emission Strength'].default_value = emit
    last = b.outputs[0]
    if trans:
        tr = t.nodes.new('ShaderNodeBsdfTranslucent'); tr.inputs[0].default_value = (base,) * 3 + (1,); mx = t.nodes.new('ShaderNodeMixShader'); mx.inputs[0].default_value = trans
        t.links.new(last, mx.inputs[1]); t.links.new(tr.outputs[0], mx.inputs[2]); last = mx.outputs[0]
    t.links.new(last, out.inputs[0]); return m
def mesh(name, v, f, m=None, smooth=True):
    d = bpy.data.meshes.new(name); d.from_pydata([tuple(x) for x in v], [], [tuple(x) for x in f]); d.update()
    if smooth: d.polygons.foreach_set('use_smooth', [True] * len(d.polygons))
    if m: d.materials.append(m)
    return d
def put(d, M=None):
    o = bpy.data.objects.new(d.name, d); bpy.context.collection.objects.link(o)
    if M is not None: o.matrix_world = M
    return o
def shoot(name, post=None, color=False):
    s = bpy.context.scene; s.render.filepath = f'{OUT}/_{name}.png'; bpy.ops.render.render(write_still=True)
    import PIL.Image as I
    im = bpy.data.images.load(s.render.filepath); w, h = im.size; a = np.empty(w * h * 4, np.float32); im.pixels.foreach_get(a); a = a.reshape(h, w, 4)[::-1]
    l = a[..., :3] if color else a[..., :3].mean(-1); al = a[..., 3]
    if post: l, al = post(l, al)
    c = l if l.ndim == 3 else np.repeat(l[..., None], 3, -1); c = c.copy()
    # colour runs on under the clear parts, so no dark seam appears when the game makes it smaller
    from scipy.ndimage import distance_transform_edt as edt
    if (al < .02).any() and (al > .3).any(): ix = edt(al < .3, return_distances=False, return_indices=True); c = np.where((al < .3)[..., None], c[ix[0], ix[1]], c)
    I.fromarray((np.clip(np.dstack([c, al]), 0, 1) * 255 + .5).astype(np.uint8), 'RGBA').save(f'{OUT}/{name}.png'); os.remove(s.render.filepath); print(name, w, h, flush=True)
# pieces ------------------------------------------------------------------------------------------------------------------
def G(p): return (p[0], -p[2], p[1]) # the forge has y up and looks along -z
def figure(f, at, size, ry=0, look=None, sink=0.):
    """a figure of the forge, standing in the scene"""
    from core import corners
    f.bake(); lo = min(q['p'].V[:, 1].min() for q in f.P); hi = max(q['p'].V[:, 1].max() for q in f.P); k = size / (hi - lo); M = Matrix.Translation(at) @ Matrix.Rotation(math.radians(ry), 4, 'Z') @ Matrix.Scale(k, 4) @ Matrix.Translation((0, 0, -lo - sink * (hi - lo)))
    for (j, mt, name, tr, col), ps in f.groups().items():
        for p in ps:
            cs = corners(p)
            if not cs: continue
            d = bpy.data.meshes.new('x'); d.from_pydata([G(c[0]) for c in cs], [], [(i, i + 1, i + 2) for i in range(0, len(cs), 3)]); d.normals_split_custom_set([Vector(G(c[1])) for c in cs])
            at_ = d.color_attributes.new('c', 'FLOAT_COLOR', 'POINT'); at_.data.foreach_set('color', [x for c in cs for x in (*[y ** 2.2 for y in c[2]], 1)]); d.materials.append(look(mt, col) if look else paint(mt, col)); put(d, M)
def paint(kind, col, wash=(1, 1, 1), glow=2.):
    m = bpy.data.materials.new('p'); m.use_nodes = True; n, l = m.node_tree.nodes, m.node_tree.links; b = next(x for x in n if x.type == 'BSDF_PRINCIPLED'); a = n.new('ShaderNodeVertexColor'); a.layer_name = 'c'
    if kind == 'solid':
        x = n.new('ShaderNodeMix'); x.data_type = 'RGBA'; x.blend_type = 'MULTIPLY'; x.inputs[0].default_value = 1; x.inputs[7].default_value = (*wash, 1); l.new(a.outputs[0], x.inputs[6]); l.new(x.outputs[2], b.inputs['Base Color']); b.inputs['Roughness'].default_value = .6
    else: b.inputs['Base Color'].default_value = (0, 0, 0, 1); b.inputs['Emission Color'].default_value = (*[v ** 2.2 for v in (col or (1, 1, 1))], 1); b.inputs['Emission Strength'].default_value = glow
    return m
def coloured(base, rough=.8, emit=None, power=0, metal=0., alpha=1.):
    m = bpy.data.materials.new('q'); m.use_nodes = True; b = next(x for x in m.node_tree.nodes if x.type == 'BSDF_PRINCIPLED'); b.inputs['Base Color'].default_value = (*base, 1); b.inputs['Roughness'].default_value = rough; b.inputs['Metallic'].default_value = metal; b.inputs['Alpha'].default_value = alpha
    if emit: b.inputs['Emission Color'].default_value = (*emit, 1); b.inputs['Emission Strength'].default_value = power
    return m
def ridge(x, y, s, seed):
    v = 0; a = 1; f = s
    for _ in range(6): v += a * (1 - abs(mn.noise(Vector((x * f + seed, y * f, seed * 1.7)))) * 2); a *= .5; f *= 2.07
    return v
def land(w, d, nx, ny, h, m, at, seed, s=.02, foot=.0):
    V = []
    for j in range(ny):
        for i in range(nx):
            x, y = (i / (nx - 1) - .5) * w, (j / (ny - 1) - .5) * d; e = math.sin(min(1, max(0, j / (ny - 1))) * pi) ** .8 * min(1, 4 * min(i, nx - 1 - i) / (nx - 1)); V.append((x, y, max(foot, h * e * (ridge(x, y, s, seed) - .55) * .8)))
    return put(mesh('land', V, [(j * nx + i, j * nx + i + 1, (j + 1) * nx + i + 1, (j + 1) * nx + i) for j in range(ny - 1) for i in range(nx - 1)], m, False), Matrix.Translation(at))
def bloom(c, a, k=.5, r=.02, over=.75, wide=.5):
    from scipy.ndimage import gaussian_filter as gf
    h = np.clip(c - over, 0, 4); g = sum(np.dstack([gf(h[..., i], c.shape[1] * r * q) for i in range(3)]) * w for q, w in ((.35, 1), (1, .7), (3, wide))); return c + g * k, a
J = {}
def job(f): J[f.__name__] = f; return f
@job
def isles():
    """the far shore: a broken gate round the moon, two stone giants that guard it, islands adrift, mountains"""
    import land as L, guardians, soft
    s = fresh(PX, PX // 2, exposure=.2); w = s.world.node_tree.nodes['Background']; w.inputs[0].default_value = (.10, .17, .42, 1); w.inputs[1].default_value = .55
    cam((0, -150, 9), (0, 0, 43), 74); rock = coloured((.10, .14, .27), .9); far = coloured((.16, .24, .46), 1); snow = coloured((.5, .62, .9), .9)
    land(520, 60, 260, 40, 44, far, (0, 190, -4), 3.1, .011); land(200, 50, 150, 40, 46, rock, (-150, 60, -3), 8.4, .02); land(200, 50, 150, 40, 40, rock, (156, 66, -3), 5.2, .021)
    moon = coloured((0, 0, 0), 1, (1., .96, .86), 2.1); bpy.ops.mesh.primitive_circle_add(vertices=96, radius=23, fill_type='NGON', location=(0, 120, 47), rotation=(pi / 2, 0, 0)); bpy.context.object.data.materials.append(moon)
    stone = coloured((.20, .22, .36), .7); trim = coloured((.0, .0, .0), .6, (.55, .8, 1.), 2.4); g = np.random.default_rng(4)
    # the gate: blocks of a great ring, some of them drifting off
    for i in range(34):
        a = i / 34 * 2 * pi; gone = 1.05 < a < 1.5 or 2.5 < a < 2.72; k = 32 + (g.uniform(3, 9) if gone else 0) + .8 * (i % 2); x, z = math.cos(a) * k, math.sin(a) * k + 40
        if z < -3: continue
        bpy.ops.mesh.primitive_cube_add(size=1, location=(x, 60 + (g.uniform(-6, 6) if gone else 0), z), rotation=(0, -a + (g.uniform(-.6, .6) if gone else 0), g.uniform(-.5, .5) if gone else 0)); o = bpy.context.object; o.scale = (5.6 + (i % 2) * 1.2, 6, 5.5); o.data.materials.append(stone); q = o.modifiers.new('b', 'BEVEL'); q.width = .07; q.segments = 2
        if not gone:
            bpy.ops.mesh.primitive_cube_add(size=1, location=(math.cos(a) * 28.8, 59.4, math.sin(a) * 28.8 + 40), rotation=(0, -a, 0)); o = bpy.context.object; o.scale = (.5, 5, 4.6); o.data.materials.append(trim)
        if i % 4 == 0 and not gone: bpy.ops.mesh.primitive_cone_add(vertices=6, radius1=1.7, depth=9, location=(math.cos(a) * 39.5, 60, math.sin(a) * 39.5 + 40), rotation=(0, pi / 2 - a, 0)); bpy.context.object.data.materials.append(stone)
    grey = lambda kind, col: coloured((.27, .33, .52), .75) if kind == 'solid' else coloured((.2, .3, .5), .6, (.45, .8, 1.), .22)
    for n, x, r in (('celestial', -64, 158), ('asura', 64, 202)): figure(guardians.build(n), (x, 26, -4), 78, r, grey, .05)
    tint = lambda kind, col: paint(kind, col, (.40, .52, .86), 1.2)
    for n, x, y, z, k, r in (('isle1', -92, -20, 34, 20, 20), ('isle2', 88, -34, 42, 17, 70), ('isle3', 36, 20, 84, 14, 0), ('isle2', -40, 40, 86, 13, 10), ('isle3', 128, 20, 70, 20, 40), ('isle1', -136, 20, 72, 18, 80)): figure(L.ALL[n](), (x, y, z), k, r, tint)
    for n, x, y, k in (('tree_moon', -33, 6, 17), ('tree_moon', 30, 2, 15), ('tree_bamboo', -80, -30, 24), ('tree_moon', 84, -26, 25), ('tree_bamboo', 104, -40, 22), ('tree_moon', -104, -40, 24)): figure(L.ALL[n](), (x, y, -1), k, x, tint)
    for i in range(26):
        x = g.uniform(-120, 120); y = g.uniform(-20, 70); k = g.uniform(2, 6) * (1 + (abs(x) > 50)); V = [(a, b, c * .6) for a, b, c in [tuple(np.array(v) * (1 + .4 * mn.noise(Vector(v) * 2 + Vector((i, 0, 0))))) for v in ico()[0]]]; put(mesh('r', V, ico()[1], rock, False), Matrix.Translation((x if abs(x) > 14 else x + 26, y, 0)) @ Matrix.Scale(k, 4))
    lamp('SUN', (0, 0, 0), 2.2, .1, (0.05, -1, -.35), (.75, .84, 1)); lamp('POINT', (0, 84, 47), 900000, 14, None, (.9, .94, 1)); lamp('SUN', (0, 0, 0), 1.3, .2, (.55, 1, -.55), (.50, .62, 1)); lamp('SUN', (0, 0, 0), .8, .2, (-.8, .5, -.2), (.75, .55, 1))
    def post(c, a):
        hh, ww = a.shape; y, x = np.mgrid[0:hh, 0:ww].astype(np.float32); w3 = np.clip(c.min(-1) - .97, 0, .03) / .03; sel = np.argwhere(w3 > .9); cy, cx = np.median(sel, 0); rr = np.sqrt((w3 > .9)[int(cy) - hh // 8:int(cy) + hh // 8, int(cx) - ww // 16:int(cx) + ww // 16].sum() / pi); D = np.hypot(x - cx, y - cy) / rr
        seas = np.array([[mn.noise(Vector((i * .035, j * .035, 3.))) + .5 * mn.noise(Vector((i * .09, j * .09, 8.))) for i in range(200)] for j in range(200)], np.float32); from scipy.ndimage import map_coordinates as mc
        k = mc(seas, [np.clip((y - cy) / rr * 95 + 100, 0, 199), np.clip((x - cx) / rr * 95 + 100, 0, 199)], order=1); on = np.clip((1.0 - D) / .03, 0, 1) * (w3 > .3); face = (.98 - .16 * np.clip(k * 1.5 + .35, 0, 1)) * (1 - .12 * D ** 3)
        c = c * (1 - on[..., None]) + face[..., None] * np.array((1., .97, .9)) * on[..., None]; c, a = bloom(c, a, .5, .02, .8); halo = np.exp(-np.clip(D - .95, 0, None) / .5) * .5 * (D > .95); c = c + halo[..., None] * np.array((.45, .6, 1.)) * a[..., None]; h = c.shape[0]; f = np.linspace(0, 1, h)[:, None]; mist = np.clip((f - .72) / .2, 0, 1) ** 1.3 * .6; c = c * (1 - mist[..., None]) + np.array((.42, .56, .95)) * mist[..., None]; x = np.linspace(-1, 1, c.shape[1])[None]
        return c, a * np.clip((1 - abs(x)) / .1, 0, 1) * np.clip((1 - f) / .06, 0, 1)
    shoot('isles', post, True)
def ico(sub=2):
    if sub not in ICO:
        bpy.ops.mesh.primitive_ico_sphere_add(subdivisions=sub, radius=1); o = bpy.context.object; ICO[sub] = ([v.co[:] for v in o.data.vertices], [p.vertices[:] for p in o.data.polygons]); bpy.data.objects.remove(o)
    return ICO[sub]
ICO = {}
@job
def rose():
    """the great window behind the one who arrives: stone tracery, panes of light. Grey: the prize gives it its colour"""
    s = fresh(clear=True); cam((0, -10, 0), (0, 0, 0), ortho=2.06); lead = mat(.09, .5, metal=.0); g = np.random.default_rng(2)
    def bar(pts, r, z=0.):
        c = bpy.data.curves.new('c', 'CURVE'); c.dimensions = '3D'; c.bevel_depth = r; c.bevel_resolution = 2; sp = c.splines.new('POLY'); sp.points.add(len(pts) - 1)
        for q, (x, y) in zip(sp.points, pts): q.co = (x, z, y, 1)
        o = bpy.data.objects.new('b', c); bpy.context.collection.objects.link(o); c.materials.append(lead)
    circ = lambda r, x=0, y=0, n=64: [(x + r * math.cos(i / n * 2 * pi), y + r * math.sin(i / n * 2 * pi)) for i in range(n + 1)]
    for r, w in ((.985, .022), (.93, .010), (.70, .014), (.655, .007), (.30, .014), (.262, .006), (.13, .009)): bar(circ(r), w)
    n = 12
    for i in range(n):
        a = i / n * 2 * pi; c, si = math.cos(a), math.sin(a); P = lambda r, t: (r * math.cos(t), r * math.sin(t)); bar([P(.30, a), P(.70, a)], .010); h = pi / n
        # pointed petals, and the small rounds between them
        bar([P(.30 + .36 * k / 14 , a + h + math.sin(k / 14 * pi) * h * .74) for k in range(15)], .008); bar([P(.30 + .36 * k / 14, a + h - math.sin(k / 14 * pi) * h * .74) for k in range(15)], .008)
        bar(circ(.098, *P(.815, a + h), 30), .010); bar(circ(.052, *P(.815, a + h), 24), .005); bar([P(.70, a), P(.93, a)], .010); bar([P(.13, a), P(.262, a + h)], .005); bar([P(.13, a), P(.262, a - h)], .005)
    def post(c, a):
        # the glass is worked out here: every pane its own light, brighter towards the middle
        h, w = a.shape; y, x = np.mgrid[0:h, 0:w].astype(np.float32); X, Y = (x + .5) / w * 2.06 - 1.03, 1.03 - (y + .5) / h * 2.06; R = np.hypot(X, Y); T = np.arctan2(Y, X)
        from scipy.ndimage import label, gaussian_filter as gf
        lab, k = label(a < .35); val = np.random.default_rng(7).uniform(.42, 1., k + 1); hue = np.random.default_rng(9).uniform(-.10, .10, k + 1); grain = gf(np.random.default_rng(1).normal(size=(h, w)), 5) * 9; grain2 = gf(np.random.default_rng(3).normal(size=(h, w)), 18) * 26
        v = val[lab] * (.55 + .62 * np.exp(-(R / .5) ** 2)) * (1 + .08 * grain + .12 * grain2); col = np.stack([v * (1 + hue[lab]), v, v * (1 - hue[lab])], -1); inside = np.clip((.985 - R) / .006, 0, 1)
        out = c * a[..., None] + col * (1 - a[..., None]); al = np.maximum(a, inside * (1 - a) * 1.); g2 = np.dstack([gf(np.clip(out[..., i], 0, 1) * inside, 9) for i in range(3)]); return out + g2 * .28, al
    lamp('AREA', (-4, -6, 5), 500, 3, (0, 0, 0)); lamp('POINT', (0, -1.2, 0), 60, .3); shoot('rose', post, True)
@job
def shards():
    """sixteen splinters of glass on one sheet, 4 x 4"""
    fresh(); cam((0, 0, 10), (0, 0, 0), ortho=8); g = np.random.default_rng(12); s = bpy.context.scene; w = s.world.node_tree; bg = w.nodes['Background']; tx = w.nodes.new('ShaderNodeTexNoise'); tx.inputs['Scale'].default_value = 2.2; rmp = w.nodes.new('ShaderNodeValToRGB'); rmp.color_ramp.elements[0].position = .46; rmp.color_ramp.elements[1].position = .62; w.links.new(tx.outputs[0], rmp.inputs[0]); w.links.new(rmp.outputs[0], bg.inputs[0]); bg.inputs[1].default_value = 1.3
    m = coloured((.35, .42, .6), .05, metal=1.)
    for i in range(16):
        n = [3, 4, 3, 5, 4, 3, 4, 5][i % 8]; a = np.sort(g.uniform(0, 2 * pi, n)) if n > 3 else np.array([0, 2.3, 4.1]) + g.uniform(-.35, .35, 3); r = g.uniform(.45, .92, n); r[g.integers(n)] = .93; P = np.stack([np.cos(a) * r, np.sin(a) * r * g.uniform(.6, 1)], 1); P -= (P.max(0) + P.min(0)) / 2; P *= .86 / np.abs(P).max(); q = g.uniform(-pi, pi)
        z = .10; I = P * .84 - (P * .84).mean(0) * .2; V = [(*p, -z) for p in P] + [(*p, z) for p in I]; F = [tuple(range(n))[::-1], tuple(range(n, 2 * n))] + [(k, (k + 1) % n, n + (k + 1) % n, n + k) for k in range(n)]
        put(mesh('s', V, F, m, False), Matrix.Translation((i % 4 * 2 - 3, 3 - i // 4 * 2, 0)) @ Matrix.Rotation(q * .02, 4, 'X') @ Matrix.Rotation(g.uniform(-.25, .25), 4, 'Y'))
    lamp('AREA', (3, 4, 6), 300, 3, (0, 0, 0))
    def post(c, a):
        from scipy.ndimage import gaussian_filter as gf, distance_transform_edt as edt
        k = c.shape[0] / 1024; d = edt(a > .5) / k; edge = np.exp(-d / 3.2); y, x = np.mgrid[0:c.shape[0], 0:c.shape[1]] / c.shape[0]; ph = (x * 5.3 + y * 7.1 + d * .02) * 2 * pi; pr = np.stack([.5 + .5 * np.cos(ph), .5 + .5 * np.cos(ph - 2.1), .5 + .5 * np.cos(ph - 4.2)], -1); l = c.mean(-1); l = np.clip(l, 0, 1.4)
        col = (.62 + .38 * pr) * (.35 + .75 * l[..., None]) + edge[..., None] * (.55 + .45 * pr); return np.clip(col, 0, 1), a * np.clip(.20 + .50 * l + .8 * edge, 0, 1)
    shoot('shards', post, True)
if __name__ == '__main__':
    os.makedirs(OUT, exist_ok=True)
    for n in sys.argv[1:]: J[n]()
