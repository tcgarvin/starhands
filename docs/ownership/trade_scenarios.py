"""Scenarios for trade_model.py. Run: python3 trade_scenarios.py > trade_results.txt (about eight minutes; also writes trade_series.json, which isn't kept)"""
from trade_model import *
from multiprocessing import Pool
PL=dict(one=lambda d,n:1 if d==0 else 0, fixed20=lambda d,n:20 if d==0 else 0,
 steady=lambda d,n:10 if d==0 else round(10*1.03**d)-n, double=lambda d,n:20 if d in(0,40) else 0,
 leave=lambda d,n:40 if d==0 else(-20 if d==60 else 0), rush=lambda d,n:100 if d==0 else 0)
def series(a):
    name,kw,plan,days=a;s=Sim(0,**kw);s.step(60*86400);rows=[];prev={}
    for d in range(days):
        k=PL[plan](d,len(s.ships))
        for _ in range(max(0,k)):s.add()
        if k<0:
            gone=set(x['id'] for x in s.ships[k:]);s.ships=s.ships[:k]
            s.ev=[e for e in s.ev if not(e[2]=='own' and e[3]['id'] in gone)];heapq.heapify(s.ev)
            for q in s.ports:
                for g in GOODS:s.inb[q][g]=0
            for e in s.ev:
                if e[2] in('own','npc'):
                    for g,n,_ in e[3]['cargo']:s.inb[e[3]['at']][g]+=n
                    b=e[3].get('booked')
                    if b:
                        for g,n in b[0].items():s.inb[e[3]['to']][g]+=n
        w0=sum(x['wait'] for x in s.ships);s.step((61+d)*86400);n=max(1,len(s.ships))
        dn=sum(x['settled']-prev.get(x['id'],0) for x in s.ships);o=prev.get('now',0);prev={x['id']:x['settled'] for x in s.ships};prev['sp']=o;prev['now']=sum(x['surplus'] for x in s.ships)
        mk=[(w['port'],w['out']) for w in s.works];buy=[(q,g) for q in s.ports for g in('fuel','rations','parts') if (q,g) not in mk]
        ix=lambda L:sum(s.price(*z)/s.norm[z[0]][z[1]] for z in L)/len(L)
        sp=sum(x['surplus'] for x in s.ships);rows.append(dict(day=d+1,surplus=(sp-prev.get('sp',0))/n,ships=len(s.ships),net=dn/n,standby=(sum(x['wait'] for x in s.ships)-w0)/86400/n,towns=s.size(),works=s.prod(),buyer=ix(buy),maker=ix(mk)))
    return name,rows
def worth(a):
    n,k,seed=a
    s,_=run(n,days=60,seed=seed,crew=(lambda i:k if i%4==0 else 0))
    c=[x for x in s.ships if x['id']%4==0];o=[x for x in s.ships if x['id']%4] or run(n,days=60,seed=seed)[0].ships
    m=lambda L,f:sum(x[f] for x in L)/len(L)/60
    v=(m(c,'settled')-m(o,'settled'))/m(c,'shifts')
    return dict(ships=n,perleg=k,seed=seed,robots=m(o,'settled'),crewed=m(c,'settled'),shifts=m(c,'shifts'),worth=v,after=m(c,'settled')-32.5*m(c,'shifts'))
def lane(i):
    out=[]
    for sw in(True,False):
        s=Sim(0,look=1. if sw else 0.);s.step(60*86400)
        for _ in range(i+1):s.add()
        x=s.ships[i];s.ships=[x];s.ev=[e for e in s.ev if not(e[2]=='own' and e[3]['id']!=x['id'])];heapq.heapify(s.ev)
        s.step(120*86400);out.append((x['settled']/60,x['wait']/86400/60))
    return LANES[i],out
def thousand(_):return series(('1,000 ships on one day',{},'k',60))
PL['k']=lambda d,n:1000 if d==0 else 0
if __name__=='__main__':
    with Pool(10) as p:
        A=p.imap(worth,[(n,k,sd) for n in(1,8,24,100) for k in(1,3,6) for sd in(1,2)])
        B=p.imap(series,[(f'{pl} seed {sd}',dict(seed=sd),pl,100) for pl in PL if pl!='k' for sd in(1,2)]+[('rush, growth off',dict(grow=False),'rush',100)])
        C=p.map_async(lane,range(len(LANES)),chunksize=1);K=p.map_async(thousand,[0])
        print('WORTH OF A SHIFT TO THE OWNER (60 days, every fourth ship crewed). A rested shift costs 32 CR.')
        for x in A:print('  ships {ships:3} shifts a crossing {perleg} seed {seed}: worth {worth:4.0f} | shifts/day {shifts:4.1f} | owner a day: robots only {robots:5.0f}, crewed, after pay {after:5.0f}'.format(**x))
        out={}
        for k,r in B:
            out[k]=r;print(k)
            for i in range(0,100,10):
                w=r[i:i+10];a=lambda f:sum(x[f] for x in w)/10
                print(f"  days {i+1:3}-{i+10:3} ships {w[-1]['ships']:4} owner a day {a('net'):5.0f} standby {a('standby'):4.0%} towns {a('towns'):6.0f} works {a('works'):6.0f} price at buyers {a('buyer'):.2f} at makers {a('maker'):.2f}")
        print('ONE SHIP, 60 DAYS, BY STARTING LANE: owner a day and standby, changing course when idle / never changing course')
        for l,o in C.get():print(f"  {l[0]:>12} - {l[1]:12} {o[0][0]:5.0f} {o[0][1]:4.0%} / {o[1][0]:5.0f} {o[1][1]:4.0%}")
        k,r=K.get()[0];out[k]=r;print(k)
        for i in range(0,60,10):
            w=r[i:i+10];a=lambda f:sum(x[f] for x in w)/10
            print(f"  days {i+1:3}-{i+10:3} owner a day {a('net'):5.0f} standby {a('standby'):4.0%} towns {a('towns'):6.0f} works {a('works'):6.0f}")
        json.dump(out,open('trade_series.json','w'))
