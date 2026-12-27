"""The clouds of the draw: clouds.py <name> ...  A volume of vapour that turns round an axis, worked out in polar coordinates
(log radius, angle, depth), so everything flows with the whirl; the light walks outwards from the middle. -> <out>/<name>.png"""
import os, sys, numpy as np
from scipy.ndimage import map_coordinates as mc, gaussian_filter as gf
from PIL import Image
OUT = os.environ.get('WISH', '/tmp/claude-0/s/451803826324/scratchpad/wish'); Z = float(os.environ.get('Z', 1)); pi = np.pi
def worley(n, cells, g):
    """1 in the middle of a lump, 0 between them; tiles in all directions"""
    p = (np.stack(np.meshgrid(*[np.arange(cells)] * 3, indexing='ij'), -1) + g.random((cells,) * 3 + (3,))) ; a = (np.arange(n) + .5) / n * cells; q = np.stack(np.meshgrid(a, a, a, indexing='ij'), -1).astype(np.float32); c = q.astype(int); best = np.full((n,) * 3, 9., np.float32)
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            for dz in (-1, 0, 1):
                k = c + (dx, dy, dz); w = p[k[..., 0] % cells, k[..., 1] % cells, k[..., 2] % cells] + (k - k % cells); best = np.minimum(best, ((q - w) ** 2).sum(-1).astype(np.float32))
    return np.clip(1 - np.sqrt(best), 0, 1)
def soft(n, cells, g):
    a = g.random((cells,) * 3).astype(np.float32); q = np.arange(n) / n * cells; return mc(a, np.meshgrid(q, q, q, indexing='ij'), order=3, mode='grid-wrap').astype(np.float32)
def smooth(a, b, x): t = np.clip((x - a) / (b - a), 0, 1); return t * t * (3 - 2 * t)
SHADE, LIGHT = np.array((.34, .40, .74)), np.array((1., .97, .9))
def vortex(name, seed, r0=.42, arms=3, turn=1.5, depth=.5, cover=.5, wall=.34, solid=False, light=1., px=1024, flow=2.2, thick=26., rim=.97, front=.3, open_=1.2, lump=1., gain=1.15, gam=1.25, ragged=.16, slices=56):
    g = np.random.default_rng(seed); nr, nt, nz = int(420 * Z), int(1400 * Z), int(slices * Z); N = 72
    W1, W2, F1 = worley(N, 5, g), worley(N, 9, g), soft(N, 6, g)
    lo, hi = np.log(.03 if solid else r0 * .5), np.log(1.5 if solid else 1.); lr = np.linspace(lo, hi, nr, dtype=np.float32)[:, None, None]; th = np.linspace(0, 2 * pi, nt, endpoint=False, dtype=np.float32)[None, :, None]; z = np.linspace(0, 1, nz, dtype=np.float32)[None, None, :]
    r = np.exp(lr); ph = th + turn * lr # along an arm this stays the same
    def n(v, along, across, deep, off):
        # `across` counts how many times it repeats round the ring: whole numbers close it
        P = np.broadcast_arrays((ph / (2 * pi) * across + off) * N, (lr * along + off * 3.1) * N, (z * deep + off * 1.7) * N); return mc(v, P, order=1, mode='grid-wrap').astype(np.float32)
    warp = n(F1, .55, 1, .5, .3) - .5; ph = ph + warp * .7; big = n(W1, .32 * flow * .5 * lump, 2, .42, .1); mid = n(W2, .5 * flow * .5 * lump, 3, .8, .45); fine = n(W2, 1.0 * flow * .5 * lump, 7, 1.7, .8); hair = n(F1, .25, 13, 1.1, .2)
    dens = big * .62 + mid * .30 + fine * .16 + (hair - .5) * .10; arm = .5 + .5 * np.cos(ph * arms + 1.3 * np.sin(2 * z * pi) + 6 * warp)
    if solid: edge = np.exp(lr) - (.04 + .95 * (1 - z) ** 2.1); shape = smooth(-.05, .16, edge) * (1 - 0 * z)
    else: hole = r0 * (1.22 - .3 * z) + ragged * (arm - .5) + .3 * (mid - .45) * (big + .3); shape = smooth(-.03, wall, r - hole) * (1 - smooth(rim - .2, rim, r + .3 * (.5 - dens))) * smooth(0, .18, z) * (1 - smooth(.8, 1, z) * .7)
    d = np.clip(dens + (arm - .5) * .2 - (1 - cover * shape * open_), 0, None) * 7.; d = np.clip(d, 0, 1.4) * (shape > .01)
    dr = r * (hi - lo) / nr # what the light meets on its way out from the middle
    od = np.cumsum(d * dr, 0) * thick * .62; oz = np.cumsum(d, 2) / nz * depth * thick
    lit = np.exp(-od * 1.6) * .8 + np.exp(-od * .3) * .26 + np.exp(-od * .06) * .05; lit = lit * light * (np.minimum(1.5, (.55 / np.maximum(r, .12)) ** .75)); side = np.exp(-oz * .8) * front * (.55 + .45 * np.cos(th - 2.2)); amb = .03 + .13 * smooth(.35, .95, dens)
    step = d * depth / nz * thick * 1.5; T = np.exp(-(np.cumsum(step, 2) - step)); a = 1 - np.exp(-step); src = (lit + side + amb) * (1 - .45 * np.exp(-d * 3)); L = (T * a * src).sum(2); A = 1 - np.exp(-step.sum(2)); L = L / np.maximum(A, 1e-3)
    px2 = int(px * Z) if Z < 1 else px; y, x = np.mgrid[0:px2 * 2, 0:px2 * 2].astype(np.float32); X, Y = (x + .5) / px2 - 1, (y + .5) / px2 - 1; R = np.hypot(X, Y); TH = np.arctan2(Y, X) % (2 * pi); P = [(np.log(np.maximum(R, 1e-3)) - lo) / (hi - lo) * (nr - 1), TH / (2 * pi) * nt]
    pad = lambda v: np.concatenate([v, v[:, :2]], 1)
    L, A = mc(pad(L), P, order=1, mode='nearest'), mc(pad(A), P, order=1, mode='nearest' if solid else 'constant'); half = lambda v: v.reshape(px2, 2, px2, 2).mean((1, 3)); L, A = half(L), half(A)
    l = np.clip(1.16 * (1 - np.exp(-L * gain)), 0, 1) ** gam; q = np.clip(l * 1.2, 0, 1)[..., None] ** .9; c = l[..., None] * (SHADE * (1 - q) + LIGHT * q)
    if solid: A = np.ones_like(A)
    else: R1 = half(R); A = A * np.clip((.995 - R1) / .06, 0, 1)
    Image.fromarray((np.clip(np.dstack([c, A]), 0, 1) * 255 + .5).astype(np.uint8), 'RGBA').save(f'{OUT}/{name}.png'); print(name, px2, 'light', round(float(l.mean()), 2), 'cover', round(float(A.mean()), 2), flush=True)
J = dict(ring_a=lambda: vortex('ring_a', 3, r0=.34, cover=.7, turn=.9, wall=.3, lump=.8), ring_b=lambda: vortex('ring_b', 8, r0=.4, arms=2, turn=.7, cover=.66, wall=.34, ragged=.3, lump=.7), ring_c=lambda: vortex('ring_c', 21, r0=.3, arms=5, turn=1.3, cover=.62, wall=.4, flow=3, ragged=.2),
    tunnel=lambda: vortex('tunnel', 5, solid=True, depth=1.2, cover=.6, turn=1., light=.8, lump=.6, slices=120))
if __name__ == '__main__':
    for k in sys.argv[1:]: J[k]()
