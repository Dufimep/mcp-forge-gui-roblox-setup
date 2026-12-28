def rd(f):return dict((l.rsplit('\t',1)) for l in open(f).read().split('\n') if '\t' in l)
a,b=rd('new_paths.txt'),rd('studio_paths.txt')
x=[k for k in b if k not in a];y=[k for k in a if k not in b];z=[(k,a[k],b[k]) for k in a if k in b and a[k]!=b[k]]
print('only in studio',len(x));[print(' ',k,b[k]) for k in sorted(x)[:40]];print('only in new file',len(y));[print(' ',k,a[k]) for k in sorted(y)[:40]];print('count differs',z[:20])
