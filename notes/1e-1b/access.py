"""Independent checks on actual beneficiaries, routes and the original proxy probe."""
from pathlib import Path
from collections import Counter, defaultdict
from stats import read, lines, ACTIVE, longest
import json
import sys

assert __debug__
logs = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/"evidence"/"logs"


def proxy(name):
    data = lines(logs,name)
    assert data[-2:] == ["ACTIVITY_OK","EXIT 0"]
    by_route = {"silence":[], "rain":[]}
    for line in data:
        if not line.startswith("ACT "):
            continue
        _,wet,tick,raw = line.split(" ",3)
        route = by_route["rain" if int(wet) else "silence"]
        assert len(route)==int(tick)
        people = json.loads(raw)
        assert len(people)==40
        route.append(people)
    for route,frames in by_route.items():
        assert len(frames)==121
        moving = [sum(v[1] for v in frame) for frame in frames[1:]]
        stationary = [v[0][0] for v in zip(*frames[1:]) if not any(row[1] for row in v)]
        print(name, route, "mean moving",round(sum(moving)/120,3),"zero",moving.count(0),"never",stationary)
    return by_route


def audit(name,roster):
    frames, events = read(logs,name)
    ids = list(frames[0])
    formerly_excluded = {i for i,_,_,lane in roster if not lane}
    assert len(formerly_excluded)==28
    assert ids==[v[0] for v in roster]
    meals = defaultdict(list)
    ready = {}
    extras = 0
    activity = Counter()
    for eid,t,kind,actors,targets,parents,action,delta,xy in events:
        if kind=="human.task_completed":
            seat = targets[0]
            if action=="set_table":
                assert seat not in ready and delta=={"extra_place":1}
                ready[seat]=eid
            elif action in ("eat","rest"):
                meals[actors[0]].append(t)
                if "extra_place" in delta:
                    assert action=="eat" and delta["extra_place"]==-1 and ready.pop(seat) in parents
                    extras+=1
        if kind=="human.visit_completed":
            a,b = actors
            assert frames[t][a][4] != frames[t][b][4]
            for i,j in [(a,b),(b,a)]:
                assert frames[t][i][0]=="social" and frames[t][i][5] in parents
                assert frames[t-1][i][3].endswith(str(j))
        if t<=120 and kind in ("island.water_crops","island.tend_crops","human.focus_built","human.field_cancelled"):
            print(name, "outcome", eid, t, kind, actors, targets, parents)
    served = {i for i,ts in meals.items() if min(ts)<=120}
    assert served==set(ids)
    gaps = [(b-a,i,a,b) for i,times in meals.items() for a,b in zip([0]+times,times+[1800])]
    print(name,"service by 120",len(served),"including",len(served&formerly_excluded),"formerly excluded")
    print("  last first service",max((ts[0],i) for i,ts in meals.items()),
          "longest service gap (s, actor, from, through)",max(gaps),"extra settings used",extras,"still ready",len(ready))
    for lo,hi in [(1,120),(121,600),(601,1800),(1,1800)]:
        flat = frames[lo:hi+1]
        idle = max((longest(row[i][0] not in ACTIVE for row in flat),i) for i in ids)
        assert all(row[i][0]!="unknown" for row in flat for i in ids)
        # Fixture regression. A stale proposed story once occupied two
        # neighbors for 1,681 seconds after their last ordinary visit.
        assert idle[0]<120, (name,lo,hi,idle)
        attempts = [(t,i) for t in range(lo,hi+1) for i in ids if frames[t][i][0]=="blocked" and
                    (t%12==0 or frames[t-1][i][0]!="blocked" or t==lo)]
        later = sum(any(t<m<=hi for m in meals[i]) for t,i in attempts)
        print(" ",lo,hi,"max without engagement (s, actor)",idle,"blocked incl carry-in",len(attempts),"then served",later)
    for r in lines(logs,name):
        if r.startswith("VIEW 56 "):
            _,_,i,raw = r.split(" ",3)
            view = json.loads(raw)
            activity[view["evidence"]["title"]]+=1
            if int(i) in (6,7,39):
                print(" ",i,view["evidence"],view["judgment"].replace("\n"," / "))
    assert sum(activity.values())==40
    print(" ",dict(activity))


old = proxy("activity")
new = proxy("activity-village")
for route in ["rain","silence","repeat"]:
    audit("village-"+route, old["rain"][0])
