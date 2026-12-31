"""Review real card transcripts and independently enumerate decision evidence."""
from pathlib import Path
import json
import re
import sys

if not __debug__:
    raise SystemExit("Enable assertions")
ENGINE = "Godot Engine v4.7.2.stable.official.ed1daf0bf"
EXPECTED = {"silence": (5464, 811, 1306, 0), "rain": (5510, 834, 1307, 1)}
SAW = "Saw wilting crops at West Ridge."


def log(path, marker):
    assert path.is_file(), f"missing {path.name}"
    lines = path.read_text().splitlines()
    assert lines[0].startswith(ENGINE) and lines[-1] == "EXIT 0", path
    assert not any(re.search(r"ERROR:|WARNING:|Assertion failed|FATAL|FAIL", row) for row in lines), path
    assert sum(r.startswith(marker.split()[0]) for r in lines)==1, "missing or duplicate terminal"
    assert lines[-2] == marker, "incorrect terminal "+path.name
    return lines


def census(root, phase, route):
    total, below, low, multi = EXPECTED[route]
    rows = log(root / f"{phase}-{route}.log", f"CENSUS_OK {route} {total}")
    records = [json.loads(r[4:]) for r in rows if r.startswith("ROW ")]
    ids = [r[0] for r in records]
    assert len(ids) == len(set(ids)), "duplicate decision"
    assert len(ids) == total, "missing row"
    ledger, = [json.loads(r[4:]) for r in rows if r.startswith("IDS ")]
    assert ledger == ids == sorted(ids), "decision order"
    counts = (len(records), sum(h<1000 and "Hungry" in w for _,_,_,h,_,_,_,w,_ in records),
              sum("Hungry" in w and "Hunger then · low" in w for *_,w,_ in records),
              sum(len(r[4])>1 for r in records))
    if phase == "after":
        for event, tick, actor, hunger, jobs, action, chapter, why, person in records:
            assert not re.search(r"\bhungry\b", why+person, re.I), f"hunger {event}"
            assert not re.search("priority|deserv|every seat|table full|preferred", why+person, re.I), "allocation"
            if not jobs:
                assert "No task was offered. No recorded cause." in why
            elif action == "idle":
                assert "No task was accepted. No recorded cause." in why and "Only task offered" in why
            if action == "eat":
                assert "A meal was offered." in why
            if action == "set_table":
                assert "Only task offered · Set another place" in why and "No meal was offered." in why
            if "Hunger then" in why:
                band = "urgent" if hunger>=7500 else "raised" if hunger>=3500 else "low"
                assert f"Hunger then · {band}." in why, (event,hunger)
            if event == 46:
                assert (tick,actor,hunger,jobs)==(0,6,1300,["set_table"]) and "Hunger then · low." in why
            if route=="silence" and event==219:
                assert (tick,actor,hunger,jobs)==(24,26,540,[])
    assert counts == (EXPECTED[route] if phase=="before" else (total,0,0,multi)), counts
    return counts, records


def transcript(path):
    phase, viewport, mode = path.stem.split("-")
    counts = {"640x360": (9497,13472), "832x468": (4924,5166), "1280x720": (4924,5166)}
    checks = counts[viewport][("normal","large").index(mode)]
    rows = log(path, f"CARDS_OK {phase} {mode} {checks}")
    cards = [r.split(" ",2) for r in rows if r.startswith("CARD ")]
    assert [k for _,k,_ in cards] == ["juniper","fetch","back","belief-back","una","idle","alder","setting"]
    data = {label:json.loads(value) for _,label,value in cards}
    for title, actor, decision, tick, previous, card, why in (
        ("Juniper", 15, 211, 24, 119, "juniper", "fetch"),
        ("Sage", 26, 219, 24, 127, "una", "idle"),
        ("Alder", 6, 46, 0, None, "alder", "setting"),
    ):
        for key in (card, why):
            row = data[key]
            assert (row["card"]["title"],row["actor"],row["decision"],row["tick"]) == (title,actor,decision,tick), key+" identity"
        assert data[card]["links"] == {"why":["why",actor,decision],"beliefs":["beliefs",actor,0]}, card+" links"
        older = {"older":["why",actor,previous]} if previous else {}
        assert data[why]["links"] == older, why+" history link"
    return data


def hunger(cards):
    for key in ("una","idle","alder","setting"):
        assert "Hungry" not in cards[key]["card"]["copy"], f"false hunger {key}"
    assert "Hunger then · low" in cards["setting"]["card"]["copy"]
    assert "No recorded cause." in cards["idle"]["card"]["copy"]


def order(cards):
    assert SAW in cards["juniper"]["card"]["copy"], "missing observation"
    assert cards["juniper"]==cards["back"]==cards["belief-back"], "order dependence"


def red(path):
    cards = transcript(path)
    for check in (hunger,order):
        try:
            check(cards)
        except AssertionError as error:
            print("DEFECT", error)
        else:
            raise AssertionError("failed to reproduce "+check.__name__)
    print("RED both defects reproduced")
    return 1


if __name__=="__main__" and sys.argv[1]=="red":
    raise SystemExit(red(Path(sys.argv[2])))


def payload(rows, start):
    value, = [json.loads(r[len(start):]) for r in rows if r.startswith(start)]
    return value


def compare(root):
    def neutral(text):
        return (text.replace(" Hungry, with no meal offered.", "")
                    .replace("Hungry. No meal was offered.", "No meal was offered.")
                    .replace("Hungry · meal table next", "Meal table next"))
    for route in EXPECTED:
        old, original = census(root, "before", route)
        new, corrected = census(root, "after", route)
        for a, b in zip(original, corrected):
            assert a[:7] == b[:7], f"decision facts {route} {b[0]}"
            # These probes call Why first, so even the old person card is warm.
            assert list(map(neutral, a[7:])) == b[7:], f"unexpected explanation {route} {b[0]}"
        if route == "rain":
            assert [r[0] for r in corrected if r[4] and r[5]=="idle"] == [675]
            fern, = [r for r in corrected if len(r[4]) > 1]
            assert fern[:3]==[751,96,11] and fern[4]==["pray","socialize"]
            assert "Pray 18, Talk with Gale 20. Sociability lifted conversation from 18 to 20." in fern[7]
        print(route, old, "->", new, "facts and all other wording identical")


def pages(root):
    from collections import Counter
    def read(phase, marker, total):
        rows = log(root/f"{phase}-breaks.log",marker)
        data = [json.loads(r[6:]) for r in rows if r.startswith("PAGES ")]
        assert len(data)==1119 and sum(r[2] for r in data)==total
        return data
    parent = read("before","FIT_OK 447077 pages 2522",2522)
    candidate = read("after","FIT_OK 439531 pages 2481",2481)
    changes = Counter()
    for x,y in zip(parent,candidate):
        assert x[:2]==y[:2]
        if x[2]!=y[2]:
            assert "Hungry" in x[3] and "Hungry" not in y[3]
            changes[x[1][0],x[2],y[2]]+=1
    assert changes=={("person",3,2):24,("why",2,1):14,("why",4,3):3}
    print("Matched 1119 card addresses",dict(changes))


def film(root):
    def geometry(phase, checks):
        data = log(root/f"delta-{phase}.log", f"TOUR_OK film checks={checks} frames=356")
        return [json.loads(r[9:]) for r in data if r.startswith("GEOMETRY ")]
    old, new = geometry("before",34090), geometry("after",34108)
    assert len(old)==len(new)==219
    assert [i for i,(a,b) in enumerate(zip(old,new)) if a!=b]==[163]
    assert old[163][:5]==[24,15,1,15,180] and new[163][:5]==[24,15,2,16,198]
    assert set(new[163][5])==set(old[163][5])|{"more"}
    print("Film 219 layouts, one additional More target at tick 24, +18 checks")


def pictures(root):
    import struct
    n = 0
    for w,h in ((640,360),(832,468),(1280,720)):
        for size in ("normal","large"):
            for phase in ("before","after"):
                name=f"{phase}-{w}x{h}-{size}"
                path=root/(name+".log")
                data=transcript(path)
                assert "Forward Mobile" in path.read_text()
                assert f" {phase} ({w}, {h}) {size}" in path.read_text()
                assert data["juniper"]["decision"]==211 and data["juniper"]["actor"]==15
                assert data["idle"]["decision"]==219 and data["una"]["card"]["title"]=="Sage"
                assert data["setting"]["decision"]==46 and data["alder"]["tick"]==0
                if phase=="before":
                    assert SAW not in data["juniper"]["card"]["copy"] and SAW in data["back"]["card"]["copy"]
                    assert all("Hungry" in data[k]["card"]["copy"] for k in ("setting","idle","una","alder"))
                else:
                    hunger(data)
                    order(data)
                    assert "No meal was offered." in data["setting"]["card"]["copy"]
                    assert SAW in data["fetch"]["card"]["copy"]
                for key, item in data.items():
                    shots=sorted((root.parent/"pics"/name).glob(key+"-*.png"))
                    assert shots and item["paint"]
                    for i, shot in enumerate(shots):
                        assert shot.name==f"{key}-{i}.png"
                        with shot.open("rb") as f:
                            header=f.read(24)
                        assert header[:8]==b"\x89PNG\r\n\x1a\n" and struct.unpack(">II",header[16:])==(w,h)
                        n+=1
    print("12 Mobile captures", n, "screenshots")


def records(root, t, op):
    rows=log(root/f"records-{t}-{op}.log",f"RECORDS_OK {t} {op}")
    values=[json.loads(r[5:]) for r in rows if r.startswith("NEED ")]
    thresholds=[0,1,540,999,1000,1300,3499,3500,7499,7500]
    assert [r[2] for r in values]=={0:thresholds[4:],24:thresholds,36:[]}[t]
    for actor,event,h,person,why,later in values:
        def band(n):
            return "low" if n<3500 else "raised" if n<7500 else "urgent"
        assert (actor,event)==((6,46) if t==0 else (26,219))
        assert "Hunger "+band(h) in person["copy"] and "Hunger "+band(10000-h) in later["copy"]
        assert "Hungry" not in str((person,why,later))
        assert ("Hunger then · "+band(h)+"." if t==0 else "No task was offered. No recorded cause.") in why["copy"]
    if t==24:
        assert SAW in payload(rows,"DIRECT ")["copy"] and SAW not in payload(rows,"ADVANCED ")["copy"]
        for tag in "absent foreign malformed unrelated wrong_owner float_link unlinked missing_record future".split():
            copy=payload(rows,"ISOLATED "+tag+" ")["copy"]
            assert SAW not in copy and "Water was available" in copy, "memory leak "+tag
        gaps=[r.split(" ",2)[1:] for r in rows if r.startswith("GAP ")]
        assert [k for k,_ in gaps]=="missing truncated float negative overflow wrong_actor future".split()
        assert all("incomplete" in s and "No task" not in s for _,s in gaps)
    real=[json.loads(r[5:]) for r in rows if r.startswith("REAL ")]
    assert [a for a,_,_ in real]==([[6,46]] if not t else [[6,46],[26,219],[15,211]])
    if t:
        assert SAW in real[2][2]["copy"] and (SAW in real[2][1]["copy"])==(t==24)
        assert "No task was offered. No recorded cause." in real[1][2]["copy"]
    return rows[2:-2]


def anchors(root):
    rows=log(root/"anchors.log","ANCHORS_OK")
    parents,setter,diner=payload(rows,"MEAL ")
    assert parents==[117,86]
    assert (setter["title"],setter["chapter"]) == ("Alder","Earlier · 0 s"), "setter identity"
    assert (diner["title"],diner["chapter"]) == ("Holly","Why · 12 s"), "diner identity"
    assert setter["links"].get("follow")==["why",13,117], "diner link"
    assert diner["links"].get("follow")==["why",6,46], "setter return link"
    assert diner["links"].get("older")==["why",13,53], "diner history link"
    assert "Set a place at 7 s. Holly used it at 20 s. No meal for setting it." in setter["copy"], "table outcome"
    assert "Ate at 20 s. Hunger fell. Alder set this place." in diner["copy"]
    assert payload(rows,"BUILD focus ")==[486,"human.focus_built",[6,12,13],[105],56]
    assert payload(rows,"BUILD village ")==[511,"human.focus_built",[6,11,14],[104],56]


def openings(root):
    import statistics
    for phase in ("before","after"):
        rows=log(root/f"{phase}-open.log","OPEN_OK")
        for tick in (24,600,1800):
            cold,warm,card=payload(rows,f"COST {tick} ")
            assert len(cold)==len(warm)==31
            print(phase,tick,"median us",statistics.median(cold),statistics.median(warm))
            if tick==24:
                back=payload(rows,"RETURN ")
                assert SAW in back["copy"] and (card==back)==(phase=="after")
                ids,field,reading,creation=payload(rows,"EVIDENCE ")
                assert ids==[171] and field["evidence"]==reading["event_id"]==171
                assert creation["event_id"]==172 and creation["actors"]==[15] and creation["targets"]==[76]
    rows=log(root/"replacement.log","REPLACEMENT_OK 4308")
    assert SAW in payload(rows,"QUIET ")[0]["copy"] and SAW not in payload(rows,"RAIN ")[0]["copy"]


def integrated(root, fresh):
    marks=[0,7,20,24,28,34,56,108,109,110,111,300,600,1800]
    counts = {("plain","1x"):(1828,2263), ("plain","Fast"):(595,1030),
              ("read","1x"):(31428,32379), ("read","Fast"):(30195,31146)}
    def proof(path, route, view="plain", rate="1x"):
        checks = counts[view,rate][("silence","rain").index(route)]
        rows=log(path, f"MATCH_OK {json.dumps([route,view,rate])} {checks}")
        data=[r for r in rows if r.startswith(("ROUTE ","PROOF "))]
        assert [r.split()[:2] for r in data]==[[key,str(t)] for t in marks for key in ("ROUTE","PROOF")]
        return data
    for route in EXPECTED:
        baseline=proof(root/f"integrated-{route}.log",route)
        runs = [("parent-"+route, "plain", "1x")]
        runs.extend((f"{route}-{view}-{rate}",view,rate) for view in ("plain","read") for rate in ("1x","Fast"))
        for tag,view,rate in runs:
            other=proof(fresh/"logs"/(tag+".log"),route,view,rate)
            for a,b in zip(baseline,other):
                assert a==b, (tag,a,b)
    print("112 candidate comparisons and 28 Village Life points against integrated develop")


if __name__=="__main__":
    root=Path(sys.argv[1])
    compare(root)
    pages(root)
    film(root)
    pictures(root)
    for tick in (0,24,36):
        assert records(root,tick,"write")==records(root,tick,"read"),tick
    anchors(root)
    openings(root)
    print("EXPLANATIONS_OK")
    if len(sys.argv)==3:
        integrated(root,Path(sys.argv[2]))
        print("INTEGRATED_OK")
