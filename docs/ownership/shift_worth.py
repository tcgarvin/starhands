"""What each shift in a session saves and is worth, from ShipStats' formula. Pay shown is today's (39 to 65); the design halves it and keeps half=300."""
import math
TAU=600/math.log(2);R=9;W=dict(helm=.35,engine=.35,electrical=.30)
def leg(ev,d,half=300):
    tau=half/math.log(2);lv={};t=0.;left=d;i=0;ev=sorted(ev)
    dt=5.;f=math.exp(-dt/tau)
    while left>0:
        while i<len(ev) and ev[i][0]<=t:
            lv[ev[i][1]]=min(1,lv.get(ev[i][1],0)+ev[i][2]);i+=1
        s=1+R*sum(W[k.split(':')[0]]*v for k,v in lv.items());left-=s*dt;t+=dt
        for k in lv:lv[k]*=f
    return t-max(0,-left/s)
def rested(m):return max(0,min(1,1-(m-10)/30))
def sess(stations,n,d=9720,start=0,hands=1,half=300,clear=1.):
    ev=[];out=[];base=leg([],d)
    for j in range(n):
        m=j*2/hands; r=rested(m); t=start+120*(j//hands+1)
        T0=leg(ev,d,half)
        if t>=T0:break
        ev.append((t,stations[j%len(stations)]+':0',.17*(.5+.5*r)*clear));T1=leg(ev,d,half)
        pay=39+26*r
        out.append((round(t/60),round(T0-T1),round((T0-T1)/60*11.5),round(pay)))
    return out,base,leg(ev,d,half)
for name,a in dict(solo_rotating=(['helm','engine','electrical'],20),solo_helm=(['helm'],20),solo_elec=(['electrical'],20),late=(['helm','engine','electrical'],4,9720,8400),four=(['helm','engine','electrical','helm'],60,9720,0,4)).items():
    o,b,e=sess(*a);print(name,'leg',b,'->',round(e),'(min, sec saved, worth, pay)');print('  ',o);print('   total worth',sum(x[2] for x in o),'pay',sum(x[3] for x in o),'underwater',sum(x[2]<x[3] for x in o),'of',len(o))
print('--- boosts carry over to the next crossing (modelled as one long flight)')
for name,a in dict(solo_rotating=(['helm','engine','electrical'],30,60000),solo_elec=(['electrical'],20,60000),two=(['helm','engine','electrical'],40,60000,0,2),four=(['helm','engine','electrical'],60,60000,0,4)).items():
    o,b,e=sess(*a);print(name,[(x[0],x[2],x[3],min(x[3],round(.85*x[2]))) for x in o],'worth',sum(x[2] for x in o),'scale',sum(x[3] for x in o),'offer',sum(min(x[3],round(.85*x[2])) for x in o))
