import sys;sys.path.insert(0,'.');import salv as C,salvwear as W,collections
for i in sys.argv[1].split(','):
    f=(C.ALL.get(i) or W.ALL.get(i))();g=f.groups();c=collections.Counter(('Drape' if k[0].startswith('Drape') else k[0]) for k in (g if not isinstance(g,dict) else g.keys()))
    print(i,f.tris(),len(g),len(f.J),c.most_common(12))
