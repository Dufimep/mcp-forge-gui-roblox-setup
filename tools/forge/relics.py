"""relics.py <part>/<parts> <out dir> [names] [px] | the pictures of the interface: weapons from base.py, everything else below"""
import sys,os;sys.path.insert(0,os.path.dirname(os.path.abspath(__file__)))
import relic,base
from relic import *
def thing(n):
    if n in base.KINDS: return base.picture(n)
    import relic_things as R
    return R.thing(n)
if __name__=='__main__':
    i,n=map(int,sys.argv[1].split('/'));L=sys.argv[3].split(',');px=int(sys.argv[4]) if len(sys.argv)>4 else 128
    for k in L[i::n]:
        try: relic.shoot({k:thing(k)},sys.argv[2],px,max(320,int(px*1.5)),int(os.environ.get('SP','40')))
        except Exception as e:
            import traceback;print('BAD',k,type(e).__name__,e,traceback.format_exc()[-400:],flush=True)
