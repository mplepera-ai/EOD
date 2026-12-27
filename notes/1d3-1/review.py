"""Check the supplied receipts without invoking Godot."""
import json
from pathlib import Path
import re
import struct

root = Path(__file__).resolve().parent / "evidence"
before, after = root / "before", root / "after"

def rows(folder, file, tag):
    return [json.loads(line[len(tag):]) for line in (folder / file).read_text().splitlines() if line.startswith(tag)]

def one(folder, file, tag):
    item, = rows(folder, file, tag)
    return item

for log in after.glob("*.log"):
    assert not re.search(r"ERROR|WARNING|Assertion failed|FATAL|^FAIL", log.read_text(), re.M), log
for folder in (before, after):
    assert all(line.endswith(" exit=0") for line in (folder / "status.txt").read_text().splitlines())
    for entity in (6,7,12,13,105):
        assert struct.unpack(">II", (folder / f"{entity}.png").read_bytes()[16:24]) == (1280,720)
    assert (folder / "paired.log").read_text().strip().endswith("PAIRED_OK")
    assert "CARD same_after_reload=true same_snapshot=true" in (folder / "cards.log").read_text()
    assert one(folder,"cards.log","CARD broken_chain=") == "The story of these stones is incomplete."
    assert (folder / "suites.log").read_text().strip().endswith("VERIFIED")

assert (before/"h1.log").read_bytes() == (after/"h1.log").read_bytes() == (after/"h1proxy.log").read_bytes()
assert not rows(before,"h1proxy.log","H1 ")[-1]["island"]
assert one(after,"h1proxy.log","H1_FIELDS ")["has_spell"]
assert (before/"startup.log").read_bytes() == (after/"startup.log").read_bytes()
old, new = [rows(d,"h3.log","H3 ") for d in (before,after)]
assert len(old)==len(new)==8 and old[0]==new[0]
assert all(not r["valid_after_alloc"] and not r["save_ok"] for r in old[1:])
assert all(not r["allocated"] and r["valid_after_alloc"] and r["cast_after"] and r["save_ok"] for r in new[1:])
a,b = [one(d,"cards.log","CARD live=") for d in (before,after)]
assert a["history"] == b["history"] and "12 · saw · devotion" in b["history"]
assert "unsure" in a["12"].splitlines()[0] and "keeper" in b["12"].splitlines()[0]
assert "13" in b["12"].splitlines()[1] and "unsure" in b["12"].splitlines()[1]
control, lost = rows(before,"table.log","ST ")
other, fixed = rows(after,"table.log","ST ")
assert control==other and lost["eat_completed_by_household"].get("4",0)==0
assert fixed["log"]==["ok",True,"Keep the table clear"] and fixed["eat_completed_by_household"]["4"]==5
for key in ["eat_completed_by_household","eat_blocked_by_household","household4_hunger"]:
    assert fixed[key] == control[key]
forgeries = rows(after,"forged_save.log","FG ")
assert len(forgeries)==9 and [r["case"] for r in forgeries if r["loaded"]]==["control_unchanged"]
assert "CORRECTION_OK" in (after/"correction.log").read_text()
assert (before/"startup.log").read_bytes()==(after/"suppressed.log").read_bytes()
assert sorted((before/"suites.log").read_text().splitlines())==sorted((after/"suites.log").read_text().splitlines())
for folder in (before,after):
    assert (folder/"gameplay.txt").read_text().strip().endswith("SUMMARY groups=56 checks=5177 failures=0")
    benchmark = (folder/"benchmark.txt").read_text().strip().splitlines()
    assert benchmark[-1]=="SUMMARY groups=56 checks=5177 failures=1"
    assert [line for line in benchmark if line.startswith("FAIL")] == [
        "FAIL: production gameplay shell runnable from project",
        "FAIL P1A3 Gameplay shell and boundaries (60 checks)"]
    matrix = (folder/"drought.log").read_text().splitlines()
    assert matrix[-1]=="DROUGHT checks=160 failures=0"
    old = next(line.split(" t96=")[1] for line in matrix if line.startswith("MATRIX move_sign"))
    assert old in (folder/"legal_move.log").read_text()
    assert (folder/"legal_move.log").read_text().strip().endswith("LEGAL_MOVE_OK")
old = next(line for line in (before/"legal_move.log").read_text().splitlines() if line.startswith("PREFIX"))
assert old in (after/"legal_move.log").read_text()
assert (after/"focus-scene.log").read_text().strip().endswith("FOCUS_CAPTURE_OK")
assert (after/"table-frame.log").read_text().strip().endswith("TABLE_OK preview rejected, neighbor committed")
rendered = (after/"drought-scene.log").read_text()
assert rendered.strip().endswith("DROUGHT_CAPTURE_OK")
for name, beds in [("silence",[3,0,3]),("early",[9,0,3]),("late",[5,0,3])]:
    assert f'RESULT {name} {{ "beds": {beds}' in rendered
assert "UNRELATED_OK memory=110 tick=50" in (after/"missing-links.log").read_text()
print("REVIEW_OK")
