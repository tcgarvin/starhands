"""How often a round trip loses money, and what margin covers it. `booked`: sale prices fixed on departure. `open`: cargo is sold at whatever
the price is on arrival. `edge` is the margin a captain wants in the quote before she sails. Robots only, 100 days."""
from trade_model import *
from multiprocessing import Pool
import trade_scenarios as ts
def go(a):
    name,plan,kw=a;s=Sim(0,**kw);s.step(60*86400)
    for d in range(100):
        for _ in range(ts.PL[plan](d,len(s.ships))):s.add()
        s.step((61+d)*86400)
    L=[z for x in s.ships for z in x['log']];life=sum((s.t-x['born'])/86400 for x in s.ships)
    lose=[p for p,c in L if p<0];c=sum(c for _,c in L);q=sorted(p/c for p,c in L)
    return f"{plan:8} {name:22} trips {len(L):6} losing {len(lose)/len(L):4.0%} average loss {sum(lose)/max(1,len(lose)):6.0f} (trip cost {c/len(L):5.0f}) margin on cost: all trips {sum(p for p,_ in L)/c:6.1%}, middle trip {q[len(q)//2]:6.1%}, worst 5% {q[len(q)//20]:6.1%} owner a day {sum(x['settled'] for x in s.ships)/life:5.0f} ships behind {sum(x['settled']<0 for x in s.ships)} of {len(s.ships)} waiting {sum(x['wait'] for x in s.ships)/life/86400:4.0%} towns {s.size():6.0f}"
if __name__=='__main__':
    C=[('booked',dict(lock=True))]+[(f'open, edge {e:.0%}',dict(lock=False,edge=e)) for e in(0,.05,.1,.2)]
    with Pool(8) as p:
        for x in p.imap(go,[(n,pl,k) for pl in('one','fixed20','steady') for n,k in C]):print(x,flush=True)
