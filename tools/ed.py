"""ed(path under src, (old, new), ...): exact single replacements."""
R='/home/user/guardian-rising/src/'
def ed(p,*prs):
    s=open(R+p).read()
    for a,b in prs:
        n=s.count(a);assert n==1,(p,n,a[:90]);s=s.replace(a,b)
    open(R+p,'w').write(s)
