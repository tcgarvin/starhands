"""Minutes and shifts per crossing for a ship worked nonstop, from ShipStats' boost formula."""
import math
from functools import lru_cache
W=dict(helm=.35,engine=.35,electrical=.30);st=list(W)
@lru_cache(None)
def steady(hands,d,tired=False,mult=80,slow=2,half=300):
    "repeat crossings, boosts frozen at berth; avg minutes and shifts per crossing"
    tau=half/math.log(2);lv={};k=0;T=0;N=0;t=0;out=[]
    for c in range(14):
        left=d*1080*slow;m=0;n=0
        while left>0:
            t+=5;m+=5
            for q in lv:lv[q]*=math.exp(-5/tau)
            if t%120==0:
                for h in range(hands):
                    q=st[k%3];k+=1;lv[q]=min(1,lv.get(q,0)+.17*(.5 if tired else 1));n+=1
            left-=5*(1+(mult-1)*sum(W[q]*v for q,v in lv.items()))
        if c>=4:T+=m;N+=n
    return T/600,N/10
if __name__=='__main__':
    for h in(1,2,4):
        for ti in(False,True):print(h,ti,[tuple(round(v,1) for v in steady(h,d,ti)) for d in(5,10,15)])
