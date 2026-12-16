"""Self-regulating trade economy: design-time model of docs/ownership.
Ports/lanes/works/ships come from the game. Player ships are Drays on two-port runs, trading their own cargo."""
import json,re,math,heapq,random,sys
import os,subprocess
from steady import steady
# the game as it was before this design was built into it
OLD=lambda f:subprocess.check_output(['git','-C',os.path.dirname(os.path.abspath(__file__)),'show','bf8ac54:game/'+f],text=True)
J=json.loads(OLD('data/economy.json')); W=OLD('core/world.gd')
AT={m[0]:(float(m[1]),float(m[2])) for m in re.findall(r'"(\w+)": \{"name": "[^"]+", "kind": "\w+", "at": Vector2\(([-\d.]+), ([-\d.]+)\)',W) if m[0]!='scree'}
LANES=[tuple(x) for x in re.findall(r'\["(\w+)", "(\w+)"\]',W[W.index('const LANES'):W.index('const FIELDS')])]
D=lambda a,b:math.dist(AT[a],AT[b])
NPC=[]
for m in re.finditer(r'"(\w+)": \{"name": "[^"]+", "hull": "(dray|courser)".*?"route": \["(\w+)", "(\w+)"\](.*?)"leg": (\d+), "dwell": (\d+)',W,re.S):
    via=re.findall(r'"(\w+)"',m[5]); via=[v for v in via if v in AT]
    path=[m[3]]+via+[m[4]]
    NPC.append(dict(id=m[1],hold=30 if m[2]=='dray' else 15,a=m[3],b=m[4],d=sum(D(path[i],path[i+1]) for i in range(len(path)-1)),leg=int(m[6]),dwell=int(m[7])))
GOODS=J['order']
P=dict(clock=12.0,npcwear=1.,slack=1.05,slow=2.,mult=80.,wear=.2,npcx=1,money=.5,lift=0.,tired=True,wage=0.,pace=1080,dwell=1200,hold=30,swing=.15,spread=.01,days_stock=10.0,fore=True,eta=.1,k=5.0,es=1.0,ed=1.0,down=.4,
       thin=.0,load=.6,npc_mark=.95,fuel_u=.06,elastic=True,standby=True,grow=True,start=2.,floor=.4,smooth=1.0,cmin=9.5,cmax=30.,mstar=.0,kc=.0,share=1.,gate=.8,look=1.,cship=11.5,lock=False,edge=.0,fish=240,mix=(.8,1.,.6),lot=5,shift=None,raw=dict(ore=110,crops=70,fuel=130),conv=dict(rations=50,parts=150))
def dijkstra(src):
    d={src:0}; q=[(0,src)]
    while q:
        x,u=heapq.heappop(q)
        if x>d[u]:continue
        for a,b in LANES:
            for s,t in((a,b),(b,a)):
                if s==u and x+D(s,t)<d.get(t,1e9): d[t]=x+D(s,t); heapq.heappush(q,(d[t],t))
    return d
DIST={p:dijkstra(p) for p in AT}
class Sim:
    def __init__(s,n=0,seed=1,crew=None,**kw):
        s.p=dict(P,**kw); s.r=random.Random(seed); p=s.p;z=p['money'];p['raw']={k:v*z for k,v in p['raw'].items()};p['conv']={k:v*z for k,v in p['conv'].items()};p['fish']*=z
        p['pace']*=p['slow'];p['shift']=p['shift'] or .17/3*(p['mult']-1)*300/math.log(2);s.refp=600*z;s.reff=220*z;s.sup={}
        # haul cost per crate per map unit for a robot-run Dray, at an average load
        s.leg_cost=lambda d:p['wear']*p['pace']*d/3600*s.refp+p['fuel_u']*d*s.reff
        s.h=lambda d:s.leg_cost(d)/(p['hold']*p['load'])
        s.ports=list(J['ports']); s.works=[]; s.use={}; s.norm={}
        for q in s.ports:
            for w in J['ports'][q]['works']: s.works.append(dict(port=q,out=w['out'],inp=w['in'],K=w['per_day']*p['start'],K0=w['per_day']*p['start']))
            z=J['ports'][q]['use']['rations']*p['start'];s.use[q]=dict(ore=0,crops=0,fuel=p['mix'][0]*z,rations=p['mix'][1]*z,parts=p['mix'][2]*z)
        # size the works to what the towns and the NPC ships' upkeep need
        npc=lambda g:sum(86400/(x['leg']*p['slow']+x['dwell'])*(p['fuel_u']*x['d'] if g=='fuel' else p['npcwear']*p['wear']*x['leg']*p['slow']/3600 if g=='parts' else 0) for x in NPC*p['npcx'])
        need={g:sum(u[g] for u in s.use.values())+npc(g) for g in GOODS};s.npcneed=npc('parts')
        for g in('parts','rations','ore','crops','fuel'):
            W_=[w for w in s.works if w['out']==g];tot=sum(w['K'] for w in W_);f=p['slack']*need[g]/tot
            for w in W_:
                w['K']*=f;w['K0']=w['K']
                for i_,n_ in w['inp'].items():need[i_]+=n_*w['K']
        s.use0={q:dict(u) for q,u in s.use.items()}
        for _ in range(30):
            s.norms();s.refp=sum(s.norm[q]['parts'] for q in s.ports)/10;s.reff=sum(s.norm[q]['fuel'] for q in s.ports)/10
        s.S={};s.T={};s.inb={}
        for q in s.ports:
            s.S[q]={};s.T[q]={};s.inb[q]={g:0 for g in GOODS}
        s.targets();s.eats()
        s.clk={}
        for a,b in LANES:s.clk[(a,b)]=s.clk[(b,a)]=p.get('cship',p['clock'])
        s.marg={}
        s.ema={};s.util={};s.served={}
        for q in s.ports:
            for g in GOODS:s.S[q][g]=s.T[q][g]*1.0;s.ema[(q,g)]=s.norm[q][g]
        s.took={};s.legs=[];s.hands=lambda x,t:0;s.t=0;s.ev=[];s.seq=0;s.ships=[];s.hist=[];s.hauled=0;s.npc_hauled=0;s.burn=0
        for i,x in enumerate(NPC*p['npcx']): x=dict(x,leg=x['leg']*p['slow']);s.push(s.r.random()*(x['leg']+x['dwell']),'npc',dict(x,at=x['a'],to=x['b'],cargo=[]))
        s.crew=crew or (lambda i:0)
        for i in range(n): s.add()
        s.push(3600,'hour',None)
    def add(s):
        i=len(s.ships); l=LANES[i%len(LANES)]
        x=dict(id=i,a=l[0],b=l[1],at=l[0],to=l[1],cargo=[],net=0.,gross=0.,cost=0.,legs=0,wait=0,born=s.t,shifts=0,log=[],lastc=0,lastk=0,sold=0,trip=0.,saved=0.,tc=0.,surp=0.,settled=0.,surplus=0.,robot=0.,half=0,tk=0,fee=0.,booked=None)
        s.ships.append(x); s.push(s.t+s.r.random()*9000,'own',x)
    def fee(s,profit,flown):
        "What the robots keep of a round trip, judged at robot speed: time saved by hands is always the owner's. Robots charge (1-share) of the surplus on the part they flew; `flown` is the part of the trip's time hands saved. With sales booked, a losing trip costs the owner nothing; in the open market (lock=False) the robots carry the same part of a loss as of a profit."
        if profit<0 and s.p['lock']:return profit
        return profit*(1-s.p['share'])*(1-flown)
    def push(s,t,k,x): s.seq+=1; heapq.heappush(s.ev,(t,s.seq,k,x))
    def norms(s):
        "Cost-plus norms: what each good should cost where, if a robot-run Dray carries it for its running cost plus a thin margin."
        p=s.p; m=1+p['thin']
        made=lambda g:[w['port'] for w in s.works if w['out']==g]
        mk={}; land={}
        def landing(g):
            for q in s.ports: land[(q,g)]=min(mk[(o,g)]+(0 if o==q else s.path_cost(o,q)*m) for o in made(g))
        for g in('ore','crops','fuel'):
            for o in made(g): mk[(o,g)]=p['raw'][g]
            landing(g)
        for g in('rations','parts'):
            for w in s.works:
                if w['out']==g: mk[(w['port'],g)]=sum(land[(w['port'],i)]*n for i,n in w['inp'].items())+p['conv'][g] if w['inp'] else p['fish']
            landing(g)
        for q in s.ports: s.norm[q]={g:(mk[(q,g)] if (q,g) in mk else land[(q,g)]) for g in GOODS}
        for w in s.works:
            w['VA0']=s.norm[w['port']][w['out']]-sum(s.norm[w['port']][i]*n for i,n in w['inp'].items())
    def path_cost(s,o,q):
        return s.leg_cost(DIST[o][q])/(s.p['hold']*s.p['load'])
    def flow(s,q,g):
        f=s.use[q][g]+s.sup.get((q,g),0)
        for w in s.works:
            if w['port']==q:
                if w['out']==g:f=max(f,w['K'])
                f+=w['inp'].get(g,0)*w['K']
        return f
    def targets(s):
        for q in s.ports:
            for g in GOODS: s.T[q][g]=max(30.,s.p['days_stock']*s.flow(q,g))
    def eats(s):
        s.eat={(q,g):s.use[q][g]+s.sup.get((q,g),0)+sum(w['inp'].get(g,0)*w['K'] for w in s.works if w['port']==q)-sum(w['K'] for w in s.works if w['port']==q and w['out']==g) for q in s.ports for g in GOODS}
    def price(s,q,g,S=None):
        S=s.S[q][g] if S is None else S
        return s.norm[q][g]*(1+s.p['swing']*max(-1,min(1,1-S/s.T[q][g])))
    def best(s,a,b,cap,floor=0.,npc=False):
        "Fill a hold in lots of 5 with whatever earns most per crate, walking both price curves and counting cargo already inbound."
        Sa=dict(s.S[a]);Sb={g:s.S[b][g]+s.inb[b][g] for g in GOODS};out={};tot=0;sp=s.p['spread']
        if s.p['fore']:
            h=(s.p['pace']*D(a,b)+s.p['dwell'])/86400 if (a,b) in s.clk else 0.1
            for g in GOODS:Sb[g]-=h*s.eat[(b,g)];L=s.p['lot']
        while cap>0:
            bg=None;bm=floor
            for g in GOODS:
                if Sa[g]-L<.25*s.T[a][g] or Sb[g]>2.2*s.T[b][g]:continue
                mg=s.price(b,g,Sb[g]+L/2)*(1-sp)-s.price(a,g,Sa[g]-L/2)*(1+sp)
                if mg>bm:bm=mg;bg=g
            if bg is None:break
            Sa[bg]-=L;Sb[bg]+=L;out[bg]=out.get(bg,0)+L;tot+=bm*L;cap-=L
        return out,tot
    def unload(s,x):
        rev=0
        for g,n,paid in x['cargo']:
            q=x['at'];pr=s.price(q,g,s.S[q][g]+n/2)*(1-s.p['spread']);s.S[q][g]+=n;s.inb[q][g]-=n;rev+=pr*n-paid
        x['cargo']=[];return rev
    def loadup(s,x,a,b,ld):
        for g,n in ld.items():
            pr=s.price(a,g,s.S[a][g]-n/2)*(1+s.p['spread']);s.S[a][g]-=n;s.inb[b][g]+=n;x['cargo'].append((g,n,pr*n))
    def cost(s,a,d,save=0):
        "Fuel by distance, parts by hours under way, at this port's prices."
        return s.price(a,'fuel')*s.p['fuel_u']*d+s.price(a,'parts')*s.p['wear']*(s.p['pace']*d-save)/3600
    def fuel(s,a,d,save=0):
        c=s.cost(a,d,save)
        for g,n in(('fuel',s.p['fuel_u']*d),('parts',s.p['wear']*(s.p['pace']*d-save)/3600)):
            s.S[a][g]=max(0,s.S[a][g]-n);s.took[(a,g)]=s.took.get((a,g),0)+n
        s.burn+=c;return c
    def step(s,until):
        while s.ev and s.ev[0][0]<=until:
            t,_,k,x=heapq.heappop(s.ev);s.t=t
            if k=='hour':s.hour();s.push(t+3600,'hour',None)
            elif k=='npc':
                s.unload(x);a,b=x['at'],x['to']
                floor=s.path_cost(a,b)*s.p['npc_mark'] if len(x)else 0
                ld,_=s.best(a,b,x['hold'],floor);s.loadup(x,a,b,ld);s.fuel(a,x['d'],(s.p['pace']*x['d']-x['leg']*s.p['npcwear']));n=sum(ld.values());s.npc_hauled+=n*x['d']
                x['at'],x['to']=b,a;s.push(t+x['leg']+x['dwell'],'npc',x)
            else:
                d=D(x['at'],x['to'])
                if x['lastc']:
                    r=s.unload(x)
                    if s.p['lock']:r=x['sold']
                    x['net']+=r;x['gross']+=r;pr=r-x['lastc'];s.legs.append((s.t,x['id'])+x['pend']+(r,x['lastc'],d))
                    x['trip']+=pr;x['tc']+=x['lastc'];x['tk']+=x['lastk'];x['half']+=1;x['lastc']=0
                    if x['half']==2:
                        fee=s.fee(x['trip']-x['saved'],x['saved']/x['robot']);x['net']-=fee;x['fee']+=fee;x['settled']+=x['trip']-fee;x['surp']=x['trip']-x['saved'];x['surplus']+=x['trip']-x['saved'];x['saved']=x['robot']=0
                        x['log'].append((x['surp'],x['tc']));x['surp']=x['tc']=0;x['trip']=0;x['half']=0;x['tk']=0
                a,b=x['at'],x['to'];bk=x['booked'];x['booked']=None
                if bk:ld,out=bk;back=1e9
                else:ld,out=s.best(a,b,s.p['hold']);bl,back=s.best(b,a,s.p['hold'])
                ck=1;c=(s.cost(a,d)+s.cost(b,d))/2;hn=s.hands(x,t);sv=0;sh=0;dw=s.p['dwell']
                if hn:
                    mn,sh=steady(hn,round(d,1),s.p['tired']);sv=s.p['pace']*d-mn*60
                    if s.p['lift']:
                        rate=1+hn*s.p['lift']*(.5 if s.p['tired'] else 1)/2;lm=s.p['dwell']/60/rate;dw=lm*60;sh+=hn*lm/2
                    c=(s.cost(a,d,sv)+s.cost(b,d,sv))/2+sh*s.p['wage']
                if s.p['standby'] and out+back<2*c*(1+s.p['edge']):
                    x['wait']+=3600
                    if s.r.random()<s.p['look']/12 if x['wait']<1 else s.p['look']/6:s.switch(x)
                    s.push(t+(600 if hn else 3600),'own',x);continue
                if bk:    # reserved when she left home: goods already off the shelf, sale already counted as inbound
                    for g,q in ld.items():x['cargo'].append((g,q,0))
                else:
                    s.loadup(x,a,b,ld)
                    if s.p['lock']:x['booked']=(bl,back)
                    for g,q in bl.items() if s.p['lock'] else ():s.S[b][g]-=q;s.inb[a][g]+=q
                save=sv if hn else min((1-1.5/s.p['mult'])*s.p['pace']*d,s.crew(x['id'])*s.p['shift']);x['pend']=(hn,sh)
                T=s.p['pace']*d+dw-save
                c0=s.cost(a,d);cc=s.fuel(a,d,save);x['net']-=cc;x['cost']+=cc;x['saved']+=c0-cc;x['robot']+=c0;x['legs']+=1;x['lastc']=cc;x['lastk']=s.crew(x['id']);x['sold']=out;x['shifts']+=s.crew(x['id'])
                s.hauled+=sum(ld.values())*d;x['at'],x['to']=b,a
                s.push(t+T,'own',x)
        s.t=until
    def switch(s,x):
        "An owner (or a restless captain) looks at the opportunities panel and changes course to the best run out of here."
        a=x['at'];o=[]
        for l in LANES:
            if a in l:
                b=l[0] if l[1]==a else l[1];d=D(a,b)
                o.append(((s.best(a,b,30)[1]+s.best(b,a,30)[1])/(s.cost(a,d)+s.cost(b,d)),b))
        x['a'],x['b'],x['to']=a,max(o)[1],max(o)[1]
    def hour(s):
        p=s.p;H=s.leg_cost(8.5)/p['hold']
        for k in sorted(set(s.took)|set(s.sup)):s.sup[k]=s.sup.get(k,0)+(s.took.get(k,0)*24-s.sup.get(k,0))/72
        s.took={}
        for w in s.works:
            q,g=w['port'],w['out'];S,T=s.S[q][g],s.T[q][g];u=1 if S<=T else max(0,(3*T-S)/(2*T))
            va=s.price(q,g)-sum(s.price(q,i)*k for i,k in w['inp'].items())
            n=w['K']/24*u*max(0,min(2,1+p['es']*(va-w['VA0'])/H))
            for i,k in w['inp'].items():n=min(n,s.S[q][i]/k)
            for i,k in w['inp'].items():s.S[q][i]-=n*k
            s.S[q][g]+=n;z=id(w);s.util[z]=s.util.get(z,1.)+(min(1,n*24/w['K'])-s.util.get(z,1.))/72
        for q in s.ports:
            for g in GOODS:
                n=s.use[q][g]/24*math.exp(-p['ed']*(s.price(q,g)-s.norm[q][g])/H);z=min(1,s.S[q][g]/n) if n>0 else 1;s.served[(q,g)]=s.served.get((q,g),1.)+(z-s.served.get((q,g),1.))/72;s.S[q][g]=max(0,s.S[q][g]-n)
        a=1/(24*p['smooth'])
        for q in s.ports:
            for g in GOODS:s.ema[(q,g)]+=a*(s.price(q,g)-s.ema[(q,g)])
        if p['grow']:
            c=lambda z:max(-1,min(1,z));H=s.leg_cost(8.5)/p['hold']
            for q in s.ports:
                u=s.use[q];tot=sum(u.values())
                sig=sum(u[g]*(s.norm[q][g]-s.ema[(q,g)]) for g in GOODS)/tot/H
                f=c(p['k']*sig);f=min(f,0) if min(s.served[(q,g)] for g in GOODS if u[g]>0)<p['gate'] else f;f=math.exp(p['eta']/24*(f if f>0 else f*p['down']))
                for g in GOODS:u[g]=max(s.use0[q][g]*p['floor'],u[g]*f)
            for w in s.works:
                q=w['port'];va=s.ema[(q,w['out'])]-sum(s.ema[(q,i)]*n for i,n in w['inp'].items())
                f=c(p['k']*(va-w['VA0'])/H);f=min(f,0) if s.util[id(w)]<p['gate'] else f;w['K']=max(w['K0']*p['floor'],w['K']*math.exp(p['eta']/24*(f if f>0 else f*p['down'])))
        s.targets();s.eats()
    def size(s):return sum(sum(u.values()) for u in s.use.values())
    def prod(s):return sum(w['K'] for w in s.works)
def run(n,days=90,warm=60,**kw):
    s=Sim(0,**kw);s.step(warm*86400)
    for i in range(n):s.add()
    rows=[]
    prev=[0]*n
    for d in range(days):
        s.step((warm+d+1)*86400);net=[x['net'] for x in s.ships];dn=[a-b for a,b in zip(net,prev)];prev=net
        rows.append((d+1,sum(dn)/max(1,n),s.size(),s.prod(),s.hauled,s.npc_hauled,sum(s.clk.values())/len(s.clk)));s.hauled=s.npc_hauled=0
    return s,rows
if __name__=='__main__':
    print(len(AT),'ports',len(LANES),'lanes',len(NPC),'npc; npc cap crate-units/day',round(sum(86400/(x['leg']+x['dwell'])*x['hold']*x['d'] for x in NPC)), 'dray',round(86400/(1080*9+1200)*30*9))
    s=Sim(0)
    for q in s.ports:print(q,{g:round(v) for g,v in s.norm[q].items()})
    for n in(1,20,100):
        s,r=run(n)
        for d,net,z,k,h,nh in r:
            if d in(1,5,10,20,30,45,60,75,90):print(f'n={n} day {d:3} net/ship {net:7.0f} use {z:6.0f} make {k:6.0f} player cu {h:7.0f} npc cu {nh:7.0f}')
        g=sum(x['gross'] for x in s.ships)/n/90;w=sum(x['wait'] for x in s.ships)/n/90/86400
        print('  gross/day',round(g),'standby',round(w,2),'neg ships',sum(x['net']<0 for x in s.ships))
