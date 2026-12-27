"""The Japanese lines of Forgotten Salvation. Spoken by VOICEVOX (credit it asks for: "VOICEVOX:青山龍星"), dry, one file for each line:
   voice_salv.py [names]  ->  assets/voice/<name>.wav      Needs voicevox_core, its runtime, the dictionary and model 15 in VV (see assets/voice/README.md)
Left as it comes, the machine reads: every syllable as long as the next, the voice never leaving its place. So every line has a score here, like
one an actor would be given: how long each syllable is held, how high it goes, where it slides to, where he stops, and where he breathes.
What is done afterwards (the hall, the echo) is in tools/audio_salv.py."""
import os, sys, io, wave, math, warnings
import numpy as np
from scipy import signal, ndimage
warnings.filterwarnings('ignore')
VV = os.environ.get('VV', '/tmp/claude-0/s/451803826324/scratchpad/vv/'); OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../assets/voice/')
CALM, FIRE, GRIM, SOFT, SAD, HUSH = 13, 81, 82, 84, 85, 86 # his ways of speaking
# A part: text, way, where it starts (s), his own height (Hz), how it grows (loudness at its start), how torn the voice is, the score.
# The score, one for each syllable: milliseconds, half tones over his height ("a>b>c" slides), "_ms" stops for so long. "!" sounds a vowel that is swallowed otherwise.
# One man, one voice: the user liked worlds4 (SOFT, low, close, never shouting) and heard the others as somebody else. So every line is spoken in that way,
# from the same height; what is strong in a line is held longer and falls deeper, it is not louder or torn.
LINES = {
    'black1': (.42, [('光よ、眠れ。', SOFT, 0, 92, 1, 0, '70:0 140:2 100:1 320:1>0>-3 _400 170:0 150:3>2 440:0>-4>-9')]),
    'black3': (.3, [('くろの、とき。', SOFT, 0, 95, 1, 0, '85:0! 125:3 280:2>1>-2 _200 140:1! 430:4>1>-4>-9!')]),
    'black4': (.16, [('終わりだ。', SOFT, 0, 92, 1, 0, '150:-1>0 120:2.5 95:1.5 420:0>-4>-9')]),
    'worlds1': (.3, [('目を覚ませ。', SOFT, 0, 95, 1, 0, '110:0 95:2.5 90:2 105:3 330:2>1>-3'), ('忘れられた、世界よ。', SOFT, 1.38, 95, 1, 0, '80:-1 70:1.5 75:2 70:2 70:1.5 190:1>0>-2 _140 125:2 120:4 80:3 440:2>-2>-8')]),
    'worlds2': (.3, [('ときは、ひとつ。', SOFT, 0, 92, 1, 0, '90:0 95:2.5 280:1>0>-3 _200 75:0 150:3 440:0>-4>-9')]),
    'worlds3': (.14, [('ときよ。', SOFT, 0, 98, 1, 0, '75:1! 85:3! 190:2>0>-2'), ('砕けろ。', SOFT, .49, 98, 1, 0, '75:1! 110:4 95:4 400:2>-2>-8')]),
    'worlds4': (.3, [('これで、すくわれた。', SOFT, 0, 92, 1, 0, '95:-1 85:1.5 300:1>0>-3 _330 80:0 85:2 150:4>3 105:1 450:-1>-4>-9')]),
    'over': (.2, [('時間切れだ。', SOFT, 0, 92, 1, 0, '115:0 130:3 115:2>1 85:1 80:0 330:-1>-4>-9')]),
    'undo': (.12, [('まだだ。', SOFT, 0, 98, 1, 0, '95:1 130:4>3 360:2>-2>-7')]),
    'meet': (.5, [('やっと。', SOFT, 0, 92, 1, 0, '210:1>3>1 130:0 260:0>-3'), ('見つけた。', SOFT, 1.12, 92, 1, 0, '120:-1 75:0 140:4>3 460:1>-3>-8')]),
}
SR = 48000; N = lambda s: int(round(s * SR))
def main(only):
    import pyworld
    from voicevox_core import Mora
    from voicevox_core.blocking import Onnxruntime, OpenJtalk, Synthesizer, VoiceModelFile
    lib = [f for f in os.listdir(VV + 'ort23/lib') if '.so.1' in f][0]
    y = Synthesizer(Onnxruntime.load_once(filename=VV + 'ort23/lib/' + lib), OpenJtalk(VV + 'dic'), cpu_num_threads=3)
    with VoiceModelFile.open(VV + 'voicevox_vvm/vvms/15.vvm') as f: y.load_voice_model(f)
    os.makedirs(OUT, exist_ok=True); rng = np.random.default_rng(7)
    def say(q, style):
        q.pre_phoneme_length, q.post_phoneme_length, q.output_sampling_rate, q.output_stereo = .02, .12, 24000, False
        w = wave.open(io.BytesIO(y.synthesis(q, style, enable_interrogative_upspeak=False))); return signal.resample_poly(np.frombuffer(w.readframes(w.getnframes()), '<i2').astype(np.float64) / 32768, 2, 1)
    LIFT = 1.17 # a shout comes from a throat pulled short, and from higher than the machine will go: spoken lower and slower, then run that much faster
    def act(text, style, base, score, down=0, lift=1):
        """the query of a line, every syllable of it set by the score. Slides are many short vowels in a row"""
        q = y.create_audio_query(text, style); notes = score.split(); k = 0
        said = [m.pitch for p in q.accent_phrases for m in p.moras if m.pitch > 0]; mid = sum(said) / len(said); L = math.log(base / lift) - down * math.log(2) / 12
        T, goal = .02, []
        for p in q.accent_phrases:
            new = []
            for m in p.moras:
                ms, tones = notes[k].split(':'); k += 1; loud = tones.endswith('!'); tones = [float(v) for v in tones.rstrip('!').split('>')]; sec = int(ms) / 1000 * lift
                own = (m.pitch - mid) * .25 if m.pitch > 0 else 0; v = m.vowel.lower() if loud else m.vowel; mute = m.pitch == 0 and not loud
                at = lambda t: 0. if mute else L + own + math.log(2) / 12 * float(np.interp(t, np.linspace(0, 1, len(tones)), tones))
                T += m.consonant_length or 0
                if not mute: goal += [(T + sec * u, at(u) + math.log(lift)) for u in np.linspace(0, 1, 9)]
                T += sec; n = 1 if len(tones) == 1 else max(2, round(sec / .055))
                for i in range(n): new.append(Mora(m.text if i == 0 else {'a': 'ア', 'i': 'イ', 'u': 'ウ', 'e': 'エ', 'o': 'オ'}.get(v, m.text), v, sec / n, at((i + .5) / n if n > 1 else 0), m.consonant if i == 0 else None, m.consonant_length if i == 0 else None))
            p.moras = new; z = p.pause_mora
            if z:
                if k < len(notes) and notes[k][0] == '_': sec = int(notes[k][1:]) / 1000 * lift; k += 1
                else: sec = .12
                T += sec; p.pause_mora = Mora('、', 'pau', sec, 0., None, None)
        assert k == len(notes), (text, k, len(notes)); q.goal = [(t / lift, math.exp(v)) for t, v in goal]; return q
    def reach(x, goal):
        """where the machine's voice stops short of the score it is bent the rest of the way"""
        f, tt = pyworld.harvest(x, SR, f0_floor=60, f0_ceil=520, frame_period=5); g = np.interp(tt, *zip(*goal)); k = np.where((f > 0) & (np.abs(np.log(g / np.maximum(f, 1))) < .45), g / np.maximum(f, 1), 1)
        k = np.clip(ndimage.gaussian_filter1d(ndimage.median_filter(k, 7), 4), .86, 1.2); i = np.cumsum(np.interp(np.arange(int(len(x) * 1.2)) / SR, tt, k)); i = i[i < len(x) - 1]; return np.interp(i, np.arange(len(x)), x)
    def alive(x, grow, torn):
        """what a throat does to a held sound: it never stands quite still, and when it is driven hard it breaks up"""
        n = len(x); t = np.arange(n) / SR; knots = np.arange(0, t[-1] + .3, .12); slow = np.interp(t, knots, rng.standard_normal(len(knots))); f0, tt = pyworld.harvest(x, SR, f0_floor=60, f0_ceil=520, frame_period=5); f = np.interp(t, tt, f0); on = ndimage.uniform_filter1d((f > 0).astype(float), N(.03))
        held = ndimage.uniform_filter1d(np.clip(ndimage.uniform_filter1d((f > 0).astype(float), N(.16)) - .75, 0, .25) * 4, N(.05))
        wob = .0028 * slow + .005 * held * np.sin(2 * np.pi * 5.6 * t + .7); x = np.interp(np.clip(np.arange(n) + np.cumsum(wob - wob.mean()), 0, n - 1), np.arange(n), x)
        e = ndimage.uniform_filter1d(x ** 2, N(.02), mode='constant'); e = np.sqrt(np.maximum(e, 0)); e /= e.max() + 1e-9
        if torn: # half the pitch of the voice shaking it, and the breath that tears through
            ph = 2 * np.pi * np.cumsum(np.where(f > 0, f, 0) / 2) / SR; hard = np.clip((f - 190) / 130, 0, 1) * on * e ** .5; air = signal.sosfilt(signal.butter(2, [1500, 7500], 'bp', fs=SR, output='sos'), rng.standard_normal(n)); air *= .05 * torn * hard * (.6 + .4 * np.sin(ph * 2)) * 1
            x = x * (1 - torn * .55 * hard * (.5 + .5 * np.sin(ph + .8 * slow))) * (1 + .3 * torn * hard) + air * np.abs(x).max(); x = np.tanh(x * (1 + 1.6 * torn) / np.abs(x).max()) * np.abs(x).max() / np.tanh(1 + 1.6 * torn)
        g = np.interp(np.linspace(0, 1, n), [0, .7, 1], [grow, 1, 1]); return x * g
    q = y.create_audio_query('はああ', HUSH); q.speed_scale = 1.15; h = say(q, HUSH); w = np.where(np.abs(h) > .012)[0]; h = signal.sosfilt(signal.butter(2, 500, 'hp', fs=SR, output='sos'), h[w[0]:w[-1]])[::-1]
    def gasp(sec): # drawn in, not let out: the whisper run backwards, quicker towards its end
        x = signal.resample(h, N(sec)); return x / np.abs(x).max() * np.linspace(.15, 1, len(x)) ** 1.3 * np.minimum(1, np.linspace(len(x) / N(.03), 0, len(x)))
    for name, (breath, parts) in LINES.items():
        if only and name not in only: continue
        A, B = [], []
        for text, style, at, base, grow, torn, score in parts:
            k = LIFT if torn else 1; run = lambda x: signal.resample_poly(x, 1000, int(1000 * k)) if k != 1 else x
            q = act(text, style, base, score, 0, k); a = alive(reach(run(say(q, style)), q.goal), grow, torn); q = act(text, style, base, score, 5, k); b = reach(run(say(q, style)), q.goal) if torn else a * 0; A.append((N(at), a)); B.append((N(at), b))
        n = max(i + len(x) for i, x in A + B); o = np.zeros((n, 2))
        for c, L in ((0, A), (1, B)):
            for i, x in L: m = min(len(x), n - i); o[i:i + m, c] += x[:m]
        g = gasp(breath) * np.abs(o[:, 0]).max() * (.3 if any(p[5] for p in parts) else .2); o = np.concatenate([np.stack([g, g * 0], 1), np.zeros((N(.05), 2)), o]); o /= max(1, np.abs(o).max() / .95)
        with wave.open(OUT + name + '.wav', 'wb') as f: f.setnchannels(2); f.setsampwidth(2); f.setframerate(SR); f.writeframes((np.clip(o, -1, 1) * 32767).astype('<i2').tobytes())
        ends = [round(i / SR + np.where(np.abs(x) > .02)[0][-1] / SR, 2) for i, x in A]; f0, _ = pyworld.harvest(o[:, 0].copy(), SR, f0_floor=60, f0_ceil=520); f0 = f0[f0 > 0]
        print(name, 'breath', breath, 'ends', ends, 'height %.0f..%.0f..%.0f Hz' % tuple(np.percentile(f0, (5, 50, 95))), 'peak %.2f' % np.abs(o).max())
if __name__ == '__main__': main(sys.argv[1:])
