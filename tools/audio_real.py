"""The fight sounds of the game, put together from REAL recordings (all CC0 / public domain, see tools/sfx_cc0/SOURCES.md) and packed into
ONE file, so one upload is enough.
   audio_real.py <out folder> [names]  ->  GuardianRisingAudio.ogg + src/ReplicatedStorage/Shared/SoundPack.luau
A blow is built like in film: air before it, the edge, the body, the weight, and what the element leaves behind. Nothing here is a bell,
a chime or a note; what is meant to shake the ground also carries low mids, because a phone cannot play the very low end."""
import os, sys, subprocess, wave, zlib
import numpy as np
from scipy import signal, ndimage
SR = 44100; HERE = os.path.dirname(os.path.abspath(__file__)); SRC = HERE + '/sfx_cc0/'
N = lambda s: int(round(s * SR))
# name -> file (in sfx_cc0), where it starts, how much of it
B = {}
def bank(names, *a):
    for l in names.strip().split('\n'):
        q = l.split(); B[q[0]] = (q[1], float(q[2]) if len(q) > 2 else 0, float(q[3]) if len(q) > 3 else None)
bank('''
cut1 9/20-sword*/sword.1.ogg
cut2 9/20-sword*/sword.10.ogg
cut3 9/20-sword*/sword.9.ogg
cut4 9/20-sword*/sword.7.ogg
cut5 9/20-sword*/sword.8.ogg
cut6 9/20-sword*/sword.5.ogg
clash1 9/20-sword*/sword_clash.1.ogg
clash2 9/20-sword*/sword_clash.10.ogg
clash3 9/20-sword*/sword_clash.4.ogg
clash4 9/20-sword*/sword_clash.9.ogg
sw1 12/swish-bamboo*/swosh-16.flac
sw2 12/swish-bamboo*/swosh-19.flac
sw3 12/swish-bamboo*/swosh-15.flac
sw4 12/swish-bamboo*/swosh-26.flac
sw5 12/swish-bamboo*/swosh-22.flac
sw6 12/swish-bamboo*/swosh-20.flac
sw7 12/swish-bamboo*/swosh-11.flac
swb1 12/swish-bamboo*/swosh-24.flac
swb2 12/swish-bamboo*/swosh-37.flac
swb3 12/swish-bamboo*/swosh-39.flac
swb4 12/swish-bamboo*/swosh-33.flac
air1 9/fire-staff*/LEGIT_FIR_Fire_Staff_6-Audio.wav
air2 9/fire-staff*/LEGIT_FIR_Fire_Staff_7-Audio.wav
air3 9/fire-staff*/LEGIT_FIR_Fire_Staff_11-Audio.wav
air4 9/fire-staff*/LEGIT_FIR_Fire_Staff_8-Audio.wav
airx 9/fire-staff*/LEGIT_FIR_Fire_Staff_20-Audio.wav
airy 9/fire-staff*/LEGIT_FIR_Fire_Staff_3-Audio.wav
airz 9/fire-staff*/LEGIT_FIR_Fire_Staff_18-Audio.wav
mega1 12/wind-hit*/qubodup-megaswosh1.wav
mega2 12/wind-hit*/qubodup-megaswosh2.wav
slomo 12/wind-hit*/qubodup-slomo1.wav
gale 3/air-whoosh/whoosh2_0.wav 0.55 1.25
gale2 3/air-whoosh/whoosh2_0.wav 1.45 1.35
wind 11/space-winds/space-wind_0.mp3 1.5 6
hiss1 k/kenney/whoosh-4.mp3
hiss2 k/kenney/whoosh-1.mp3
hit1 12/37-hits*/hit01.mp3.flac
hit2 12/37-hits*/hit05.mp3.flac
hit3 12/37-hits*/hit08.mp3.flac
hit4 12/37-hits*/hit19.mp3.flac
hit5 12/37-hits*/hit24.mp3.flac
hit6 12/37-hits*/hit31.mp3.flac
hit7 12/37-hits*/hit37.mp3.flac
hit8 12/37-hits*/hit03.mp3.flac
hit9 12/37-hits*/hit15.mp3.flac
hita 12/37-hits*/hit17.mp3.flac
slam1 k/kenney/ground_slam-1.mp3
slam3 k/kenney/ground_slam-3.mp3
slam4 k/kenney/ground_slam-4.mp3
punch k/kenney/impactPunch_heavy_001.mp3
thw 10/thwack*/thwack-07.wav
thw2 10/thwack*/thwack-10.wav
meat 11/impact/qubodupImpactMeat02.flac
bone1 8/deep-bone*/Deep_Break_1.wav
bone2 8/deep-bone*/Deep_Break_8.wav
wood 11/impact/qubodupImpactWood.flac
crunch 12/5-break*/impactcrunch04.mp3.flac
crunch2 12/5-break*/impactcrunch05.mp3.flac
b1 3/action-game*/BigShot2.wav
b2 3/action-game*/BigShot3.wav
b3 3/action-game*/BigShot1.wav
b4 10/sound-effects-pack-2/Explosion_6_-_Sound_effects_Pack_2.wav
b5 10/sound-effects-pack-2/Explosion_4_-_Sound_effects_Pack_2.wav
b6 10/sound-effects-pack-2/Explosion_7_-_Sound_effects_Pack_2.wav
b7 10/sound-effects-pack-2/Explosion_10_-_Sound_effects_Pack_2.wav
b8 k/kenney/explosionCrunch_003.mp3
b9 k/kenney/explosionCrunch_001.mp3
sup 10/superpowers*/explosion-1.ogg
naval 12/tiny-naval*/WaterSurfaceExplosion02.wav
naval2 12/tiny-naval*/WaterSurfaceExplosion01.wav
ship 12/war-on-water*/boatexplode.ogg
mech 8/mechanical-expl*/mechanical_explosion.wav
chunky 11/chunky*/Chunky_Explosion.mp3
big1 3/action-game*/Explosion2.wav
big2 3/action-game*/Explosion4.wav
big3 3/action-game*/Explosion3.wav
cine1 3/horror-hit*/Mid_15.wav
cine2 3/horror-hit*/Mid_16.wav
cine3 3/horror-hit*/Mid_2.wav
cine4 3/horror-hit*/Mid_3.wav
cine5 3/horror-hit*/Mid_8.wav
low1 3/horror-hit*/Very_Bassy_1.wav
low2 3/horror-hit*/Very_Bassy_4.wav
low3 3/horror-hit*/Bassy_4.wav
low4 8/electricity*/deathboom.wav
canon 9/cannon-hit/cannon_hit_0.ogg
canon2 9/cannon-hit-cannon/cannon_hit_cannon_0.ogg
canon3 9/cannon-hit-wall/cannon_hit_wall_0.ogg
fuzz 11/metal-clang-expl*/explosion-fuzzy1.wav 0 4
far 11/explosion-somewhere*/explosion_somewhere_far.mp3
kraken 9/cugzilia-sound*/krakenexplosion.wav 0 7
quake 11/earthquake*/shake.flac
rumble 10/sound-effects-pack/earthquake.wav 4 8
ball 11/fireball-1/105016__julien-matthey__jm-fx-fireball-01.wav
fire 9/synthesized-fire*/fire_sound_effect_0.mp3 0 3.4
flame 9/fire-staff*/LEGIT_FIR_Fire_Staff_21-Audio.wav 0 3.4
burn 11/fire-crackling/fire-1_0.ogg
zap1 8/electricity*/teleport_1.wav
zap2 8/electricity*/groundhit.wav
zap3 8/electricity*/death_1.wav
crackle 8/electricity*/crackleelectricityloop.wav
arc k/kenney/electric-1.mp3
arc2 12/spell-sounds/electricspell.ogg 11 2.9
storm1 k/kenney/thunder-1.mp3 0.45
storm2 12/spell-sounds/electricspell2.ogg 9.2 2.4
ice1 11/freeze-spell-0/freeze.wav
ice2 12/ice-spells/coldsnap.wav
ice3 12/ice-spells/ice.wav
ice4 11/ice-breaking*/LedasLuzta33.ogg
ice5 11/ice-breaking*/LedasLuzta5.ogg
gls1 10/75-cc0*/bfh1_glass_breaking_03.ogg
gls2 10/75-cc0*/bfh1_glass_breaking_04.ogg
wat1 12/tiny-naval*/Splash.wav
wat2 10/40-cc0-water*/splash_11.ogg
wat3 10/40-cc0-water*/splash_07.ogg
wat4 10/40-cc0-water*/splash_05.ogg
wat5 10/40-cc0-water*/splash_04.ogg
flow 10/40-cc0-water*/loop_water_02.ogg 1 4
bub 10/40-cc0-water*/loop_bubbles_02.ogg 1 3
rock1 10/75-cc0*/bfh1_rock_breaking_01.ogg
rock2 10/75-cc0*/bfh1_rock_falling_01.ogg
rock3 10/75-cc0*/bfh1_rock_falling_03.ogg
rock4 10/75-cc0*/bfh1_rock_falling_02.ogg
earth 11/earth-element*/Earth_Element_Magic_Spell_0.flac
sand 12/sand-spell/sand-spell.flac
dark1 12/3-dark*/fout-01.flac
dark2 12/3-dark*/fout-02.flac
dark3 12/3-dark*/fout-03.flac
warp 12/4-space*/1.mp3 0.2 3
warp2 12/4-space*/4.mp3 0.2 3
tele 12/spell-sounds/teleport.ogg 2.3 2
drain 11/energy-drain/qubodup-PowerDrain.flac
beam 8/laser-beam/laserbeam.wav
beam2 8/electricity*/turbo.wav 0 5
beam3 3/action-game*/LaserBeam3.wav 0 5
jet k/kenney/thrusterFire_000.mp3
jet2 k/kenney/thrusterFire_004.mp3
rocket 12/rocket-launch/launch.wav 1.2 4.6
missile 10/missile*/missile.wav
load 8/electricity*/chargestart.wav 0 3
doom 9/doomsday*/doomsday_laser_cannon_short.wav
roar1 9/cc0-deep*/monster_roar.wav 0 4.5
roar2 11/monster-sound-pack*/Monster-2.wav
roar3 11/monster-sound-effects-pack/monster-10.wav
roar4 11/monster-sound-effects-pack/monster-8.wav
roar5 3/25-sounds*/big_monster_death.ogg
roar6 9/16-monster*/monster.11.ogg
roar7 9/16-monster*/monster.9.ogg
roar8 9/16-monster*/monster.8.ogg
snap1 12/40-wet-towel-clubpoundhitattack-sounds/wet_towel_on_body-37.flac
snap2 12/40-wet-towel-clubpoundhitattack-sounds/wet_towel_on_body-29.flac
snap3 12/40-wet-towel-clubpoundhitattack-sounds/wet_towel_on_body-33.flac
snap4 12/40-wet-towel-clubpoundhitattack-sounds/wet_towel_on_body-13.flac
snap5 12/40-wet-towel-clubpoundhitattack-sounds/wet_towel_on_body-12.flac
blast 11/explosion-0/explosion.wav
blast2 10/sound-effects-pack-2/Explosion_3_-_Sound_effects_Pack_2.wav
bang 9/25-cc0-bang*/bang_05.ogg
grunt 10/80-cc0-creature*/grunt_01.ogg
grunt2 10/80-cc0-creature*/troll_01.ogg
flap 9/dragon-flap*/dragonflap.wav
''')
_c = {}
def rec(k):
    """the recording: silence before it cut away, every one equally strong at its loudest moment; also where that moment is"""
    if k not in _c:
        f, a, d = B[k]
        cmd = ['ffmpeg', '-v', 'quiet', '-nostdin'] + (['-ss', str(a)] if a else []) + ['-i', SRC + k + '.flac'] + (['-t', str(d)] if d else ['-t', '9']) + ['-f', 'f32le', '-ac', '2', '-ar', str(SR), '-']
        x = np.frombuffer(subprocess.run(cmd, capture_output=True).stdout, np.float32).reshape(-1, 2).astype(float)
        x = signal.sosfiltfilt(signal.butter(2, 28, 'hp', fs=SR, output='sos'), x, axis=0) if len(x) > 400 else x
        e = np.sqrt(np.maximum(0, ndimage.uniform_filter1d((x ** 2).mean(1), N(.02)))); pk = e.max(); on = np.where(e > pk * .035)[0]
        s, t = max(0, on[0] - N(.004)), min(len(x), on[-1] + N(.03)); x = x[s:t] / (pk + 1e-9) * .3; e = e[s:t]
        if d: n = min(len(x) // 4, N(.02)); x[:n] *= np.linspace(0, 1, n)[:, None]
        # two copies cancelling each other on a phone's one speaker are no use: keep the middle at least as strong as the sides
        m, w = x.mean(1), (x[:, 0] - x[:, 1]) / 2; q = np.sqrt((m ** 2).mean()) / (np.sqrt((w ** 2).mean()) + 1e-9)
        if q < 1.2: w = w * q / 1.2; m = m if q > .25 else m + signal.lfilter([0, 0, 1], [1], x[:, 0]) * .5
        _c[k] = (np.stack([m + w, m - w], 1), int(np.argmax(e > e.max() * .8)))
    return _c[k]
def filt(x, lo=None, hi=None, o=2):
    if lo: x = signal.sosfilt(signal.butter(o, lo, 'hp', fs=SR, output='sos'), x, axis=0)
    if hi: x = signal.sosfilt(signal.butter(o, min(hi, 20000), 'lp', fs=SR, output='sos'), x, axis=0)
    return x
class Mix:
    def __init__(s): s.p = []; s.end = None; s.whole = False # end: cut it there. whole: keep the time before the first sound (in step with a scene)
    def add(s, k, at=0, g=1.0, p=1.0, lo=None, hi=None, d=None, fade=None, rise=0, peak=False, rev=False, pan=0):
        """at: when it starts, or with peak=True when its loudest moment lands. p: speed and pitch together, as on tape"""
        x, top = rec(k); x = x.copy()
        if rev: x, top = x[::-1], len(x) - top
        if p != 1: x = signal.resample(x, max(64, int(len(x) / p)), axis=0) if len(x) < 6 * SR else signal.resample_poly(x, 100, int(100 * p), axis=0); top = int(top / p)
        if lo or hi: x = filt(x, lo, hi)
        if d and len(x) > N(d): x = x[:N(d)]; fade = fade or d * .5
        if fade: n = min(len(x), N(fade)); x[-n:] *= (np.linspace(1, 0, n) ** 1.6)[:, None]
        if rise: n = min(len(x), N(rise)); x[:n] *= (np.linspace(0, 1, n) ** 2)[:, None]
        at = N(at) - (top if peak else 0)
        if at < 0: x = x[-at:]; at = 0; n = min(len(x), N(.006)); x[:n] *= np.linspace(0, 1, n)[:, None]
        if pan: x = x * [1 - max(0, pan), 1 + min(0, pan)]
        s.p.append((at, x * g)); return s
    def out(s):
        y = np.zeros((max(a + len(x) for a, x in s.p), 2))
        for a, x in s.p: y[a:a + len(x)] += x
        if s.end and len(y) > N(s.end): n = N(.07); y = y[:N(s.end)]; y[-n:] *= np.linspace(1, 0, n)[:, None] ** 1.5
        return y
def room(sec, bright, seed):
    r = np.random.default_rng(seed); n = N(sec); t = np.arange(n) / SR; x = r.standard_normal((n, 2)) * np.exp(-t / (sec * .21))[:, None]
    x = filt(x, 160, bright, 1); x[:N(.012)] = 0; return x / np.sqrt((x ** 2).sum(0))
ROOMS = {'s': room(.7, 5200, 1), 'm': room(1.5, 4200, 2), 'l': room(2.8, 3400, 3)}
def limit(x, top=.93):
    a = np.abs(x).max(1); k = N(.003); need = ndimage.maximum_filter1d(a, 2 * k + 1); inv = 1 - np.minimum(1, top / np.maximum(need, 1e-9)); r = np.exp(-1 / (SR * .06)); held = inv.copy()
    for i in range(1, len(held)):
        if held[i] < held[i - 1] * r: held[i] = held[i - 1] * r
    w = np.hanning(2 * k + 1); g = 1 - np.convolve(np.pad(held, k, mode='edge'), w / w.sum(), 'valid'); return np.clip(x * g[:, None], -.985, .985)
def loud(x):
    """how strong it is to the ear while it is there: the loudest 0.25 s, the very low end counted less (K-weighted like broadcast)"""
    y = filt(x, 60, None, 2); y = y + 1.0 * filt(y, 1800, None, 1) * .58; e = ndimage.uniform_filter1d((y ** 2).sum(1), N(.25), mode='constant'); return 10 * np.log10(e.max() + 1e-12)
C = {}
def clip(name, wet=.12, size='s', level=-11.0, big=False, d=None, drive=0):
    """drive: how hard it is pushed into the tape, the thick, torn edge a drawn blow has"""
    def keep(f): C[name] = (f, wet, size, level, big, d, drive); return f
    return keep
def finish(name):
    f, wet, size, level, big, d, drive = C[name]; m = Mix(); f(m); x = m.out()
    if drive: k = np.abs(x).max() + 1e-9; x = filt(np.tanh(filt(x, 60) / k * drive) * k, None, 11000, 1) * .75 + x * .25
    # weight for small speakers: the low end also sounds an octave or two up
    low = signal.sosfiltfilt(signal.butter(2, [38, 130], 'bp', fs=SR, output='sos'), x, axis=0); h = np.tanh(low / (np.abs(low).max() + 1e-9) * 3.2) * np.abs(low).max()
    z = lambda y, f, kind: signal.sosfiltfilt(signal.butter(1, f, kind, fs=SR, output='sos'), y, axis=0)
    x = filt(x, 42); x = x - .55 * z(x, 85, 'lp') + z(filt(h, 150, 700), 150, 'hp') * 1.1; x = x + .45 * z(x, 1500, 'hp')
    # nothing sharp enough to hurt, nothing that whistles
    x = x - .1 * signal.sosfilt(signal.butter(2, [2600, 5200], 'bp', fs=SR, output='sos'), x, axis=0)
    if wet:
        ir = ROOMS[size]; w = np.stack([signal.fftconvolve(x[:, c], ir[:, c]) for c in (0, 1)], 1); w *= np.sqrt((x ** 2).sum() / ((w ** 2).sum() + 1e-12)); y = np.zeros_like(w); y[:len(x)] = x; x = y + w * wet
    # glue: the body comes up behind the first blow
    e = np.sqrt(np.maximum(0, ndimage.uniform_filter1d((x ** 2).mean(1), N(.03)))) + 1e-6; th = e.max() * .35; g = np.where(e > th, (th / e) ** .35, 1); x = x * ndimage.uniform_filter1d(g, N(.02))[:, None]
    for _ in range(4):
        x = x * 10 ** ((level - loud(x)) / 20); x = limit(np.tanh(x * .9) / .9)
    e = np.abs(x).max(1); on = np.where(e > .0045)[0]; x = x[0 if m.whole else max(0, on[0] - 60):on[-1] + 1]
    if d and len(x) > N(d): x = x[:N(d)]
    n = min(len(x) // 3, N(.25 if len(x) > SR else .05)); x[-n:] *= (np.cos(np.linspace(0, np.pi, n)) * .5 + .5)[:, None]; x[:44] *= np.linspace(0, 1, 44)[:, None]
    return x.astype(np.float32)
exec(open(HERE + '/audio_real_mixes.py').read())
def main(out, only=()):
    from concurrent.futures import ProcessPoolExecutor
    os.makedirs(out, exist_ok=True); names = [k for k in C if not only or k in only]
    with ProcessPoolExecutor(4) as pool: made = list(pool.map(finish, names, chunksize=3))
    gap = np.zeros((N(.16), 2), np.float32); parts, at, where = [gap], len(gap), {}
    for k, y in zip(names, made): where[k] = (at / SR, len(y) / SR, C[k][4]); parts += [y, gap]; at += len(y) + len(gap)
    x = np.concatenate(parts); w = os.path.join(out, 'pack.wav')
    with wave.open(w, 'wb') as f: f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes((np.clip(x, -1, 1) * 32767).astype('<i2').tobytes())
    np.save(os.path.join(out, 'where.npy'), where, allow_pickle=True)
    if only: return
    ogg = os.path.join(out, 'GuardianRisingAudio.ogg'); subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-i', w, '-c:a', 'libvorbis', '-q:a', '6', ogg], check=True)
    lua = ['-- ReplicatedStorage.Shared.SoundPack (ModuleScript)', '-- Made by tools/audio_real.py from free recordings: where each clip starts and how long it is (seconds) inside the one sound file (Updates.SoundFile).', '-- A third value: the clip answers with the echo of the place.', 'return { seconds = %.2f, clips = {' % (len(x) / SR)]
    lua += ['\t%s = { %.3f, %.3f%s },' % (k, a, d, ', true' if big else '') for k, (a, d, big) in where.items()] + ['} }', '']
    open(os.path.join(HERE, '../src/ReplicatedStorage/Shared/SoundPack.luau'), 'w').write('\n'.join(lua))
    print(len(where), 'clips', round(len(x) / SR, 1), 's', os.path.getsize(ogg) // 1024, 'KB')
if __name__ == '__main__': main(sys.argv[1], sys.argv[2:])
