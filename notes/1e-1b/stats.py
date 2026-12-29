"""Count elapsed one-second observations. Run on complete survey logs only."""
import gzip
import json
import itertools
from collections import Counter, defaultdict
from pathlib import Path
import sys

ACTIVE = {"work", "travel", "social", "eating", "rest", "sacred"}
COLUMNS = "work travel social eating rest sacred waiting blocked idle unknown".split()
NAMES = {"human.task_completed", "human.visit_completed", "human.claim_shared",
         "island.tend_crops", "island.water_crops", "human.focus_built", "human.focus_visited"}


def lines(folder, name):
    path = folder / (name + ".log")
    if path.exists():
        return path.read_text().splitlines()
    with gzip.open(str(path) + ".gz", "rt") as file:
        return file.read().splitlines()


def read(folder, name):
    data = lines(folder, name)
    assert data[-1] == "EXIT 0" and data[-2].startswith("SURVEY_OK ")
    assert not any("ERROR:" in line or "WARNING:" in line for line in data)
    frames = []
    events = []
    for line in data:
        if line.startswith("SAMPLE "):
            _, t, row = line.split(" ", 2)
            assert int(t) == len(frames)
            frame = {v[0]: v[1:] for v in json.loads(row)}
            assert len(frame) == 40 and (not frames or frame.keys() == frames[0].keys())
            frames.append(frame)
        elif line.startswith("EVENT "):
            events.append(json.loads(line[6:]))
    assert len(frames) == 1801
    assert sum(e[2] == "island.rain" for e in events) == (2 if name.endswith("repeat") else int(name.endswith("rain")))
    if name == "parent-rain":
        assert any(e[:5] == [486, 56, "human.focus_built", [6, 12, 13], [105]] for e in events)
    return frames, events


def longest(values):
    return max([sum(1 for _ in g) for k, g in itertools.groupby(values) if k] or [0])


def measure(frames, events, lo, hi):
    ids = list(frames[0])
    window = frames[lo:hi+1]
    seconds = len(window)
    totals = Counter(v[0] for row in window for v in row.values())
    assert totals.keys() <= set(COLUMNS) and not totals["unknown"]
    active = sum(totals[k] for k in ACTIVE)
    engaged = {i for row in window for i in ids if row[i][0] in ACTIVE}
    still = [i for i in ids if all(row[i][4] == frames[0][i][4] for row in window)]
    counts = [sum(v[0] == "idle" for v in row.values()) for row in window]
    quiet = [t for t in range(lo, hi+1) if not any(v[0] in ACTIVE for v in frames[t].values())]
    idle, actor = max((longest(row[i][0] == "idle" for row in window), i) for i in ids)
    per_home = [Counter() for _ in range(4)]
    attempts = defaultdict(list)
    for t in range(lo, hi+1):
        for i, v in frames[t].items():
            if v[0]=="blocked" and (not t or frames[t-1][i][0]!="blocked" or t%12==0):
                attempts[i].append(t)
    later = sum(any(f[i][0] in ACTIVE for f in frames[t+1:hi+1]) for i in attempts for t in attempts[i])
    decisions = set()
    served = set()
    for eid, t, kind, people, targets, parents, action, change, xy in events:
        if not lo <= t <= hi or kind not in NAMES:
            continue
        for i in people + (targets if kind=="human.claim_shared" else []):
            state, selected, phase, label, pos, decision = frames[t][i]
            assert state in ACTIVE and decision not in decisions, (eid, i, decision, state)
            decisions.add(decision)
            if kind=="human.task_completed":
                assert selected==action and decision in parents and pos==[xy["x_cm"],xy["z_cm"]]
                if action in ("eat","rest"):
                    served.add(i)
                    pressure = change["hunger_bps" if action=="eat" else "energy_bps"]
                    assert pressure["before"] > pressure["after"] >= 0
                else:
                    assert change == {"extra_place":1}
            if kind=="human.visit_completed":
                assert decision in parents and len(people)==2 and state=="social" and selected=="socialize"
                assert change[str(i)]["before"] - change[str(i)]["after"] == 60
            per_home[ids.index(i)//10][action or kind.split(".")[1]]+=1
    return dict(start=lo,end=hi,persons=seconds*40,totals={k:totals[k] for k in COLUMNS},
                active=active,percent=round(100*active/(40*seconds),4),without_rest=round(100*(active-totals["rest"])/(40*seconds),4),
                average=round(active/seconds,3),mean_idle=round(totals["idle"]/seconds,3),peak_idle=max(counts),
                longest_idle=idle,example_actor=actor,participants=len(engaged),inactive=sorted(set(ids)-engaged),
                never_moved=still,home_unengaged=sorted(set(still)-engaged),all_idle=counts.count(40),
                idle_intervals=[[lo+g[0][0],lo+g[-1][0]] for yes,group in
                                itertools.groupby(enumerate(counts), lambda item: item[1]==40)
                                if yes for g in [list(group)]],
                no_engagement=quiet,household_completions=per_home,unique_diners_or_resters=len(served),
                blocked_attempts=sum(map(len,attempts.values())),later_active=later)


def main():
    folder=Path(sys.argv[1])
    results={}
    for name in sys.argv[2:] or ["parent-silence","parent-rain","village-silence","village-rain","village-repeat"]:
        frames,events=read(folder,name)
        results[name]=[measure(frames,events,*w) for w in [(1,120),(121,600),(601,1800),(1,1800),(0,119)]]
    for route in ["silence","rain"]:
        if "village-"+route not in results or "parent-"+route not in results:
            continue
        a,b=results["parent-"+route],results["village-"+route]
        for old,new in zip(a,b):
            assert old["totals"]["idle"]>new["totals"]["idle"] and old["active"]<new["active"]
        assert len(a[0]["home_unengaged"])>len(b[0]["home_unengaged"])
    print(json.dumps(results,indent=2))


if __name__=="__main__":
    main()
