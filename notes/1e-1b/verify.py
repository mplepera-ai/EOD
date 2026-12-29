"""Verify exact routes, reloads, frame accounting and the retained evidence."""
import json
import re
import sys
from pathlib import Path
from stats import lines,read,measure
from paths import route

LOGS=Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/"evidence"/"logs"
assert __debug__
MARKS=[0,2,5,7,20,24,28,33,56,108,300,600,1800]
MATCHED=[0,20,56,108,109,110,111,120,300,600,1800]
ROUTE=re.compile(r'^ROUTE (\d+) events=(\d+) ledger=([a-f0-9]{64}) rng=([a-f0-9]{64}) spell=([a-f0-9]{64}) authority=([a-f0-9]{64})$')


def run(name,marker):
    data=lines(LOGS,name)
    assert data[-1]=="EXIT 0" and data[-2].startswith(marker), name
    assert not any(re.search("ERROR:|WARNING:|Assertion failed|FAIL:|FATAL",r) for r in data),name
    return data


def rows(data,tag):
    return [r for r in data if r.split(" ",1)[0]==tag]


def one(data,tag):
    items=rows(data,tag)
    assert len(items)==1,(tag,len(items))
    return items[0]


def routes(data):
    result={}
    for line in rows(data,"ROUTE"):
        row=ROUTE.fullmatch(line)
        assert row,line
        t=int(row[1])
        assert t not in result
        result[t]=line
    return result


def live(name,control):
    fast=name=="life-fast"
    data=run(name,"LIVE_OK Fast 108" if fast else "LIVE_OK 1x 1800")
    tick=previous=0
    worst=credit=debt=stalls=0
    for i,line in enumerate(rows(data,"F"),1):
        _,n,stamp,gap,mark,pending,steps,sim,last,admitted,behind,visible=line.split()
        dt=int(gap)
        assert int(n)==i and int(stamp)==previous+dt and 0<=int(steps)<=4
        assert int(mark)==tick+int(steps) and behind==visible
        assert int(admitted)==int(mark)*1000000+round(float(pending)*1e6) and int(admitted)>=credit
        worst=max(worst,dt)
        debt=max(float(pending),debt)
        stalls+=int(dt>=500000)
        previous,tick,credit=int(stamp),int(mark),int(admitted)
    end=one(data,"END").split()
    deadline=one(data,"DEADLINE").split()
    stop=one(data,"STOP").split()
    assert [tick,int(last),previous,i]==[int(n) for n in end[1:5]]
    assert int(stop[1])==tick*1000000+round(1e6*float(stop[2]))
    assert int(deadline[2])>=(27 if fast else 1800)*1000000
    assert tick in (range(108,112) if fast else [1800])
    assert routes(data)=={tick:control[tick]}
    if not fast:
        assert one(data,"RAIN").startswith("RAIN 20 ") and len(rows(data,"CLOSE"))==len(rows(data,"INSPECT"))==3
    print(name,"committed",tick,"draws",i,"last commit us",last,"elapsed us",previous,"admitted us",credit,
          "stop",stop[1:],"worst gap us",worst,"gaps >=500 ms",stalls,"max pending",debt)


def match(name,baseline):
    control={}
    for view,rate in [("plain","Fast"),("inspect","Fast"),("inspect","1x")]:
        data=run(f"{name}-{view}-{rate}","PAIRED_OK ")
        actual=routes(data)
        if view=="inspect": assert len(rows(data,"READ"))==len(MATCHED)
        assert list(actual)==MATCHED
        assert all(actual[t]==line for t,line in baseline.items()), (name,view,rate)
        assert not control or control==actual
        control=actual
    write=run(name+"-write","MATRIX_OK ")
    load=run(name+"-read","MATRIX_OK ")
    assert rows(write,"HASH")==rows(load,"HASH") and rows(write,"CONTINUE")==rows(load,"CONTINUE")
    assert [int(r.split()[1]) for r in rows(write,"CONTINUE")]==MARKS
    assert [int(r.split()[1]) for r in rows(write,"SAVE")]==MARKS
    hashes=[json.loads(r[5:]) for r in rows(write,"HASH")]
    assert [h["tick"] for h in hashes]==MARKS
    for h in hashes:
        t=h["tick"]
        if t in control:
            expect="ROUTE {tick} events={events} ledger={ledger} rng={rng} spell={spell} authority={authority}".format(**h)
            assert control[t]==expect,(t,expect,control[t])
    limit=run(name+"-limit","LIMIT_OK ")
    assert int(rows(limit,"SIZE")[-1].split()[2])>16777216
    assert all(int(r.split()[2])<=16777216 for r in rows(limit,"SIZE")[:-1])
    print(name,"three matched view runs, 13 exact restorations and continuations",rows(write,"SAVE")[-1],one(limit,"LIMIT_OK"))
    live("life-desktop" if name=="rain" else "life-fast",control)
    return control


def main():
    results={}
    for name in ["parent-silence","parent-rain","village-silence","village-rain","village-repeat"]:
        frames,events=read(LOGS,name)
        results[name]=[measure(frames,events,*w) for w in [(1,120),(121,600),(601,1800),(1,1800),(0,119)]]
        if name.startswith("village"):
            assert all(m["participants"]==40 for m in results[name]), name
            assert max(measurement["longest_idle"] for measurement in results[name])<120
            print(name,"moving segments / distinct",*route(frames))
        print(name,[(m["percent"],m["without_rest"],m["participants"]) for m in results[name]])
    for name in ["rain","silence"]:
        for a,b in zip(results["parent-"+name],results["village-"+name]):
            assert a["totals"]["idle"]>b["totals"]["idle"] and a["active"]<b["active"]
        assert results["parent-"+name][0]["home_unengaged"] and not results["village-"+name][0]["inactive"]
        baseline=routes(lines(LOGS,"village-"+name))
        assert list(baseline)==[0,20,56,108,120,300,600,1800]
        control=match(name,baseline)
        if name=="rain":
            for build in ["regular","stripped"]:
                digest=one(run(build,"START_OK "),"START_OK").split()[1]
                assert control[56].endswith("authority="+digest)
            for size in ["small","tablet"]:
                assert routes(run("render-"+size,"RENDER_OK "))=={56:control[56]}
        else:
            for view,marker in [("render-normal","RENDER_OK "),("close","DETAIL_OK "),("after","FILM_OK")]:
                assert routes(run(view,marker))=={120:control[120]}
            assert routes(run("prior","FILM_OK"))=={120:routes(lines(LOGS,"parent-silence"))[120]}
    for key in ["actions","power","interrupt"]:
        run("render-"+key,"RENDER_OK ")
    for key in ["after","prior"]:
        assert rows(lines(LOGS,key),"FILM")==[f"FILM {i*100} {i*10}" for i in range(13)]
    for key in ["first-final","logic2"]:
        print(run(key,"FIRST_OK " if key=="first-final" else "LOGIC_OK ")[-2])
    print("VILLAGE_VERIFIED")


if __name__=="__main__":
    main()
