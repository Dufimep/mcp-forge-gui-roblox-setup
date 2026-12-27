"""Copies the recordings audio_real.py uses out of the downloaded CC0 collections into tools/sfx_cc0/<name>.flac and writes where each came from."""
import sys, os, glob, re, subprocess, collections
Z = sys.argv[1]; H = os.path.dirname(os.path.abspath(__file__)); O = H + '/sfx_cc0/'; os.makedirs(O, exist_ok=True)
s = open(H + '/audio_real.py').read(); i = s.index("bank('''"); rows = [l.split() for l in s[i + 8:s.index("''')", i)].strip().split('\n')]
man = {}
for f in glob.glob(Z + '/m*.tsv'):
    n = re.search(r'm(\d+)\.tsv', f)[1]
    for l in open(f, errors='replace').read().split('\n')[1:]:
        q = l.split('\t')
        if len(q) > 4: man[n + '/' + re.sub(r'[^A-Za-z0-9._/-]', '_', q[0])] = q[0].split('/')[0]
out = collections.defaultdict(list); bad = []
for q in rows:
    pack, base = q[1].rsplit('/', 1); hits = sorted(glob.glob(f'{Z}/f/{pack}/**/{base}', recursive=True) or glob.glob(f'{Z}/f/{pack}*/**/{base}', recursive=True))
    if not hits: bad.append(q[:2]); continue
    p = hits[0]; rel = os.path.relpath(p, Z + '/f'); src = man.get(rel)
    if not os.path.exists(O + q[0] + '.flac'): subprocess.run(['ffmpeg', '-v', 'error', '-nostdin', '-y', '-i', p, '-t', '14', '-map', '0:a:0', '-map_metadata', '-1', '-ar', '44100', '-ac', '2', '-sample_fmt', 's16', O + q[0] + '.flac'], check=True)
    out['https://opengameart.org/content/' + src if src else 'https://kenney.nl and OpenGameArt authors, taken from https://github.com/ChrisWu132/game-sfx (CC0)'].append(q[0] + ' = ' + os.path.basename(p))
open(O + 'SOURCES.md', 'w').write('# Where the recordings come from\n\nAll of them are CC0 1.0 (public domain): free for any game, no credit needed. The OpenGameArt ones were taken from the copies at https://github.com/zuujis-cc0 (licence CC0 in each).\n\n' + '\n'.join(f'- {k}\n  - ' + '\n  - '.join(v) for k, v in sorted(out.items())) + '\n')
print(len(rows), 'names', len(out), 'sources; missing', bad)
