"""Progression model. Islands fall on a wished timeline; purchases follow income; out comes the Chi an island must ask for."""
import math
T={1:.03,3:.35,6:1.5,9:3.4,12:6.5,15:11,18:17,21:25,24:35,27:47,30:61,33:77,36:95,39:115,42:137,45:161}
def when(i):
    ks=sorted(T)
    if i in T:return T[i]
    a=max(k for k in ks if k<i);b=min(k for k in ks if k>i);f=(i-a)/(b-a)
    return T[a]+(T[b]-T[a])*f**1.15
# (needBest, mult, hours of income) of the path
G=[(0,1,0),(1,2,.02),(3,3.2,.12),(5,5,.3),(8,9,.6),(11,16,1),(15,32,1.6),(19,64,2.4),(24,140,3.2),(30,320,4.2),(37,750,5.5),(44,1800,6)]
COIN=[2,8,32,100,330,1200,4000,14e3,48e3,170e3,580e3,2e6,6.8e6,23e6,80e6]
while len(COIN)<45:COIN.append(COIN[-1]*2.15)
B=[(.05,1.5),(.7,2),(2,3),(5.5,4.2),(13,6),(30,9),(62,13),(105,18)] # hours when bought, mult
S=[(.1,4),(1.2,9),(3,18),(6.5,32),(11,60),(18,95),(28,150),(40,230),(60,380),(85,560),(110,800),(140,1150)] # summons total
EYE=[(2,1.5),(5,2.2),(14,3),(30,4.2),(80,6)]
TR=[(0,2),(2,2.6),(5,3.4),(9,4.5),(14,6),(20,8),(27,11),(35,15),(45,20)]
MARK=1.6
def at(tab,t):
    v=1
    for h,m in tab:
        if t>=h:v=m
        elif v>1 or True:break
    return v
def lvl(R):return 25+20*min(R,15)+10*max(0,R-15)
def need(R):return 280*1.05**lvl(R)
def run(mark=MARK,verbose=True):
    t=0;dt=.01;R=0;xp=0;chi=0;best=0;hist=[];peak=0
    own=[None]*12;own[0]=0
    out={}
    while best<45:
        for k,(nb,m,h) in enumerate(G):
            if own[k] is None and best>=nb and (own[k-1] is not None):
                t0=when(nb) if nb else 0
                if t>=max(t0,own[k-1])+h*(1 if k<6 else 1.3):own[k]=t
        k=max(j for j in range(12) if own[j] is not None)
        aw=min(10,1+ (t-own[k])/max(.2,G[k][2]*2.2)*5)
        g=G[k][1]*(1+.12*aw)
        if k: g=max(g,G[k-1][1]*2.2)
        bond=1+.02*min(30,4+t*.8);rank=1+.01*min(120,12*t**.5);gear=1+min(9,.25+.09*best*.9)
        tot=g*bond*rank*gear*at(B,t)*max(1.2,at(S,t))*at(EYE,t)*(1+R)*mark**(best//3)
        tr=max(m for r,m in TR if R>=r)
        inc=tot*3600*dt*(.5*tr*1.9+.5*1.6)
        chi+=inc;xp+=inc
        nxt=when(best+1)
        if t>=nxt:
            best+=1;out[best]=(t,chi,tot,R,k,tr,aw);xp=xp
        elif xp>=need(R) and (nxt-t)>min(.5,(nxt-when(best) if best else 1)*.35):
            R+=1;chi=0;xp=0
        t+=dt
    return out
if __name__=='__main__':
    o=run()
    for i in range(1,46):
        t,chi,tot,R,k,tr,aw=o[i]
        print(f"{i:2d} {t:6.2f}h chi {chi:9.2e} rate {tot:9.2e} reb {R:2d} guard {k+1:2d} train {tr:4.1f} awaken {aw:3.0f} rec {tot*tr*2*3600*.25/.2:9.2e} coins/h {COIN[i-1]*80:9.2e}")
