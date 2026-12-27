"""The second sound file: everything Forgotten Salvation is heard with. The same free recordings and the same desk as audio_real.py, and his voice.
   audio_salv.py <out folder> [names]  ->  GuardianRisingAudio2.ogg + src/ReplicatedStorage/Shared/SoundPack2.luau
His time is a machine as big as a house: it is heard as weight that falls into place, never as a bell or a little tick."""
import sys, os, wave, subprocess
import numpy as np
from scipy import signal, ndimage
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import audio_real as R
from audio_real import *
for k in [k for k in dir(R) if not k.startswith('__')]: globals()[k] = getattr(R, k)
C.clear()

# tools of the desk that a big anime blow is made with, all of them turned on real recordings ------------------------------------------------
def bend(m, k, at, g=1, p0=1.4, p1=.6, d=1, curve=1, lo=None, hi=None, rise=0, fade=None, beat=None, torn=0, start=0, pan=0):
    """the recording played on a tape whose speed slides from p0 to p1. beat: (from, to, depth) times a second it throbs. torn: how hard it is driven"""
    x, top = rec(k); n = N(d); t = np.linspace(0, 1, n) ** curve; v = p0 * (p1 / p0) ** t; w = np.cumsum(v) + N(start)
    if w[-1] >= len(x) - 1: # longer than it is: there and back again, so that no seam is heard
        L = len(x) - 2; w = np.abs((w + L) % (2 * L) - L)
    i = np.arange(len(x)); y = np.stack([np.interp(w, i, x[:, c]) for c in (0, 1)], 1)
    if lo or hi: y = filt(y, lo, hi)
    if torn: q = np.abs(y).max() + 1e-9; y = np.tanh(y / q * torn) * q * .7
    if beat: f = beat[0] * (beat[1] / beat[0]) ** np.linspace(0, 1, n); y = y * (1 - beat[2] * (.5 + .5 * np.cos(2 * np.pi * np.cumsum(f) / SR)))[:, None]
    r = max(N(.004), N(rise)); y[:r] *= (np.linspace(0, 1, r) ** 1.6)[:, None]; r = N(fade if fade is not None else d * .45); y[-r:] *= (np.linspace(1, 0, r) ** 1.5)[:, None]
    if pan: y = y * [1 - max(0, pan), 1 + min(0, pan)]
    m.p.append((max(0, N(at)), y * g)); return m
def drop(m, at, g=1, d=1.6): # the floor goes away under everybody
    bend(m, 'low2', at, 1 * g, 1.7, .42, d, .5, torn=2.2); bend(m, 'low4', at, .8 * g, 1.3, .4, d * 1.2, .5, torn=2)
def shear(m, at, g=1, p=1, i=0): # the edge itself: a tear that falls in pitch as it goes through
    bend(m, ('cut1', 'cut5', 'cut3')[i % 3], at - .015, .8 * g, 1.9 * p, .55 * p, .34, .7, hi=10500, torn=2.4); bend(m, 'beam3', at - .01, .55 * g, 1.5 * p, .5 * p, .3, .6, hi=8500, torn=2.8); bend(m, 'zap2', at, .35 * g, 1.2 * p, .5 * p, .22, .7, hi=8000, torn=2)
def crack(m, at, g=1, i=0): # the first two hundredths of a second
    snap(m, at, 1.2 * g, i, .8); m.add('bang', at, .8 * g, 1.1, peak=True, d=.3).add('blast', at, .9 * g, .9, peak=True, d=.4).add('canon3', at, .8 * g, .9, peak=True, d=.4)
def mass(m, at, g=1, i=0): # behind the crack: the thing itself, slow, wide and torn
    bend(m, ('chunky', 'big1', 'sup')[i % 3], at, 1.1 * g, .95, .55, 2.6, .5, torn=2.4); bend(m, ('b4', 'mech', 'b5')[i % 3], at + .015, 1 * g, .8, .5, 2.2, .5, torn=2.6); m.add(('cine1', 'cine2', 'cine3')[i % 3], at, .8 * g, .8, peak=True).add('canon', at, .7 * g, .8, d=3)
def roll(m, at, g=1, d=3, i=0): # and it goes on, away over the hills
    bend(m, 'storm1', at, .9 * g, .7, .4, d, 1, hi=5500, rise=.05, beat=(11, 4, .45)); bend(m, 'kraken', at + .1, .8 * g, .75, .5, d, 1, hi=4500, rise=.3, beat=(7, 3, .35)); m.add('far', at + .2, .8 * g, .75, d=d).add('rumble', at, .9 * g, .85, d=d, rise=.1, fade=d * .7)
def suck(m, end, d=.6, g=1): # the air of the whole place goes in, and then nothing
    bend(m, 'gale2', end - d, 1 * g, .5, 1.7, d, 1.6, rise=d * .9, fade=.012); bend(m, 'jet', end - d, .7 * g, .5, 2, d, 1.8, rise=d * .9, fade=.012, hi=7000); m.add('cine2', end, .7 * g, 1.1, rev=True, peak=True, d=d)
def cog(m, at, g=1, p=1):
    """one second falls into place: wood, iron and a floor that feels it"""
    m.add('wood', at, .9 * g, 1.25 * p, peak=True, d=.12, hi=5000).add('crunch', at, .55 * g, 1.3 * p, peak=True, d=.12, hi=6000).add('canon3', at, .7 * g, 1.4 * p, peak=True, d=.25).add('slam4', at, .8 * g, 1.1 * p, peak=True, d=.35)
def drum(m, at, g=1, p=1): m.add('canon', at, .8 * g, 1.25 * p, peak=True, d=.7).add('slam1', at, .7 * g, .8 * p, peak=True, d=.6).add('low3', at, .5 * g, 1.3 * p, peak=True, d=.7)
def pane(m, at, g=1, p=1): # glass as thick as a wall
    m.add('gls1', at, .5 * g, .42 * p, hi=6000).add('gls2', at + .03, .5 * g, .36 * p, hi=5500).add('ice4', at + .02, .6 * g, .4 * p, hi=6000).add('ice5', at + .3, .45 * g, .42 * p, hi=5500).add('crunch2', at, 1 * g, .6 * p, peak=True)

# his works -------------------------------------------------------------------------------------------------------------------------------
@clip('sv_tick', level=-10.8, wet=.2, size='l', d=1.3)
def _(m): cog(m, .02, 1, .75); bend(m, 'low1', .02, .8, 1.5, .7, .9, .5, torn=1.8)
@clip('sv_stop', level=-8.6, wet=.26, size='l', big=True, d=3)
def _(m): # everything runs down to nothing, one stroke, and the world stands
    m.whole = True; bend(m, 'warp2', 0, .8, 1.6, .3, .56, 1, hi=6000, rise=.1, fade=.02, beat=(26, 5, .6)); suck(m, .56, .5, .7); crack(m, .62, .6, 1); cog(m, .62, 1.2, .5); drop(m, .62, .9, 1.7); m.add('dark1', .66, .4, .38, hi=3000)
@clip('sv_cuts', level=-10.8, wet=.12, d=.7)
def _(m): air(m, .06, .8, 1, 1); shear(m, .06, 1, 1.1, 0); snap(m, .065, .6, 1, 1); shear(m, .16, .9, 1.25, 1); snap(m, .165, .5, 2, 1.1); m.add('b1', .165, .4, 1.2, peak=True, d=.35)
@clip('sv_click', level=-9.8, wet=.18, size='m', d=.95)
def _(m): edge(m, .03, 1.1, 2, .6); m.add('crunch', .05, .9, .9, peak=True, d=.25).add('canon3', .05, 1, 1, peak=True, d=.4).add('slam4', .05, .9, .8, peak=True); bend(m, 'low1', .05, .7, 1.6, .7, .6, .5, torn=2)
@clip('sv_glass', level=-7.8, wet=.26, size='l', big=True, d=3.6)
def _(m): crack(m, .03, 1, 0); pane(m, .035, 1.2); mass(m, .04, .85, 1); drop(m, .04, .7, 1.4); m.add('gale', .1, .6, .7, peak=True); pane(m, .55, .4, .85)
@clip('sv_crack', level=-10, wet=.2, size='m', d=1.6)
def _(m): m.add('crunch2', .02, 1, .7, peak=True).add('ice4', .03, .5, .5, hi=6500).add('rock1', .05, .7, .6, peak=True).add('canon2', .03, .7, .85, peak=True); bend(m, 'storm1', .02, .7, 1.4, .6, .9, .6, hi=7000, torn=2); bend(m, 'quake', .05, .6, 1.2, .7, 1.2)
@clip('sv_fall', level=-10, wet=.14, d=1.1)
def _(m): m.whole = True; bend(m, 'beam3', 0, .6, 2.4, 1.2, .18, 1, rise=.1, fade=.01, hi=9000); m.add('airx', .16, .8, 1.3, peak=True); shear(m, .18, .8, .9, 0); crack(m, .19, .55, 2); boom(m, .195, .7, 1, 1); el(m, 'earth', .2, .6, 0)
@clip('sv_nova', level=-6.2, wet=.28, size='l', big=True, d=6)
def _(m): # the light goes in; nothing; and then all of it
    m.whole = True; suck(m, .5, .5, 1); crack(m, .8, 1.2, 0); drop(m, .8, 1.2, 2.2); mass(m, .87, 1.2, 0); boom(m, .87, .9, 3, 2); bend(m, 'rocket', .85, .9, 1.1, .6, 2.6, .6, torn=2.2, rise=.03); bend(m, 'beam3', .84, .5, .9, .4, 1.8, .6, hi=6500, torn=2.4)
    mass(m, 1.42, .8, 1); roll(m, 1.3, 1, 4.2); rubble(m, 1.9, .7, 0, 3)
@clip('sv_leap', level=-10.6, wet=.14, d=1.2)
def _(m): el(m, 'earth', .03, .7, 0); crack(m, .03, .4, 3); bend(m, 'gale', .03, 1, .8, 1.7, .7, .7, fade=.4); m.add('mega1', .1, .9, 1, peak=True); bend(m, 'rocket', .02, .6, 1, 1.9, .8, .8, fade=.5)
@clip('sv_hang', level=-13.5, wet=.24, size='m', d=1)
def _(m): m.add('slomo', .4, .8, 1.2, peak=True).add('dark3', .4, .4, .9, rev=True, peak=True, d=.7)
@clip('sv_crash', level=-6.4, wet=.26, size='l', big=True, d=5)
def _(m): crack(m, .02, 1.2, 1); mass(m, .03, 1.2, 2); drop(m, .03, 1.1, 2); boom(m, .1, .8, 3, 3); el(m, 'earth', .06, 1.1, 2); m.add('ship', .05, .8, .7, peak=True); pane(m, .12, .45, .8); roll(m, .7, .9, 3.8); rubble(m, .8, 1, 1, 3.4)
@clip('sv_back', level=-11.5, wet=.2, size='m', d=1.6)
def _(m): m.whole = True; bend(m, 'warp', 0, .8, .5, 2, 1, 1.4, rise=.6, fade=.02, beat=(5, 24, .6)); suck(m, 1, .8, .8); cog(m, 1.05, 1, .9); bend(m, 'low1', 1.04, .7, 1.5, .8, .5, .5, torn=2)
@clip('sv_rise', level=-11, wet=.24, size='l', big=True, d=3)
def _(m): drop(m, .04, .5, 1.2); m.add('gale2', .35, .9, .7, peak=True); bend(m, 'jet2', .05, .6, .6, 1.2, 2.4, 1, rise=.6, fade=1, beat=(4, 9, .4)); m.add('rumble', .05, .8, 1, d=2.6, rise=.5, fade=.9); bend(m, 'roar1', .1, .35, .35, .5, 2.4, 1, hi=2600, rise=.6)
@clip('sv_slash', level=-7.4, wet=.24, size='l', big=True, d=3.2)
def _(m): # it is already over when it is heard
    m.whole = True; bend(m, 'gale', 0, .7, .8, 2.2, .1, 1, rise=.08, fade=.01); shear(m, .1, 1.7, .8, 0); shear(m, .115, 1.2, .55, 1); bend(m, 'mega2', .1, 1, 1.1, .45, .9, .6, torn=2.4); bend(m, 'missile', .1, .8, 1.3, .5, 1.2, .6, torn=2); snap(m, .105, 1.1, 1, .65)
    crack(m, .3, .7, 2); mass(m, .3, .8, 2); drop(m, .3, .8, 1.5); roll(m, .8, .45, 2.2)
@clip('sv_shot', level=-8.6, wet=.2, size='m', big=True, d=2.1)
def _(m): crack(m, .03, .7, 0); bend(m, 'missile', .03, 1, 1.5, .55, 1.2, .6, torn=2.2); bend(m, 'doom', .02, .6, 1.4, .8, 1.3, .7, torn=1.8); air(m, .05, .9, 2, 1); bend(m, 'low1', .03, .9, 1.7, .6, 1, .5, torn=2)
@clip('sv_open', level=-7.2, wet=.28, size='l', big=True, d=5)
def _(m): # the sky is torn along its seam
    m.whole = True; suck(m, .38, .38, .8); crack(m, .42, 1, 3); bend(m, 'storm1', .42, 1.3, 1.1, .45, 2.2, .6, torn=2.4); shear(m, .43, 1.1, .6, 2); bend(m, 'mech', .44, .9, .7, .35, 2.4, .7, torn=2.4, beat=(16, 5, .45)); mass(m, .5, .8, 0); drop(m, .44, 1, 2)
    m.add('wind', .4, .8, .8, d=3.6, rise=.2); bend(m, 'roar1', .7, .5, .42, .25, 3, 1, hi=2400, rise=.4, beat=(9, 4, .4)); roll(m, 1.2, .7, 3.4); pane(m, .5, .5, .7)
@clip('sv_meteor', level=-9.2, wet=.18, size='m', d=1.8)
def _(m): m.add('airz', .05, .7, 1, peak=True); crack(m, .08, .7, 1); boom(m, .08, 1, 2, 1); el(m, 'fire', .08, .7, 1); el(m, 'earth', .1, .7, 1, 2); drop(m, .08, .5, .9)
@clip('sv_gather', level=-10.2, wet=.18, size='m', big=True, d=1.45)
def _(m): # faster and faster, higher and higher
    m.whole = True; bend(m, 'jet', 0, .9, .5, 1.7, 1.3, 1.3, rise=.9, fade=.02, torn=2, beat=(6, 34, .7)); bend(m, 'beam', 0, .4, .4, 1.3, 1.3, 1.3, hi=6000, rise=1, fade=.02, beat=(6, 34, .6)); bend(m, 'drain', 0, .5, .5, 1.5, 1.3, 1.3, hi=6000, rise=.8, fade=.02); bend(m, 'crackle', .3, .3, .7, 1.4, 1, 1, hi=8000, rise=.7, fade=.02)
    m.add('rumble', .02, 1, 1.2, d=1.28, rise=.8, fade=.03); suck(m, 1.3, .7, .9); m.end = 1.36
@clip('sv_hole', level=-8.4, wet=.24, size='l', big=True, d=3.4)
def _(m): # it eats: everything runs towards it, lower and slower, and its heart beats
    crack(m, .02, .5, 3); drop(m, .02, 1.1, 1.6); bend(m, 'warp2', .03, 1, 1.4, .35, 3.2, .8, hi=6500, torn=1.8, beat=(15, 3.2, .7), fade=.5); bend(m, 'fuzz', .03, .9, .9, .4, 3.2, .8, torn=2.2, beat=(15, 3.2, .5), fade=.5); bend(m, 'drain', .1, .7, .8, .3, 3, 1, hi=4500, beat=(15, 3.2, .4))
    m.add('rumble', .05, 1.1, .8, d=3.2, rise=.3, fade=.6); bend(m, 'wind', .1, .9, .6, 1.5, 3, 1.5, rise=1.8, fade=.15); bend(m, 'roar1', .2, .4, .45, .3, 2.8, 1, hi=2500, beat=(8, 3.2, .4))
@clip('sv_snap', level=-9, wet=.3, size='l', d=1.3)
def _(m): m.add('snap3', .02, 1, 1.5, peak=True, d=.12).add('thw2', .02, .8, 1.4, peak=True, d=.12).add('crunch', .025, .7, 1.4, peak=True, d=.15).add('b8', .03, .5, 1.3, peak=True, d=.3); bend(m, 'low1', .03, .9, 1.8, .7, .8, .5, torn=2)
@clip('sv_worlds', level=-7.8, wet=.26, size='l', big=True, d=4.4)
def _(m): # a world comes down: its own weather, its own ground, and the heart of everybody under it
    m.whole = True; m.add('quake', .05, 1.1, .7, d=4.2, rise=.4).add('rumble', .05, 1.1, .75, d=4.3, rise=.8); bend(m, 'kraken', .1, .9, .6, .35, 4.2, 1, rise=.8, torn=1.8, beat=(3, 11, .5), fade=.2); bend(m, 'wind', .1, 1, .5, 1.3, 4.2, 1.6, rise=1.8, fade=.12)
    bend(m, 'roar1', .5, .5, .3, .5, 3.7, 1, hi=2400, rise=1, beat=(3, 11, .4), fade=.2); bend(m, 'mech', 1, .5, .3, .5, 3.2, 1, hi=3500, rise=1.2, torn=2, fade=.15); bend(m, 'jet', 1.6, .8, .5, 1.5, 2.6, 1.6, rise=2, fade=.05, torn=1.8)
    for n, t in enumerate((.35, 1.1, 1.75, 2.3, 2.75, 3.1, 3.38, 3.6, 3.78)): drum(m, t, .6 + .07 * n, 1 + .015 * n)
    rubble(m, 1.4, .6, 1, 2); rubble(m, 2.6, .8, 2, 1.6)
@clip('sv_over', level=-7, wet=.3, size='l', big=True, d=4.8)
def _(m): # twelve, all at once
    m.whole = True; suck(m, .34, .34, .8); crack(m, .42, 1, 1); cog(m, .42, 1.4, .45); drop(m, .42, 1.2, 2.4); mass(m, .45, .9, 1); bend(m, 'storm2', .43, .7, 1.1, .5, 1.6, .6, hi=7000, torn=2); m.add('gale2', .7, .9, .6, peak=True); roll(m, .9, .8, 3.6)
    cog(m, 1.25, 1, .5); cog(m, 2.07, .8, .5)
# his weapon and his hand: each shape has its own edge
def blade(name, f, n=2, level=-10.2, d=.8): many(name, f, n=n, level=level, wet=.12, d=d)
def _(m, i): air(m, .07, .9, 1, i); shear(m, .07, 1.1, 1, i); edge(m, .07, .7, i, .78); body(m, .09, .7, i); snap(m, .085, .6, i, .9); m.add(('b1', 'b7')[i % 2], .09, .6, 1.05, peak=True, d=.35)
blade('st_salv', _)
def _(m, i): air(m, .06, .8, 1, i + 1); shear(m, .06, .9, 1.2, i); shear(m, .135, 1, 1.05, i + 1); snap(m, .07, .5, i, 1.05); snap(m, .14, .6, i + 1, .95); m.add('b1', .14, .6, 1.1, peak=True, d=.35)
blade('st_salvpart', _)
def _(m, i): m.add('clash1', .05, .35, .62, peak=True, d=.25, hi=6500).add('crunch', .1, .7, .9, peak=True); shear(m, .1, 1.3, .75, i); shear(m, .115, 1, .7, i + 2); crack(m, .11, .55, i); m.add('canon3', .11, .9, .95, peak=True, d=.5).add('slam1', .11, .8, .85, peak=True); air(m, .08, .8, 2, i)
blade('st_salvshear', _, d=.95)
def _(m, i): bend(m, 'gale', 0, .9, .7, 2, .14, 1.2, rise=.1, fade=.02); m.add('mega1', .07, .8, 1.2, peak=True); shear(m, .08, .9, .9, i); bend(m, 'missile', .08, .8, 1.8, .8, .5, .6, torn=2.2); m.add('b3', .1, .8, 1.05, peak=True, d=.5); crack(m, .1, .5, i + 1); body(m, .1, .6, i + 1)
blade('st_salvlance', _, d=.95)
def _(m, i): m.add('crunch', .012, .8, 1.1 + .1 * i, peak=True, d=.12, hi=7000).add('wood', .012, .5, .9, peak=True, d=.1).add('ice4', .012, .3, .5, d=.18, hi=6000); bend(m, 'zap2', .01, .3, 1, .5, .16, .7, hi=6000, torn=2)
many('touch_time', _, n=2, level=-15, d=.24)
@clip('fin_salv', level=-7.4, wet=.24, size='l', big=True, d=2.9)
def _(m): air(m, .06, .9, 2, 3); shear(m, .06, 1.4, .8, 0); shear(m, .075, 1, .6, 1); crack(m, .08, .9, 2); mass(m, .1, .8, 0); drop(m, .085, .9, 1.4); cog(m, .08, .9, .6); rubble(m, .3, .5, 1, 1.6); roll(m, .55, .4, 1.8)

# where the blow is in those that take a breath first: the game starts them there, and lets the breath be heard before it when it knows the moment
LEAD = {'sv_stop': .61, 'sv_nova': .79, 'sv_open': .41, 'sv_over': .41, 'sv_back': 1.03, 'sv_fall': .17, 'sv_slash': .09}

# his voice -------------------------------------------------------------------------------------------------------------------------------
VOX = HERE + '/../assets/voice/'
def shelf(x, f, g, kind='hp', o=1): return x + (10 ** (g / 20) - 1) * signal.sosfilt(signal.butter(o, f, kind, fs=SR, output='sos'), x, axis=0)
def squeeze(x, th=.16, ratio=3.2):
    e = np.sqrt(np.maximum(0, ndimage.uniform_filter1d(x ** 2, N(.012)))) + 1e-6; g = np.where(e > th, (e / th) ** (1 / ratio - 1), 1); return x * ndimage.uniform_filter1d(g, N(.01))
def hall(x, sec, bright, seed, pre=.03):
    ir = room(sec, bright, seed); w = np.stack([signal.fftconvolve(x, ir[:, c]) for c in (0, 1)], 1); w *= np.sqrt((x ** 2).sum() / ((w ** 2).sum() + 1e-12)); return np.concatenate([np.zeros((N(pre), 2)), w])
VOICES = {}
def spoken(name, level=-9.5, lead=.35, under=0, big=.24, push=1.05, shout=False): VOICES[name] = (level, lead, under, big, push, shout)
# lead: the breath he draws (tools/voice_salv.py) and a twentieth of a second; then the first word
# (one man in one room: the same room, the same distance and nearly the same loudness for every line. worlds4 is the one the user liked)
for v, lead in (('black1', .47), ('black3', .35), ('black4', .21), ('worlds1', .35), ('worlds2', .35), ('worlds3', .19), ('worlds4', .35), ('over', .25), ('undo', .17), ('meet', .55)): spoken(v, -9.6 if v in ('black3', 'worlds3', 'undo') else -10.4, lead, big=.34)
def speak(name):
    level, lead, under, big, push, shout = VOICES[name]
    with wave.open(VOX + name + '.wav') as f: raw = np.frombuffer(f.readframes(f.getnframes()), '<i2').reshape(-1, 2) / 32768.; sr = f.getframerate()
    raw = signal.resample_poly(raw, SR, sr, axis=0); a, b = (filt(raw[:, c][:, None], 70)[:, 0] for c in (0, 1)); top = np.abs(a).max(); a = a / top * .6; b = b / top * .6
    # near and dry, and left alone as far as it goes: what is soft in it has to stay soft
    a = squeeze(a, .22, 1.7); a = np.tanh(a / np.abs(a).max() * push) / np.tanh(push) * .6; a = shelf(a, 2800, 3); a = shelf(a, 220, 1.5, 'lp'); a = a - .22 * signal.sosfilt(signal.butter(2, [6200, 9500], 'bp', fs=SR, output='sos'), a)
    n = len(a) + N(big * 9 + .6); y = np.zeros((n, 2)); y[:len(a)] += a[:, None]
    if under: # in a shout something larger shouts with him
        b = filt(b[:, None], None, 2600)[:, 0]; lag = N(.021); y[:len(b), 0] += b * under; y[lag:lag + len(b), 1] += b * under
    if shout: # torn open: an echo from the far end of the sky, twice
        for k, (t, g) in enumerate(((.19, .2), (.37, .11))): q = filt(a[:, None], 300, 3000)[:, 0] * g; y[N(t):N(t) + len(q), k % 2] += q; y[N(t):N(t) + len(q), 1 - k % 2] += q * .35
    src = filt(a[:, None], 170)[:, 0]; w = hall(src, 3.0, 4600, 11) * big; e = min(len(w), n); y[:e] += w[:e]
    for _ in range(4): y = y * 10 ** ((level - loud(y)) / 20); y = limit(np.tanh(y * .9) / .9)
    e = np.abs(y).max(1); last = np.where(e > .006)[0][-1]; y = y[:last + 1]; k = min(len(y) // 3, N(.3)); y[-k:] *= (np.cos(np.linspace(0, np.pi, k)) * .5 + .5)[:, None]; return y.astype(np.float32), lead
def made_(k): return speak(k[3:])[0] if k.startswith('vo_') else finish(k)
def main(out, only=()):
    from concurrent.futures import ProcessPoolExecutor
    os.makedirs(out, exist_ok=True); names = [k for k in list(C) + ['vo_' + v for v in VOICES] if not only or k in only]
    with ProcessPoolExecutor(3) as pool: made = list(pool.map(made_, names, chunksize=2))
    gap = np.zeros((N(.16), 2), np.float32); parts, at, where = [gap], len(gap), {}
    for k, y in zip(names, made): where[k] = (at / SR, len(y) / SR, k in C and C[k][4]); parts += [y, gap]; at += len(y) + len(gap)
    x = np.concatenate(parts); w = os.path.join(out, 'pack2.wav')
    with wave.open(w, 'wb') as f: f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes((np.clip(x, -1, 1) * 32767).astype('<i2').tobytes())
    if only: return
    ogg = HERE + '/../GuardianRisingAudio2.ogg'; subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '6', ogg], check=True)
    lua = ['-- ReplicatedStorage.Shared.SoundPack2 (ModuleScript)', '-- Made by tools/audio_salv.py: Forgotten Salvation, his works and his voice, in the second sound file (Updates.SoundFile2).', '-- lead: what begins with a breath; the word, or the blow, comes so many seconds later. Voice: VOICEVOX:青山龍星', 'return { seconds = %.2f, clips = {' % (len(x) / SR)]
    lua += ['\t%s = { %.3f, %.3f%s },' % (k, a, d, ', true' if big else '') for k, (a, d, big) in where.items()] + ['}, lead = { ' + ', '.join(['%s = %.2f' % q for q in LEAD.items()] + ['vo_%s = %.2f' % (v, q[1]) for v, q in VOICES.items()]) + ' } }', '']
    open(HERE + '/../src/ReplicatedStorage/Shared/SoundPack2.luau', 'w').write('\n'.join(lua)); print(len(where), 'clips', round(len(x) / SR, 1), 's', os.path.getsize(ogg) // 1024, 'KB')
if __name__ == '__main__': main(sys.argv[1], sys.argv[2:])
