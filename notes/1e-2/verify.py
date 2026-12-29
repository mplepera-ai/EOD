"""Verify a fresh run.sh output directory or the retained evidence."""
import gzip
import json
import math
from pathlib import Path
import re
import struct
import subprocess
import sys

HERE = Path(__file__).resolve().parent
OUT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else HERE / "audit-evidence"
PARENT = HERE.parent / "1e-1b/evidence"
MARKS = [0, 7, 20, 24, 28, 34, 56, 108, 109, 110, 111, 300, 600, 1800]
BAD = re.compile(r"ERROR:|WARNING:|Assertion failed|FATAL|FAIL:")
if not __debug__:
    raise SystemExit("Assertions must be enabled")


def log(name, marker, folder=OUT):
    path = folder / "logs" / (name + ".log")
    data = (path.read_text() if path.exists() else gzip.open(str(path)+".gz", "rt").read()).splitlines()
    assert data[-1] == "EXIT 0" and data[-2].startswith(marker), (name, data[-2:])
    assert sum(r.startswith(marker) for r in data) == 1, name
    assert not any(BAD.search(r) for r in data), name
    return data


def rows(data, tag):
    return [r for r in data if r.split(" ", 1)[0] == tag]


def one(data, tag):
    r = rows(data, tag)
    assert len(r) == 1, tag
    return r[0].split()


def controls(route):
    parent = log("parent-"+route, "MATCH_OK ")
    expected = rows(parent, "ROUTE")
    proofs = rows(parent, "PROOF")
    for data in (expected, proofs):
        assert [int(r.split()[1]) for r in data] == MARKS
    assert all(len(r.split()) == 9 and all(re.fullmatch("[0-9a-f]{64}", value)
               for value in r.split()[5:]) for r in proofs)
    for op in ("plain", "read"):
        for speed in ("1x", "Fast"):
            name = "-".join([route, op, speed])
            data = log(name, "MATCH_OK "+json.dumps([route, op, speed]))
            assert rows(data, "ROUTE") == expected and rows(data, "PROOF") == proofs, name
            assert [(int(r.split()[1]), r.split()[2]) for r in rows(data, "READ")] == (
                [(t, k) for t in MARKS for k in (["why", "beliefs"] if t % 2 else ["beliefs", "why"])]
                if op == "read" else []), name
    print(route, "parent and 4 variants match at", MARKS, "decoded endpoint", proofs[-1].split()[2])
    return dict(zip(MARKS, expected))


def summary(name, values):
    a = sorted(values)
    print(name, "n", len(a), "p50/p95/max us", *(a[math.ceil(q*len(a))-1] for q in (.50, .95, 1)),
          ">=500ms", sum(x >= 500000 for x in a), ">=1s", sum(x >= 1000000 for x in a))


def live(name, control):
    fast = name in ("fast","package")
    data = log(name, "LIVE_OK Fast 108" if fast else "LIVE_OK 1x 1800")
    tick = previous = credit = peak = 0
    gaps = [[], []]
    frames = rows(data, "F")
    draws = rows(data, "DRAW")
    assert len(frames) == len(draws)
    for i, (frame, draw) in enumerate(zip(frames, draws), 1):
        _, serial, elapsed, gap, t, debt, count, cost, last, admitted, catching, shown = frame.split()
        _, j, opened, interval = draw.split()
        assert int(serial) == i and interval == gap and j == serial and opened in ("0", "1")
        assert int(elapsed) == previous + int(gap) and 0 <= int(count) <= 4
        assert int(t) == tick + int(count) and catching == shown
        assert credit <= int(admitted) == int(t)*1000000 + round(float(debt)*1e6)
        previous, tick, credit = int(elapsed), int(t), int(admitted)
        peak = max(peak, float(debt))
        gaps[int(opened)].append(int(gap))
    end = one(data, "END")
    deadline = one(data, "DEADLINE")
    stop = one(data, "STOP")
    assert [tick, int(last), previous, i] == list(map(int, end[1:5]))
    assert int(stop[1]) == tick*1000000 + round(1e6*float(stop[2])) >= credit
    assert int(deadline[2]) >= (27 if fast else 1800)*1000000
    assert tick in (range(108,112) if fast else [1800])
    assert rows(data, "ROUTE") == [control[tick]]
    if not fast:
        assert one(data, "RAIN")[1] == "20"
    events = rows(data, "INPUT")
    latencies = rows(data, "PAGE_US")
    assert len(events) == len(latencies) == (18 if fast else 30)
    for at, (action, delay) in enumerate(zip(events, latencies)):
        n = int(delay.split()[1])
        key = action.split()[2]
        assert key == delay.split()[2] and key in [
            ["open"], ["why"], ["back"], ["beliefs"], ["account", "back"], ["close"]][at % 6]
        assert draws[n-1].split()[2] == str(int(key != "close"))
    print(name, "draws", i, "commit", tick, "last commit us", last, "draw us", previous,
          "credit us", credit, "max pending", peak, "deadline", deadline[1:], "stop", stop[1:])
    summary("closed", gaps[0])
    summary("open", gaps[1])
    summary("input incl checks", [int(x.split()[3]) for x in events])
    summary("to next draw", [int(x.split()[3]) for x in latencies])



def audited_offers():
    for tick in [12,24,96]:
        trials = [log(f"offer-{tick}-{mode}",f"OFFERS_OK {tick} {mode}") for mode in ["write","read"]]
        for tag in ["PAGE","GAPS","DENIED"]:
            assert rows(trials[0],tag) == rows(trials[1],tag)
        pages = rows(trials[0],"PAGE")
        assert len(pages) == len(rows(trials[0],"GAPS")) == (1 if tick==96 else 7)
        if tick == 96:
            assert all(word in pages[0] for word in ["Pray 18","Talk with Gale 20","Sociability"])
        else:
            assert "Only task offered" in pages[0]
            for page in pages[1:]:
                assert "No task was offered" in page and "No recorded cause" in page
                if tick==24:
                    assert "Earlier" in page and "Missed" not in page
    assert rows(log("base-double","DOUBLE_OK 1800"),"DOUBLE_OK") == rows(log("revised-double","DOUBLE_OK 1800"),"DOUBLE_OK")
    print("Offers 12/24/96, gaps, reload, ranking isolation, two casts without construction through 1800")


def adjacent():
    for route, near, below, above in [("silence",2123,16722827,16804223),
                                      ("rain",2063,16757927,16841730),("focus",4223,16774119,16827571)]:
        controls = []
        for build in ["base","revised"]:
            writer, reader = [log(f"{build}-{route}-{mode}",f"ADJACENT_OK {route} {mode}") for mode in ["write","read"]]
            states = rows(writer,"STATE")
            assert [int(row.split()[1]) for row in states] == [1800,near,near+1]
            assert [int(row.split()[2]) for row in states[1:]] == [below,above]
            assert rows(reader,"STATE")==states[1:2]
            assert one(writer,"END")==one(reader,"END") and int(one(reader,"END")[1])==near+13
            assert all(re.fullmatch("[a-f0-9]{64}",s.split()[-1]) for s in states+rows(reader,"END"))
            assert "both unchanged" in " ".join(one(writer,"REFUSED"))
            if route!="focus":
                counts=json.loads(rows(writer,"COUNTS")[0].split(" ",1)[1])
                if route=="silence": assert sum(counts)==5464 and counts[2]==0
                else:
                    assert counts[2]==1
                    multi=json.loads(rows(writer,"OPTIONS")[0][8:])
                    assert (multi["event_id"],multi["tick"],multi["actors"])==(751,96,[11])
                assert len(rows(writer,"OFFER"))==6
                print(build,route,"no offer / one / multiple",counts)
            controls.append(states+rows(writer,"END")+rows(writer,"OPTIONS")+rows(writer,"DIRECT")+rows(writer,"OFFER"))
        assert controls[0]==controls[1]
        print(route,"saved",near,below,"refused",near+1,above,"backup preserved, continued",near+13)

def screenshots():
    for name, size, tag in [
        ("offers",(1280,720),"options"), ("normal",(1280,720),"used"), ("small",(640,360),"listener"),
        ("wide",(960,432),"memory"), ("tablet",(1024,768),"clearing"),
        ("early",(832,468),"released"), ("late",(832,468),"result"),
        ("water",(832,468),"result"), ("locks",(832,468),"busy"),
        ("double",(832,468),"cloud"), ("film",(640,360),"home"),
        ("desktop",(832,468),"endpoint"), ("fast",(960,540),"endpoint"), ("package",(960,540),"endpoint")]:
        png = (OUT / "pics" / name / (tag+".png")).read_bytes()
        assert png[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II", png[16:24]) == size, name
        if name in ("desktop", "fast", "package"):
            continue
        data = log(name, "TOUR_OK "+name+" ")
        assert any("Forward Mobile" in line for line in data)
        if name == "normal":
            assert len(rows(data, "PRIVATE_OK")) == 4
        if name == "locks":
            assert len(rows(data, "WORKER")) == 2
        if name == "film":
            count = int(data[-2].split("frames=")[-1])
            assert count > 200
            tags = {r.split()[1] for r in rows(data, "PAGE")}
            assert {"used","diner","listener","speaker","back","none","clearing","pickup","result","home"} <= tags
            stream = json.loads(subprocess.check_output(["ffprobe","-v","error","-count_frames",
                "-show_streams","-of","json",OUT/"walkthrough.mp4"]))["streams"][0]
            assert (stream["width"],stream["height"]) == size and stream["r_frame_rate"] == "4/1"
            assert int(stream["nb_read_frames"]) == count
            print("Uncut captures",count,"frames,",count/4,"seconds")
    print("Viewport tours and endpoints verified")


def regression():
    for name in ["inherited","candidate"]:
        data = subprocess.check_output([sys.executable,HERE.parent/"1e-1/check.py",OUT/name], text=True)
        assert "PORT_VERIFIED" in data
        print(name, "PORT_VERIFIED")
    assert (OUT/"inherited/logs/reference.log").read_bytes() == (OUT/"candidate/logs/reference.log").read_bytes()
    v = log("v1","V1_OK")
    assert "RETAINED_OK" in v and any("live=3" in s for s in rows(v,"FAST_CONTROLS_OK"))
    print(*rows(v,"FAST_CONTROLS_OK"))
    print(log("candidate-v1","FAST_CONTROLS_OK")[-2])
    village = OUT/"village"
    data = subprocess.check_output([sys.executable,HERE.parent/"1e-1b/verify.py",village/"logs"], text=True)
    assert "VILLAGE_VERIFIED" in data and "LOGIC_OK 258" in data
    for route in ["rain","silence"]:
        for mode in ["write","read","limit"]:
            name = route+"-"+mode
            marker = "LIMIT_OK" if mode == "limit" else "MATRIX_OK"
            for tag in ("HASH","CONTINUE","SAVE","SIZE","LIMIT_OK"):
                current = rows(log(name,marker,village),tag)
                previous = rows(log(name,marker,PARENT),tag)
                if tag == "SAVE":
                    # The envelope includes UTC. Compare decoded bytes, not Zstd length.
                    current = [x.split()[:3] for x in current]
                    previous = [x.split()[:3] for x in previous]
                assert current == previous, (name,tag)
    for name in ["access.txt","stats.json"]:
        assert (village/name).read_bytes() == (PARENT/name).read_bytes()
    assert (village/"activity.md").read_bytes() == (PARENT.parent/"activity.md").read_bytes()
    print("VILLAGE_VERIFIED 258, 26 checkpoint pairs, continuation and size parity")


if __name__ == "__main__":
    print(log("proof","WHY_OK 127")[-2])
    print(log("fit","FIT_OK ")[-2])
    print(log("navigation","NAV_OK ")[-2])
    audited_offers()
    adjacent()
    live("desktop",controls("rain"))
    silence = controls("silence")
    live("fast",silence)
    live("package",silence)
    screenshots()
    regression()
    print("WHY_VERIFIED")
