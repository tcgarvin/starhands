"""Margins when everyone aboard loads cargo in port. lift is the robot minutes of loading a rested shift takes off (a tired one half); the game's
12-crate Hoist shift takes 4 off a Dray's 20, so lift 8 with tired hands matches it. wage is averaged over all hands, the owner unpaid."""
from trade_model import *
from multiprocessing import Pool
PL=dict(one=lambda d,n:1 if d==0 else 0,fixed20=lambda d,n:20 if d==0 else 0,steady=lambda d,n:10 if d==0 else round(10*1.03**d)-n)
def go(a):
    plan,h,hrs,wage,sd,tired,lift=a;s=Sim(0,seed=sd,wage=wage,tired=tired,lift=lift);s.step(60*86400)
    s.hands=lambda x,t:h if x['id']%4==0 and (t/3600)%24<hrs else 0
    for d in range(100):
        for _ in range(PL[plan](d,len(s.ships))):s.add()
        s.step((61+d)*86400)
    L=[l for l in s.legs if l[1]%4==0 and l[2]==h]
    days=sum((s.t-x['born'])/86400 for x in s.ships if x['id']%4==0)
    return a,L,days,len({l[1] for l in L})
def row(R):
    L=[l for _,q,_,_ in R for l in q];days=sum(r[2] for r in R);a=R[0][0];w=a[3]
    E=sum(l[4] for l in L);U=sum(l[5] for l in L);sh=sum(l[3] for l in L);W=sh*w;n=len(L)
    # pair into round trips by ship
    by={}
    for r in R:
        for l in r[1]:by.setdefault((r[0][4],l[1]),[]).append(l)
    P=[(x[i],x[i+1]) for x in by.values() for i in range(0,len(x)-1,2)]
    lose=sum(1 for p in P if sum(l[4]-l[5]-l[3]*w for l in p)<0)/max(1,len(P))
    ms=[ (r[0][4],round(sum(l[4]-l[5]-l[3]*w for l in r[1])/max(1,sum(l[5]+l[3]*w for l in r[1])),2)) for r in R]
    hr=a[2]*days
    return f"{a[0]:8} hands {a[1]} {a[2]:2}h/day wage {w:4} tired {a[5]!s:5}: round trips {n/2/days:5.1f}/d | per round trip earned {E/n*2:6.0f} upkeep {U/n*2:5.0f} wages {W/n*2:5.0f} left {(E-U-W)/n*2:6.0f} shifts {sh/n*2:4.0f} | margin {(E-U-W)/(U+W):7.0%} | losing {lose:4.0%} | per hour {(E-U-W)/hr:6.0f} | per shift {(E-U-W)/max(1,sh):5.1f} seeds {ms}"
if __name__=='__main__':
    C=[(pl,h,24,w,True,lf) for pl in('steady','fixed20') for lf in(0.,4.,8.) for h,w in((1,0.),(2,6.),(4,9.),(2,12.),(4,12.))]
    J=[(pl,h,hrs,w,sd,ti,lf) for pl,h,hrs,w,ti,lf in C for sd in(1,2)]
    with Pool(10) as p:
        B=[]
        for r in p.imap(go,J):
            B.append(r)
            if len(B)==2:print('lift',r[0][6],row(B)[:250]);B=[]
