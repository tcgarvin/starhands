"""What an owner keeps at each pay rate when hired hands work her ship nonstop (a quarter of ships crewed). Pay is CR a shift.
About twelve minutes for everything; name worlds to run as arguments, or world:hands:rested."""
import sys
from full_time import *
if __name__=='__main__':
    C=[(pl,h,24,float(w)*(1 if ti else 2),ti) for pl in('fixed20','steady') for ti in(True,False) for h in(1,2,4) for w in(4,8,12,14,16,18,20,22,26)]
    if sys.argv[1:]:C=[c for c in C if c[0] in sys.argv or f"{c[0]}:{c[1]}:{'tired' if c[4] else 'rested'}" in sys.argv]
    with Pool(10) as p:
        B=[]
        for r in p.imap(go,[(pl,h,hrs,w,sd,ti) for pl,h,hrs,w,ti in C for sd in(1,2,3)]):
            B.append(r)
            if len(B)==3:
                L=[l for q in B for l in q[1]];days=sum(q[2] for q in B);w=B[0][0][3];E=sum(l[4] for l in L);U=sum(l[5] for l in L);sh=sum(l[3] for l in L) or 1;k=E-U-sh*w
                print(f"{B[0][0][0]:8} hands {B[0][0][1]} {'tired ' if B[0][0][5] else 'rested'} pay {w:4.0f}: trips/d {len(L)/2/days:5.1f} margin {k/(U+sh*w):6.1%} owner/hour {k/24/days:6.1f} owner/trip {2*k/max(1,len(L)):5.0f} worth a shift {(E-U)/sh:5.1f} hand/hour {sh*w/24/days/B[0][0][1]:5.0f}",flush=True);B=[]
