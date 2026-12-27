# The score: which recordings make which sound. Read by audio_real.py.
# building blocks -----------------------------------------------------------------------------------------------
def air(m, land, g=1, w=1, i=0):
    """the swing before a blow; it is loudest just before it lands"""
    if w == 0: m.add(('sw1', 'sw2', 'sw3', 'sw4')[i % 4], land, g, 1.05, peak=True).add(('cut4', 'cut2', 'cut1', 'cut3')[i % 4], land, .16 * g, .8, peak=True, hi=9000)
    if w == 1: m.add(('air3', 'air1', 'air4', 'air2')[i % 4], land, g, .95, peak=True).add(('sw2', 'sw4', 'sw1', 'sw6')[i % 4], land, .5 * g, .9, peak=True)
    if w == 2: m.add(('mega1', 'airy', 'mega2', 'swb1')[i % 4], land, g, .85, peak=True).add(('air4', 'air3', 'airx', 'air1')[i % 4], land, .7 * g, .75, peak=True).add('gale', land, .35 * g, 1.2, peak=True, d=.8)
def edge(m, at, g=1, i=0, p=.85):
    """a real blade through the air: steel, but short and dark enough not to ring"""
    m.add(('cut1', 'cut2', 'cut3', 'cut5', 'cut4')[i % 5], at, .55 * g, p, peak=True, hi=9500).add(('clash2', 'clash1', 'clash3')[i % 3], at, .22 * g, p * .8, peak=True, hi=7000, d=.16)
def body(m, at, g=1, i=0):
    m.add(('hit6', 'hit9', 'hita', 'hit4', 'hit2', 'hit8')[i % 6], at, g, 1, peak=True).add(('slam1', 'slam4', 'meat', 'slam3', 'punch')[i % 5], at, .7 * g, 1, peak=True)
def boom(m, at, g=1, s=1, i=0):
    """1: a hard blast. 2: a blast that shakes the arena. 3: the sky falls"""
    if s == 1: m.add(('b1', 'b2', 'b7', 'b6')[i % 4], at, g, 1, peak=True).add('slam4', at, .6 * g, .85, peak=True).add('b8', at, .5 * g, 1.1, peak=True, d=.9)
    if s == 2:
        m.add(('b2', 'b4', 'b5', 'mech')[i % 4], at, g, .88, peak=True).add(('cine3', 'cine1', 'cine2', 'cine5')[i % 4], at, .75 * g, 1.05, peak=True, d=2.2).add('b8', at, .7 * g, .85, peak=True)
        m.add('slam1', at, .5 * g, .8, peak=True).add(('low1', 'low2', 'low3')[i % 3], at, .5 * g, 1.15, peak=True, d=1.6)
    if s == 3:
        m.add(('b2', 'b4', 'mech', 'b5')[i % 4], at, 1.05 * g, .78, peak=True).add('chunky', at, .8 * g, .95, d=3).add(('big1', 'big2')[i % 2], at, .7 * g, 1, d=3.2).add(('cine1', 'cine2', 'cine3')[i % 3], at, .8 * g, .85, peak=True)
        m.add('canon', at, .6 * g, .9, d=3.4).add('low2', at, .6 * g, .95, peak=True).add('slam1', at, .5 * g, .65, peak=True)
def rubble(m, at, g=1, i=0, d=1.6): m.add(('rock2', 'rock3', 'rock1')[i % 3], at, .5 * g, .7, hi=6500).add(('rock4', 'rock2', 'rock3')[i % 3], at + .16, .4 * g, .62, hi=6000).add('quake', at, .6 * g, 1.1, d=d)
def charge(m, end, g=1, e='wind'):
    """power gathering: air drawn in, a roar that climbs, then nothing for a blink"""
    m.add('gale2', end - .05, .8 * g, .8, rev=False, peak=True, rise=.4).add('rocket', max(0, end - 1.6), .6 * g, 1.25, d=1.5, rise=1.0, fade=.12).add('cine2', end, .55 * g, 1, rev=True, peak=True)
    if e == 'bolt': m.add('load', max(0, end - 1.5), .45 * g, 1.1, d=1.45, rise=.5, fade=.1, hi=8000)
    if e == 'fire': m.add('fire', max(0, end - 1.4), .6 * g, .9, d=1.35, rise=.8, fade=.1)
    if e == 'void': m.add('dark3', end, .5 * g, .8, peak=True, d=1.6)
def beam(m, at, d, g=1, p=1):
    """light with weight: the roar of a jet, the tear of a beam, and the ground trembling under it"""
    m.add('beam', at, .34 * g, .62 * p, d=d, fade=d * .45, rise=.03, hi=7000).add('rocket', at - .0, .75 * g, 1 * p, d=d, fade=d * .4, rise=.05).add('jet', at, .6 * g, .9 * p, d=d, fade=d * .4)
    m.add('beam3', at, .5 * g, .8 * p, d=d, fade=d * .4).add('rumble', at, .7 * g, 1.2, d=d, fade=d * .4)
def el(m, e, at, g=1, s=1, i=0):
    """what the element adds. s: 0 a touch, 1 a blow, 2 a storm"""
    A = m.add
    if e == 'fire':
        if s == 0: A('ball', at, .8 * g, 1.7, peak=True, d=.5).add('fire', at, .4 * g, 1.3, d=.4)
        if s == 1: A('ball', at + .03, .9 * g, 1.05, peak=True).add('fire', at, .8 * g, 1, d=1.4).add('flame', at, .25 * g, .9, d=1.3, hi=8000)
        if s == 2: A('fire', at, 1 * g, .8, d=3.2).add('jet', at, .7 * g, .8, d=2.8, rise=.05).add('ball', at + .05, .9 * g, .8, peak=True).add('burn', at + .5, .5 * g, 1, d=2.2).add('flame', at, .3 * g, .75, d=2.6, hi=8000)
    if e == 'bolt':
        if s == 0: A('zap1', at, .55 * g, 1.1, d=.4, hi=9000).add('zap2', at, .35 * g, .8, peak=True, hi=8000)
        if s == 1: A('storm1', at, 1 * g, 1.35, peak=True, d=1.7).add('zap1', at, .6 * g, .85, hi=9000).add('arc', at, .35 * g, 1, d=.9, hi=8000)
        if s == 2: A('storm1', at, 1.2 * g, .95, peak=True).add('storm2', at + .1, .8 * g, 1, peak=True).add('zap3', at, .4 * g, .8, hi=8000).add('zap1', at, .7 * g, .7, hi=8500).add('arc2', at + .15, .5 * g, .9, d=2.4, hi=8000)
    if e == 'ice':
        if s == 0: A('ice4', at, .4 * g, .8, d=.35, hi=8000).add('ice2', at, .22 * g, .75, d=.3, hi=7500)
        if s == 1: A('ice4', at, .55 * g, .6, hi=7500).add('gls1', at + .01, .32 * g, .6, hi=7000).add('ice1', at, .6 * g, 1.1, peak=True).add('crunch', at, .7 * g, .8, peak=True)
        if s == 2: A('ice1', at, .9 * g, .75, peak=True).add('ice4', at + .02, .6 * g, .45, hi=7000).add('gls2', at + .05, .35 * g, .5, hi=6500).add('ice5', at + .35, .4 * g, .5, hi=6500).add('crunch2', at, .9 * g, .65, peak=True).add('gale', at, .5 * g, .7, peak=True)
    if e == 'water':
        if s == 0: A('wat4', at, .6 * g, .85, peak=True, d=.5, hi=9000).add('wat2', at, .5 * g, 1.2, peak=True, d=.4)
        if s == 1: A('naval', at, .9 * g, .95, peak=True, d=1.8).add('wat1', at + .12, .7 * g, 1.1, peak=True, d=1.6).add('wat3', at, .45 * g, .75, hi=8000)
        if s == 2: A('naval', at, 1 * g, .75, peak=True).add('wat1', at + .25, .9 * g, .72, peak=True).add('flow', at, .7 * g, .7, d=3.2, rise=.2).add('naval2', at + .3, .6 * g, .7, peak=True).add('wat3', at + .1, .4 * g, .6, hi=8000)
    if e == 'earth':
        if s == 0: A('rock1', at, .5 * g, .8, peak=True, d=.4).add('slam3', at, .8 * g, .8, peak=True)
        if s == 1: A('earth', at + .1, .9 * g, 1.1, peak=True).add('rock1', at, .6 * g, .6, peak=True); rubble(m, at + .08, g, i)
        if s == 2: A('quake', at, 1.1 * g, .85, d=3.4).add('earth', at + .15, .9 * g, .7, peak=True).add('canon2', at, .7 * g, .8, peak=True); rubble(m, at + .15, 1.1 * g, i, 2.6)
    if e == 'wind':
        if s == 0: A('hiss1', at, .22 * g, .9, d=.4, hi=8000).add('air4', at, .7 * g, 1.2, peak=True)
        if s == 1: A('gale', at, 1 * g, .95, peak=True).add('mega1', at, .8 * g, .75, peak=True).add('airy', at + .1, .6 * g, .9, peak=True)
        if s == 2: A('gale2', at, 1.1 * g, .7, peak=True).add('gale', at + .55, .9 * g, .8, peak=True).add('wind', at, .8 * g, 1.1, d=3.2).add('airz', at + .1, .6 * g, .8, peak=True, d=2.4)
    if e == 'void':
        if s == 0: A('dark2', at, .5 * g, .9, peak=True, d=.4, hi=6000).add('air2', at, .7 * g, .7, peak=True)
        if s == 1: A('dark2', at, .6 * g, .62, peak=True, hi=6000).add('warp', at, .6 * g, 1.1, d=1.8).add('drain', at + .05, .5 * g, .8, d=1.4, hi=5000)
        if s == 2: A('warp2', at, .8 * g, .8, d=3.2).add('dark1', at, .55 * g, .55, hi=5000).add('drain', at + .1, .6 * g, .55, hi=4000).add('fuzz', at, .7 * g, .8, d=3)
    if e == 'light':
        if s == 0: A('hiss1', at, .25 * g, .75, d=.35, hi=8000).add('zap1', at, .3 * g, .7, d=.35, hi=6000)
        if s == 1: A('missile', at, .8 * g, 1.2, peak=True, d=1.6).add('jet', at, .4 * g, 1, d=1.3)
        if s == 2: beam(m, at, 3, g)
    if e == 'blood':
        if s == 0: A('meat', at, .8 * g, .9, peak=True).add('hit9', at, .5 * g, .9, peak=True)
        if s == 1: A('meat', at, .9 * g, .7, peak=True).add('bone2', at + .03, .6 * g, .9, peak=True).add('wat5', at + .05, .5 * g, .7, peak=True)
        if s == 2: A('meat', at, .9 * g, .55, peak=True).add('bone1', at + .05, .7 * g, .7, peak=True).add('wat5', at + .1, .6 * g, .55, peak=True).add('fuzz', at, .5 * g, .9, d=2.4)
    return m
def roar(m, at, g=1, p=1, i=0):
    a, b = (('roar5', 'roar6'), ('roar1', 'roar7'), ('roar4', 'roar8'), ('roar5', 'roar7'), ('roar1', 'roar6'))[i % 5]
    m.add('roar1', at, .8 * g, 1.1 * p, d=3).add(a, at + .05, .9 * g, .8 * p).add(b, at + .08, .3 * g, .6 * p, hi=5000).add('roar3', at + .1, .7 * g, .55 * p)

# the plain fight ----------------------------------------------------------------------------------------------
def many(name, f, **k):
    for i in range(k.pop('n')): clip(name + ('_%d' % (i + 1) if i else ''), **k)(lambda m, i=i: f(m, i))
many('swing', lambda m, i: air(m, .1, 1, 0, i), n=3, level=-15.5, wet=.05)
def snap(m, at, g=1, i=0, p=1):
    """the drawn blow: a hard crack in the middle of the voice, a torn blast right behind it, over before you can blink"""
    m.add(('snap1', 'snap2', 'snap3', 'snap4', 'snap5')[i % 5], at, g, .9 * p, peak=True).add(('snap4', 'snap3', 'snap1', 'snap2')[i % 4], at + .012, .6 * g, .62 * p, peak=True)
    m.add(('blast', 'blast2')[i % 2], at + .004, .75 * g, 1.15 * p, peak=True, d=.5).add('bang', at, .5 * g, .8 * p, peak=True)
def _hit(m, i): snap(m, .012, 1, i, 1.05 - .05 * i); body(m, .012, .9, i); boom(m, .014, .55, 1, i); m.add(('slam3', 'thw', 'slam1', 'thw2')[i], .012, .6, 1.1, peak=True).add(('sw1', 'sw3', 'sw4', 'sw2')[i], .01, .3, 1.2, peak=True)
many('hit', _hit, n=4, level=-10.6, wet=.14, d=.62, drive=2.4)
def _crit(m, i): snap(m, .012, 1.2, i + 1, .8); m.add('blast', .05, .7, .7, peak=True, d=.9); edge(m, .014, 1.1, i, .75); body(m, .014, 1, i); boom(m, .016, 1, 1, i); m.add('cine4', .02, .5, 1.3, peak=True, d=.9)
many('crit', _crit, n=3, level=-8.4, wet=.22, size='m', d=1.35, drive=2.2)
@clip('hurt', level=-13, d=.7)
def _(m): snap(m, .014, .6, 3, .8); body(m, .014, 1, 4); m.add('hit3', .016, .8, .8, peak=True).add('punch', .014, .8, .8, peak=True)
def _defeat(m, i): snap(m, .014, .7, i, .85); body(m, .014, .8, i + 2); boom(m, .02, .8, 1, i + 2); m.add('sand', .06, .4, 1.2, d=.7)
many('defeat', _defeat, n=2, level=-13, d=.9)
@clip('slam', level=-10.5, wet=.16, size='m', d=1.6)
def _(m): boom(m, .014, 1, 2, 1); rubble(m, .05, .8, 0, 1.2)
@clip('whirl', level=-12, wet=.1)
def _(m): air(m, .16, .9, 1, 0); air(m, .38, .9, 1, 1); air(m, .62, 1, 2, 0); edge(m, .4, .5, 1); edge(m, .62, .6, 0)
@clip('parry', level=-10.5, wet=.2, size='m', d=1.3)
def _(m): m.add('clash1', .012, .9, .62, peak=True, hi=8000).add('clash2', .012, .6, .5, peak=True, hi=7000).add('canon2', .014, .7, 1.4, peak=True, d=.9); snap(m, .012, .6, 0, .9); body(m, .012, .8, 3); boom(m, .014, .6, 1, 1)
@clip('flash_step', level=-12, wet=.12, d=1.1)
def _(m): m.add('slomo', .22, .7, 1.4, peak=True).add('hiss1', .2, .25, 1, hi=8000).add('zap1', .2, .3, .8, hi=6000); air(m, .24, 1, 2, 2)
@clip('shatter', level=-10, wet=.18, size='m', d=2)
def _(m): boom(m, .014, 1, 2, 3); el(m, 'ice', .014, .8, 1); m.add('canon2', .014, .7, .9, peak=True)
@clip('gather', level=-13, wet=.1)
def _(m): charge(m, 1.45, 1); m.end = 1.5
@clip('burst_out', level=-9, wet=.2, size='l', big=True, d=3)
def _(m): boom(m, .02, 1, 3, 0); m.add('gale', .15, .8, .8, peak=True); rubble(m, .15, .7, 1, 2.2)
@clip('boss_fall', level=-9, wet=.22, size='l', big=True, d=4)
def _(m): boom(m, .02, 1, 3, 1); m.add('kraken', .1, .7, .8, d=3.6).add('roar1', 0, .5, .6, d=2.6); rubble(m, .5, 1, 0, 3)
@clip('boss', level=-9.5, wet=.2, size='l', big=True, d=3.2)
def _(m): roar(m, 0, 1, .8, 0); m.add('low1', .3, .7, .9, peak=True).add('quake', .1, .5, .9, d=2.6)
@clip('zap', level=-13, d=.7)
def _(m): el(m, 'bolt', .01, 1, 0); m.add('storm1', .05, .6, 2, peak=True, d=.5)
@clip('heave', level=-13)
def _(m): m.add('grunt', .3, .7, .7, peak=True).add('swb1', .45, .8, .7, peak=True); air(m, .5, .8, 2, 3)
@clip('soar', level=-13)
def _(m): m.add('flap', .3, .8, 1, peak=True).add('flap', .75, .7, 1.1, peak=True).add('air4', .32, .6, .7, peak=True).add('air4', .77, .6, .8, peak=True).add('gale', .8, .4, 1, peak=True)
@clip('dig', level=-12.5, d=1.4)
def _(m): el(m, 'earth', .1, .9, 1, 1)
@clip('log_swap', level=-13, d=.6)
def _(m): m.add('wood', .05, .9, .8, peak=True).add('thw', .06, .7, 1, peak=True); air(m, .22, .7, 1, 1)

# where a heavy blow lands ----------------------------------------------------------------------------------------
def blow(e, i, extra=None, d=2.4, s=2):
    @clip('blow_' + e, level=-8.6, wet=.17, size='m', big=True, d=d)
    def _(m):
        boom(m, .014, 1, s, i); el(m, {'bolt': 'bolt', 'fire': 'fire', 'ice': 'ice', 'water': 'water', 'earth': 'earth', 'wind': 'wind', 'void': 'void', 'light': 'light', 'petal': 'wind', 'blood': 'blood', 'body': 'blood'}[e], .014, .9, 0 if e == 'body' else 1, i)
        if extra: extra(m)
blow('fire', 0); blow('ice', 3); blow('bolt', 1); blow('water', 2); blow('earth', 1, lambda m: m.add('canon2', .014, .7, .8, peak=True), 2.6); blow('wind', 2, lambda m: m.add('gale2', .2, .5, 1, peak=True))
blow('void', 0, lambda m: m.add('dark1', .1, .4, .6, hi=5000), 2.6); blow('light', 1); blow('petal', 2, lambda m: air(m, .06, .5, 1, 2), 1.8, 1); blow('blood', 3, lambda m: edge(m, .014, .9, 0, .7), 1.8); blow('body', 1, lambda m: body(m, .014, .9, 3), 1.4)

# the guardians: each strike, the last strike, the ultimate ---------------------------------------------------------
W = { # element, heavy (0 fan .. 2 hammer), how much blade, second element
    'monk': ('blood', 1, 0, None), 'jade': ('wind', 1, .7, None), 'tide': ('water', 1, .3, None), 'ember': ('fire', 1, .8, None), 'frost': ('ice', 0, 1, None), 'bloom': ('wind', 0, .3, None), 'storm': ('bolt', 2, .2, None),
    'tengu': ('void', 0, .8, 'wind'), 'colossus': ('earth', 2, 0, None), 'solar': ('fire', 1, .5, 'light'), 'lunar': ('void', 1, .8, 'light'), 'celestial': ('light', 1, 1, 'fire'), 'asura': ('blood', 1, 1, 'fire'), 'kirin': ('bolt', 1, .5, 'void'),
    'reaper': ('void', 2, .9, None), 'fan': ('wind', 0, .5, None), 'prism': ('ice', 0, .6, 'light'), 'crimson': ('blood', 0, 1.1, None), 'wyrm': ('ice', 2, .4, None), 'chrono': ('light', 1, .7, 'bolt'), 'eclipse': ('void', 2, 1, 'fire')}
def guardian(j, g, e, w, b, e2):
    def st(m, i):
        air(m, .075, 1, w, j + i); (b and edge(m, .075, b, j + i, .95 - w * .12)); body(m, .095, .75, j + i); m.add(('snap1', 'snap3', 'snap2', 'snap5')[(j + i) % 4], .095, .4, .95 - w * .1, peak=True); m.add(('b1', 'b7')[i], .1, .5 + .2 * w, 1.25 - w * .15, peak=True, d=.4)
        el(m, e, .085, .8, 0, i)
    many('st_' + g, st, n=2, level=-11.6 + w * .4, wet=.07, d=.62 + w * .12)
    @clip('fin_' + g, level=-8.7, wet=.17, size='m', big=True, d=1.95)
    def _(m):
        air(m, .05, 1, 2, j); (b and edge(m, .05, 1.2 * b, j, .72)); body(m, .06, .7, j); snap(m, .06, .8, j, .8 - w * .05); boom(m, .062, 1, 2, j); el(m, e, .062, .95, 1, j)
        if e2: el(m, e2, .09, .5, 1, j)
    beats, T, k = SCENE[g]
    @clip('ulti_' + g, level=-8, wet=.2, size='l', big=True, d=T + 2.15)
    def _(m):
        """in step with the picture: the scene opens, every blow is heard, the air is drawn in, nothing for a blink, and then everything at once"""
        m.whole = True; air(m, .09, .7, 2, j); m.add('low1', .1, .6, 1, peak=True, d=1.6).add('rumble', .05, .5, 1.1, d=T - .2, rise=.4, fade=.15); (b and edge(m, .09, .8 * b, j, .62))
        for n, t in enumerate(beats):
            f = k * (.75 + .35 * n / max(1, len(beats) - 1)); air(m, t, .7 * f, 2 if len(beats) < 5 else 1, n); (b and edge(m, t, .8 * b * f, n, .78 + .03 * (n % 4))); body(m, t + .015, .7 * f, n); snap(m, t + .012, .5 * f, n, .9)
            m.add(('b1', 'b7', 'b2')[n % 3], t + .015, .55 * f, .9 + .03 * (n % 5), peak=True, d=.7 if len(beats) < 5 else .4); (n % 2 == 0 or len(beats) < 8) and el(m, e, t, .7 * f, 1 if len(beats) < 5 else 0, n)
        charge(m, T - .1, .75, {'bolt': 'bolt', 'fire': 'fire', 'void': 'void'}.get(e, 'wind'))
        (b and edge(m, T - .02, 1.3 * b, j, .55)); air(m, T - .02, .8, 2, j + 1); snap(m, T, 1.1, j, .65); boom(m, T, 1.15, 3, j); el(m, e, T + .02, 1.1, 2, j); beam(m, T + .04, 2, .55, .95)
        if e2: el(m, e2, T + .1, .6, 1, j)
        extra = ULT.get(g)
        if extra: extra(m, T)
steps = lambda a, d, n: [a + d * q for q in range(n)]
# when the blows of each ultimate land in its scene (UltFxA/B/C), and when it ends; then how loud a single blow is
SCENE = {'monk': (steps(.25, .13, 9), 1.7, .9), 'jade': (steps(.3, .16, 7), 1.75, .7), 'tide': (steps(.3, .18, 6), 1.7, .7), 'ember': ([.45, .8, 1.15], 1.75, 1), 'frost': ([.18, .5, .75, 1, 1.3], 1.95, .7), 'bloom': (steps(.55, .09, 11), 1.85, .5),
    'storm': (steps(.35, .28, 4), 1.75, 1), 'tengu': (steps(.3, .12, 9), 1.8, .7), 'colossus': ([.4, .8], 1.7, 1.2), 'solar': (steps(.5, .25, 4), 1.95, .9), 'lunar': (steps(.4, .2, 6), 2, .8), 'celestial': (steps(.45, .14, 7), 2.05, .8),
    'asura': (steps(.18, .15, 9), 1.8, .8), 'kirin': ([.36, .82, 1.25], 1.85, 1), 'reaper': (steps(.3, .2, 6), 1.8, .75), 'fan': (steps(.3, .13, 10), 1.8, .6), 'prism': (steps(.45, .17, 7), 1.9, .8), 'crimson': (steps(.25, .1, 13), 1.9, .65),
    'wyrm': (steps(.45, .4, 3), 2, 1.1), 'chrono': ([.4] + steps(.7, .09, 12), 2.1, .75), 'eclipse': (steps(.55, .16, 8), 2.45, .85)}
ULT = {
    'celestial': lambda m, T: (roar(m, .5, .4, 1, 0), roar(m, T, .6, .85, 0)), 'wyrm': lambda m, T: (roar(m, .1, .6, .75, 1), roar(m, T, .6, .7, 0)), 'tengu': lambda m, T: m.add('flap', .5, .6, .9, peak=True).add('flap', 1, .6, 1, peak=True).add('roar6', T, .3, .9, hi=6000),
    'colossus': lambda m, T: (rubble(m, 1, .8, 1, 1), boom(m, T + .35, .7, 2, 1)), 'reaper': lambda m, T: m.add('swb1', T, .8, .5, peak=True), 'kirin': lambda m, T: el(m, 'bolt', T, .7, 2),
    'chrono': lambda m, T: m.add('canon2', .4, .9, .6, peak=True, d=1.2).add('canon2', T, .8, .5, peak=True), 'eclipse': lambda m, T: (el(m, 'light', T + .05, .6, 1), m.add('jet2', .05, .5, .7, d=2, fade=.3)), 'solar': lambda m, T: m.add('jet', .1, .45, .75, d=T - .2, rise=.5, fade=.15)}
for j, (g, (e, w, b, e2)) in enumerate(W.items()): guardian(j, g, e, w, b, e2)

# the ultimate's own moments ------------------------------------------------------------------------------------------
@clip('riser', level=-12.5, wet=.08)
def _(m): charge(m, 1.3, 1, 'fire'); m.end = 1.36
@clip('ult_ready', level=-13, wet=.15, size='m', d=1.7)
def _(m): m.add('gale', .5, .8, 1, peak=True).add('low1', .45, .7, 1.3, peak=True, d=1).add('missile', .5, .5, 1.3, peak=True, d=1.2)
# Varekh's five ultimates: the bed under the scene, up to the last blow (which its scene plays by itself: fin_ and ult_boom)
def varekh(n, T, f):
    @clip('ulti_varekh%d' % n, level=-10.5, wet=.2, size='l', big=True, d=T + .5)
    def _(m):
        m.whole = True; m.add('low2', .1, .8, .9, peak=True).add('gale2', .12, .6, .75, peak=True).add('rumble', .02, .55, 1.1, d=T - .15, rise=.4, fade=.15); f(m, T); charge(m, T - .06, .9, {3: 'fire'}.get(n, 'void')); m.end = T + .02
def slashes(m, ts, k=1, w=1):
    for n, t in enumerate(ts): air(m, t, .7 * k, w, n); edge(m, t, .8 * k, n, .72 + .03 * (n % 4)); body(m, t + .015, .6 * k, n); m.add(('b1', 'b7')[n % 2], t + .015, .5 * k, .95, peak=True, d=.4)
varekh(1, 1.62, lambda m, T: (el(m, 'void', .1, .6, 1), slashes(m, steps(.6, .14, 5))))
varekh(2, 2.2, lambda m, T: (el(m, 'void', .1, .5, 1), [el(m, 'earth', t, .6, 0, n) for n, t in enumerate(steps(.46, .11, 7))], rubble(m, .5, .7, 1, 1.2), boom(m, 1.3, .7, 2, 1)))
varekh(3, 4.35, lambda m, T: (el(m, 'fire', .1, .6, 1), boom(m, .92, .8, 2, 0), el(m, 'fire', 1.7, .8, 2), [boom(m, t, .45, 1, n) for n, t in enumerate(steps(1.74, .13, 6))], boom(m, 2.86, .9, 3, 1), [m.add('slam1', t, .7, .7, peak=True) for t in steps(3.1, .22, 5)]))
varekh(4, 4.95, lambda m, T: (slashes(m, [.3], 1.2, 2), boom(m, .62, .8, 2, 2), el(m, 'blood', .62, .7, 1), [m.add('slam3', t, .5, .7, peak=True) for t in steps(.96, .075, 6)], slashes(m, steps(1.45, .13, 14), .6), boom(m, 4.25, .9, 2, 1), slashes(m, [4.55, 4.8], 1, 2)))
varekh(5, 6.6, lambda m, T: (boom(m, .5, .7, 3, 1), charge(m, 2.15, .8, 'void'), boom(m, 2.2, .9, 3, 2), [(m.add('canon2', t, .5, .7, peak=True, d=.6), m.add('slam1', t, .6, .7, peak=True)) for t in steps(2.5, .16, 8)], boom(m, 4.3, .6, 2, 0), charge(m, 5.25, .7, 'fire'), slashes(m, [5.32, 5.5], 1.3, 2), boom(m, 5.5, .9, 3, 1), beam(m, 5.55, .95, .6)))
@clip('unsheathe', level=-13, wet=.15, size='m', d=1.1)
def _(m): m.add('cut6', .2, .45, .5, peak=True, hi=6000).add('cut4', .28, .35, .55, peak=True, hi=6000).add('air4', .26, .7, .8, peak=True).add('clash3', .3, .15, .5, peak=True, hi=6000)
@clip('ult_cast', level=-10, wet=.18, size='l', big=True, d=2.6)
def _(m): m.add('cine3', .1, .9, .9, peak=True).add('b2', .08, .6, .8, peak=True); charge(m, 1.9, .9, 'bolt'); m.add('rumble', .1, .6, 1.2, d=2, rise=.3)
@clip('ult_open', level=-8, wet=.2, size='l', big=True, d=3.4)
def _(m): edge(m, .03, 1.2, 0, .55); boom(m, .035, 1, 3, 2); beam(m, .05, 2.8, .8); m.add('gale', .15, .6, .7, peak=True)
@clip('ult_boom', level=-7.6, wet=.2, size='l', big=True, d=3.2)
def _(m): boom(m, .014, 1.1, 3, 0); beam(m, .04, 2.2, .45); rubble(m, .3, .5, 2, 2)
@clip('ult_beast', level=-9, wet=.2, size='l', big=True, d=3.2)
def _(m): boom(m, .02, .9, 2, 1); roar(m, .06, 1.1, .85, 0)
for k, (n, p, i, e) in enumerate((('biped', .8, 0, 'earth'), ('wing', 1.15, 4, 'wind'), ('fox', 1.05, 3, 'fire'), ('worm', .68, 2, 'earth'), ('hydra', .75, 1, 'water'))):
    clip('roar_' + n, level=-9.5, wet=.2, size='l', big=True, d=3)(lambda m, p=p, i=i, e=e: (roar(m, .02, 1, p, i), el(m, e, .15, .35, 1), m.add('low2', .3, .5, 1, peak=True)))

# techniques --------------------------------------------------------------------------------------------------------------
def cast(n, e, w=1, d=.7): clip('cast_' + n, level=-13.5, wet=.08, d=d)(lambda m: (air(m, .14, .8, w, 1), e and el(m, e, .14, .9, 0)))
cast('gesture', None, 0, .4); cast('wind', 'wind'); cast('fire', 'fire'); cast('lightning', 'bolt', 0); cast('water', 'water'); cast('earth', 'earth'); cast('eye', 'void', 1, .9); cast('body', 'blood', 1, .5)
def tech(name, d=2, level=-9.4, wet=.16, size='m', big=False):
    return clip(name, level=level, wet=wet, size=size, big=big, d=d)
@tech('gust_barrage', 1.3)
def _(m): [(air(m, .1 + .17 * k, .9, 1, k), el(m, 'wind', .1 + .17 * k, .7, 0)) for k in range(4)]; m.add('gale', .6, .6, 1.2, peak=True)
@tech('spiral_core', 1.7)
def _(m): m.add('beam3', 0, .6, 1.2, d=1.4, rise=.1).add('gale2', .3, .8, 1.3, peak=True).add('drain', .1, .5, 1.1, d=1.2); el(m, 'wind', .35, .8, 1)
@tech('grand_spiral', 2.2)
def _(m): m.add('beam3', 0, .7, .85, d=2, rise=.1); el(m, 'wind', .3, 1, 2); boom(m, .1, .5, 1)
@tech('gale_star', 1.6)
def _(m): air(m, .15, 1, 2, 0); edge(m, .15, .9, 0, .8); el(m, 'wind', .3, .9, 1)
@tech('ember_volley', 1.3)
def _(m): [(el(m, 'fire', .08 + .15 * k, .9, 0), m.add('b1', .1 + .15 * k, .5, 1.3 - .05 * k, peak=True, d=.35)) for k in range(4)]
@tech('blaze_orb', 1.7)
def _(m): el(m, 'fire', .1, 1, 1); boom(m, .12, .6, 1, 1)
@tech('flame_dragon', 2.3, -10)
def _(m): el(m, 'fire', .1, 1, 2); roar(m, .05, .8, 1, 0)
@tech('inferno_tide', 2.8, -9.5, big=True)
def _(m): el(m, 'fire', .1, 1.1, 2); boom(m, .15, .7, 2, 0)
@tech('thunder_palm', 1.6)
def _(m): body(m, .08, 1, 3); el(m, 'bolt', .08, 1, 1); boom(m, .09, .6, 1, 0)
@tech('arc_chain', 1.3)
def _(m): [el(m, 'bolt', .05 + .16 * k, .8, 0) for k in range(4)]; m.add('storm1', .1, .7, 1.7, peak=True, d=1).add('arc', .1, .3, 1, d=1, hi=7000)
@tech('storm_mantle', 1.6)
def _(m): m.add('arc2', 0, .6, 1.1, d=1.4, hi=7500).add('beam3', 0, .4, .9, d=1.4); el(m, 'bolt', .1, .8, 1)
@tech('heaven_bolt', 2.8, -9, .2, 'l', True)
def _(m): el(m, 'bolt', .08, 1.1, 2); boom(m, .09, .9, 2, 1)
@tech('bubble_prison', 1.8)
def _(m): m.add('bub', 0, .9, .8, d=1.6).add('wat5', .15, .8, .8, peak=True); el(m, 'water', .15, .5, 1)
@tech('tidal_serpent', 2.4)
def _(m): el(m, 'water', .15, 1, 2); roar(m, .1, .45, .8, 2)
@tech('tsunami_wave', 3, -9.5, .18, 'l', True)
def _(m): el(m, 'water', .2, 1.1, 2); boom(m, .25, .6, 2, 2); m.add('rumble', 0, .6, 1, d=2.6, rise=.2)
@tech('rising_spires', 1.7)
def _(m): [m.add('rock1', .06 + .13 * k, .7, .75 - .05 * k, peak=True).add('slam1', .06 + .13 * k, .6, .9, peak=True) for k in range(4)]; el(m, 'earth', .2, .9, 1)
@tech('stone_bulwark', 1.7)
def _(m): el(m, 'earth', .08, 1, 1, 1); boom(m, .1, .5, 1, 2)
@tech('boulder_crash', 2, -9.5)
def _(m): boom(m, .06, 1, 2, 1); el(m, 'earth', .08, 1, 1, 2)
@tech('eclipse_flame', 2.6, -10)
def _(m): el(m, 'fire', .1, .9, 2); el(m, 'void', .1, .8, 1); boom(m, .12, .5, 1, 1)
@tech('moon_illusion', 2.4, -12, .22, 'l')
def _(m): el(m, 'void', .2, .9, 2); m.add('gale2', .5, .5, .7, peak=True)
@tech('void_rift', 2.4, -10, .2, 'l', True)
def _(m): el(m, 'void', .15, 1, 2); boom(m, .2, .8, 2, 0)
@tech('heaven_repulsion', 2.4, -9.5, .2, 'l', True)
def _(m): m.add('cine5', .1, .8, .9, peak=True); boom(m, .1, .9, 2, 2); el(m, 'wind', .2, .9, 1); m.add('rumble', .1, .5, 1.2, d=2)
@tech('gravity_star', 3, -9.8, .2, 'l', True)
def _(m): charge(m, 1.2, .8, 'void'); boom(m, 1.3, 1, 2, 1); el(m, 'earth', 1.35, .8, 1)
@tech('black_orbs', 1.4)
def _(m): [el(m, 'void', .1 + .2 * k, .9, 0) for k in range(4)]; m.add('drain', .1, .5, .8, d=1.2)
@tech('mirror_clones', .9, -12)
def _(m): m.add('slomo', .25, .7, 1.7, peak=True); [air(m, .16 + .12 * k, .8, 1, k) for k in range(3)]
@tech('hundred_palm', 2.2, -9.8)
def _(m): [(body(m, .06 + .09 * k, .8, k), snap(m, .06 + .09 * k, .5, k, .9 + .02 * k), m.add('b1', .07 + .09 * k, .35, 1.2 + .03 * k, peak=True, d=.25)) for k in range(12)]; boom(m, 1.25, 1, 2, 1)
@tech('crimson_overdrive', 2, -10)
def _(m): roar(m, .05, .7, 1.1, 3); el(m, 'fire', .1, .8, 1); m.add('low1', .15, .8, 1.1, peak=True)
@tech('zen_mode', 3, -12, .24, 'l')
def _(m): m.add('gale2', .8, .8, .7, peak=True).add('low3', .5, .7, .9, peak=True).add('wind', 0, .7, .9, d=2.8, rise=.6).add('missile', .8, .4, .8, peak=True)

# the elements by themselves: a blow in a technique or a boss's scene, and the touch of an element on a plain hit
for n, e, i in (('fire', 'fire', 0), ('ice', 'ice', 3), ('thunder', 'bolt', 1), ('water', 'water', 2), ('earth', 'earth', 1), ('void', 'void', 0), ('holy', 'light', 2)):
    clip('ult_' + n, level=-9.5, wet=.2, size='l', big=True, d=2.5)(lambda m, e=e, i=i: (boom(m, .014, .8, 2, i), el(m, e, .014, 1.1, 1 if e in ('ice', 'light') else 2, i)))
clip('ult_flurry', level=-10.5, wet=.12, size='m', d=1.1)(lambda m: slashes(m, [.02, .12, .24, .36, .5], 1))
clip('rift', level=-14, d=.8)(lambda m: el(m, 'void', .1, 1, 0))
clip('summon', level=-10, wet=.18, size='l', big=True, d=2.2)(lambda m: (boom(m, .014, .9, 2, 1), roar(m, .2, .6, 1, 3), m.add('gale', .15, .6, .8, peak=True)))
clip('summon_hit', level=-12.5, d=.7)(lambda m: (body(m, .014, 1, 2), el(m, 'earth', .014, .7, 0)))
for n, e in (('fire', 'fire'), ('bolt', 'bolt'), ('ice', 'ice'), ('wave', 'water'), ('void', 'void'), ('sand', 'earth'), ('spire', 'earth'), ('sun', 'fire'), ('star', 'light'), ('leaf', 'wind'), ('petal', 'wind'), ('steel', None), ('blood', 'blood')):
    clip('touch_' + n, level=-15, wet=.05, d=.42)(lambda m, e=e, n=n: el(m, e, .03, 1, 0, len(n)) if e else m.add('thw', .014, .9, 1.1, peak=True).add('clash1', .014, .3, .5, peak=True, hi=4500, d=.12).add('sw3', .012, .5, 1.1, peak=True))
