"""Validate archived or newly collected Linux evidence without starting Godot."""
from datetime import datetime
from pathlib import Path
import json
import re
import sys
import struct
import runpy

if not __debug__:
    sys.exit("Run with assertions enabled")
HERE = Path(__file__).resolve().parent
OUT = Path(sys.argv[1]) if len(sys.argv) > 1 else HERE / "evidence"
BASE = HERE.parent / "1d3-3" / "evidence"
D1 = runpy.run_path(str(HERE.parent / "1d3-3a" / "verify.py"))
BAD = r"ERROR:|WARNING:|Assertion failed|FATAL|Traceback|timed out"


def log(name, marker="", folder="logs", benchmark=False):
    path = OUT / folder / (name + ".log")
    data = path.read_text()
    assert not re.search(BAD, data, re.I), path
    assert data.strip().endswith("EXIT " + str(int(benchmark))), path
    failures = [line for line in data.splitlines() if "FAIL:" in line]
    assert failures == (["FAIL: production gameplay shell runnable from project"] if benchmark else []), path
    assert not marker or data.count(marker) == 1, (path, marker)
    return data


def rows(data, prefix):
    return [line for line in data.splitlines() if line.startswith(prefix + " ")]


def photo(name, label, size):
    d = (OUT / "pics" / name / (label + ".png")).read_bytes()
    assert d.startswith(b"\x89PNG") and struct.unpack(">II", d[16:24]) == size, (name, label)


def records(data, tag):
    # Include bare and badly spaced tags so a malformed duplicate cannot hide.
    return [line for line in data.splitlines() if line.split(maxsplit=1)[:1] == [tag]]


def single(data, tag, name):
    found = records(data, tag)
    if len(found) != 1:
        raise SystemExit(f"{name}: expected exactly one {tag} record, found {len(found)}")
    return found[0]


def route_tick(row, name):
    match = re.fullmatch(
        r"ROUTE ([0-9]+) events=[0-9]+ ledger=[0-9a-f]{64} rng=[0-9a-f]{64} "
        r"spell=[0-9a-f]{64} authority=[0-9a-f]{64}", row)
    if not match:
        raise SystemExit(f"{name}: malformed ROUTE record: {row}")
    return int(match[1])


def references():
    # The parent emits rain first and then a new silence world. Both visit 68 and 108.
    if not (OUT / "logs" / "reference.log").is_file():
        raise SystemExit("Unverified: missing parent reference log")
    data = records(log("reference", "REFERENCE_OK"), "ROUTE")
    rain, silence = data[:7], data[7:]
    if [route_tick(row, "rain reference") for row in rain] != [20, 24, 32, 56, 60, 68, 108]:
        raise SystemExit("Missing, duplicate or out-of-order rain reference")
    ticks = [route_tick(row, "silence reference") for row in silence]
    if len(set(ticks)) != len(ticks):
        raise SystemExit("Duplicate silence reference in " + str(ticks))
    # The immutable archive ends at 108. Fresh runs must supply the full extension.
    if ticks not in ([68, 108], [68, 108, 109, 110, 111]):
        raise SystemExit(f"Unverified: missing or unexpected silence reference in {ticks}")
    return rain, dict(zip(ticks, silence))


def live(name, mode, goal, silence=None):
    data = log(name, f"LIVE_OK {mode} {goal}")
    assert "Forward Mobile" in data
    previous = tick = backlog = stalls = caught = worst = 0
    frames = records(data, "F")
    if not frames:
        raise SystemExit(f"{name}: missing F records")
    for i, row in enumerate(frames, 1):
        if not re.fullmatch(r"F (?:[0-9]+ ){4}[0-9]+(?:\.[0-9]+)? (?:[0-9]+ ){4}[01] [01]", row):
            raise SystemExit(f"{name}: malformed F record: {row}")
        _, frame, elapsed, gap, mark, debt, count, sim, last, admitted, pending, visible = row.split()
        if int(frame) != i or int(elapsed) != int(gap) + previous:
            raise SystemExit(f"{name}: inconsistent F sequence or elapsed time: {row}")
        if int(mark) != tick + int(count) or not 0 <= int(count) <= 4:
            raise SystemExit(f"{name}: inconsistent F tick or step count: {row}")
        if int(admitted) != int(mark)*1000000 + round(float(debt)*1000000):
            raise SystemExit(f"{name}: inconsistent F credit: {row}")
        if pending != visible:
            raise SystemExit(f"{name}: inconsistent F catch-up status: {row}")
        caught += int(pending)
        backlog = max(backlog, float(debt))
        worst = max(worst, int(gap))
        stalls += int(gap) >= 500000
        previous, tick = int(elapsed), int(mark)
    end = single(data, "END", name).split()
    try:
        if len(end) != 6 or not all(n.isascii() and n.isdecimal() for n in end[1:5]):
            raise ValueError
        datetime.strptime(end[5], "%Y-%m-%dT%H:%M:%S")
    except ValueError:
        raise SystemExit(f"{name}: malformed END record: {end}")
    if (tick, int(last), previous, i) != tuple(map(int, end[1:5])):
        raise SystemExit(f"{name}: END {end[1:5]} disagrees with final F at tick {tick}")
    if mode == "Fast":
        actual = single(data, "ROUTE", name)
        reported = route_tick(actual, name)
        if reported != tick:
            raise SystemExit(f"Fast ROUTE tick {reported} disagrees with END and final F tick {tick}")
        if tick not in range(108, 112) or tick not in silence:
            raise SystemExit(f"Unverified: no Fast silence reference for tick {tick}")
        expected = silence[tick]
        if actual != expected:
            raise SystemExit(f"Fast ROUTE mismatch at tick {tick}\nExpected {expected}\nReceived {actual}")
    assert tick >= goal and previous >= goal*1000000/(4 if mode == "Fast" else 1)
    deadline = single(data, "DEADLINE", name)
    if not re.fullmatch(r"DEADLINE (?:[0-9]+ ){3}[0-9]+(?:\.[0-9]+)?", deadline):
        raise SystemExit(f"{name}: malformed DEADLINE record")
    stop = single(data, "STOP", name)
    if not re.fullmatch(r"STOP [0-9]+ [0-9]+(?:\.[0-9]+)? active_us=[0-9]+ paused_us=[0-9]+", stop):
        raise SystemExit(f"{name}: malformed STOP record")
    stop = stop.split()
    assert int(stop[1]) == tick*1000000 + round(float(stop[2])*1000000)
    if mode == "1x":
        assert tick == 1800 and len(rows(data, "RAIN")) == 1
        assert "RAIN 20 " in data and [int(r.split()[2]) for r in rows(data,"CARD")] == [12,105,105]
        assert len(rows(data,"CLOSE")) == 3
    print(name, f"{tick} ticks, {i} draws, {previous/1e6:.6f}s, worst gap {worst}us,",
          f"{stalls} gaps >=500ms, {caught} catch-up frames, peak queue {backlog}s, stop debt {stop[2]}s")
    return rows(data, "ROUTE")


def views():
    for phase in ["before", "final"]:
        for scene in ["sacred_focus", "touch_discovery"]:
            broken = phase == "before" and scene == "touch_discovery"
            for rate, key, correct, wrong in [("Fast","F8",1.25,2.0),("Pause","F7",0.25,0.0)]:
                data = log(f"{phase}-{scene}-{rate}", "PROBE_END " + scene)
                assert f"expected={correct} actual={wrong if broken else correct}" in data
                assert f"{key} {scene} started={str(not broken).lower()}" in data
    # The immutable eight-scene archive is also copied by test_fast.py.
    archived = (OUT/"logs/profiles.log").read_bytes() == (HERE/"evidence/logs/profiles.log").read_bytes()
    if not archived:
        log("profiles", "PROFILE village_life.tscn village village EODZ")
    for name, marker in dict(smoke="Forward Mobile", clock="PORT_CLOCK_OK", profiles="PROFILES_OK 8" if archived else "PROFILES_OK 9",
                             edges="EDGES_OK", paired="PAIRED_OK", shutdown="QUIT_OK 56").items():
        log(name, marker)
    log("smoke-port", "Forward Mobile")
    log("inherited-worker", "WORKERS_OK")
    jobs = log("checkpoints", "WORKER_OK")
    assert [int(x.split()[1]) for x in rows(jobs,"DISPATCH")] == list(range(1,8))
    assert rows(jobs,"FOREIGN_TO_FOCUS")[0].split()[1] == rows(jobs,"TRUNCATED_TO_FOCUS")[0].split()[1]
    assert "VISIBLE Saving" in jobs
    rain, silence = references()
    assert rows(log("meaning","MEANING_OK"),"ROUTE") == rain
    captured = {}
    for name in "actions normal normal-restart small tablet wide orbit quiet reduced grow silence late".split():
        route = name.split("-")[-1]
        data = log(name, "DISCOVERY_OK " + route + " ")
        assert "Forward Mobile" in data
        print(name, rows(data, "DISCOVERY_OK")[0])
        captured[name] = data
        if route in ("actions","grow"):
            continue
        if route == "late":
            oracle = (BASE / "focus_rain20-oracle.log").read_text()
            target = next(d for d in map(lambda r: json.loads(r[5:]), rows(oracle,"HASH")) if d["mark"] == 1800)
            assert rows(data,"ROUTE")[0].endswith("authority=" + target["state"])
            continue
        expected = [silence[68]] if route == "silence" else rain[:3]
        assert rows(data, "ROUTE") == expected, name
    all_powers = "".join(captured[k] for k in ("actions", "grow", "normal"))
    for power in ("rain","growth","heal","move","sign"):
        for kind in ("INVALID","CANCEL","CAST","STATE"):
            assert f"{kind} {power} " in all_powers
    assert "STALE No cast." in all_powers and "INVALID rain Ready in" in all_powers
    for name, labels, size in [
        ("normal", "opening drought villager invalid preview rain recovery", (1280,720)),
        ("actions", "drag move-preview", (1280,720)), ("silence","silence",(1280,720)),
        ("wide","preview",(960,432)), ("tablet","villager",(1024,768)),
        ("small","controls villager",(640,360)), ("checkpoints","progress missing recovery",(832,468)),
        ("meaning","card-12-0 card-6-0 card-7-0 card-105-0",(832,468)),
        ("late","available-normal available-large reserve-normal reserve-large",(832,468)),
        ("desktop","endpoint",(832,468)), ("fast","endpoint",(960,540))]:
        for label in labels.split():
            photo(name,label,size)
    live("fast", "Fast", 108, silence)
    assert live("desktop","1x",1800) == rows(captured["late"],"ROUTE")
    print("VIEW_ROUTES_OK")


def inherited():
    for phase in ["parent","port"]:
        folder = "d1-" + phase
        transcript = (OUT / "logs" / (phase+".log")).read_text()
        assert "D1_VERIFIED " + D1["PIN"] in transcript and not re.search(BAD,transcript)
        focused = re.findall(r"^(\w+) checks=(\d+) failures=0$",transcript,re.M)
        assert len(focused) == 11 and sum(int(n) for _, n in focused) == 1367
        for name, n in focused:
            log(name,f"checks={n} failures=0",folder)
        for name in ["scenario-write","scenario-read","forgeries","readback","clock","faults","storage-write","storage-read"]:
            log(name,folder=folder)
        original = (OUT/"logs/profiles.log").read_bytes() == (HERE/"evidence/logs/profiles.log").read_bytes()
        total = 5177 if phase=="parent" or original else 5179
        benchmark = log("benchmark",f"SUMMARY groups=56 checks={total} failures=1",folder,True)
        history = log("history",f"SUMMARY groups=56 checks={total} failures=0",folder)
        if total==5179:
            for data in (benchmark,history):
                for marker in ("SCAN simulation files=14 violations=[]", "boundary_files=20 reverse_dependency_negative_control=PASS",
                               "P1A3_BOUNDARIES files=20 negative_controls=PASS"):
                    assert data.count(marker)==1, marker
        for scenario in ["focus", "drought"]:
            for event in ["rain20", "silence"]:
                route = scenario + "_" + event
                D1["compare"](route, *(log(route+"-"+m, "MATRIX_OK "+route+" "+m, folder) for m in ["write","read"]))
        horizon = log("limit-write","HORIZON_OK write 4236",folder)
        assert "LAST 4223" in horizon and "REFUSED 4224" in horizon
        assert rows(horizon,"HORIZON_OK")[0].split()[-1] == rows(log("limit-read","HORIZON_OK read 4236",folder),"HORIZON_OK")[0].split()[-1]
        print(phase,f"D1_OK 1367 focused, {total} history, known launcher only")
    for phase in "1c1 1c2 1d1 1d2 1d3".split():
        name = "restart-" + phase
        expected = sorted((BASE / name).glob("*.txt"))
        assert expected and len(expected) == len(list((OUT / name).glob("*.txt")))
        for file in expected:
            assert file.read_bytes() == (OUT / name / file.name).read_bytes(), file
        print(name,len(expected),"identical")
    startup = (OUT / "logs/startup.log").read_text()
    assert "CORRECTION_OK" in startup and not re.search(BAD,startup)
    assert "PLACEMENT_OK" in startup and "CARDS_OK" in startup
    print("INHERITED_OK")


if __name__ == "__main__":
    views()
    inherited()
    print("PORT_VERIFIED")
