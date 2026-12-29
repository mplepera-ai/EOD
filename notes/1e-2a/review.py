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
    assert lines[-2].startswith(marker) and sum(r.startswith(marker.split()[0]) for r in lines)==1, "missing or duplicate terminal"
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
    rows = log(path,"CARDS_OK ")
    cards = [r.split(" ",2) for r in rows if r.startswith("CARD ")]
    assert [k for _,k,_ in cards] == ["juniper","fetch","back","belief-back","una","idle","alder","setting"]
    return {label:json.loads(value) for _,label,value in cards}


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
