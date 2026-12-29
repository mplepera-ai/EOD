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
OUT = Path(sys.argv[1]).resolve() if len(sys.argv) > 1 else HERE.parent / "1e-2a/evidence"
PARENT = HERE.parent / "1e-1b/evidence"
MARKS = [0, 7, 20, 24, 28, 34, 56, 108, 109, 110, 111, 300, 600, 1800]
BAD = re.compile(r"ERROR:|WARNING:|Assertion failed|FATAL|FAIL:|Traceback|timed out", re.I)
ENGINE = "Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org"
TOURS = dict(normal=13646, small=15985, wide=14396, tablet=12389, early=4015,
             late=4113, water=2975, double=2537, locks=1916, offers=6383, film=34108)
WAITING = [(6, 110), (23, 124), (39, 137), (42, 138), (43, 139), (51, 147)]
REFUSAL = "History exceeds the 16 MiB decoded safety limit. No new checkpoint saved."
if not __debug__:
    raise SystemExit("Assertions must be enabled")


def log(name, marker, folder=OUT):
    path = folder / "logs" / (name + ".log")
    data = (path.read_text() if path.exists() else gzip.open(str(path)+".gz", "rt").read()).splitlines()
    assert data[-1] == "EXIT 0" and rows(data, "EXIT") == ["EXIT 0"], name
    if name not in ("v1", "candidate-v1"):
        assert data[0] == ENGINE and rows(data, "Godot") == [ENGINE], name
    if marker:
        assert data[-2] == marker and rows(data, marker.split()[0]) == [marker], (name, marker, data[-2])
    assert not any(BAD.search(r) for r in data), name
    return data


def rows(data, tag):
    return [r for r in data if r.split(maxsplit=1)[:1] == [tag]]


def one(data, tag):
    r = rows(data, tag)
    assert len(r) == 1, tag
    return r[0].split()


def match_marker(route, op="plain", speed="1x"):
    counts = {"rain": (2263, 1030, 32379, 31146), "silence": (1828, 595, 31428, 30195)}
    count = counts[route][2 * (op == "read") + (speed == "Fast")]
    return f"MATCH_OK {json.dumps([route, op, speed])} {count}"


def controls(route):
    parent = log("parent-"+route, match_marker(route))
    expected = rows(parent, "ROUTE")
    proofs = rows(parent, "PROOF")
    for data in (expected, proofs):
        assert [int(r.split()[1]) for r in data] == MARKS
    assert all(len(r.split()) == 9 and all(re.fullmatch("[0-9a-f]{64}", value)
               for value in r.split()[5:]) for r in proofs)
    for op in ("plain", "read"):
        for speed in ("1x", "Fast"):
            name = "-".join([route, op, speed])
            data = log(name, match_marker(route, op, speed))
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
    assert any("Forward Mobile" in r for r in data)
    assert one(data, "BEGIN")[1:3] == (["Fast", "108"] if fast else ["1x", "1800"])
    tick = previous = credit = peak = 0
    gaps = [[], []]
    frames = rows(data, "F")
    draws = rows(data, "DRAW")
    assert len(frames) == len(draws) > 0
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
    limit = (27 if fast else 1800)*1000000
    first = next(f.split() for f in frames if int(f.split()[2]) >= limit)
    assert deadline[1:] == [first[i] for i in (1, 2, 4, 5)]
    initial = int(one(data, "INITIAL")[1])  # 1x credit before the first pause
    active = int(stop[3].removeprefix("active_us="))
    assert int(stop[1]) == initial + (active-initial) * (4 if fast else 1)
    assert tick in (range(108,112) if fast else [1800])
    assert rows(data, "ROUTE") == [control[tick]]
    if not fast:
        assert one(data, "RAIN")[1] == "20"
    events = rows(data, "INPUT")
    latencies = rows(data, "PAGE_US")
    assert len(events) == len(latencies) == (18 if fast else 30)
    for at, (action, delay) in enumerate(zip(events, latencies)):
        n = int(delay.split()[1])
        assert 1 <= n <= i and (not at or n > int(latencies[at-1].split()[1]))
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



def decisions():
    proof = log("proof", "WHY_OK 127")
    table = " ".join(one(proof, "TABLE"))
    assert "Only task offered · Set another place" in table and "Hunger then · low." in table and "Hungry" not in table
    assert len(rows(proof, "MEETING")) == 2 and all("No story passed" in r for r in rows(proof, "MEETING"))
    pond = rows(proof, "POND")
    assert len(pond) == 3
    for row, tick, result in zip(pond, [0, 25, 29], ["Watered 3 beds", "Released before pickup", "Returned the load"]):
        assert row.startswith(f"POND {tick} ") and result in row
    conflict = " ".join(one(proof, "CONFLICT"))
    assert "Saw rain" in conflict and "Heard from Clover" in conflict
    assert "Built the cairn together" in " ".join(one(proof, "RAIN"))
    assert "visits" in " ".join(one(proof, "LATER"))
    print(proof[-2])


def audited_offers():
    for tick in [12, 24, 96]:
        writer, reader = [log(f"offer-{tick}-{mode}", f"OFFERS_OK {tick} {mode}") for mode in ["write", "read"]]
        for tag in ["PAGE", "GAPS", "DENIED"]:
            assert rows(writer, tag) == rows(reader, tag), (tick, tag)
        cases = [(11, 751)] if tick == 96 else [(6, 46), *WAITING]
        pages, gaps = rows(writer, "PAGE"), rows(writer, "GAPS")
        assert len(pages) == len(gaps) == len(cases)
        if tick == 96:
            assert not rows(writer, "DENIED")
        else:
            ids = [6, 22, 23, 27, 42, 43, 51] if tick == 12 else [10, 18, 19, 23, 36, 47, 48]
            assert one(writer, "DENIED")[1:] == [str(tick), json.dumps({str(i): "eat" for i in ids},
                                                                         sort_keys=True, separators=(",", ":"))]
        for (actor, event), page, gap in zip(cases, pages, gaps):
            key = json.dumps(["why", actor, event])
            prefix = f"PAGE {tick} {key} "
            assert page.startswith(prefix) and gap.startswith(f"GAPS {key} ")
            assert "Available tasks are unknown" in gap and "list of available tasks is incomplete" in gap
            d = json.loads(page[len(prefix):])
            text = d["copy"]
            assert not any(term in text for term in ("Hungry", "every seat", "Table full", "Staying home", "won this time"))
            if event == 751:
                assert d["title"] == "Fern" and d["chapter"] == "Why · 96 s"
                assert "Pray 18, Talk with Gale 20" in text and "Sociability lifted conversation from 18 to 20" in text
            elif event == 46:
                assert "Only task offered · Set another place" in text and "No meal was offered" in text
                assert ("Still available" if tick == 12 else "Holly used it at 20 s") in text
                assert "Task scores" not in text
            else:
                assert "No task was offered. No recorded cause." in text
                assert "Task scores" not in text and "Only task" not in text
                assert d["chapter"] == ("Why" if tick == 12 else "Earlier") + " · 12 s"
                assert ("Missed" in text) == (tick == 12 and actor != 39)
                assert ("Now ·" in text) == (tick == 12)
    for build in ["base", "revised"]:
        double = log(build+"-double", "DOUBLE_OK 1800 42f62b2806c4d88feca999ebd59d79213fc79b2fd32a422f5809268c3b991687")
        assert rows(double, "BASIS") == ["BASIS 82 passing_cloud"]
    print("Offers 12/24/96, 15 pages + missing and incomplete traces before and after reload, ranking isolation")
    print("Two casts without construction through 1800 on parent and candidate")


def survey(writer, route):
    counts = json.loads(" ".join(one(writer, "COUNTS")[1:]))
    assert counts == ([1404, 4060, 0] if route == "silence" else [1396, 4113, 1]), (route, counts)
    assert rows(writer, "OFFER") == [
        f"OFFER {event} {actor} idle 0 {1120 if actor == 39 else 1520} false" for actor, event in WAITING]
    if route == "silence":
        assert not rows(writer, "OPTIONS") and not rows(writer, "DIRECT")
    else:
        e = json.loads(" ".join(one(writer, "OPTIONS")[1:]))
        assert (e["event_id"], e["tick"], e["actors"], e["event_type"]) == (751, 96, [11], "human.decision")
        facts = e["facts"]
        assert (facts["selected_action"], facts["selected_target"]) == ("socialize", 12)
        assert [(c["action_key"], c["target_id"], c["base_desire"], c["final_score"])
                for c in facts["candidates"]] == [("idle", 0, 5, 5), ("pray", 65, 18, 18), ("socialize", 12, 18, 20)]
        assert facts["candidates"][2]["trait_contributions"][0]["trait_key"] == "sociability"
        readings = ["unsure"] * 4 + ["possible_keeper", "passing_cloud", "passing_cloud"] + ["possible_keeper"] * 2
        assert rows(writer, "DIRECT") == [f"DIRECT {i+7} {i+77} {event} {readings[i]}"
                                           for i, event in enumerate([202,205,208,211,214,218,221,224,228])]
    return counts


def reference(route):
    if route == "focus":
        source = OUT / "candidate/d1-port"
        matrix = (source / "focus_rain20-write.log").read_text().splitlines()
        state = next(d["state"] for d in (json.loads(r[5:]) for r in rows(matrix, "HASH")) if d["mark"] == 1800)
        return 7678250, state
    parent = log("parent-"+route, match_marker(route))
    return int(rows(parent, "PROOF")[-1].split()[2]), rows(parent, "ROUTE")[-1].split("authority=")[1]


def adjacent():
    for route, near, below, above in [("silence", 2123, 16722827, 16804223),
                                      ("rain", 2063, 16757927, 16841730),
                                      ("focus", 4223, 16774119, 16827571)]:
        controls = []
        raw, digest = reference(route)
        for build in ["base", "revised"]:
            writer, reader = [log(f"{build}-{route}-{mode}", f"ADJACENT_OK {route} {mode}") for mode in ["write","read"]]
            states = rows(writer, "STATE")
            assert [int(r.split()[1]) for r in states] == [1800, near, near+1], (build, route, "boundary")
            assert states[0] == f"STATE 1800 {raw} {digest}", (build, route, "1800")
            assert [int(r.split()[2]) for r in states[1:]] == [below, above]
            assert rows(reader, "STATE") == states[1:2] and not rows(reader, "REFUSED")
            end = one(writer, "END")
            assert end == one(reader, "END") and int(end[1]) == near+13, (build, route, "continuation")
            assert all(re.fullmatch(r"STATE [0-9]+ [0-9]+ [a-f0-9]{64}", s) for s in states)
            assert len(end) == 3 and re.fullmatch("[a-f0-9]{64}", end[2])
            assert re.fullmatch("REFUSED " + re.escape(REFUSAL) + r" primary=[1-9]\d* backup=[1-9]\d* both unchanged",
                                " ".join(one(writer, "REFUSED")))
            if route == "focus":
                horizon = (OUT / "candidate/d1-port/limit-read.log").read_text().splitlines()
                assert one(horizon, "HORIZON_OK")[2:] == end[1:]
            else:
                print(build, route, "no offer / one / multiple", survey(writer, route))
            controls.append(states + [end] + rows(writer, "OPTIONS") + rows(writer, "DIRECT") + rows(writer, "OFFER"))
        assert controls[0] == controls[1], (route, "parent mismatch")
        print(route, "saved", near, below, "refused", near+1, above, "backup preserved, continued", *end[1:])


def tour(name):
    count = TOURS[name]
    return f"TOUR_OK {name} checks={count} frames={356 if name == 'film' else 0}"


def book_pages(data):
    pages = {}
    for row in rows(data, "PAGE"):
        _, label, tick, actor, payload = row.split(" ", 4)
        assert label not in pages
        pages[label] = int(tick), int(actor), json.loads(payload)
    return pages


def read_tour(data):
    pages = book_pages(data)
    assert pages["table"][:2] == (5, 6)
    assert "No meal was offered" in pages["table"][2]["copy"]
    assert "Only task offered" in pages["reason"][2]["copy"]
    assert "Hunger then · low." in pages["reason"][2]["copy"]
    assert all("Hungry" not in item[2]["copy"] for item in pages.values())
    # The panel can switch sides when the selected villager moves.
    assert pages["return"][:2] == pages["used"][:2] == (20, 6)
    assert pages["return"][2] == dict(pages["used"][2], left=False)
    assert pages["back"] == pages["memory"]
    assert pages["diner"][:2] == (20, 13)
    assert "Holly used it at 20 s" in pages["used"][2]["copy"]
    assert pages["listener"][:2] == (56, 6) and "Heard from Briar" in pages["listener"][2]["copy"]
    assert pages["speaker"][:2] == (56, 7) and "Saw rain" in pages["speaker"][2]["copy"]
    assert pages["none"][:2] == (56, 39) and "No memory" in pages["none"][2]["copy"]
    assert pages["clearing"][:2] == (56, 104)


def screenshots():
    project = log("project", "TOUR_OK normal checks=10416 frames=0")
    assert rows(project, "PAGE") == rows(log("normal", tour("normal")), "PAGE")
    extracted = log("extracted", tour("offers"))
    assert rows(extracted, "PAGE") == rows(log("offers", tour("offers")), "PAGE")
    pages = book_pages(extracted)
    for label, tick, actor, term in [
        ("wait", 12, 6, "No recorded cause"), ("before", 24, 6, "No task was offered"),
        ("cloud", 56, 12, "passing cloud"), ("recovery", 56, 13, "recovering"),
        ("earlier-rain", 56, 13, "passing cloud"), ("options", 96, 11, "Pray 18, Talk with Gale 20")]:
        assert pages[label][:2] == (tick, actor) and term in pages[label][2]["copy"]
    assert pages["before"][2]["chapter"] == "Earlier · 12 s" and "Missed" not in pages["before"][2]["copy"]
    assert any("Forward Mobile" in line for line in log("startup-zip", None))
    print("Extracted ZIP startup, normal and rendered offers match")

    for name, size, tag in [
        ("extracted",(1280,720),"options"), ("offers",(1280,720),"options"), ("normal",(1280,720),"used"), ("small",(640,360),"listener"),
        ("wide",(960,432),"memory"), ("tablet",(1024,768),"clearing"),
        ("early",(832,468),"released"), ("late",(832,468),"result"),
        ("water",(832,468),"result"), ("locks",(832,468),"busy"),
        ("double",(832,468),"cloud"), ("film",(640,360),"home"),
        ("desktop",(832,468),"endpoint"), ("fast",(960,540),"endpoint"), ("package",(960,540),"endpoint")]:
        png = (OUT / "pics" / name / (tag+".png")).read_bytes()
        assert png[:8] == b"\x89PNG\r\n\x1a\n" and struct.unpack(">II", png[16:24]) == size, name
        if name in ("desktop", "fast", "package"):
            continue
        data = log(name, tour("offers" if name == "extracted" else name))
        if name in ("normal", "small", "wide", "tablet", "film"):
            read_tour(data)
        assert any("Forward Mobile" in line for line in data)
        if name == "normal":
            assert rows(data, "PRIVATE_OK") == ["PRIVATE_OK 6 beliefs", "PRIVATE_OK 6 account",
                                                 "PRIVATE_OK 39 beliefs", "PRIVATE_OK 104 builders"]
        if name == "locks":
            assert [r.split()[2] for r in rows(data, "WORKER")] == ["saved", "restored"]
        if name == "film":
            count = int(data[-2].split("frames=")[-1])
            assert count == 356
            tags = {r.split()[1] for r in rows(data, "PAGE")}
            assert {"used","diner","listener","speaker","back","none","clearing","pickup","result","home"} <= tags
            stream = json.loads(subprocess.check_output(["ffprobe","-v","error","-count_frames",
                "-show_streams","-of","json",OUT/"walkthrough.mp4"]))["streams"][0]
            assert (stream["width"],stream["height"]) == size and stream["r_frame_rate"] == "4/1"
            assert int(stream["nb_read_frames"]) == count
            print("Uncut captures",count,"frames,",count/4,"seconds")
    print("Viewport tours and endpoints verified")


def d1():
    saved = OUT / "candidate/d1-port"
    markers = {
        "scenario-write": "SCENARIO_OK", "scenario-read": "RESTART_OK drought 12 -> 24",
        "forgeries": "FORGERIES_OK", "readback": "READBACK_OK", "clock": "CLOCK_OK",
        "faults": "FAULTS_OK 16 atomic faults, 2 broken anchors, invalid and stale commands, external allocator gap",
        "storage-write": "STORAGE_OK malformed=20 failures=4 retry=1",
        "storage-read": "RECOVERY_OK plain and compressed, continuation 36 c013ac51dbcb2b66188a01d7d54da3080dca63cb92ca89e1d6e5e1839cc76d50",
    }
    for name, marker in markers.items():
        data = (saved / (name+".log")).read_text().splitlines()
        assert data[0] == ENGINE and data[-2:] == [marker, "EXIT 0"], name
        assert rows(data, "EXIT") == ["EXIT 0"]
        expected = (["RESTART_OK focus 12 -> 24", marker] if name == "scenario-read" else [marker])
        assert rows(data, marker.split()[0]) == expected
    print("D1 recovery, rollback, forgeries, readback, clock, faults and storage verified")


def regression():
    d1()
    for name in ["inherited","candidate"]:
        data = subprocess.check_output([sys.executable,HERE.parent/"1e-1/check.py",OUT/name], text=True)
        assert data.splitlines()[-1] == "PORT_VERIFIED" and "port D1_OK 1367 focused, 5179 history, known launcher only" in data
        print(name, "PORT_VERIFIED")
    assert (OUT/"inherited/logs/reference.log").read_bytes() == (OUT/"candidate/logs/reference.log").read_bytes()
    v = log("v1","V1_OK")
    assert rows(v, "RETAINED_OK") == ["RETAINED_OK"]
    assert rows(v, "FAST_CONTROLS_OK") == ["FAST_CONTROLS_OK accepted=8 refused=48 live=3"] * 2
    print(*rows(v,"FAST_CONTROLS_OK"))
    print(log("candidate-v1","FAST_CONTROLS_OK accepted=5 refused=45 live=0")[-2])
    village = OUT/"village"
    data = subprocess.check_output([sys.executable,HERE.parent/"1e-1b/verify.py",village/"logs"], text=True)
    assert data.splitlines()[-2:] == ["LOGIC_OK 258", "VILLAGE_VERIFIED"]
    log("logic2", "LOGIC_OK 258", village)
    for route in ["rain","silence"]:
        for mode in ["write","read","limit"]:
            name = route+"-"+mode
            marker = (f"LIMIT_OK 2160 {REFUSAL} continued=2172" if mode == "limit"
                      else "MATRIX_OK " + json.dumps([route, mode]))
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
    decisions()
    print(log("fit","FIT_OK 439531 pages 2481")[-2])
    print(log("navigation","NAV_OK 9153")[-2])
    audited_offers()
    adjacent()
    live("desktop",controls("rain"))
    silence = controls("silence")
    live("fast",silence)
    live("package",silence)
    screenshots()
    regression()
    print("WHY_VERIFIED")
