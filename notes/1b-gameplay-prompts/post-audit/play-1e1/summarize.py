import json,collections,statistics,pathlib
stats={}
for line in pathlib.Path("activity.log").read_text().splitlines():
    if not line.startswith("ACT "): continue
    _,route,t,body=line.split(' ',3)
    stats.setdefault(route,[]).append(json.loads(body))
for route,rows in stats.items():
    print("Rain" if route=="1" else "Silence","ticks",len(rows)-1,"lane eligible",sum(row[3] for row in rows[0]))
    people=collections.defaultdict(list)
    moved=[];idle=[];home=[]
    for tick in rows[1:]:
        moved.append(sum(m for i,m,l,k in tick))
        idle.append(sum(l=='At home · idle' for i,m,l,k in tick))
        home.append(sum(l.startswith('At home') for i,m,l,k in tick))
        for i,m,l,k in tick: people[i].append((m,l))
    stationary=[i for i,seq in people.items() if not any(m for m,l in seq)]
    spoke=[i for i in stationary if any(l.startswith("Spoke") for m,l in people[i])]
    at_home=[i for i in stationary if all(l.startswith('At home') for m,l in people[i])]
    print('Never moved',len(stationary),stationary, 'of which spoke',len(spoke),'always at home label',len(at_home))
    for k,s in [('moving',moved),('idle',idle),('at home + idle',home)]:
        print(k, 'avg',round(statistics.mean(s),2), 'peak',max(s),'zero ticks',s.count(0))
    for t in [12,20,30,45,56,60,90,120]:
        if t<len(rows): print(t, 'moving',moved[t-1],'idle',idle[t-1], 'home incl idle',home[t-1])
