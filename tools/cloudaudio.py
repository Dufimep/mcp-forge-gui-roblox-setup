#!/usr/bin/env python3
"""Uploads GuardianRisingAudio.ogg to the owner's Roblox account through Open Cloud and writes its id into Shared/Updates.luau.
  cloudaudio.py          upload once (tools/cloudaudio.json remembers it, by the file's own fingerprint), wait, write the id
  cloudaudio.py state    what Roblox says about it now (moderation)
  cloudaudio.py 2 ...    the same for the second file, GuardianRisingAudio2.ogg (Forgotten Salvation and his voice), into U.SoundFile2
  cloudaudio.py 3 ...    the third file, GuardianRisingAudio3.ogg (the sounds of the buttons), into U.SoundFile3
The key is never here: the environment adds it to requests for apis.roblox.com. It needs the Assets permission, read and write."""
import hashlib, json, os, re, subprocess, sys, time
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__))); TWO = sys.argv[1] if sys.argv[1:2] in (['2'], ['3']) else ''; ARGS = sys.argv[2 if TWO else 1:]; F = ROOT + '/GuardianRisingAudio%s.ogg' % TWO; J = ROOT + '/tools/cloudaudio.json'
API = 'https://apis.roblox.com/assets/v1/'; USER = '7761771682'
done = json.load(open(J)) if os.path.exists(J) else {}; mark = hashlib.sha256(open(F, 'rb').read()).hexdigest()[:16]
def curl(*a):
    r = subprocess.run(['curl', '-sS', '-m', '100', *a], capture_output=True, text=True)
    try: return json.loads(r.stdout)
    except ValueError: sys.exit('no answer from Roblox: ' + (r.stdout + r.stderr)[:300])
def keep(**k): done.setdefault(mark, {}).update(k); json.dump(done, open(J, 'w'), indent=1)
me = done.get(mark, {})
if 'operation' not in me and 'id' not in me:
    if ARGS == ['state']: sys.exit('not uploaded yet')
    req = {'assetType': 'Audio', 'displayName': 'Guardian Rising Audio' + (' ' + TWO if TWO else ''), 'description': 'Sound effects for Guardian Rising', 'creationContext': {'creator': {'userId': USER}, 'expectedPrice': 0}}
    d = curl('-X', 'POST', API + 'assets', '--form-string', 'request=' + json.dumps(req), '-F', 'fileContent=@%s;type=audio/ogg' % F)
    op = d.get('operationId') or (d.get('path') or '').split('/')[-1]
    if not op: sys.exit('refused: ' + json.dumps(d)[:400])
    keep(operation=op); me = done[mark]
for i in range(25):
    if 'id' in me: break
    d = curl(API + 'operations/' + me['operation'])
    if d.get('done'):
        a = (d.get('response') or {}).get('assetId')
        if not a: del done[mark]; json.dump(done, open(J, 'w'), indent=1); sys.exit('failed: ' + json.dumps(d)[:400])
        keep(id=int(a)); me = done[mark]
    else: time.sleep(2)
if 'id' not in me: sys.exit('still being taken in; run again')
d = curl(API + 'assets/%d' % me['id']); print('id', me['id'], '|', json.dumps(d.get('moderationResult') or d)[:200])
u = ROOT + '/src/ReplicatedStorage/Shared/Updates.luau'; s = open(u).read(); s, n = re.subn(r'U\.SoundFile%s = \d+' % TWO, 'U.SoundFile%s = %d' % (TWO, me['id']), s); assert n == 1; open(u, 'w').write(s)
