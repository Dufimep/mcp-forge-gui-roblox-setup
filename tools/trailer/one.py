import sys,json;from comp import *
n,u=sys.argv[1],float(sys.argv[2]);SH=shots.S[n];N=len(json.load(open(T+'rec/%s.json'%SH['rec']))['frames']);i=int(u*(N-1));a=load(T+'out/%s.exr'%n);f=fxload(T+'fx/%s/%04d.bin'%(n,i),800,336);x=finish(merge(a,f),(800,336),**SH.get('grade',{}));save(T+'out/%s_c.png'%n,x);os.remove(T+'fx/%s/%04d.bin'%(n,i))
