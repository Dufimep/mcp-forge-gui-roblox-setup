#!/usr/bin/env python3
"""The developer products of the store, kept in step with Shared/Gate.luau through Roblox's Open Cloud.
  products.py plan          what would change (nothing is sent)
  products.py push [off]    create what is missing, correct what differs; off = not on sale yet
  products.py on | off      put every product on sale / take it off
  products.py ids           write their ids into Shared/Updates.luau (the game's reserve, should it not find a name)
  products.py list          what Roblox has now
The key is never here: the environment adds it to requests for apis.roblox.com. A product is found by its exact name, so
running this twice never makes a second one. Prices changed by hand in the Creator Hub are only reported unless PRICES=1."""
import json, os, re, subprocess, sys, time
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
U = 'https://apis.roblox.com/developer-products/v2/universes/10793158529/developer-products'

def table():
    s = open(ROOT + '/src/ReplicatedStorage/Shared/Gate.luau').read()
    s = s[s.index('G.Products = {'):]; s = s[:s.index('\n}\n')]
    L = []
    for l in s.split('\n')[1:]:
        g = lambda k, t='"([^"]*)"': (re.search(r'\b%s = %s' % (k, t), l) or [None, None])[1]
        p = dict(key=g('key'), name=g('name'), price=int(g('robux', r'(\d+)')), text=g('text'))
        if 'pearls' in p['key']: p['text'] = '%s. The first time you buy this pack you get twice as many.' % p['name']
        if p['key'].startswith('seals'): p['text'] = '%s for draws at the Spirit Gate. Every chance is shown in the game under Details.' % p['name']
        L.append(p)
    assert len(L) == len({p['name'] for p in L}) and all(p['key'] and p['text'] for p in L), L
    return L

def call(method, url, form=None):
    a = ['curl', '-sS', '-m', '40', '-X', method, '-w', '\n%{http_code}', url]
    for k, v in (form or {}).items():
        a += ['-F', 'imageFile=@%s;type=image/png' % v] if k == 'imageFile' else ['--form-string', '%s=%s' % (k, v)]
    for n in range(4):
        time.sleep(.45)
        r = subprocess.run(a, capture_output=True, text=True); body, _, code = r.stdout.rpartition('\n')
        if code == '429': time.sleep(3 * (n + 1)); continue
        break
    if not code.startswith('2'): sys.exit('%s %s -> %s %s %s' % (method, url.split('/developer-products', 2)[-1], code, body[:400], r.stderr[:200]))
    return json.loads(body) if body.strip() else {}

def have():
    L, t = [], ''
    while True:
        d = call('GET', U + '/creator?pageSize=50' + ('&pageToken=' + t if t else '')); L += d.get('developerProducts', []); t = d.get('nextPageToken')
        if not t: return L

def main():
    do = sys.argv[1] if len(sys.argv) > 1 else 'plan'; now = {}
    rows = have()
    for r in rows: now.setdefault(r['name'], []).append(r)
    if do == 'list':
        for r in rows: print(json.dumps(r, ensure_ascii=False))
        return print(len(rows), 'products')
    if do == 'ids':
        L = ['%s = %s' % (p['key'], now[p['name']][0]['productId']) for p in table() if p['name'] in now]
        f = ROOT + '/src/ReplicatedStorage/Shared/Updates.luau'; s = open(f).read(); a = s.index('\nU.Products = {') + 1; b = s.index('}', a) + 1
        open(f, 'w').write(s[:a] + 'U.Products = {\n' + ''.join('\t' + ', '.join(L[i:i + 4]) + ',\n' for i in range(0, len(L), 4)) + '}' + s[b:])
        return print(len(L), 'ids written')
    twins = [n for n, l in now.items() if len(l) > 1]
    if twins: sys.exit('twice at Roblox, look first: %s' % twins)
    for p in table():
        r = (now.get(p['name']) or [None])[0]; pic = ROOT + '/assets/shop/%s.png' % p['key']
        if do in ('on', 'off'):
            if r and r.get('isForSale') != (do == 'on'):
                call('PATCH', U + '/%s' % r['productId'], {'isForSale': str(do == 'on').lower()}); print(do, p['name'])
            continue
        if not r:
            print('new ', p['name'], p['price'], end=' ')
            if do == 'push':
                d = call('POST', U, {'name': p['name'], 'description': p['text'], 'price': p['price'], 'isForSale': str(sys.argv[2:] != ['off']).lower(), 'isManagedPricingEnabled': 'false', 'imageFile': pic}); print('->', d.get('productId'), end='')
            print()
            continue
        f, price = {}, (r.get('priceInformation') or {}).get('defaultPriceInRobux')
        if r.get('description') != p['text']: f['description'] = p['text']
        if price != p['price']:
            print('price', p['name'], 'Roblox', price, 'game', p['price'])
            if os.environ.get('PRICES'): f['price'] = p['price']
        if f:
            print('fix ', p['name'], list(f))
            if do == 'push': call('PATCH', U + '/%s' % r['productId'], f)
main()
