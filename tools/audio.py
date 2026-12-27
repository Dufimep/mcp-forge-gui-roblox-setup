"""Makes the game's own sounds from nothing (no samples) and packs them into ONE file, so one upload is enough.
   audio.py <out folder> [names]  ->  GuardianRisingAudio.ogg + src/ReplicatedStorage/Shared/SoundPack.luau (where each clip starts and how long it is)
Clean by construction: nothing is distorted to be loud. A blow is a click, a short bright tick, a body that falls in pitch, a pure low
end and a tail in a wide room; blades and wind are tuned air with a glassy sheen; everything that rings is in the scale of the whole game.
Left and right are made separately, so noise and sparks stand wide while the weight stays in the middle; a look-ahead limiter
keeps the peaks instead of cutting them."""
import sys, os, wave, subprocess, zlib
import numpy as np
from scipy import signal, ndimage
SR = 44100
rng = np.random.default_rng(7)
N = lambda s: int(s * SR)
T = lambda s: np.arange(N(s)) / SR
PI2 = 2 * np.pi
U = lambda a, b: rng.uniform(a, b)

# building blocks -------------------------------------------------------------------------------------------
def env(d, a=0.004, p=3.0, hold=0.0):
    t = T(d); e = np.ones(len(t)); m = t < a; e[m] = np.sin(t[m] / a * np.pi / 2) ** 2; k = t > a + hold
    e[k] = np.maximum(0, 1 - (t[k] - a - hold) / max(1e-6, d - a - hold)) ** p
    return e
def decay(d, tau, a=0.0008):
    t = T(d); return np.sin(np.minimum(1, t / a) * np.pi / 2) ** 2 * np.exp(-t / tau) * np.sin(np.minimum(1, (d - t) / min(.03, d * .35)) * np.pi / 2) ** 2
def curve(d, pts):
    px, py = zip(*pts); return np.exp(np.interp(np.linspace(0, 1, N(d)), px, np.log(np.maximum(py, 1e-5))))
def tone(f, d, shape='sin', ph0=0.0):
    f = np.full(N(d), f, float) if np.isscalar(f) else f[:N(d)]
    ph = np.cumsum(f) / SR + ph0; top = max(2, int(min(30, 9000 / max(20, f.max()))))
    if shape == 'sin': return np.sin(PI2 * ph)
    # the overtones fall a little faster than in a bare saw: warm, not buzzing
    if shape == 'saw': return sum(np.sin(PI2 * k * ph) / k ** 1.15 for k in range(1, top)) * .6
    if shape == 'sq': return sum(np.sin(PI2 * k * ph) / k ** 1.15 for k in range(1, top, 2)) * .8
    return sum((-1) ** ((k - 1) // 2) * np.sin(PI2 * k * ph) / k ** 2 for k in range(1, min(top, 12), 2)) * .85
def noise(d): return rng.standard_normal(N(d)) * .35
def sweep(d, centre, width):
    """noise whose colour moves: centre in Hz along pts, width in octaves"""
    x = noise(d + .1); f, t, Z = signal.stft(x, SR, nperseg=1024, noverlap=768)
    c = np.interp(t / (d + 1e-9), *zip(*[(a, np.log2(b)) for a, b in centre])); lf = np.log2(np.maximum(f, 20))[:, None]
    _, y = signal.istft(Z * np.exp(-.5 * ((lf - c[None, :]) / (width / 2)) ** 2), SR, nperseg=1024, noverlap=768)
    y = y[:N(d)]; return y / (np.sqrt(np.mean(y ** 2)) + 1e-9) * .3
def filt(x, lo=None, hi=None, order=2):
    if lo: x = signal.sosfilt(signal.butter(order, lo, 'hp', fs=SR, output='sos'), x)
    if hi: x = signal.sosfilt(signal.butter(order, min(hi, 20000), 'lp', fs=SR, output='sos'), x)
    return x
def band(x, f, q=5): b, a = signal.iirpeak(f, q, fs=SR); return signal.lfilter(b, a, x)
def drive(x, g):
    """glue, not grit: brings a stack to full height and rounds only what stands out"""
    y = x / (np.abs(x).max() + 1e-9) * (1 + .12 * g); a = np.abs(y)
    return np.where(a > .7, np.sign(y) * (.7 + .3 * np.tanh((a - .7) / .3)), y)
def grit(x, g): return np.tanh(x * g) / np.tanh(max(1, g * .7))   # only for throats
def mix(*parts):
    n = max(N(s) + len(x) for x, s, g in parts); out = np.zeros(n)
    for x, s, g in parts: out[N(s):N(s) + len(x)] += x * g
    return out
def slow(x, r): return signal.resample(x, int(len(x) / r))
back = lambda x: x[::-1].copy()
def fades(x, a=.003, b=.02):
    x = x.copy(); x[:N(a)] *= np.sin(np.linspace(0, 1, N(a)) * np.pi / 2) ** 2; x[-N(b):] *= np.sin(np.linspace(1, 0, N(b)) * np.pi / 2) ** 2; return x
def note(k): o, i = divmod(k, 5); return 146.83 * 2 ** (o + (0, 2, 3, 7, 8)[i] / 12)   # D E F A Bb, the scale of the whole game
SCALE = np.array([note(k) for k in range(-15, 40)])
def near(f): return SCALE[np.argmin(np.abs(np.log(SCALE / f)))]   # chance picks the place, the scale picks the pitch

# weight
def kick(f0, f1, d, tau=.03, tail=.35): t = T(d); return tone(f1 + (f0 - f1) * np.exp(-t / tau), d) * decay(d, d * tail, .0015)
def snap(g=1.0, lo=1800): return filt(noise(.016), lo, 11000) * decay(.016, .0032, .0004) * 3 * g
def crack(lo=600, hi=4200, d=.09, tau=.018): return filt(noise(d), lo, hi) * decay(d, tau, .0007) * 2.4
def punch(w=.6, tint=1.0):
    """w: how heavy (0 = a slap, 1 = a house falls)"""
    d = .24 + w * .85
    return drive(mix((snap(1, 2800), 0, 1.7), (crack(1000 * tint, 6800 * tint, .1, .016), 0, 1.45 - w * .45), (filt(noise(.14), 220 * tint, 1100 * tint) * decay(.14, .03, .0015), .001, 1.3),
        (kick(520 * tint, 150 * tint, .15, .018, .26), 0, 1.0), (kick(185 - 30 * w, 62 - 14 * w, d, .034 + .02 * w, .23), .001, .45 + .95 * w), (filt(noise(d), 45, 260) * decay(d, d * .16, .006), .004, .45 * w)), 1.2)
def boom(d=2.0, lo=36, bright=1.0):
    t = T(d); low = tone(lo + 105 * np.exp(-t / .06), d) * decay(d, d * .28, .002); air = sweep(d, [(0, 2600 * bright), (.08, 900), (.35, 300), (1, 130)], 2.2) * decay(d, d * .15, .003)
    roll = 1 + .35 * np.sin(PI2 * 5.2 * t + 1.7 * np.sin(PI2 * 1.7 * t)); return drive(mix((punch(.95), 0, .9), (low, 0, 1.25), (air, 0, 1.15), (filt(noise(d), 30, 125) * roll * decay(d, d * .26, .04), .03, 1.2)), 1.2)
def rumble(d, hi=150, p=2): t = T(d); return filt(noise(d), 28, hi, 3) * 2.2 * (1 + .3 * np.sin(PI2 * 4.3 * t + 2 * np.sin(PI2 * 1.3 * t))) * env(d, .03, p)
def crackle(d, rate, lo=1500, hi=9000, p=1.5, size=1):
    x = np.zeros(N(d)); n = int(d * rate * .7)
    for i in (rng.random(n) * max(1, len(x) - 700)).astype(int): k = int(rng.integers(60, 300) * size); k = min(k, len(x) - i); x[i:i + k] += rng.standard_normal(k) * np.hanning(2 * k)[k:] ** 2 * U(.15, .8)
    return filt(x, lo, min(hi, 9000)) * env(d, .004, p)
# metal, glass, strings
def ring(f, d, parts, tau=.3):
    t = T(d); out = np.zeros(len(t))
    for i, (r, g) in enumerate(parts):
        if f * r < 13000: out += np.sin(PI2 * f * r * (1 + U(-.0012, .0012)) * t + i * 1.7) * g * np.exp(-t / (tau * d / (1 + i * .45)))
    return fades(out, .001, .04) * .45
BELL = ((1, 1), (2.0, .45), (3.0, .22), (4.1, .12), (5.4, .06)); STEEL = ((1, .8), (1.5, .7), (2.25, .5), (3.02, .36), (4.5, .2), (6.05, .12)); PLATE = ((1, 1), (1.5, .7), (2.0, .6), (2.67, .45), (3.02, .32), (4.0, .22), (5.1, .12))
bell = lambda f, d: ring(f, d, BELL); steel = lambda f, d: ring(near(f), d, STEEL, .26); plate = lambda f, d: ring(near(f), d, PLATE, .3)
def glint(f, d, index=1.6, ratio=3.0, tau=.26):
    """a glassy note: bright for a moment, then pure"""
    t = T(d); return fades(np.sin(PI2 * f * t + index * np.exp(-t / (tau * d * .3)) * np.sin(PI2 * f * ratio * t)) * np.exp(-t / (tau * d)), .0015, .04) * .55
def sparkle(d, n, lo=1900, hi=6400, p=1.4, up=False):
    """motes of light: short tuned grains that thin out"""
    out = [(np.zeros(N(d)), 0, 0)]
    for i in range(n):
        L = U(.09, .26); at = U(0, 1) ** p * max(.01, d - L); f = near(np.exp(U(np.log(lo), np.log(hi))) * (1 + (.6 * at / d if up else 0)))
        out.append((glint(f, L, .9, 2.0, .3), at, U(.12, .42) * (1 - .55 * at / d)))
    return mix(*out)
def gong(f, d):
    t = T(d); out = np.zeros(len(t))
    for i, r in enumerate((1, 1.19, 1.5, 1.83, 2.25, 2.71, 3.3)): out += np.sin(PI2 * f * r * t * (1 + .0012 * np.sin(t * 5 + i)) + i + U(0, .5)) * np.exp(-t * (2.2 + i * .7) / d) * (1 - np.exp(-t * (30 - i * 3))) / (1 + i * .5)
    return fades(out, .001, .08) * .45
def pluck(f, d, bright=.6, g=.996):
    p = SR / f; n = int(p); ex = signal.lfilter([bright * .8], [1, bright * .8 - 1], rng.uniform(-1, 1, n)); x = np.zeros(N(d)); x[:n] = ex; a = np.zeros(n + 3); a[0] = 1; fr = p - n
    a[n] = -g * .5 * (1 - fr); a[n + 1] = -g * .5; a[n + 2] = -g * .5 * fr; y = signal.lfilter([1], a, x); y = fades(y - y.mean(), .001, .03); return y / (np.abs(y).max() + 1e-9) * .7
def both(a, b): n = max(len(a), len(b)); return np.pad(a, (0, n - len(a))) * .75 + np.pad(b, (0, n - len(b))) * .4
def chime(ks, gap, d=.9, f=bell): return mix(*[(both(f(note(k), d), glint(note(k), d)), i * gap, .8) for i, k in enumerate(ks)])
def drum(f0, f1, d, s=.5): return drive(mix((kick(f0, f1, d, .03, .28), 0, 1.3), (crack(300, 2000, .05, .012), 0, s), (snap(.6), 0, s * .7)), 1.2)
# voices
def formant(x, fs, q=6): return sum(band(x, f, q) * g for f, g in fs)
AH, OO, EE = ((640, 1), (1080, .6), (2500, .18), (3300, .07)), ((340, 1), (780, .5), (2300, .08)), ((330, .9), (2100, .6), (2900, .3))
def choir(ks, d, a=.2, vowel=AH):
    t = T(d); out = sum(tone(note(k) * (1 + det * U(.7, 1.3) + .0035 * np.sin(PI2 * (4.6 + det * 40) * t + U(0, 6))), d, 'saw', U(0, 1)) for k in ks for det in (-.007, -.002, .003, .008))
    return (formant(out, vowel, 3.2) + filt(out, 150, 900) * .12) * env(d, max(a, .02), 1.6, d * .25) / len(ks) * .9
def growl(d, f, rough=26, noisy=.6, fm=((330, 1), (760, .8), (1500, .4), (2600, .2))):
    t = T(d); jit = filt(rng.standard_normal(len(t)), None, 30); jit /= np.abs(jit).max() + 1e-9
    fr = curve(d, f) * (1 + .09 * jit); s = tone(fr, d, 'saw') * (.68 + .32 * np.sin(PI2 * rough * 2 * t * (1 + .1 * jit))) + noise(d) * noisy * .55
    return grit(formant(s, fm, 3) * 1.6 + filt(s, None, 220) * .8, 1.3)
def flute(f, d):
    t = T(d); s = tone(f * (1 + .007 * np.sin(PI2 * 5.1 * t) * np.clip((t - .2) * 3, 0, 1)) * (1 - .04 * np.exp(-t * 16)), d) + .16 * tone(f * 2, d); br = sweep(d, [(0, f * 2.2), (1, f * 2)], .5) * (.14 + .6 * np.exp(-t * 18))
    return (s * .55 + br) * np.sin(np.minimum(1, t / .05) * np.pi / 2) ** 2 * np.minimum(1, (d - t) / .14)
def brass(ks, d, a=.05):
    t = T(d); out = np.zeros(N(d))
    for k in ks:
        for q in (-.005, 0, .006): x = tone(note(k) * (1 + q * U(.7, 1.3)), d, 'saw', U(0, 1)); out += (filt(x, 60, 700) + filt(x, 700, 2800) * np.minimum(1, t / (a * 3)) * np.exp(-t / (d * .4)) * .7) * .67
    return drive(out / len(ks) * env(d, a, 1.3, d * .3), .6)
# air
def swell(d, peak, a=1.8, b=2.0):
    x = np.linspace(0, 1, N(d)); u = np.where(x < peak, x / peak, (1 - x) / (1 - peak)); return np.where(x < peak, np.sin(u * np.pi / 2) ** (a * 1.4), np.sin(u * np.pi / 2) ** (b * 1.2))
def whoosh(d, a, top, b, w=1.4, peak=.4):
    """tuned air: a soft wide breath with a narrow singing line in it"""
    e = swell(d, peak); return (sweep(d, [(0, a), (peak, top), (1, b)], w) * .8 + sweep(d, [(0, near(a)), (peak, near(top)), (1, near(b))], .3) * .55) * e * 2.0
def rise(d, a, b, w=1.6, p=1.6):
    r = np.linspace(0, 1, N(d)) ** p; return fades(sweep(d, [(0, a), (1, b)], w) * r * 1.2 + sweep(d, [(0, near(a)), (1, near(b))], .3) * r * .8, .004, .012) * 1.3
def sheen(f, d, peak=.3):
    """the light on an edge: high tuned partials that swell and die with the cut"""
    t = T(d); e = swell(d, peak, 1.2, 1.5); f = near(f); return sum(np.sin(PI2 * f * r * (1 + .012 * (t / d - peak)) * t + U(0, 6)) * g for r, g in ((1, 1), (1.5, .7), (2.0, .5), (3.02, .3)) if f * r < 12500) * e * .3
def slash(d, top, heavy=.3, rip=90):
    """a blade: a narrow line of singing air, a glassy sheen, a soft push below"""
    d = max(d, .16); t = T(d); fl = 1 + .1 * np.sin(PI2 * rip * .5 * t)
    return mix((sweep(d, [(0, top * .3), (.3, top), (1, top * .4)], .7) * swell(d, .3) * fl, 0, 1.9), (sweep(d, [(0, top * .18), (.32, top * .5), (1, top * .16)], 1.5) * swell(d, .32), 0, 1.0), (sheen(min(top * .62, 4200), d * 1.1, .28), 0, .5), (whoosh(d * 1.15, 150, 440, 150, 1.3, .35), 0, heavy * 1.7))
# elements
def fire(d, p=1.5, hi=1700, roar=1.0):
    t = T(d); fl = filt(rng.standard_normal(len(t)), None, 9); fl = 1 + .45 * fl / (np.abs(fl).max() + 1e-9)
    return mix((sweep(d, [(0, 420), (.12, hi), (1, 300)], 2.2) * fl * env(d, .04, p), 0, 2.0), (filt(noise(d), 45, 210) * fl * env(d, .03, p), 0, 1.3 * roar), (crackle(d, 14, 700, 3800, p), 0, .28), (sparkle(d, int(4 * d) + 1, 900, 2600), 0, .22))
def whoomp(d=.6, lo=42): return mix((kick(130, lo, d, .05, .32), 0, 1.4), (sweep(d, [(0, 260), (.18, 1200), (1, 200)], 2.0) * env(d, .045, 2.4), 0, 1.5))
def water(d, p=1.4, hi=1500, drops=16):
    out = [(sweep(d, [(0, 380), (.3, hi), (1, 400)], 1.9) * env(d, .08, p), 0, 1.6)]
    for _ in range(int(d * drops)): L = U(.05, .11); f = near(U(420, 1500)); out.append((tone(curve(L, [(0, f), (1, f * U(1.35, 1.7))]), L) * env(L, .008, 2), U(0, max(.01, d * .8 - L)), U(.08, .24)))
    return mix(*out)
def splash(d=.8): return mix((filt(noise(.06), 900, 6000) * decay(.06, .016, .002), 0, 1.2), (water(d, 2.2, 2300, 24), .01, 1), (kick(210, 70, .3, .05), 0, .8))
def ice(d=.8, n=16, lo=2200): return mix((snap(1, 3000), 0, 1.4), *[(both(plate(U(lo, lo * 2.4), U(.22, .55)), glint(near(U(lo, lo * 2)), .3)), U(0, d * .55) ** 1.25, U(.12, .34)) for _ in range(n)], (sparkle(d, n // 2, 2600, 7000), .01, .8), (crackle(d, 40, 2600, 9000, 2), .01, .45), (kick(700, 260, .06, .01), 0, .8))
def zap(d, rate=70, lo=700, hi=9500):
    """electricity from tiny falling chirps on a soft hum, not from torn noise"""
    out = [(filt(tone(note(-3) * 2, d, 'saw') * (1 + .6 * np.sin(PI2 * 31 * T(d))), max(lo * .6, 300), 3600) * .5, 0, 1), (filt(noise(d), 2500, 8000) * (.5 + .5 * np.sign(np.sin(PI2 * rate * .4 * T(d)))), 0, .22)]
    for _ in range(int(d * rate * 1.1) + 2):
        L = U(.007, .024); f = U(2200, 6200); out.append((tone(curve(L, [(0, f), (1, max(lo * .6, f * U(.16, .4)))]), L) * env(L, .0008, 1.6), U(0, max(.001, d - L)), U(.2, .8)))
    return filt(mix(*out), max(150, lo * .5), hi)[:N(d)] * 1.1
def thunder(d=1.6):
    t = T(d); m = 1 + .45 * np.sin(PI2 * 5.3 * t + 2 * np.sin(PI2 * 1.9 * t))
    return drive(mix((crack(700, 8000, .16, .024), 0, 2.4), (snap(1.4, 2500), .04, 1.2), (zap(.34, 95) * decay(.34, .08), .008, .9), (tone(curve(.22, [(0, 3400), (1, 180)]), .22) * decay(.22, .05), 0, .8), (boom(d * .8), .02, 1.3), (filt(noise(d), 40, 340) * m * decay(d, d * .26, .03), .05, 2.0)), 1.2)
def stone(d, p=1.8, n=22):
    out = [(rumble(d, 240, p), 0, .8), (crackle(d, 80, 260, 2600, p, 2.4), 0, 1.0)]
    for _ in range(int(n * d)): f = U(180, 900); out.append((ring(f, .09, ((1, 1), (1.7, .6), (2.6, .35)), .2), U(0, d * .85) ** 1.1, U(.3, .8)))
    return drive(mix(*out), 1)
def void(d, a=95, b=36):
    t = T(d); return drive(mix((tone(curve(d, [(0, a), (1, b)]), d, 'saw') * (.7 + .3 * tone(curve(d, [(0, 21), (1, 7)]), d)) * env(d, .03, 1.3), 0, .8), (tone(b * 1.1, d) * env(d, .1, 1.2), 0, 1.3), (sweep(d, [(0, 1900), (.5, 420), (1, 180)], .8) * env(d, .06, 1.4), 0, .8), (choir([3, 5], d, .1, OO), 0, .25)), .8)
def suck(d, top=3000): return fades(back(sweep(d, [(0, top), (1, 240)], 1.3) * decay(d, d * .3)), .006, .006) * 1.6 + fades(back(sheen(top * .6, d, .08)), .006, .006) * .6
def shine(d, ks=(15, 18, 20, 23), gap=.05): return mix((chime(ks, gap, d * .85), 0, .5), (sparkle(d, int(9 * d) + 3, 2400, 7600), .02, .8), (filt(sweep(d, [(0, 5000), (1, 9500)], 1.2), 3000) * env(d, .06, 2.4), 0, .16))
def wet(d=.3): return mix((sweep(d, [(0, 1700), (.4, 480), (1, 800)], .6) * env(d, .006, 2), 0, 1.3), (water(d, 2, 900, 24), .02, .6), (kick(240, 80, .16, .03), 0, 1.0))
def chirps(d, r=34): return mix(*[(tone(curve(L, [(0, f), (.5, f * 1.2), (1, f * .8)]), L) * env(L, .005, 1.5), i / r + U(0, .012), U(.12, .34)) for i in range(int(d * r)) for L, f in [(U(.02, .045), near(U(2600, 5000)))]])
def ticks(ts, f=1900): return mix(*[(mix((ring(near(f * (1 if i % 2 else .74)), .1, ((1, 1), (2.7, .4), (5.2, .2)), .16), 0, 1), (snap(.3), 0, .8)), t, .9) for i, t in enumerate(ts)])

# clips -------------------------------------------------------------------------------------------------------
# name: (function, room seconds, how wet, loudness, passes through the echo of the place)
C = {}
def clip(name, f, room=.5, wetness=.2, loud=1.0, big=False): C[name] = (f, room, wetness, loud, big)
# interface: small, clean, one family
clip('click', lambda: mix((kick(1250, 700, .05, .01), 0, .55), (glint(note(20), .09, .6, 2.0), 0, .5), (snap(.2, 3500), 0, .4)), .18, .06, .4)
clip('open', lambda: mix((whoosh(.2, 900, 3600, 2600, 1.0, .6), 0, .35), (glint(note(13), .5), .04, .6), (glint(note(18), .55), .09, .55)), .6, .28, .44)
clip('shut', lambda: mix((whoosh(.16, 2600, 1400, 600, 1.0, .3), 0, .35), (glint(note(15), .3), 0, .5), (glint(note(10), .34), .055, .55)), .4, .16, .38)
clip('coin', lambda: mix((glint(note(20), .22, 1.2), 0, .6), (glint(note(23), .5, 1.4), .06, .8), (sparkle(.4, 4, 3000, 6500), .06, .6)), .5, .22, .42)
clip('error', lambda: mix((tone(note(3), .12, 'tri') * env(.12, .006, 2), 0, .8), (tone(note(1), .2, 'tri') * env(.2, .006, 2), .11, .9)), .25, .08, .44)
clip('levelup', lambda: mix((drum(170, 80, .35), 0, .45), *[(both(glint(note(k), 1.0), pluck(note(k), .8, .7)), i * .065, .6) for i, k in enumerate((8, 10, 13, 15, 18, 20))], (shine(1.2), .32, .9)), 1.2, .32, .7)
clip('unlock', lambda: mix((rise(.24, 1000, 5200), 0, .5), (punch(.35), .22, .45), (chime([13, 15, 18, 20, 23], .055, 1.3), .22, .75), (sparkle(1.1, 14), .26, .8)), 1.3, .33, .75)
clip('equip', lambda: mix((whoosh(.26, 1800, 7000, 5200, .9, .75), 0, .6), (steel(1500, .8), .18, .8), (punch(.25, 1.3), .18, .6)), .6, .25, .75)
clip('rebirth', lambda: mix((back(gong(98, .9)), 0, .9), (boom(2.0, 36), .86, .9), (gong(98, 2.4), .86, .9), (choir([5, 8, 10], 2.4, .2), .8, .9), (chime([10, 12, 13, 15, 17, 18, 20], .08, 1.3), 1.0, .5)), 1.8, .35, 1, True)
clip('awakenUp', lambda: mix((suck(.45), 0, .8), (boom(1.4, 40), .45, .9), (brass([5, 8, 10], 1.3), .45, .6), (shine(1.4), .5, .8)), 1.4, .3, 1, True)
clip('awakenRise', lambda: mix((rise(1.4, 200, 5200, 1.6, 1.5), 0, .9), (tone(curve(1.4, [(0, 70), (1, 280)]), 1.4, 'saw') * np.linspace(.1, 1, N(1.4)) * .3, 0, .6), (ticks([.0, .3, .55, .77, .95, 1.08, 1.18, 1.26, 1.32], 900), 0, .5)), .8, .2, .8)
clip('wave', lambda: mix(*[(drum(190, 66, .6), t, g) for t, g in ((0, .6), (.15, .75), (.3, 1.1))], (gong(150, 1.5), .3, .5)), 1.2, .28, .85)
clip('ult_ready', lambda: mix((rise(.32, 700, 7000), 0, .7), (steel(1900, 1.1), .3, .6), (chime([10, 13, 18], .05, 1.0), .3, .7), (punch(.5), .3, .7)), 1, .3, .8)
clip('riser', lambda: mix((rise(1.1, 200, 5600, 1.6, 2.2), 0, 1), (tone(curve(1.1, [(0, 73.4), (1, 293.7)]), 1.1, 'saw') * np.linspace(0, 1, N(1.1)) ** 2 * .35, 0, 1), (sparkle(1.05, 16, 1500, 5000, .7, True), 0, .8)), .4, .14, .82)
clip('ult_cast', lambda: mix((punch(.8), 0, 1), (gong(73, 1.8), 0, .7), (rise(.9, 300, 6500, 1.6, 1.4), .1, .9), (brass([0, 5, 8], 1.0, .08), .02, .5)), 1.3, .3, 1, True)
clip('ult_open', lambda: mix((boom(2.8, 30, 1.2), 0, 1.5), (plate(73, 2.2), 0, .35), (brass([0, 5, 8], 1.8, .03), 0, .5), (sweep(2.2, [(0, 4200), (.1, 1300), (1, 150)], 1.4) * decay(2.2, .45), 0, 1.1), (sparkle(2.0, 18), .05, .9)), 2.2, .34, 1.08, True)
# the plain fight
for i, k in enumerate((1, .87, 1.13)):
    clip('swing' + ('_%d' % (i + 1) if i else ''), lambda k=k: slash(.26, 3300 * k, .45, 60), .4, .1, .58)
    clip('crit' + ('_%d' % (i + 1) if i else ''), lambda k=k: mix((punch(.7, k), 0, 1.1), (steel(1180 * k, .8), .002, .6), (glint(near(2350 * k), .7, 2.2), .004, .7), (slash(.3, 5200 * k, .2), 0, .6), (sparkle(.7, 9), .03, .8)), .9, .24, 1.0)
for i, (k, f) in enumerate(((1, 10), (.86, 8), (1.16, 13), (.94, 11))):
    clip('hit' + ('_%d' % (i + 1) if i else ''), lambda k=k, f=f: mix((punch(.3, k), 0, 1.2), (glint(note(f + 5), .16, 1.4), .002, .32), (ring(note(f), .12, ((1, 1), (2, .4)), .2), 0, .4), (sweep(.16, [(0, 2600 * k), (1, 700)], 1.4) * decay(.16, .035, .002), .002, .9)), .4, .11, .84)
clip('hurt', lambda: mix((punch(.5, .72), 0, 1), (kick(260, 90, .26, .04), 0, .7), (sweep(.3, [(0, 1100), (1, 260)], 1.2) * env(.3, .004, 2.2), 0, .8)), .4, .12, .85)
for i, k in enumerate((1, .85)): clip('defeat' + ('_%d' % (i + 1) if i else ''), lambda k=k: mix((punch(.45, k), 0, .9), (whoosh(.5, 1600 * k, 900, 260, 2.2, .1), 0, .9), (chime([13, 11, 8], .05, .5), .05, .4)), .6, .22, .7)
clip('slam', lambda: mix((boom(1.2, 40, .9), 0, 1.2), (stone(.8, 2.2), .02, .45), (sweep(.7, [(0, 1600), (1, 220)], 1.8) * env(.7, .006, 2.4), .01, 1)), 1, .22, 1.02, True)
clip('whirl', lambda: whoosh(.9, 500, 2200, 700, 1.3, .5) * (.4 + .6 * np.abs(np.sin(PI2 * 6.5 * T(.9)))), .4, .12, .75)
clip('parry', lambda: mix((snap(1.2, 3000), 0, .8), (steel(2100, 1.0), 0, 1.1), (steel(1370, .8), .003, .8), (glint(near(3100), .9, 2.4), 0, .8), (punch(.4, 1.3), 0, .6), (sparkle(.8, 12, 2600, 7000), .02, .9)), 1.1, .33, 1.0)
clip('flash_step', lambda: mix((suck(.14, 4600), 0, .7), (slash(.42, 4700, .8, 60), .11, 1), (glint(note(20), .5), .13, .35), (kick(170, 60, .3), .12, .6)), .9, .3, .85)
clip('shatter', lambda: mix((punch(.8), 0, 1), (ice(.9, 22, 1500), 0, 1), (plate(520, .9), 0, .6)), 1, .25, 1.05, True)
clip('gather', lambda: mix((rise(1.2, 180, 2800, 1.8, 1.3), 0, 1), (tone(curve(1.2, [(0, 48), (1, 96)]), 1.2, 'saw') * np.linspace(.2, 1, N(1.2)) * .4, 0, .9)), .6, .15, .8)
clip('burst_out', lambda: mix((boom(2.6, 32), 0, 1.2), (stone(1.8, 1.5), .03, .8), (brass([-5, 0], 1.4, .03), 0, .6)), 1.6, .25, 1.1, True)
clip('boss_fall', lambda: mix((boom(3.4, 28), 0, 1.2), (stone(2.8, 1.3), .1, .7), (gong(55, 3.0), 0, 1), (choir([0, 3, 5], 2.6, .3, OO), .3, .8)), 2.2, .32, 1.1, True)
clip('boss', lambda: mix((growl(1.8, [(0, 46), (.3, 78), (1, 38)], 17, .7), 0, .8), (gong(65, 2.4), 0, .9), (drum(130, 44, 1.0), 0, 1.1)), 1.6, .3, 1, True)
clip('zap', lambda: mix((snap(1.4), 0, 1), (zap(.35, 90) * decay(.35, .1), 0, .9), (punch(.35, 1.4), 0, .7)), .5, .18, .9)
clip('heave', lambda: mix((growl(.6, [(0, 70), (.5, 110), (1, 60)], 22, .8) * env(.6, .08, 1.4), 0, .7), (whoosh(.7, 180, 900, 260, 1.7, .55), 0, 1.1)), .6, .2, .85)
clip('soar', lambda: mix((whoosh(.8, 300, 1800, 500, 1.6, .4), 0, 1), (whoosh(.3, 160, 600, 200, 1.6, .3), .3, .9), (whoosh(.3, 160, 600, 200, 1.6, .3), .56, .7)), .7, .2, .8)
clip('dig', lambda: mix((stone(1.1, 1.0, 34), 0, 1), (rumble(1.1, 120, 1), 0, .8)), .5, .15, .9)
clip('log_swap', lambda: mix((whoosh(.36, 900, 1700, 300, 2.4, .12), 0, .9), (ring(420, .16, ((1, 1), (2.3, .5)), .2), .03, 1.2), (ring(330, .16, ((1, 1), (2.3, .5)), .2), .14, .9)), .4, .12, .8)
# a heavy blow by element
B = dict(room=1.4, wetness=.28, loud=1.08, big=True)
clip('blow_fire', lambda: mix((punch(1, .9), 0, 1), (whoomp(.9, 38), 0, 1.3), (fire(1.7, 1.7, 2300), .03, 1.1)), **B)
clip('blow_ice', lambda: mix((punch(.8, 1.3), 0, 1), (ice(1.3, 30, 1700), 0, 1.3), (plate(330, 1.0), 0, .6), (kick(120, 44, .7), 0, .9)), **B)
clip('blow_bolt', lambda: thunder(2.0), **B)
clip('blow_water', lambda: mix((punch(.9, .7), 0, .9), (splash(1.5), .01, 1.5), (kick(100, 34, 1.0, .08), 0, 1.3), (water(1.5, 1.2, 900), .15, .9)), **B)
clip('blow_earth', lambda: mix((boom(1.7, 32, .5), 0, 1), (stone(1.8, 1.4, 34), .01, 1.4)), **B)
clip('blow_wind', lambda: mix((punch(.6, 1.1), 0, .8), (whoosh(1.2, 2600, 1300, 220, 1.1, .06), 0, 1.6), (slash(.4, 5600, .6), 0, 1), (whoosh(.9, 300, 900, 200, 1.4, .3), .15, 1)), **B)
clip('blow_void', lambda: mix((suck(.2, 4000), 0, 1.1), (boom(2.0, 27, .4), .2, 1.2), (void(1.7, 150, 32), .2, 1)), **B)
clip('blow_light', lambda: mix((punch(.8, 1.2), 0, 1), (choir([8, 10, 13], 1.5, .02), 0, 1), (shine(1.5, (13, 15, 18, 20, 23), .035), .01, 1.1), (kick(120, 48, .8), 0, .9)), **B)
clip('blow_petal', lambda: mix((punch(.5, 1.2), 0, .8), (whoosh(1.0, 1800, 3400, 900, 2.0, .15), 0, 1.1), (chime([15, 18, 16, 20, 21], .045, .9), .02, .7), (pluck(note(5), 1.2), 0, .8)), **B)
clip('blow_blood', lambda: mix((punch(.9, .8), 0, 1), (wet(.55), .01, 1.4), (slash(.45, 4800, .5, 150), 0, 1.1), (steel(870, .9), 0, .5)), **B)
clip('blow_body', lambda: mix((punch(1), 0, 1.2), (punch(.6, .7), .05, .8), (drum(150, 44, .9), 0, 1)), 1, .2, 1.08, True)

# the guardians: st = each strike (two takes), fin = the last strike, ulti = the ultimate's own voice
def swords(n, gap, top, spread=.2): return mix(*[(slash(.17, top * U(1 - spread, 1 + spread), .3, U(70, 150)), i * gap, U(.7, 1)) for i in range(n)])
G = {
    'monk': (lambda k: mix((punch(.35, 1.1 * k), 0, .8), (ring(310 * k, .24, ((1, 1), (2.4, .7), (3.9, .5)), .3), 0, 1.5)),
        lambda: mix((punch(.9), 0, 1), (gong(147, 1.9), 0, 1.4), (drum(150, 50, .8), 0, .8)),
        lambda: mix(*[(punch(.4 + i * .05, .9 + (i % 3) * .1), i * .13, .8) for i in range(9)], (gong(110, 2.6), .2, 1), (choir([0, 3, 5], 2.6, .5, OO), .1, .9))),
    'jade': (lambda k: mix((slash(.26, 3000 * k, .7, 60), 0, 1), (flute(note(13) * k, .18), .03, .35)),
        lambda: mix((slash(.5, 3400, 1, 60), 0, 1.2), (whoosh(1.2, 600, 1900, 400, 1.2, .25), 0, 1.2), (punch(.5, 1.1), .03, .8), (flute(note(10), .7), .05, .6)),
        lambda: mix(*[(whoosh(.7, 400, 1700 + i * 200, 500, 1.2, .5), i * .3, .9) for i in range(8)], *[(flute(note(n), .45), i * .3, .7) for i, n in enumerate((8, 10, 13, 11, 10, 13, 15))], (drum(120, 46, .9), 0, .9))),
    'tide': (lambda k: mix((slash(.26, 1900 * k, .8, 40), 0, .8), (splash(.4), .03, 1)),
        lambda: mix((punch(.7, .7), .02, .8), (splash(1.2), 0, 1.4), (water(1.4, 1.3, 1000, 24), .1, 1), (steel(520, 1.0), 0, .4)),
        lambda: mix((water(3.0, .9, 1300, 26), 0, 1.6), (rumble(3.0, 120, 1), 0, 1), (choir([0, 5], 2.8, .5, OO), 0, .8), (growl(1.6, [(0, 70), (.4, 120), (1, 60)], 11, .2, OO), .2, .5), (splash(1.0), 1.7, 1))),
    'ember': (lambda k: mix((slash(.22, 4200 * k, .4, 110), 0, 1), (fire(.42, 1.8, 2600), .03, 1.1), (snap(.8), .03, .7)),
        lambda: mix((slash(.4, 4600, .8, 120), 0, 1), (whoomp(.8), .03, 1.2), (fire(1.3, 1.6, 2600), .04, 1.3), (steel(1250, .6), 0, .4)),
        lambda: mix((whoomp(1.0, 36), 0, 1.2), (fire(3.0, .9, 2000), 0, 1.4), (brass([0, 5, 7], 2.4, .3), 0, .7), *[(slash(.3, 4400, .6, 120), .4 + i * .42, .8) for i in range(5)])),
    'frost': (lambda k: mix((slash(.2, 6200 * k, .15, 160), 0, .9), (plate(2600 * k, .4), .03, .5), (crackle(.2, 90, 3000, 12000), .03, .7)),
        lambda: mix((slash(.34, 6800, .3, 160), 0, .9), (ice(1.1, 24, 2300), .04, 1.2), (punch(.6, 1.3), .04, .8)),
        lambda: mix((whoosh(3.0, 900, 2600, 700, 1.0, .5), 0, 1), *[(plate(note(20) * 2 ** (n / 12), 1.2), i * .22, .4) for i, n in enumerate((0, 3, 7, 8, 12, 15, 12, 8, 7, 3))], (ice(1.0, 20), .1, .8), (ice(1.0, 20, 1700), 1.9, .9))),
    'bloom': (lambda k: mix((pluck(note(10) * k, .4, .9), 0, 1), (whoosh(.22, 2200, 5200, 2600, .8, .25), .03, .8), (bell(note(20), .3), .1, .3)),
        lambda: mix((pluck(note(5), 1.2, .9), 0, 1.1), (pluck(note(8), 1.2, .9), .02, .8), (whoosh(.8, 1800, 4200, 1200, 1.8, .2), .02, 1), (chime([18, 20, 21, 23], .05, .9), .08, .6), (punch(.45, 1.2), .05, .7)),
        lambda: mix(*[(pluck(note(n), 1.4, .7), i * .16, .8) for i, n in enumerate((5, 8, 10, 11, 13, 15, 13, 16, 18, 20, 18, 21, 23))], (whoosh(2.8, 1500, 3200, 1300, 2.0, .5), 0, .9), (choir([10, 13, 15], 2.6, .5), 0, .7))),
    'storm': (lambda k: mix((punch(.45, .85 * k), 0, .7), (zap(.36, 85, 1100) * decay(.36, .1), .005, 1.6), (snap(1.5, 3000), .03, 1)),
        lambda: thunder(1.6),
        lambda: mix(*[(thunder(1.1), t, g) for t, g in ((0, 1), (.7, .8), (1.3, .9), (2.0, 1))], (tone(55, 3.0, 'saw') * env(3.0, .1, 1), 0, .4), *[(drum(110, 44, .6), i * .35, .8) for i in range(8)])),
    'tengu': (lambda k: mix((whoosh(.22, 700, 2300 * k, 500, 1.0, .3), 0, 1), (tone(curve(.2, [(0, 900 * k), (1, 260)]), .2, 'saw') * decay(.2, .05), .01, .3), (void(.3, 180, 70), .02, .5)),
        lambda: mix((growl(.6, [(0, 420), (.3, 900), (1, 380)], 38, 1.1, ((1200, 1), (2600, .8))), 0, .5), (whoosh(1.0, 2200, 900, 180, 1.3, .08), .03, 1.4), (void(1.2, 140, 40), .05, .9), (punch(.6, .9), .03, .9)),
        lambda: mix(*[(whoosh(.24, 500, 1900, 400, 1.2, .4), i * .14, .8) for i in range(18)], *[(growl(.35, [(0, 700), (.4, 1000), (1, 500)], 40, 1, ((1300, 1), (2700, .8))), t, .35) for t in (.1, .6, 1.0, 1.7, 2.1)], (void(2.8, 100, 40), 0, 1))),
    'colossus': (lambda k: mix((punch(.7, .7 * k), 0, 1), (plate(210 * k, .5), 0, .8), (whoosh(.3, 200, 700, 200, 1.6, .3), 0, .7)),
        lambda: mix((boom(1.6, 34, .6), 0, .7), (plate(196, 1.6), 0, 1.7), (stone(1.3, 1.6), .03, 1)),
        lambda: mix(*[(mix((punch(.9, .6), 0, 1), (plate(110 + i * 14, .9), 0, .8)), i * .5, .9) for i in range(6)], (stone(3.0, .9), 0, .9), (brass([-5, 0, 3], 2.6, .3), 0, .8))),
    'solar': (lambda k: mix((slash(.18, 3800 * k, .4, 50), 0, .35), (gong(588 * k, .5), 0, 1.6), (fire(.36, 2, 3200), .02, .9)),
        lambda: mix((punch(.7), 0, .9), (gong(294, 1.6), 0, 1), (fire(1.1, 1.6, 2800), .02, .9), (chime([13, 15, 18], .03, 1.1, steel), 0, .5)),
        lambda: mix((brass([5, 8, 10, 15], 2.8, .5), 0, 1.1), (gong(147, 2.8), 0, .8), (fire(2.8, 1, 2600), 0, 1), (shine(2.0, (15, 18, 20, 23, 25), .1), .5, .8), (drum(120, 44, 1.0), 0, .9))),
    'lunar': (lambda k: mix((slash(.24, 5200 * k, .2, 30), 0, .3), (bell(note(18) * k, .6), .02, 1.3), (back(bell(note(20) * k, .16)), 0, .9)),
        lambda: mix((back(bell(note(13), .3)), 0, .7), (bell(note(8), 1.6), .28, 1), (bell(note(8) * 1.5, 1.4), .3, .6), (punch(.6, .9), .28, .9), (whoosh(1.0, 3000, 1200, 500, 1.1, .1), .28, .9)),
        lambda: mix((choir([8, 11, 15], 3.0, .7, OO), 0, 1.1), *[(bell(note(n), 1.5), i * .28, .6) for i, n in enumerate((20, 18, 16, 15, 13, 11, 10, 8))], *[(back(bell(note(13 + i), .5)), .2 + i * .5, .5) for i in range(5)], (void(2.8, 74, 55), 0, .12))),
    'celestial': (lambda k: mix((slash(.2, 5000 * k, .8, 100), 0, .6), (plate(720 * k, .55), .01, 1.3), (snap(1, 4000), .01, 1), (punch(.4), .01, .5)),
        lambda: mix((punch(.8), 0, 1), (plate(440, 1.3), 0, .9), (choir([10, 13, 15], 1.5, .03), 0, 1), (slash(.4, 6200, .5), 0, .9)),
        lambda: mix((growl(1.4, [(0, 60), (.2, 120), (.5, 95), (1, 48)], 24, .8), 0, .8), (choir([5, 8, 10, 13], 3.0, .4), 0, 1.2), (brass([0, 5], 2.6, .2), 0, .7), *[(slash(.25, 6000, .5), .6 + i * .25, .7) for i in range(8)], (gong(98, 2.8), 0, .7))),
    'asura': (lambda k: mix((swords(3, .045, 4300 * k), 0, 1), (punch(.35, .9), .09, .8)),
        lambda: mix((swords(6, .035, 4600), 0, .9), (punch(1, .85), .2, 1.1), (plate(300, 1.2), .2, .9), (growl(.7, [(0, 70), (1, 52)], 18, .7), .1, .5)),
        lambda: mix((swords(20, .1, 4600, .35), 0, 1), *[(punch(.5, U(.8, 1.2)), .1 + i * .2, .8) for i in range(12)], *[(drum(170, 60, .4), i * .2, .7) for i in range(13)], (growl(2.4, [(0, 60), (.4, 84), (1, 50)], 16, .5), 0, .5))),
    'kirin': (lambda k: mix((slash(.2, 3000 * k, .5, 200), 0, .3), (tone(curve(.32, [(0, 1900 * k), (1, 110)]), .32, 'sq') * decay(.32, .1), 0, 1.1), (zap(.2, 60, 400, 5000), .02, .5), (kick(200, 60, .2), .02, .6)),
        lambda: mix((suck(.18), 0, .9), (punch(.9), .18, 1), (tone(curve(1.0, [(0, 1900), (.3, 300), (1, 60)]), 1.0, 'saw') * decay(1.0, .25), .18, .6), (zap(.7, 50, 300, 6000) * decay(.7, .2), .2, .7), (bell(note(13), 1.2), .18, .6)),
        lambda: mix((void(3.0, 130, 34), 0, .5), *[(mix((kick(120, 48, .22), 0, 1), (crack(500, 2600, .06, .014), 0, .8)), t, 1.3) for i in range(6) for t in (i * .5, i * .5 + .11, i * .5 + .3)], *[(zap(.3, 60, 300, 6000) * decay(.3, .1), .3 + i * .45, .8) for i in range(6)], (choir([3, 8], 2.8, .5, EE), 0, .7))),
    'reaper': (lambda k: mix((slash(.36, 2300 * k, .8, 28), 0, 1.1), (steel(620 * k, .5), .02, .5), (choir([3], .35, .05, OO), 0, .5)),
        lambda: mix((slash(.6, 2500, 1, 28), 0, 1), (gong(82, 1.9), .04, 1.2), (void(1.4, 90, 38), .04, .8), (punch(.7, .7), .04, .9)),
        lambda: mix(*[(gong(73, 1.6), i * .9, 1) for i in range(3)], (choir([0, 1, 5], 3.0, .6, OO), 0, 1.3), *[(slash(.5, 2100 + i * 200, .9, 28), .4 + i * .5, .9) for i in range(5)], (sweep(3.0, [(0, 500), (.5, 900), (1, 400)], .6) * env(3.0, .5, 1), 0, .7))),
    'fan': (lambda k: mix((whoosh(.16, 1500, 5600 * k, 2400, .8, .3), 0, 1), (whoosh(.16, 1200, 4300 * k, 1800, .8, .3), .06, .8), (crack(900, 5000, .04, .008), .02, .6)),
        lambda: mix((whoosh(1.3, 800, 3400, 600, 1.1, .2), 0, 1.4), (chime([20, 21, 23, 25, 23], .06, .6), .05, .45), (punch(.45, 1.4), .02, .8), (whoosh(.4, 1500, 6400, 2000, .8, .3), .1, .9)),
        lambda: mix(*[(whoosh(.34, 900, 3000 + 300 * (i % 5), 1000, .9, .4), i * .16, .8) for i in range(16)], *[(flute(note(n), .3), i * .2, .7) for i, n in enumerate((13, 15, 16, 18, 20, 18, 16, 20, 21, 23, 21, 20))], *[(drum(260, 130, .2), i * .2, .5) for i in range(13)])),
    'prism': (lambda k: mix((plate(3100 * k, .4), 0, .7), (bell(note(23) * k, .4), .025, .7), (snap(1, 5000), 0, .8), (kick(900, 300, .06, .01), 0, .8)),
        lambda: mix((ice(.9, 18, 3000), 0, .9), (chime([15, 18, 20, 23, 25], .03, 1.4), 0, 1), (punch(.6, 1.4), 0, .9), (choir([15, 18], 1.3, .05, EE), 0, .6)),
        lambda: mix(*[(bell(note(n), 1.1), i * .11, .6) for i, n in enumerate((15, 18, 20, 23, 21, 25, 23, 20, 18, 21, 23, 26, 25, 23, 20, 18, 23, 28))], (tone(curve(2.8, [(0, 700), (.5, 1400), (1, 700)]), 2.8, 'tri') * env(2.8, .2, 1), 0, .35), (choir([10, 13, 18], 2.8, .4, EE), 0, .9))),
    'crimson': (lambda k: mix((slash(.13, 7400 * k, .1, 220), 0, 1), (steel(2900 * k, .35), .01, .7), (wet(.12), .03, .5)),
        lambda: mix((slash(.2, 7800, .3, 220), 0, .9), (steel(1480, 1.0), 0, .6), (wet(.5), .03, 1.2), (punch(.65, .9), .03, .9), (chime([3, 6, 10], .0, 1.3, pluck), .03, .7)),
        lambda: mix((swords(16, .12, 7000, .15), 0, .8), *[(mix((pluck(note(n), .8, .9), 0, 1), (pluck(note(n + 5), .8, .9), 0, .6)), i * .2, .9) for i, n in enumerate((5, 8, 6, 10, 8, 11, 10, 13, 11, 15, 13, 16, 15))], (choir([5, 8, 11], 2.8, .6, EE), 0, .8), *[(wet(.35), .5 + i * .7, .8) for i in range(3)])),
    'wyrm': (lambda k: mix((punch(.4, .7 * k), 0, .6), (ice(.45, 12, 1100 * k), .01, 1.7), (stone(.3, 2), .01, .7)),
        lambda: mix((growl(1.1, [(0, 60), (.2, 105), (1, 44)], 21, .9), 0, .8), (punch(1, .7), .04, 1), (ice(1.4, 28, 1300), .04, 1.1), (kick(90, 32, 1.1, .06), .04, 1)),
        lambda: mix((growl(2.6, [(0, 44), (.15, 92), (.5, 78), (1, 36)], 19, 1), 0, 1.1), (whoosh(3.0, 400, 1500, 300, 1.3, .5), 0, 1.1), *[(ice(.9, 16, 1300), .3 + i * .55, .9) for i in range(5)], (rumble(3.0, 110, 1), 0, 1))),
    'chrono': (lambda k: mix((ticks([0, .055], 2100 * k), 0, 1), (slash(.2, 4000 * k, .3, 45), .02, .7), (kick(260, 90, .15), .055, .8)),
        lambda: mix((ticks([0, .07, .14, .21]), 0, .9), (back(gong(196, .3)), 0, .7), (gong(131, 1.8), .29, 1.2), (punch(.8), .29, 1), (bell(note(10), 1.5), .29, .7)),
        lambda: mix((ticks(np.cumsum([0] + [.2 * .93 ** i for i in range(34)])), 0, .8), *[(gong(98, 1.3), i * 1.0, .9) for i in range(3)], *[(back(bell(note(15 + i), .45)), .3 + i * .42, .6) for i in range(6)], (choir([5, 10], 2.8, .5, OO), 0, .8))),
    'eclipse': (lambda k: mix((slash(.34, 2600 * k, 1, 45), 0, 1), (void(.45, 170, 44), .01, 1), (punch(.6, .8 * k), .02, .9), (steel(440 * k, .5), 0, .4)),
        lambda: mix((suck(.16, 5000), 0, 1), (boom(1.9, 27, .8), .16, 1.1), (gong(55, 1.9), .16, 1.1), (void(1.6, 120, 30), .16, .9), (fire(1.3, 1.6, 1500), .18, .8), (choir([0, 1, 5, 8], 1.6, .03, OO), .16, .9)),
        lambda: mix((void(3.6, 90, 28), 0, 1.2), (choir([0, 3, 5, 8, 10], 3.6, .8), 0, 1.6), (brass([-5, 0, 5], 3.4, .5), 0, 1.1), *[(drum(110, 38, 1.0), i * .6, 1.1) for i in range(6)], (gong(55, 3.4), 0, 1), (fire(3.4, .8, 1500), .1, .9), (rise(1.4, 200, 6000), 2.1, .8))),
}
for g, (st, fin, ulti) in G.items():
    clip('st_' + g, lambda st=st: st(1.0), .35, .12, .88); clip('st_%s_2' % g, lambda st=st: st(.89), .35, .12, .88)
    clip('fin_' + g, fin, 1.1, .25, 1.05, True); clip('ulti_' + g, ulti, 1.6, .3, .95, True)

# techniques: the gesture answers by element, then every one has its own voice
cloth = lambda: mix((whoosh(.09, 900, 3400, 900, 1.6, .3), 0, .8), (snap(.4), .04, .7))
clip('cast_gesture', lambda: cloth(), .2, .06, .45)
clip('cast_wind', lambda: mix((cloth(), 0, .7), (whoosh(.45, 500, 2800, 900, 1.0, .5), .04, 1)), .4, .15, .7)
clip('cast_fire', lambda: mix((cloth(), 0, .7), (whoomp(.4, 60), .05, .7), (fire(.45, 1.5, 2400), .05, 1)), .4, .15, .75)
clip('cast_lightning', lambda: mix((cloth(), 0, .7), (chirps(.35), .04, .7), (zap(.3, 85) * env(.3, .01, 1.4), .05, .7)), .4, .15, .75)
clip('cast_water', lambda: mix((cloth(), 0, .7), (splash(.5), .04, 1)), .4, .15, .75)
clip('cast_earth', lambda: mix((cloth(), 0, .7), (stone(.45, 1.7), .05, 1), (kick(130, 55, .3), .05, .9)), .4, .15, .8)
clip('cast_eye', lambda: mix((back(gong(190, .3)), 0, .7), (plate(1700, .7), .28, .7), (void(.6, 120, 60), .26, .6)), .9, .3, .75)
clip('cast_body', lambda: mix((cloth(), 0, .8), (drum(170, 74, .35), .1, 1)), .4, .15, .8)
def spin(d, a, b, r=14): t = T(d); return sweep(d, [(0, a), (1, b)], .7) * (.35 + .65 * np.abs(np.sin(np.pi * np.cumsum(np.linspace(r, r * 2, len(t))) / SR))) * 1.8
K = dict(room=.9, wetness=.22, loud=.98, big=True)
clip('gust_barrage', lambda: mix(*[(slash(.2, U(3600, 5600), .6, 70), i * .085, .9) for i in range(6)], (whoosh(.9, 500, 1600, 400, 1.2, .5), 0, .8)), **K)
clip('spiral_core', lambda: mix((spin(.8, 700, 3000), 0, 1.1), (tone(curve(.8, [(0, 180), (1, 520)]), .8, 'tri') * np.linspace(.2, 1, N(.8)), 0, .35), (punch(.6, 1.2), .8, 1), (whoosh(.5, 3200, 1500, 400, 1.5, .08), .8, 1)), **K)
clip('grand_spiral', lambda: mix((spin(1.1, 380, 2100, 10), 0, 1.3), (rumble(1.1, 140, .5), 0, .6), (whoosh(.9, 2600, 1200, 260, 1.8, .08), 1.0, 1.2), (punch(.9, .9), 1.0, 1)), **K)
clip('gale_star', lambda: mix((spin(1.1, 2600, 4600, 22), 0, .9), (plate(2300, 1.0), 0, .3), (slash(.3, 6000, .5), .02, .9)), **K)
clip('ember_volley', lambda: mix(*[(mix((whoomp(.22, 80), 0, .9), (fire(.35, 1.9, 3000, .5), 0, 1)), i * .1, .8) for i in range(6)]), **K)
clip('blaze_orb', lambda: mix((whoomp(.8, 40), 0, 1.2), (fire(1.3, 1, 1500), 0, 1.3), (tone(curve(1.0, [(0, 240), (1, 90)]), 1.0, 'saw') * env(1.0, .02, 1.6), 0, .25)), **K)
clip('flame_dragon', lambda: mix((growl(1.3, [(0, 70), (.25, 150), (.6, 120), (1, 60)], 25, .9), 0, 1), (fire(1.7, 1.1, 2100), .05, 1.2)), **K)
clip('inferno_tide', lambda: mix((fire(2.3, .9, 1300), 0, 1.5), (rumble(2.3, 110, 1), 0, 1.1), (whoosh(1.7, 200, 900, 260, 1.9, .5), 0, .9), (whoomp(.9, 36), 0, 1)), **K)
clip('thunder_palm', lambda: mix((chirps(.45, 44), 0, 1), (zap(.45, 100, 1400) * env(.45, .01, .8), 0, .6), (punch(.8, 1.2), .45, 1.1), (zap(.4, 80) * decay(.4, .1), .45, 1)), **K)
clip('arc_chain', lambda: mix(*[(mix((snap(1.2), 0, 1), (zap(.16, 110, 800) * decay(.16, .05), 0, 1), (punch(.3, 1.5), 0, .7)), i * .11, 1 - i * .1) for i in range(6)]), **K)
clip('storm_mantle', lambda: mix((tone(curve(1.0, [(0, 55), (.4, 150), (1, 110)]), 1.0, 'saw') * env(1.0, .06, 1.2), 0, .6), (zap(1.0, 55, 500) * env(1.0, .04, 1.1), 0, .8), (punch(.7), 0, .9)), **K)
clip('heaven_bolt', lambda: mix((suck(.25, 6000), 0, .7), (thunder(2.2), .24, 1.2)), **K)
clip('bubble_prison', lambda: mix((water(1.2, 1.1, 800, 40), 0, 1), (tone(curve(.6, [(0, 150), (1, 620)]), .6) * env(.6, .05, 1.2), .05, .7), (ring(note(13), .8, ((1, 1), (2.4, .3))), .5, .6)), **K)
clip('tidal_serpent', lambda: mix((growl(1.1, [(0, 60), (.4, 130), (1, 66)], 13, .3, OO), 0, .9), (water(1.8, .9, 1500, 24), 0, 1.4), (splash(1.0), .9, 1.1)), **K)
clip('tsunami_wave', lambda: mix((sweep(2.4, [(0, 220), (.5, 1300), (1, 320)], 2.2) * env(2.4, .7, 1.2), 0, 2.0), (rumble(2.4, 100, .9), 0, 1.4), (splash(1.4), .9, 1.3)), **K)
clip('rising_spires', lambda: mix(*[(mix((stone(.35, 2), 0, 1), (kick(170, 60, .3), 0, 1.1), (ring(U(260, 520), .12, ((1, 1), (1.7, .6)), .2), 0, .7)), i * .1, .7 + i * .08) for i in range(6)]), **K)
clip('stone_bulwark', lambda: mix((stone(.6, .6, 40), 0, 1), (punch(1, .6), .5, 1.2), (plate(150, .8), .5, .5), (stone(.7, 2), .52, .7)), **K)
clip('boulder_crash', lambda: mix((rumble(1.3, 90, .8), 0, 1.3), *[(punch(.6, U(.55, .8)), i * .2, .7) for i in range(6)], (stone(1.3, .8), 0, 1)), **K)
clip('eclipse_flame', lambda: mix((slow(fire(1.1, 1.2, 1800), .6), 0, 1.4), (void(1.7, 80, 42), 0, .8), (choir([0, 1], 1.5, .1, OO), 0, .6)), **K)
clip('moon_illusion', lambda: mix(*[(bell(note(n), 1.6), i * .16, .7) for i, n in enumerate((18, 16, 13, 11))], (back(choir([8, 11], 1.0, .1, OO)), 0, .9), (kick(80, 40, .3), .5, 1), (kick(80, 40, .3), .72, .7), (kick(80, 40, .3), 1.3, 1), (kick(80, 40, .3), 1.52, .7)), 1.6, .35, .95, True)
clip('void_rift', lambda: mix((tone(curve(1.6, [(0, 700), (1, 46)]), 1.6, 'saw') * env(1.6, .02, 1) * (.5 + .5 * np.sin(PI2 * np.cumsum(np.linspace(5, 22, N(1.6))) / SR)), 0, .7), (suck(1.3, 2600), 0, 1), (void(1.2, 70, 30), .5, 1)), **K)
clip('heaven_repulsion', lambda: mix((suck(.18), 0, .8), (punch(1), .17, 1.1), (whoosh(1.4, 3600, 1500, 180, 2.2, .04), .17, 1.5), (gong(110, 1.7), .17, .9)), **K)
clip('gravity_star', lambda: mix((tone(curve(2.2, [(0, 40), (1, 62)]), 2.2, 'saw') * np.linspace(.4, 1, N(2.2)) * (.5 + .5 * np.sin(PI2 * 5 * T(2.2))), 0, .8), (rise(2.2, 200, 2000, 1.8, 1), 0, 1), (stone(2.0, .6, 16), .2, .8)), **K)
clip('black_orbs', lambda: mix(*[(mix((kick(300 - i * 22, 90 - i * 6, .3), 0, 1), (bell(note(5) / (1 + i * .1), .4), 0, .4)), i * .1, .9) for i in range(6)], (void(1.1, 80, 50), 0, .8)), **K)
clip('mirror_clones', lambda: mix(*[(mix((whoosh(.34, 900, 1800, 320, 2.2, .1), 0, 1), (kick(280, 120, .12), 0, .8)), i * .09, .9) for i in range(4)]), .5, .15, .85)
clip('hundred_palm', lambda: mix(*[(punch(.22 + i * .012, U(.9, 1.4)), i * .07, .6 + i * .02) for i in range(18)], (punch(.9), 1.3, 1.2)), .6, .14, 1)
clip('crimson_overdrive', lambda: mix((kick(75, 40, .3), 0, 1.2), (kick(75, 40, .3), .2, 1), (growl(.9, [(0, 60), (.6, 130), (1, 110)], 30, .5) * env(.9, .2, 1), 0, .7), (boom(1.3, 38, 1.2), .62, 1.1), (wet(.5), .62, .6)), **K)
clip('zen_mode', lambda: mix((gong(196, 2.6), 0, 1), (bell(note(10), 2.2), .1, .6), (choir([5, 8, 10], 2.6, .5), 0, 1), (flute(note(13), 1.2), .5, .5)), 1.8, .4, .85, True)
# the ultimate's great blow and what the beasts and bosses say
clip('ult_boom', lambda: mix((suck(.1, 5200), 0, .9), (boom(2.6, 30, 1.2), .1, 1.5), (glint(note(15), 1.4, 2.6), .1, .5), (glint(note(20), 1.4, 2.6), .1, .4), (stone(1.4, 1.8), .13, .28), (sparkle(1.9, 26), .16, 1.0)), 2.0, .33, 1.13, True)
R_ = dict(room=1.5, wetness=.3, loud=1.02, big=True)
clip('ult_beast', lambda: mix((growl(1.9, [(0, 62), (.14, 128), (.5, 104), (1, 44)], 27, .9), 0, 1.2), (boom(1.4, 34, .6), 0, .8)), **R_)
clip('roar_biped', lambda: mix((growl(2.0, [(0, 44), (.18, 86), (.55, 72), (1, 34)], 16, .8), 0, 1.2), (rumble(2.0, 110, 1.2), 0, .9)), **R_)
clip('roar_wing', lambda: mix((growl(1.6, [(0, 260), (.15, 680), (.5, 520), (1, 190)], 44, 1.1, ((900, 1), (2100, .9), (3400, .5))), 0, .8), (growl(1.6, [(0, 70), (.2, 130), (1, 56)], 24, .8), 0, .7), (whoosh(.7, 200, 900, 260, 1.6, .3), .1, .9)), **R_)
clip('roar_fox', lambda: mix((growl(1.8, [(0, 150), (.2, 330), (.65, 300), (1, 120)], 9, .25, ((520, 1), (1250, .7), (2700, .3))), 0, 1), (choir([3, 4], 1.8, .3, EE), .1, .6), (bell(note(18), 1.4), .1, .3)), **R_)
clip('roar_worm', lambda: mix((growl(2.0, [(0, 34), (.3, 58), (1, 26)], 11, 1.2, ((240, 1), (520, .9), (1100, .4))), 0, 1.2), (sweep(1.8, [(0, 3000), (.4, 5200), (1, 1800)], .9) * env(1.8, .1, 1.4), 0, .7), (stone(1.8, 1.1), .1, .7)), **R_)
clip('roar_hydra', lambda: mix(*[(growl(1.6, [(0, a), (.2, a * 1.8), (1, a * .8)], r, .9), t, .7) for a, r, t in ((58, 20, 0), (84, 29, .12), (120, 35, .24))], (sweep(1.7, [(0, 4200), (1, 2400)], 1.0) * env(1.7, .1, 1.3), .1, .8)), **R_)
# the Spirit Gate
W = dict(room=2.0, wetness=.35, loud=.9, big=True)
clip('gate_rise', lambda: mix((rise(1.9, 150, 5200, 1.7, 1.6), 0, 1), (choir([5, 8, 10], 1.9, .9), 0, .9), *[(pluck(note(n), .8, .8), i * .15, .5) for i, n in enumerate((5, 8, 10, 13, 15, 18, 20, 23, 25))]), **W)
clip('gate_legend', lambda: mix((boom(2.6, 30), 0, 1.2), (choir([5, 8, 10, 13, 15], 3.2, .05), 0, 1.4), (brass([0, 5, 10], 2.6, .02), 0, .9), (shine(2.6, (15, 18, 20, 23, 25, 28), .07), .05, 1)), 2.2, .35, 1.1, True)
clip('wish_dark', lambda: mix((void(2.2, 60, 34), 0, 1), (sweep(2.2, [(0, 900), (1, 260)], .8) * env(2.2, .4, 1.2), 0, .9), (back(gong(110, 1.0)), 0, .6)), **W)
clip('wish_gather', lambda: mix((rise(1.6, 500, 6000, 1.4, 1.3), 0, .8), *[(bell(note(U(13, 25).__int__()), .6), i * 1.4 / 20 * (1.3 - i * .015), .3 + i * .02) for i in range(20)], (tone(curve(1.6, [(0, 73), (1, 147)]), 1.6, 'saw') * np.linspace(0, 1, N(1.6)) ** 1.5, 0, .3)), **W)
clip('wish_star', lambda: mix((tone(curve(2.0, [(0, 2400), (.6, 900), (1, 300)]), 2.0, 'tri') * env(2.0, .08, 1.1), 0, .25), (whoosh(2.2, 700, 2600, 240, 1.4, .55), 0, 1.3), (shine(1.8, (20, 23, 21, 18, 16, 15), .12), 0, .7), (rumble(2.2, 100, .8), 0, .6)), **W)
clip('wish_violet', lambda: mix((punch(.6, 1.1), 0, .9), (chime([10, 13, 16, 20], .03, 1.6), 0, 1), (choir([10, 13], 1.4, .03, EE), 0, .6), (kick(120, 50, .7), 0, .8)), **W)
clip('wish_gold', lambda: mix((boom(1.9, 34, 1.1), 0, 1), (brass([5, 8, 10, 15], 2.0, .02), 0, 1), (choir([10, 13, 15], 2.4, .05), 0, 1), (chime([15, 18, 20, 23, 25], .05, 1.6, steel), .02, .7)), 2.2, .35, 1.08, True)
clip('wish_crown', lambda: mix((suck(.4, 6000), 0, 1), (boom(3.0, 26, 1.3), .4, 1.3), (gong(55, 3.0), .4, 1), (brass([0, 5, 8, 10, 15], 2.8, .02), .4, 1.2), (choir([5, 8, 10, 13, 15, 18], 3.2, .05), .4, 1.6), (shine(2.8, (15, 18, 20, 23, 25, 28), .06), .45, 1), (drum(110, 38, 1.2), 1.0, .9), (drum(110, 38, 1.2), 1.5, .9)), 2.6, .38, 1.15, True)

# levels and the pack -----------------------------------------------------------------------------------------
def phone(x):
    """what a phone cannot play (under 150 Hz) is answered by its own second and third overtone, pure ones, so the weight is felt there too"""
    lo = signal.sosfiltfilt(signal.butter(3, 150, 'lp', fs=SR, output='sos'), np.pad(x, (0, 2000))); e = np.abs(signal.hilbert(lo)); k = N(.008); e = np.convolve(e, np.hanning(k) / np.hanning(k).sum(), 'same') + 1e-6
    u = np.clip(lo / e, -1, 1); g = np.minimum(1, e / (.05 * e.max() + 1e-9)); h = e * g * (.5 * (2 * u * u - 1) + .36 * (4 * u ** 3 - 3 * u)); h = filt(h, 95, 620)[:len(x)]
    return x + h * .75
def balance(x, much):
    """leans the colour of a clip towards that of a finished mix: warm below, soft where ears hurt (2.5-5 kHz), open at the top"""
    n = 1 << int(np.ceil(np.log2(len(x) + 4096))); P = np.abs(np.fft.rfft(x, n)) ** 2; f = np.fft.rfftfreq(n, 1 / SR); c = 40 * 2 ** (np.arange(0, 53) / 6); lv = np.array([P[(f >= q / 1.42) & (f < q * 1.42)].mean() * q for q in c])
    have = 10 * np.log10(lv + 1e-12); want = np.interp(np.log2(c), np.log2([40, 90, 200, 600, 1500, 2600, 4200, 6500, 10000, 16000]), [-3, 1, -1, -4, -4.5, -7.5, -9, -7, -9, -19]); there = have > have.max() - 38
    dev = want - have; dev -= np.average(dev, weights=10 ** (have / 20)); g = np.clip(dev * much, -8, 5) * np.where(there, 1, 0); g = ndimage.gaussian_filter1d(g, 2.5)
    G = np.interp(np.log2(np.maximum(f, 20)), np.log2(c), g) * np.log(10) / 20; cep = np.fft.irfft(G, n); cep[1:n // 2] *= 2; cep[n // 2 + 1:] = 0   # as a filter without pre-echo
    return np.fft.irfft(np.fft.rfft(x, n) * np.exp(np.fft.rfft(cep, n)), n)[:len(x)]
def hall(room):
    """a room: a breath of silence, a few early walls, then a tail whose top dies first"""
    L = N(room + .02); out = np.zeros(L); t = np.arange(L) / SR
    for lo, hi, g, k in ((220, 700, .8, 1), (700, 2200, .8, .85), (2200, 5500, .5, .6), (5500, 10500, .3, .4)): out += filt(rng.standard_normal(L), lo, hi) * np.exp(-t * 6.2 / (room * k)) * g
    out *= 1 - np.exp(-t / .012); pre = N(.014); out = np.concatenate([np.zeros(pre), out])[:L]
    for _ in range(6): i = N(U(.009, .045)); out[i] += U(.4, 1) * (1 if U(0, 1) > .5 else -1) * np.sqrt(np.sum(out ** 2)) * .16
    return out / np.sqrt(np.sum(out ** 2))
def limit(x, top=.93):
    """turns the level down just before a peak and up again after it: no edge is cut"""
    a = np.abs(x).max(1); k = N(.004); need = ndimage.maximum_filter1d(a, 2 * k + 1); g = np.minimum(1, top / np.maximum(need, 1e-9)); r = np.exp(-1 / (SR * .07)); inv = 1 - g; held = inv.copy()
    if inv.max() > 0:
        for i in range(1, len(held)):
            if held[i] < held[i - 1] * r: held[i] = held[i - 1] * r
    w = np.hanning(2 * k + 1); g = 1 - np.convolve(np.pad(held, k, mode='edge'), w / w.sum(), 'valid'); return np.clip(x * g[:, None], -.985, .985)
def finish(name):
    global rng
    f, room, wetness, loud, big = C[name]; two = []
    for ear in ('', '/r'):
        rng = np.random.default_rng(zlib.crc32((name + ear).encode())); two.append(np.asarray(f(), float))
    n = max(map(len, two)); l, r = (np.pad(q, (0, n - len(q))) for q in two); mid, side = (l + r) / 2, signal.sosfiltfilt(signal.butter(2, 260, 'hp', fs=SR, output='sos'), (l - r) / 2)
    mid = phone(filt(mid, 28)); small = loud < .5; m = np.abs(mid).max() + 1e-9; mid, side = mid / m, side / m
    if not small: mid, side = balance(mid, .55), balance(side, .35)
    k = 1 << 1; n2 = n + N(room * .85); out = np.zeros((n2, 2)); send = filt(mid, 240)
    for c, s in ((0, 1), (1, -1)): out[:n, c] = mid + side * .85 * s; w = signal.fftconvolve(send + side * s, hall(room))[:n2]; out[:len(w), c] += w * wetness * 1.1
    m = np.abs(out).max(1); last = np.nonzero(m > m.max() * .004)[0][-1]; out = out[:min(n2, last + 300)]; L = min(len(out) // 3, N(.16)); out[-L:] *= np.sin(np.linspace(1, 0, L) * np.pi / 2)[:, None] ** 2
    # the loudest 50 ms decide, heard as an ear hears it
    w = np.sqrt(np.convolve(filt(out.mean(1), 160) ** 2 + .3 * out.mean(1) ** 2, np.ones(N(.05)) / N(.05), 'full')).max(); out *= .33 * loud / w
    return limit(out).astype(np.float32)
def main(out, only=()):
    from concurrent.futures import ProcessPoolExecutor
    os.makedirs(out, exist_ok=True); names = [k for k in C if not only or k in only]
    with ProcessPoolExecutor(3) as pool: made = list(pool.map(finish, names, chunksize=4))
    gap = np.zeros((N(.16), 2), np.float32); parts, at, where = [gap], len(gap), {}
    for k, y in zip(names, made): where[k] = (at / SR, len(y) / SR, C[k][4]); parts += [y, gap]; at += len(y) + len(gap)
    x = np.concatenate(parts); w = os.path.join(out, 'pack.wav')
    with wave.open(w, 'wb') as f: f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes((np.clip(x, -1, 1) * 32767).astype('<i2').tobytes())
    np.save(os.path.join(out, 'where.npy'), where, allow_pickle=True)
    if only: return
    ogg = os.path.join(out, 'GuardianRisingAudio.ogg'); subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '6', ogg], check=True)
    lua = ['-- ReplicatedStorage.Shared.SoundPack (ModuleScript)', '-- Made by tools/audio.py: where each clip starts and how long it is (seconds) inside the one sound file (Updates.SoundFile).', '-- A third value: the clip answers with the echo of the place.', 'return { seconds = %.2f, clips = {' % (len(x) / SR)]
    lua += ['\t%s = { %.3f, %.3f%s },' % (k, a, d, ', true' if big else '') for k, (a, d, big) in where.items()] + ['} }', '']
    open(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../src/ReplicatedStorage/Shared/SoundPack.luau'), 'w').write('\n'.join(lua))
    print(len(where), 'clips', round(len(x) / SR, 1), 's', os.path.getsize(ogg) // 1024, 'KB')
if __name__ == '__main__': main(sys.argv[1], sys.argv[2:])
