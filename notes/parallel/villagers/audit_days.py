"""Reconstruct the detached schedules, independently of the game and renderer."""
import csv
import gzip
import json
import math
import sys
from collections import Counter, defaultdict
from pathlib import Path

LENGTH, DAY, LONG = 1800, 288, 24
ROLES = ["Worker", "Caregiver", "Farmer", "Hauler", "Builder"]
HOME = json.loads((Path(__file__).resolve().parents[3] / "game/prototypes/eod_agents/first-home.json").read_text())
TOTALS = "walk carry productive meal rest sleep visit wait".split()


def write(folder, name, rows):
    with (folder / (name + ".csv")).open("w") as dst:
        out = csv.DictWriter(dst, list(rows[0]), lineterminator="\n")
        out.writeheader()
        out.writerows(rows)


def as_text(counts):
    return " / ".join(f"{k} {n}" for k, n in counts.items())


def day_shift(w, tick):
    slot, ward = w["slot"], w["ward"]
    watch = (slot + 3 * (tick // DAY) + ward) % 10 < 3
    start = 79 + (slot * 7 + ward * 9) % 23 if watch else 166 + (slot * 23 + ward * 9) % 33
    return start <= tick % DAY < start + w["night"]


def person(w, orders, output, info, pairs, places, extra):
    events = w["events"]
    who = dict(info, id=w["id"], name=w["name"])
    count, spent, friends, skills = Counter(), Counter(), Counter(), Counter()
    on_duty = []
    sleeps = set()
    last_friend = last_end = 0
    pos = w["origin"]
    pressure = events[0]["needs"].copy()
    peak = pressure[:2]
    care = []
    due = {k: 0 for k, n, lim in zip(("eat", "rest"), pressure, (1000, 800)) if n >= lim}
    day_jobs = defaultdict(list)
    for e in events:
        action, start, end, seat = e["key"], e["start"], e["end"], e["seat"]
        assert e["actor"] == w["id"] and last_end == start < LENGTH and start < end
        assert e["needs"] == pressure and e["reason"]
        last_end = end
        if action in ("eat", "rest"):
            assert action in due and seat in range(3)
            places[action, seat].append((e["legs"][-1][1], end))
            if seat == 2:
                prep = orders[e["preparation"]]
                assert prep["end"] <= start and prep["worker"] == e["helper"]
                assert prep["key"] == ("table" if action == "eat" else "mats")
                assert prep["id"] not in extra
                extra.add(prep["id"])
        elif action == "socialize":
            assert e["partner"] != w["id"] and e["partner"] != last_friend
            assert pressure[2] >= 1000 and not due
            assert not any(day_shift(w, x) for x in range(start, end))
            pairs[start, min(w["id"], e["partner"]), max(w["id"], e["partner"])].append(e)
            if end <= LENGTH:
                friends[e["partner"]] += 1
                last_friend = e["partner"]
        elif action == "sleep":
            assert day_shift(w, start) and e["point"] == w["origin"] and not due
            assert e["legs"][-1][2] - e["legs"][-1][1] >= 6
            sleeps.add(start // DAY)
        elif action != "idle":
            assert not due and not any(day_shift(w, x) for x in range(start, end))
            o = orders[e["order"]]
            assert o["posted"] <= start and (o["worker"], o["end"], o["key"]) == (w["id"], end, action)
            assert o["id"] not in places["booked"]
            places["booked"].append(o["id"])
            places["station", action].append((start, end))
            assert e["point"] == (o["to"] or o["point"])
            assert e["legs"][-1][0] == "work" and end - e["legs"][-1][1] == o["time"]
            if o["to"]:
                assert any(p[0] == "load" and p[3] == o["point"] for p in e["legs"])
                assert e["legs"][-2][0] == "carry"
            if o["step"] >= 0:
                assert e["legs"][0][:3] == ["reply", start, start + 2]
            if end <= LENGTH:
                skills[o["role"]] += 1
                count["duty"] += int(o["lead"] == w["id"])
                count["cover"] += int(o["lead"] != w["id"])
                count["house"] += int(o["step"] >= 0)
                day_jobs[(end - 1) // DAY].append(action)
        if end <= LENGTH:
            count[action] += 1
        for phase, a, b, origin, target in e["legs"]:
            assert pos == origin and b > a
            pos = target
            if phase in ("walk", "carry"):
                pace = w["pace"] if phase == "walk" else w["pace"] * 3 // 4
                assert (b - a - 1) * pace < math.dist(origin, target) <= (b - a) * pace
            else:
                assert origin == target
            if a >= LENGTH:
                continue
            assert len(on_duty) == a
            group = {"work": "productive", "load": "productive", "service": "meal" if action == "eat" else "rest",
                     "reply": "wait", "meet": "wait"}.get(phase, phase)
            assert group in TOTALS
            span = min(LENGTH, b) - a
            spent[group] += span
            reason = {"reply": "Awaiting supplier", "meet": "Waiting for partner"}.get(phase, e["reason"])
            on_duty.extend([(group, reason)] * span)
        assert pos == e["point"] and e["legs"][-1][2] == end
        for tick in range(start, min(LENGTH, end) + 1):
            if tick > start and tick % 12 == 0:
                pressure = [min(10000, n + d) for n, d in zip(pressure, (220, 160, 25))]
            if action == "socialize":
                assert pressure[0] < 1000 and pressure[1] < 800
            if tick == end:
                if action in ("eat", "rest"):
                    i = int(action == "rest")
                    before = pressure[i]
                    pressure[i] = max(0, before - (1000 if i else 1200))
                    care.append([action, due.pop(action), start, tick, before, pressure[i], seat])
                if action == "sleep":
                    pressure[1] = max(0, pressure[1] - 1000)
                    due.pop("rest", None)
                if action == "socialize":
                    pressure[2] = max(0, pressure[2] - 60)
            for i, (key, limit) in enumerate([("eat", 1000), ("rest", 800)]):
                if pressure[i] >= limit:
                    due.setdefault(key, tick)
                peak[i] = max(peak[i], pressure[i])
    assert peak == w["peak"] and care == w["care_log"] and due == w["due"]
    assert len(on_duty) == sum(spent.values()) == LENGTH and set(range(6)) <= sleeps
    assert len(friends) >= 2 and len(skills) >= 2 and count["cover"] and count["duty"]
    assert count["eat"] and count["rest"] and max(peak) < 2500
    delays = Counter()
    for key, at, booked, done, before, after, seat in care:
        delays[key] = max(delays[key], done - at)
        if done - at >= LONG:
            detail = Counter(k if k != "wait" else reason for k, reason in on_duty[at:done])
            output["access_delays"].append(dict(who, service=key, due=at, booked=booked, completed=done,
                                                duration=done - at, time_in_each_activity=as_text(detail)))
    longest = n = 0
    reasons = Counter()
    for tick, (group, reason) in enumerate(on_duty + [("end", "")]):
        if group == "wait":
            n += 1
            reasons[reason] += 1
            longest = max(longest, n)
        else:
            if n >= LONG:
                output["waits"].append(dict(who, start=tick - n, end=tick, ticks=n, causes=as_text(reasons)))
            reasons.clear()
            n = 0
    for day in range(7):
        items = on_duty[day * DAY:(day + 1) * DAY]
        tally = Counter(k for k, _ in items)
        timeline = [e for e in events if day * DAY < e["end"] <= (day + 1) * DAY and e["end"] <= LENGTH]
        output["calendar"].append(dict(who, day=day + 1, ticks=len(items), **{k: tally[k] for k in TOTALS},
                                        meals=sum(e["key"] == "eat" for e in timeline),
                                        rests=sum(e["key"] == "rest" for e in timeline),
                                        partners=" ".join(str(e["partner"]) for e in timeline if e["partner"]),
                                        jobs=" ".join(day_jobs[day])))
    output["people"].append(dict(who, trade=ROLES[w["role"]], second=ROLES[w["second"]], duty=w["duty"],
        pace=w["pace"], meals=count["eat"], rests=count["rest"], nights=len(sleeps), peak_hunger=peak[0],
        peak_fatigue=peak[1], longest_meal=delays["eat"], longest_rest=delays["rest"],
        needs_at_cutoff=as_text(due), visits=count["socialize"], partners=len(friends), contacts=as_text(friends),
        jobs=sum(skills.values()), trade_jobs=skills[w["role"]], own_duty=count["duty"], covers=count["cover"],
        water=count["water"], home_jobs=count["house"], longest_wait=longest,
        unfinished=sum(o["worker"] == w["id"] and o["end"] > LENGTH for o in orders.values()),
        unassigned_duties=sum(o["lead"] == w["id"] and not o["worker"] for o in orders.values()),
        lost_bids=w["lost"], walk_pct=round(100 * (spent["walk"] + spent["carry"]) / LENGTH, 2),
        **{k: spent[k] for k in TOTALS}))
    return on_duty

def check_run(data, output):
    info = dict(route="rain" if data["rain"] else "quiet", ward=data["ward"])
    orders = {o["id"]: o for o in data["orders"]}
    names = {w["id"]: w["name"] for w in data["people"]}
    assert len(names) == 10 and len(orders) == len(data["orders"])
    pairs, places, extra = defaultdict(list), defaultdict(list), set()
    lost = Counter(row[1] for row in data["conflicts"])
    for tick, actor, order, winner, score in data["conflicts"]:
        assert actor != winner and orders[order]["posted"] <= tick
    traces = {}
    for w in data["people"]:
        w["lost"] = lost[w["id"]]
        traces[w["id"]] = person(w, orders, output, info, pairs, places, extra)
    assert sorted(places.pop("booked")) == sorted(o["id"] for o in orders.values() if o["worker"])
    assert sum(data["places"].values()) == len(extra)
    met = {}
    for (start, a, b), events in sorted(pairs.items()):
        x, y = events
        assert a < b and x["partner"] == y["actor"] and x["actor"] == y["partner"]
        assert x["seat"] == y["seat"] and x["legs"][-1][:3] == y["legs"][-1][:3]
        assert math.dist(x["point"], y["point"]) == 116
        assert start - met.get((a, b), -1000) >= 96
        met[a, b] = x["end"]
        places["socialize", x["seat"]].append((start, x["end"]))
        if x["end"] <= LENGTH:
            prior = [row[3] for row in data["ties"] if row[0] <= start and sorted(row[1:3]) == [a, b]]
            assert x["met"] == y["met"] == prior.count("visit")
            assert x["help"] == y["help"] == len(prior) - prior.count("visit")
            output["visits"].append(dict(info, start=start, end=x["end"], first=names[a], second=names[b],
                                         prior_visits=x["met"], shared_duties=x["help"], reason=x["reason"]))
    for slots in places.values():
        slots.sort()
        assert all(prev[1] <= cur[0] for prev, cur in zip(slots, slots[1:]))
    done = [q for q in orders.values() if 0 < q["end"] <= LENGTH]
    assert sum(p[3] == "visit" for p in data["ties"]) == sum(t <= LENGTH for t in met_values(pairs))
    water = [q for q in orders.values() if q["key"] == "water"]
    poured = [q for q in water if q in done]
    assert sorted(q["end"] for q in poured) == data["water"]
    assert len([q for q in orders.values() if q["key"] == "tend"]) == len(poured) + data["rain_rows"]
    assert all(q["posted"] + 47 > LENGTH or q in done for q in water)
    assert all(q["end"] - q["posted"] <= 47 for q in poured)
    for q in orders.values():
        if q["parent"]:
            parent = orders[q["parent"]]
            assert parent["end"] == q["posted"]
            if q["key"] == "tend":
                assert parent["key"] == "water"
        if q not in done:
            assert q["posted"] > LENGTH - 48
            output["unfinished"].append(dict(info, order=q["id"], posted=q["posted"], task=q["key"],
                                             lead=names[q["lead"]], worker=names.get(q["worker"], "open"),
                                             stage=traces[q["worker"]][-1][0] if q["worker"] else "awaiting worker"))
    # The external example has two marked trees, two-log capacity and four
    # construction stages. Reconstruct the expected flow from the event order.
    loose, installed, delivered, stage = {}, 0, 0, 0
    trees = {t["id"]: t["yield_timber"] for t in HOME["trees"] if not t.get("control")}
    assert len(data["stages"]) == 11 and data["stages"][0] == [0, 0, 0, 0, 0]
    for step, (tick, moved, used, work, oid) in enumerate(data["stages"][1:]):
        q = orders[oid]
        assert q["step"] == step and q["end"] == tick and q in done
        action = q["key"]
        source = next((t["id"] for t in HOME["trees"] if t["pos"] == q["point"]), 501)
        if action == "fell":
            assert source in trees and source not in loose and q["units"] == trees[source]
            loose[source] = q["units"]
        elif action == "haul":
            assert 0 < q["units"] <= HOME["carry_limit"] and q["to"] == HOME["home"]["pos"]
            loose[source] -= q["units"]
            delivered += q["units"]
        else:
            assert action == "build" and q["point"] == HOME["home"]["pos"]
            stage += 1
            installed = HOME["home"]["stages"][stage][1]
        assert (moved, used, work) == (delivered, installed, stage)
        assert min(loose.values()) >= 0 and 0 <= installed <= delivered
        assert sum(loose.values()) + delivered == sum(trees[k] for k in loose)
        output["homes"].append(dict(info, tick=tick, order=oid, worker=names[q["worker"]], task=action,
                                    delivered=delivered, installed=used, work=work, stage=HOME["home"]["stages"][work][0]))
    assert delivered == installed == HOME["home"]["required_timber"] and stage == HOME["home"]["required_work"]
    output["yards"].append(dict(info, requests=len(orders), complete=len(done), open=len(orders) - len(done),
        water_requests=len(water), water_delivered=len(poured), rain_supplied=data["rain_rows"],
        max_water_delay=max(q["end"] - q["posted"] for q in poured), home_tick=tick,
        lost_bids=len(data["conflicts"]), future_need_vetoes=data["avoided"], extra_places=len(extra)))


def met_values(pairs):
    return [group[0]["end"] for group in pairs.values()]


def audit(folder):
    output = defaultdict(list)
    raw = (folder / "days.jsonl").read_bytes()
    for row in raw.splitlines():
        check_run(json.loads(row), output)
    assert len(output["people"]) == 80
    with (folder / "controls.csv").open() as src:
        controls = list(csv.DictReader(src))
    different = 0
    for route in ("quiet", "rain"):
        staff = [p for p in output["people"] if p["route"] == route]
        assert len({p["id"] for p in staff}) == 40
        days = [p for p in output["calendar"] if p["route"] == route and p["day"] <= 6]
        # Ignore names, timing and partners for the variety check.
        assert len({r["jobs"] for r in days}) == 240
        for role in ROLES + ["All"]:
            group = [p for p in staff if role in ("All", p["trade"])]
            assert len(group) == (40 if role == "All" else 8)
            fields = "meals rests visits partners jobs trade_jobs own_duty covers water home_jobs lost_bids".split() + TOTALS
            output["roles"].append(dict(route=route, role=role, people=len(group),
                                         **{k: sum(p[k] for p in group) for k in fields}))
        for ward in range(4):
            runs = {c["setting"]: c for c in controls if c["route"] == route and int(c["ward"]) == ward}
            different += runs["full"]["ordered_visits_sha256"] != runs["no_rapport"]["ordered_visits_sha256"]
        for col, mode in [("trade_matches", "no_skills"), ("lead_matches", "no_duties")]:
            def total(variant):
                return sum(int(c[col]) for c in controls if c["route"] == route and c["setting"] == variant)
            assert total("full") > total(mode)
            print(route, col, total("full"), "vs", total(mode))
        print(route, output["roles"][-1])
    assert different > 0
    print("Ordered visits changed in", different, "of 8 households when earned rapport was omitted.")
    print("Contiguous waits at least 24 ticks", len(output["waits"]))
    for key, rows in output.items():
        write(folder, key, rows)
    (folder / "days.jsonl.gz").write_bytes(gzip.compress(raw, mtime=0))
    print("DAY_AUDIT_OK 144000 person-ticks, no visit crossed a need threshold, no double booking.")


if __name__ == "__main__":
    assert __debug__
    audit(Path(sys.argv[1]))
