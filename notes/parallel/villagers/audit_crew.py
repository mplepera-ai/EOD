"""Reconstruct every observation from the response fixture, independently of Godot."""
import csv
import gzip
import json
import math
import sys
from collections import Counter
from pathlib import Path

SOURCE = Path(__file__).resolve().parents[3] / "game/prototypes/eod_agents"
FIXED = json.loads((SOURCE / "crew-replies.json").read_text())
HOME = json.loads((SOURCE / "first-home.json").read_text())
CASES = ["supply", "last_log", "meal", "rest", "shortage", "blocked", "relief"]


def swept_gap(a, b):
    def gap(f):
        x, y = (complex(*w["pos"]) for w in f["actors"])
        return x - y
    start = gap(a)
    relative = gap(b) - start
    t = min(1, max(0, -(start / relative).real)) if relative else 0
    return abs(start + t * relative)


def verify(out, name, timeline, receipts):
    run = json.loads((out / (name + ".json")).read_text())
    frames, events = run["frames"], run["events"]
    assert run["case"] == name and frames[-1]["done"] and not frames[-1]["failure"]
    assert [w["pos"] for w in frames[0]["actors"]] == [w["pos"] for w in HOME["workers"]]
    previous, links, requests, grants, arrivals = {}, {}, {}, {}, {}
    index, seen = 0, set()
    phase = {301: 0, 302: 0, 401: HOME["meal"]["portions"]}
    work, delays, interruptions, denied = 0, 0, 0, 0
    min_gap = 10000
    early = unconfirmed = 0
    for t, f in enumerate(frames):
        assert t == f["tick"] and [w["id"] for w in f["actors"]] == [201, 202]
        if t:
            prior = frames[t - 1]
            min_gap = min(min_gap, swept_gap(prior, f))
            for a, b in zip(prior["actors"], f["actors"]):
                pace = 137 if a["id"] == 201 else (115 if a["loaded"] else 154)
                delta = math.dist(a["pos"], b["pos"])
                assert delta <= pace
                if a["stage"] != "walking":
                    assert delta == 0
                if delta and a["activity"] != "Leaving the shift":
                    assert a["claim"] and a["claim"] in grants
            if f["closed"]:
                assert prior["actors"][1]["pos"] == f["actors"][1]["pos"]
                assert f["actors"][1]["loaded"]
                delays += 1
        for e in events[index:f["last"]]:
            index += 1
            actor, op, key = e["actor"], e["op"], e["key"]
            assert e["tick"] == t and e["seq"] == index and e["after"] == previous.get(actor, 0)
            assert f["actors"][actor - 201]["pos"] == e["pos"]
            previous[actor] = index
            record = e.get("record", {})
            timeline.writerow([name, t, index, actor, op, key, e["decision"], e["claim"] or "",
                               record.get("id", ""), record.get("action", ""), *e["pos"], e["reason"]])
            if op == "propose":
                r = e["ranking"]
                task = FIXED["offers"][key]
                assert e["decision"] == index and e["need"]["shelter"] == 1
                assert r["tasks"] == [task] and r["worker"] == actor and r["tick"] == t
                assert r["considered"] == [task["id"]] and r["preference"]["task"] == e["task"] == task["id"]
                assert r["preference"]["action"] == task["kind"] and not r["household"]["awarded"]
                assert e["source_receipt"] == links.get(task["source"], 0)
                assert task["source"] != 303 and key not in requests
                requests[key] = e
            if op in ("accepted", "refused"):
                reply = FIXED["answers"][key]
                assert e["reply"] == reply and reply["worker"] == actor
                assert e["decision"] == requests[key]["seq"] and e["pos"] == requests[key]["pos"]
                assert t == requests[key]["tick"] + reply["delay"] < reply["expires"]
                if op == "accepted":
                    assert e["claim"] == reply["claim"] and e["claim"] not in grants
                    grants[e["claim"]] = e
                else:
                    assert reply["refusal"] == e["reason"] and not e["claim"]
                    denied += 1
            if op == "arrived":
                assert e["pos"] == e["goal"]
                if e["leg"] != "leave":
                    assert grants[e["claim"]]["actor"] == actor
                    target = {"deliver": FIXED["plot"], "rest": FIXED["mat"]}.get(
                        e["leg"], FIXED["offers"][key]["position"])
                    assert e["goal"] == target
                    arrivals[actor, e["claim"], e["leg"]] = e
            if op == "interrupt":
                interruptions += 1
            if op != "receipt":
                continue
            action, claim, source = record["action"], record["claim"], record["source"]
            assert record == FIXED["receipts"][key + "/" + action]
            assert record["id"] not in seen and claim == e["claim"] and actor == record["worker"]
            assert e["decision"] == grants[claim]["decision"] and t < grants[claim]["reply"]["expires"]
            arrival = arrivals[actor, claim, e["leg"]]
            early += int(t <= arrival["tick"] or e["pos"] != arrival["pos"])
            assert arrival["tick"] == e["arrival"] and early == 0
            assert record["before"] == phase[source] and e["previous_receipt"] == links.get(source, 0)
            if action in ("half", "cut"):
                assert e["leg"] == "fell" and t >= arrival["tick"] + 2
                work += 2
            if action in ("meal", "rest"):
                assert t == arrival["tick"] + 3
            if action in ("pickup", "deliver"):
                assert grants[claim]["reply"]["units"] in (1, 2)
                assert actor == 202
            if action == "pickup":
                assert e["leg"] == "haul"
            if action == "deliver":
                assert e["leg"] == "deliver"
            def balance(which):
                if source == 401:
                    return [0, 0, 0, 0, record[which]]
                state = FIXED["sources"][str(source)][record[which]]
                return [state["strokes"], *(len(state[k]) for k in ("loose", "cargo", "site")), ""]
            receipts.writerow([name, t, actor, e["decision"], key, e["claim"], arrival["seq"],
                               arrival["tick"], record["id"], e["previous_receipt"], action, source,
                               record["site"], *balance("before"), *balance("after")])
            phase[source] = record["after"]
            links[source] = record["id"]
            seen.add(record["id"])
        assert index == f["last"]
        stock = f["supply"]
        unconfirmed += int(stock["portions"] != phase[401])
        ids, carried, delivered = [], [], []
        for source in (301, 302):
            state = stock[str(source)]
            unconfirmed += int(state != FIXED["sources"][str(source)][phase[source]])
            assert unconfirmed == 0
            logs = state["loose"] + state["cargo"] + state["site"]
            expected = [f"{source}-{i}" for i in (1, 2, 3)] if state["strokes"] == 4 else []
            assert sorted(logs) == expected
            ids += logs
            carried += state["cargo"]
            delivered += state["site"]
        assert len(ids) == len(set(ids)) and len(carried) <= HOME["carry_limit"]
        assert len(delivered) == f["delivered"] and bool(carried) == f["actors"][1]["loaded"]
        assert not f["actors"][0]["loaded"]
    assert index == len(events) and min_gap >= 100 - 1e-8
    assert work == (4 if name == "shortage" else 8) and not carried
    assert len(delivered) == (3 if name == "shortage" else 6)
    assert denied == int(name in ("shortage", "last_log"))
    assert interruptions == int(name in ("meal", "relief"))
    assert delays == (4 if name == "blocked" else 0)
    if name == "last_log":
        assert requests["contender"]["tick"] == requests["winner"]["tick"]
        for label in ("access_a", "access_b"):
            permit = FIXED["answers"][label]
            assert permit["units"] == 0
            assert arrivals[permit["worker"], permit["claim"], "approach"]["tick"] <= requests["winner"]["tick"]
    if name in ("meal", "relief"):
        assert phase[401] == int(name == "relief")
        key = "resume" if name == "meal" else "cover"
        assert requests[key]["source_receipt"] == FIXED["receipts"]["oak/release"]["id"]
        assert requests[key]["actor"] == (201 if name == "meal" else 202)
    if name == "rest":
        pause = [f for f in frames if f["actors"][1]["activity"] == "Resting with load"]
        assert len(pause) == 3 and all(f["actors"][1]["loaded"] for f in pause)
        assert all(f["actors"][1]["energy_bps"] == 1500 for f in frames[21:27])
        assert frames[27]["actors"][1]["energy_bps"] == 500
    if name == "meal":
        assert all(f["actors"][0]["hunger_bps"] == 1900 for f in frames[11:24])
        assert frames[24]["actors"][0]["hunger_bps"] == 700
    return [name, f["tick"], len(events), len(grants), denied, len(seen), work,
            len(delivered), delays, round(min_gap), early, unconfirmed]


def priority(out):
    with (out / "priority.csv").open() as handle:
        rows = list(csv.DictReader(handle))
    assert len(rows) == 4138
    counts = Counter()
    for name in ("quiet", "rain"):
        with (Path(__file__).parent / "v2" / (name + "-visits.csv")).open() as handle:
            baseline = list(csv.DictReader(handle))
        chosen = [r for r in rows if r["route"] == name]
        assert len(chosen) == len(baseline)
        for a, b in zip(baseline, chosen):
            assert all(a[k] == b[k] for k in ("worker", "event", "tick", "partner"))
            assert (a["preference"] or a["service"]) == b["raw_preference"]
            assert a["service"] == b["booked"] == b["scheduled"] and b["visit_agreed"] == "false"
            counts[b["booked"]] += 1
            counts["protected"] += b["raw_preference"] == "socialize"
    assert counts == dict(eat=2247, rest=1891, protected=1421)
    print("V2_MATCH", dict(counts), "displaced 0")


def main(out):
    assert __debug__
    priority(out)
    with (out / "workers.csv").open("w") as log, (out / "summary.csv").open("w") as table, (
        out / "receipts.csv").open("w") as proof:
        receipts = csv.writer(proof, lineterminator="\n")
        fields = "case tick worker decision task claim arrival_event arrived receipt source_parent effect source site".split()
        receipts.writerow(fields + [k + "_" + when for when in ("before", "after")
                                     for k in ("strokes", "loose", "cargo", "plot", "portions")])
        timeline, summary = (csv.writer(f, lineterminator="\n") for f in (log, table))
        timeline.writerow("case tick sequence worker event task decision claim receipt effect x_cm z_cm reason".split())
        summary.writerow("case ticks events permissions refusals receipts strokes delivered blocked_ticks min_gap_cm early_work unreceipted_stock_changes".split())
        for name in CASES:
            summary.writerow(verify(out, name, timeline, receipts))
    ordered = b"".join((out / (name + ".json")).read_bytes() for name in CASES)
    (out / "traces.jsonl.gz").write_bytes(gzip.compress(ordered, mtime=0))
    print("AUDIT_OK all observed changes match fixed responses and every receipt follows arrival")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
