"""Flat pictures of the draw: plates.py wave dial prism crack curtain -> <out>/<name>.png"""
import os, sys, numpy as np
from scipy.ndimage import gaussian_filter as gf, map_coordinates as mc
from PIL import Image, ImageDraw
OUT = os.environ.get('WISH', '/tmp/claude-0/s/451803826324/scratchpad/wish'); pi = np.pi
def save(n, c, a):
    c = np.repeat(c[..., None], 3, -1) if c.ndim == 2 else c; Image.fromarray((np.clip(np.dstack([c, a]), 0, 1) * 255 + .5).astype(np.uint8), 'RGBA').save(f'{OUT}/{n}.png'); print(n, a.shape, round(float(a.mean()), 3))
def draw(w, h, fn, k=3):
    im = Image.new('L', (w * k, h * k)); fn(ImageDraw.Draw(im), k); return np.asarray(im.resize((w, h), Image.LANCZOS)).astype(np.float32) / 255
def wave():
    w, h = 1024, 320; x = np.linspace(-1, 1, 700); g = np.random.default_rng(5)
    def line(seed, amp):
        r = np.random.default_rng(seed); y = np.zeros_like(x)
        for c, s, a in ((0, .034, 1.), (-.075, .022, .30), (.075, .022, .30), (-.14, .016, .16), (.14, .016, .16), (-.36, .014, .16), (.34, .014, .20), (-.55, .012, .08), (.52, .012, .07)): y += a * np.exp(-np.abs(x - c) / s) * r.uniform(.8, 1.1)
        return y * amp + np.interp(x, np.linspace(-1, 1, 90), r.normal(0, 1, 90)) * .016 * (1 - x ** 2) * (1 + 2.2 * np.exp(-(x / .3) ** 2))
    L = [line(1, .92), -line(2, .92), line(3, .52) * np.sign(np.sin(x * 60)), -line(4, .34)]
    def f(d, k):
        for i, y in enumerate(L): d.line([((a + 1) / 2 * w * k, (.5 - b * .46) * h * k) for a, b in zip(x, y)], fill=255 if i < 2 else 170, width=int((1.7 if i < 2 else 1.2) * k), joint='curve')
        d.line([(0, h * k / 2), (w * k, h * k / 2)], fill=200, width=k)
    a = draw(w, h, f); X = np.linspace(-1, 1, w)[None]; a = a * np.clip((1 - abs(X)) / .25, 0, 1); q = np.clip(a * 1.25 + gf(a, 3) * 1.1 + gf(a, 11) * 1.3, 0, 1); save('wave', np.ones_like(q), q)
def dial():
    w = 1024; g = np.random.default_rng(3)
    def f(d, k):
        c = w * k / 2
        for i in range(180):
            t = i / 180 * 2 * pi; m = .5 + .5 * np.sin(t * 3 + 1) * np.sin(t * 7); r0 = .80; r1 = r0 + .012 + (.09 * max(0, m - .45) * 2) * (.5 + .5 * g.random()) ; d.line([(c + np.cos(t) * r0 * c, c + np.sin(t) * r0 * c), (c + np.cos(t) * r1 * c, c + np.sin(t) * r1 * c)], fill=255, width=int(2.4 * k))
        for r, z in ((.775, 1), (.96, 2)): d.ellipse([c - r * c, c - r * c, c + r * c, c + r * c], outline=255, width=int(z * k))
    a = draw(w, w, f, 2); q = np.clip(a + gf(a, 4) * .7, 0, 1); save('dial', np.ones_like(q), q)
def prism():
    w = 1024; y, x = np.mgrid[0:w, 0:w].astype(np.float32); X, Y = x / w * 2 - 1, y / w * 2 - 1; r = np.hypot(X, Y); t = np.arctan2(Y, X); u = (r - .70) / .24; a = np.exp(-((u - .5) / .50) ** 6) * (.55 + .45 * np.sin(t * 2 + .8) ** 2) * (u > -.2)
    import colorsys
    pal = np.array([colorsys.hsv_to_rgb(max(0, min(.80, .80 * q)), .78, 1) for q in np.linspace(0, 1, 64)]); c = pal[np.clip((1 - u) * 63, 0, 63).astype(int)]; edge = np.exp(-((r - .955) / .006) ** 2) * .9; A = np.clip(a * .62 + edge, 0, 1); c = c * (1 - edge[..., None]) + edge[..., None]; save('prism', c, A * (r < .99))
def crack():
    w = 1024; g = np.random.default_rng(31); n = 17; T = np.sort((np.arange(n) + g.uniform(-.32, .32, n)) / n * 2 * pi); far = g.uniform(.45, .98, n); ways = []
    for t, f in zip(T, far):
        r = np.linspace(.03, f, 9); a = t + np.cumsum(g.normal(0, .045, 9)); ways.append((r, a))
    def P(i, r): R, A = ways[i % n]; a = np.interp(r, R, A); return np.array([.5 + .5 * r * np.cos(a), .5 + .5 * r * np.sin(a)])
    cells = []; lines = []
    for i in range(n):
        lines.append(([P(i, r) for r in np.linspace(.03, far[i], 16)], 2.6)); R = [.05, .10, .17, .27, .40, .57, .78]; m = min(far[i], far[(i + 1) % n])
        for a, b in zip(R, R[1:]):
            if b < m and g.random() < .86 - b * .55: q = [P(i, b * g.uniform(.94, 1.06)), P(i + 1, b * g.uniform(.94, 1.06))]; lines.append((q, 1.8))
            if b < min(m, .5): cells.append([P(i, a), P(i, b), P(i + 1, b), P(i + 1, a)])
        if g.random() < .7: b0 = g.uniform(.3, .6) * far[i]; e = P(i, b0); d = P(i, b0 + .1) - e; q = rot(d, g.choice([-1, 1]) * .55); lines.append(([e, e + q * 1.2, e + q * 2.4 + g.normal(0, .01, 2)], 1.4))
    a = draw(w, w, lambda d, k: [d.line([tuple(p * w * k) for p in q], fill=255, width=int(z * k)) for q, z in lines], 2); c = np.zeros((w, w, 3)); fa = np.zeros((w, w))
    for q in cells:
        if g.random() < .55: m = draw(w, w, lambda d, k: d.polygon([tuple(p * w) for p in q], fill=255), 1); hue = g.random() * 2 * pi; col = .7 + .3 * np.cos(hue - np.array([0, 2.1, 4.2])); s = g.uniform(.05, .30); c += m[..., None] * col * s; fa += m * s
    y, x = np.mgrid[0:w, 0:w] / w * 2 - 1; r = np.hypot(x, y); hole = np.clip((.035 - r) / .008, 0, 1); l = np.clip(a * 1.2 + gf(a, 2.5) * .8, 0, 1); A = np.clip(l + fa * (1 - l), 0, 1); col = (np.ones((w, w, 3)) * l[..., None] + c / np.maximum(fa, 1e-3)[..., None] * (1 - l[..., None])); A = np.maximum(A, hole); col = col * (1 - hole[..., None]); save('crack', col, A)
def rot(v, a): return np.array([v[0] * np.cos(a) - v[1] * np.sin(a), v[0] * np.sin(a) + v[1] * np.cos(a)])
def curtain():
    """water rushing past: long bright curtains of it, running from the lower left to the upper right"""
    w = 1024; g = np.random.default_rng(8); y, x = np.mgrid[0:w, 0:w].astype(np.float32) / w
    u, v = (x + y * .0), y; N = lambda s: gf(g.random((s, s)), 1.2, mode='wrap'); n1, n2 = N(256), N(256); no = lambda n: (n - n.mean()) / n.std()
    n1, n2 = no(n1), no(n2); wx = mc(gf(g.normal(size=(32, 32)), 1.5, mode='wrap') * 5, [y * 3, x * 5], order=3, mode='grid-wrap'); at = lambda n, a, b: mc(n, [(v * b) * 10, (u + wx * .16) * a * 10], order=3, mode='grid-wrap')
    d = at(n1, 3.2, .16) * .7 + at(n2, 8, .3) * .45 + at(n1, 19, .7) * .28; A = np.clip(d * .8 + .30, 0, 1) ** 1.3; l = np.clip(.55 + .45 * at(n2, 14, .4), .2, 1); edge = np.sin(np.clip(x, 0, 1) * pi) ** .5 * np.sin(np.clip(y, 0, 1) * pi) ** .6; hue = np.stack([.86 + .1 * np.sin(d * 3), .95 + 0 * d, 1. + 0 * d], -1); save('curtain', l[..., None] * hue, np.clip(A * edge, 0, 1))
if __name__ == '__main__':
    for k in sys.argv[1:]: globals()[k]()
