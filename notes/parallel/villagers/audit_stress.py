"""Audit the V5 trace without using engine state or a running player."""
import copy
import csv
import gzip
import io
import json
import math
import sys
from collections import Counter, defaultdict
from pathlib import Path

from audit_days import HOME, LENGTH, day_shift, write

CASES = "quiet shortage bridge relief crops shrine surplus combined".split()
WARDS = ["West Ridge", "East Orchard", "South Meadow", "River Bend"]
CARE = (("eat", 1000, 1200), ("rest", 800, 1000))
SUPPLY = [("fell", 3), ("haul", 2), ("build", 1), ("haul", 1)] * 2 + [("build", 1)] * 2
ROOF = [("haul", 2), ("haul", 1), ("build", 1), ("build", 1)]


class Fault(Exception):
    def __init__(self, tick, reason):
        self.tick, self.reason = tick, reason
        super().__init__(f"tick {tick}, {reason}")


def check(ok, tick, why):
    if not ok:
        raise Fault(tick, why)


def risk(row, t):
    return any(a["start"] <= t < a["finish"] for a in row["alarms"])


def audit_person(row, w, orders, jobs, places, pairs, extra):
    wid, pos, previous = w["id"], w["origin"], 0
    levels = w["events"][0]["needs"].copy()
    due = {k: 0 for i, (k, limit, _) in enumerate(CARE) if levels[i] >= limit}
    care, nights, counts = [], set(), Counter()
    for e in w["events"]:
        start, end, action, seat = e["start"], e["end"], e["key"], e["seat"]
        cancelled = e.get("cancelled", False)
        check(previous == start < end and start < LENGTH and e["actor"] == wid, start, "schedule gap or overlap")
        check(not cancelled or action in ("build", "socialize"), end, "protected service interrupted")
        check(levels == e["needs"], start, "unearned relief or missing drift")
        if action not in ("idle", "eat", "rest"):
            check(not due, start, "essential care pending")
        if action == "sleep":
            check(day_shift(w, start) and e["point"] == w["origin"] and e["legs"][-1][0] == "sleep"
                  and end - e["legs"][-1][1] >= 6, start, "invalid night rest")
            nights.add(start // 288)
        if action in ("eat", "rest"):
            arrival = e["legs"][-1][1]
            check(action in due and seat in range(3) and e["legs"][-1][0] == "service"
                  and end - arrival == (4 if action == "eat" else 6), start, "invalid care booking")
            places[action, seat].append((arrival, end))
            if seat == 2:
                prep = orders[e["preparation"]]
                check(prep["id"] not in extra and prep["end"] <= start and prep["worker"] == e["helper"]
                      and prep["key"] == ("table" if action == "eat" else "mats"), start, "invalid extra place")
                extra.add(prep["id"])
        if action == "socialize":
            check(not risk(row, start), start, "new visit during crop emergency")
            check(e["partner"] != wid and levels[2] >= 1000 and seat in range(3), start, "invalid visit")
            pairs[start, *sorted([wid, e["partner"]])].append(e)
            if wid < e["partner"]:
                places[action, seat].append((start, end))
        if e["order"]:
            o = orders[e["order"]]
            check(o["posted"] <= start and e["order"] not in jobs and o["key"] == action
                  and o["worker"] == wid and o["end"] == end, start, "mismatched assignment")
            check(e["point"] == (o["to"] or o["point"]), end, "wrong destination")
            check(cancelled == o.get("cancelled", False) and e["legs"][-1][0] == "work"
                  and end - e["legs"][-1][1] == (5 if cancelled else o["time"]), end, "wrong service time")
            if o["step"] >= 0 or "roof" in o:
                check(e["legs"][0][:3] == ["reply", start, start + 2], start, "missing supplier reply")
            if o["to"]:
                loads = [leg for leg in e["legs"] if leg[0] == "load"]
                check(len(loads) == 1 and loads[0][3] == o["point"] and loads[0][2] - loads[0][1] == 2
                      and e["legs"][-2][0] == "carry" and 0 < o["units"] <= HOME["carry_limit"],
                      start, "invalid pickup")
            if o["step"] == 1 and row["bridge"] >= 0:
                legs = [l for l in e["legs"] if l[0] == "carry"]
                check(len(legs) == 2 and legs[0][1] == row["bridge"] and legs[0][4] == [650, 370]
                      and legs[1][3] == legs[0][4] and legs[1][1] == legs[0][2], row["bridge"], "closed crossing used")
            jobs[e["order"]] = e
            places[action, -1].append((start, end))
        if e["order"] or action == "socialize":
            for t in range(start, end):
                check(not day_shift(w, t), t, "assignment during sleep window")
        for phase, a, b, origin, dest in e["legs"]:
            check(origin == pos and previous == a < b, a, "discontinuous route")
            pace = w["pace"] * 3 // 4 if phase == "carry" else w["pace"]
            if phase in ("walk", "carry"):
                check((b-a-1)*pace < math.dist(origin, dest) <= (b-a)*pace, a, "wrong walking speed")
            else:
                check(origin == dest, a, "movement during service")
            pos, previous = dest, b
        check(pos == e["point"] and previous == end, end, "route ends early")
        for t in range(start, min(LENGTH, end) + 1):
            if t > start and t % 12 == 0:
                levels = [min(10000, p + d) for p, d in zip(levels, (220, 160, 25))]
            if action == "socialize":
                check(levels[0] < 1000 and levels[1] < 800, t, "visit crosses care threshold")
            if t == end and not cancelled:
                counts[action] += 1
                if action == "socialize":
                    levels[2] = max(0, levels[2] - 60)
                if action == "sleep":
                    levels[1] = max(0, levels[1] - 1000)
                    due.pop("rest", None)
                if action in ("eat", "rest"):
                    i = int(action == "rest")
                    before = levels[i]
                    levels[i] = max(0, before - CARE[i][2])
                    care.append([action, due.pop(action), start, t, before, levels[i], seat])
            for i, (key, limit, _) in enumerate(CARE):
                if levels[i] >= limit:
                    due.setdefault(key, t)
    check(previous >= LENGTH and set(range(6)) <= nights and counts["eat"] and counts["rest"],
          LENGTH, "missing sleep or care")
    check(w["care_log"] == care and w["due"] == due and w["person"]["needs"]["social_bps"] == levels[2],
          LENGTH, "incorrect service credit")
    return counts


def verify_pairs(row, pairs, places):
    visits, recalls = [], []
    for (start, a, b), events in pairs.items():
        check(len(events) == 2 and {e["partner"] for e in events} == {a, b}, start, "unilateral visit")
        first, second = events
        check(all(first.get(k) == second.get(k) for k in ("seat", "cancelled", "end"))
              and first["legs"][-1][:3] == second["legs"][-1][:3], start, "unequal release")
        if first["end"] > LENGTH:
            continue
        (recalls if first.get("cancelled") else visits).append([first["end"], a, b])
    for uses in places.values():
        uses.sort()
        for (_, end), (start, _) in zip(uses, uses[1:]):
            check(end <= start, start, "double-booked station or seat")
    actual = [r[:3] for r in row["ties"] if r[3] == "visit"]
    returned = [[n["tick"], n["worker"], n["partner"]] for n in row["incidents"] if n["kind"] == "return"]
    check(sorted(actual) == sorted(visits) and sorted(recalls) == sorted(returned), LENGTH, "visit credit mismatch")
    return len(visits), len(recalls)


def audit_queue(row, orders, jobs, reports, info):
    waits, pending, active = [], 0, 0
    for oid, o in orders.items():
        e = jobs.get(oid)
        start = e["start"] if e else LENGTH
        check(bool(e) == bool(o["worker"]), start, "missing job")
        cancelled = o.get("cancelled", False)
        accepted = bool(e and o["end"] <= LENGTH and not cancelled)
        check(o.get("received", False) == accepted, min(o["end"], LENGTH) if e else start, "invalid receipt")
        cursor = o["posted"]
        parts = row["delays"].get(str(oid), [])
        for a, b, why in parts:
            check(a == cursor < b <= start and why, cursor, "unexplained wait")
            cursor = b
        check(cursor == start, cursor, "unexplained wait")
        waits.append(start - o["posted"])
        if not e:
            pending += 1
        elif o["end"] > LENGTH:
            active += 1
        if waits[-1] >= 24 or not accepted or "alarm" in o:
            status = "cancelled" if cancelled else "done" if accepted else "active" if e else "waiting"
            reports["queue"].append(dict(info, order=oid, job=o["key"], alarm=o.get("alarm", ""),
                posted=o["posted"], assigned=start if e else "", worker=o["worker"] or "",
                end=o["end"] if accepted or cancelled else "", status=status, wait=waits[-1],
                cause=" / ".join(f"{a}–{b} {why}" for a, b, why in parts)))
        if e:
            check(waits[-1] <= 96, o["posted"] + 97, "assignment exceeded test limit")
        elif waits[-1] > 96:
            check(o["step"] == 4 and row["case"] == "shortage", o["posted"] + 97, "starved request")
    # Rebuild the contested awards, including the losing bids that may win
    # another station on the same tick. Arrival order must never break a tie.
    for t, ranks in row["contests"]:
        check(ranks == sorted(ranks), t, "wrong bid order")
        taken, assigned = set(), set()
        for rank in ranks:
            oid, worker = rank[-5:-3]
            o = orders[oid]
            if "alarm" in o:
                prior = orders[o["parent"]]["worker"] if o["parent"] else 0
                earlier = sum(1 for j in orders.values() if "alarm" in j and j["worker"] == worker
                              and jobs[j["id"]]["start"] < t)
                check(rank[:4] == [-3 if o["key"] == "tend" else -2, o["posted"], int(worker == prior), earlier],
                      t, "wrong emergency preference")
            elif t - o["posted"] >= 48 and "roof" not in o:
                check(rank[:2] == [-1, o["posted"]], t, "missing age preference")
            if worker in assigned or o["key"] in taken:
                continue
            check(oid in jobs and jobs[oid]["start"] == t and o["worker"] == worker, t, "wrong award")
            taken.add(o["key"])
            assigned.add(worker)
    return dict(max_assigned_wait=max(j["start"] - orders[i]["posted"] for i, j in jobs.items()),
                waiting=pending, active=active, contests=len(row["contests"]))


def audit_supply(row, orders, jobs):
    case = row["case"]
    stop, bridge, loss = row["stopped"], row["bridge"], row["loss"]
    check((bridge >= 0) == (case in ("bridge", "combined")) and
          (stop >= 0) == (case in ("relief", "combined")) and
          (loss >= 0) == (case in ("shortage", "combined")), LENGTH, "missing disturbance")
    stages = [[0, 0, 0, 0, 0]]
    moved = fitted = work = loose = previous = 0
    home = [o for o in orders.values() if o["step"] >= 0]
    for o in home:
        i, oid, t = o["step"], o["id"], o["posted"]
        check(i == len(stages) - 1 and (o["key"], o["units"]) == SUPPLY[i] and o["parent"] == previous,
              t, "out-of-sequence home order")
        previous = oid
        source = HOME["home"]["pos"] if o["key"] == "build" else HOME["trees"][int(i >= 4)]["pos"]
        check(o["point"] == source and (o["key"] != "haul" or o["to"] == HOME["home"]["pos"]),
              t, "unauthorized source or destination")
        if i == 4 and loss >= 0:
            check(loss == t, t, "withdrawal mistimed")
            if case == "shortage":
                check(not o["worker"] and row["delays"][str(oid)] == [[t, LENGTH, "Tree unavailable"]],
                      t, "withdrawn cut accepted")
                continue
            check(jobs[oid]["start"] >= t + 60, jobs[oid]["start"], "quarantine breached")
        e, end = jobs[oid], o["end"]
        if i == 3 and bridge >= 0:
            check(e["start"] >= bridge + 36, e["start"], "return before bridge reopened")
        if o.get("cancelled"):
            check(i == 2 and stop == end and not o.get("received"), end, "cancelled service credited")
            continue
        if i == 2 and stop >= 0:
            old = orders[o["parent"]]
            check(old.get("cancelled") and old["worker"] == o["replaces"] != o["worker"]
                  and e["start"] >= stop + 6 and t == stop and o["time"] + 5 == old["time"] == 12,
                  e["start"], "bad construction handoff")
        if o["key"] == "fell":
            loose += o["units"]
        elif o["key"] == "haul":
            loose -= o["units"]
            moved += o["units"]
        else:
            fitted += 2 if work < 3 else 0
            work += 1
        check(0 <= fitted <= moved <= 6 and loose >= 0 and o.get("received"), end, "unsupported home progress")
        stages.append([end, moved, fitted, work, oid])
        check(row["stages"][i + 1] == stages[-1], end, "wrong home receipt")
    target = (3, 2, 1, 0) if case == "shortage" else (6, 6, 4, 0)
    check(stages == row["stages"] and (moved, fitted, work, loose) == target, LENGTH, "wrong home balance")
    roof = [o for o in orders.values() if "roof" in o]
    permit = case in ("combined", "surplus")
    check(row["reserve"] == 3 * permit and len(roof) == 4 * permit, LENGTH, "unauthorized shrine stock")
    if not permit:
        check(not row["shrine"], LENGTH, "unauthorized shrine")
        if case == "shrine":
            holds = [n["reason"] for n in row["incidents"] if n["kind"] == "defer"]
            check(len(holds) == 2 and holds[-1].startswith("No spare"), stages[-1][0], "missing hold")
        return
    ready = max([stages[-1][0]] + [a["finish"] for a in row["alarms"]])
    ledger = [[ready, 0, 0, 0, 0]]
    moved = previous = 0
    for i, o in enumerate(roof):
        start = jobs[o["id"]]["start"]
        check(o["posted"] == ledger[-1][0] and o["posted"] >= ready and not risk(row, start)
              and o["parent"] == previous, o["posted"], "shrine displaced essentials")
        check(o["roof"] == i and (o["key"], o["units"]) == ROOF[i] and o.get("received")
              and o["point"] == ([-820, 120] if i < 2 else [475, 320])
              and (i >= 2 or o["to"] == [475, 320]), start, "wrong shrine supply")
        if i < 2:
            moved += o["units"]
        previous = o["id"]
        ledger.append([o["end"], moved, [0, 0, 2, 3][i], max(0, i - 1), previous])
    check(row["shrine"] == ledger and moved == 3, ledger[-1][0], "wrong shrine balance")


def audit(row, reports):
    info = dict(case=row["case"], ward=WARDS[row["ward"]])
    orders = {o["id"]: o for o in row["orders"]}
    jobs, places, pairs, extra = {}, defaultdict(list), defaultdict(list), set()
    names = {w["id"]: w["name"] for w in row["people"]}
    check(len(names) == 10 and len(orders) == len(row["orders"]), 0, "duplicate ID")
    counts = Counter()
    for w in row["people"]:
        individual = audit_person(row, w, orders, jobs, places, pairs, extra)
        counts.update(individual)
        services = [orders[e["order"]] for e in w["events"] if e["order"] and orders[e["order"]].get("received")]
        elapsed = {key: max(c[3]-c[1] for c in w["care_log"] if c[0] == key) for key in ("eat", "rest")}
        pending = max((LENGTH-t for t in w["due"].values()), default=0)
        check(len(services) > 0 and pending <= 48, LENGTH, "no work or stranded care")
        reports["people"].append(dict(info, id=w["id"], name=w["name"], duty=w["duty"], jobs=len(services),
            covered=sum(o["lead"] != w["id"] for o in services), emergency=sum("alarm" in o for o in services),
            home=sum(o["step"] >= 0 for o in services), shrine=sum("roof" in o for o in services),
            meals=individual["eat"], rests=individual["rest"], sleeps=individual["sleep"],
            longest_meal=elapsed["eat"], longest_rest=elapsed["rest"], visits=individual["socialize"],
            pending_at_end=" / ".join(f"{k} since {v}" for k, v in w["due"].items()), oldest_pending=pending))
    visits, recalls = verify_pairs(row, pairs, places)
    audit_supply(row, orders, jobs)
    stats = audit_queue(row, orders, jobs, reports, info)
    responders, times = Counter(), []
    for number, alarm in enumerate(row["alarms"], 1):
        a, b = [orders[alarm[k]] for k in ("water", "tend")]
        t, end = alarm["start"], alarm["finish"]
        check(t == a["posted"] and a["key"] == "water" and b["key"] == "tend" and
              a["end"] == b["posted"] and b["parent"] == a["id"] and b["end"] == end and
              a["alarm"] == b["alarm"] == number and a.get("received") and b.get("received"),
              t, "broken crop handoff")
        check(end - t <= 96, t + 97, "overdue emergency")
        times.append(end - t)
        responders.update([a["worker"], b["worker"]])
        reports["crops"].append(dict(info, row=number, alert=t, carrier=names[a["worker"]],
            start=jobs[a["id"]]["start"], delivered=a["end"], farmer=names[b["worker"]],
            took_over=jobs[b["id"]]["start"], finished=end, elapsed=end-t))
    check(all(row["responses"][str(w)] == responders[w] for w in names), LENGTH, "response tally")
    for n in row["incidents"]:
        reports["decisions"].append(dict(info, tick=n["tick"], seq=n["seq"], event=n["kind"],
            worker=names.get(n["worker"], ""), other=names.get(n["partner"], ""),
            order=n["order"] or "", reason=n["reason"]))
    care = [c for w in row["people"] for c in w["care_log"]]
    longest = max(c[3] - c[1] for c in care)
    check(longest <= 48, LENGTH, "excess care delay")
    home, shrine = row["stages"][-1], row["shrine"]
    reports["results"].append(dict(info, home=home[0] if home[3] == 4 else "", delivered=home[1],
        installed=home[2], work=home[3], shrine=shrine[-1][0] if shrine else "",
        alerts=len(times), longest_alert=max(times, default=0), responders=len(responders),
        meals=counts["eat"], rests=counts["rest"], sleeps=counts["sleep"], longest_care=longest,
        visits=visits, recalls=recalls, completed=sum(o.get("received", False) for o in orders.values()), **stats))


def negative_controls(original, reports):
    # One mutation per detached copy. A passing control needs the exact
    # reason and first observable tick, not just any exception.
    def use_bridge(r):
        legs = job(r, 31)["legs"]
        legs[-3][4] = legs[-2][3] = [550, 200]

    def false_visit(r):
        visit = next(e for e in r["people"][0]["events"] if e["partner"] and e["end"] == 44)
        visit.pop("cancelled")

    cases = [
        ("unearned relief or missing drift", 44, false_visit),
        ("closed crossing used", 111, use_bridge),
        ("cancelled service credited", 139, lambda r: r["orders"][33].update(received=True)),
        ("unexplained wait", 221, lambda r: r["delays"]["53"].clear()),
        ("shrine displaced essentials", 423, lambda r: r["orders"][104].update(posted=423)),
        ("wrong bid order", 44, lambda r: r["contests"][0][1].reverse()),
    ]

    def job(r, oid):
        return next(e for w in r["people"] for e in w["events"] if e["order"] == oid)

    for reason, tick, mutate in cases:
        row = copy.deepcopy(original)
        mutate(row)
        try:
            audit(row, defaultdict(list))
        except Fault as fault:
            if (fault.tick, fault.reason) != (tick, reason):
                raise
            reports["controls"].append(dict(injected=reason, expected=tick, first_bad_tick=fault.tick))
        else:
            raise RuntimeError(f"undetected {reason}")


def motion(row, out):
    """Only public playback fields. No pressure, traits, motivations or belief."""
    ox, oz = row["center"]
    for w in row["people"]:
        for e in w["events"]:
            o = row["orders"][e["order"] - 1] if e["order"] else None
            for phase, a, b, p, q in e["legs"]:
                for t in range(a, min(b, LENGTH)):
                    x, z = [round(u + (v-u)*(t-a)/(b-a)) for u, v in zip(p, q)]
                    action = "shrine_" + e["key"] if o and "roof" in o else e["key"]
                    load = bool(o and o["to"] and phase in ("carry", "work"))
                    cargo = ("timber" if action.endswith("haul") else action) if load else ""
                    home = next(s for s in reversed(row["stages"]) if s[0] <= t)
                    roof = next((s for s in reversed(row["shrine"]) if s[0] <= t), [0]*5)
                    out.writerow([t, row["ward"], w["id"], w["name"], x+ox, z+oz, action, phase,
                        e["order"], e["partner"], cargo, o["units"] if load else 0,
                        *home[1:4], *roof[1:4], int(risk(row, t)),
                        int(row["bridge"] <= t < row["bridge"]+36),
                        int(row["stopped"] <= t < row["stopped"]+6),
                        int(row["loss"] <= t < row["loss"]+60)])


def main(folder):
    reports = defaultdict(list)
    buf = io.StringIO()
    out = csv.writer(buf, lineterminator="\n")
    out.writerow("tick ward id name x_cm z_cm action phase order partner cargo units home_delivered home_fitted "
                 "home_work shrine_delivered shrine_fitted shrine_work crop_risk bridge_closed site_closed tree_hold".split())
    raw = (folder / "stress.jsonl").read_bytes()
    keys, roster = [], set()
    quiet = []
    for line in raw.splitlines():
        row = json.loads(line)
        key = row["case"], row["ward"]
        keys.append(key)
        try:
            audit(row, reports)
        except Fault as fault:
            print("FAIL", *key, fault)
            raise
        if key[0] == "quiet":
            quiet.append(row)
            roster.update(w["id"] for w in row["people"])
        if key[0] == "shrine":
            before = quiet[key[1]]
            check(all(before[k] == row[k] for k in ("people", "orders", "stages", "ties")),
                  LENGTH, "unfunded request changed schedules")
        if key[0] == "combined":
            motion(row, out)
            if key[1] == 0:
                negative_controls(row, reports)
    check(len(roster) == 40 and keys == [(c, h) for c in CASES for h in range(4)], 0, "missing schedule")
    check(len(reports["crops"]) == 24 and buf.getvalue().count("\n") == 40*LENGTH+1, 0, "trace length")
    for name, records in reports.items():
        write(folder, name, records)
    for name, data in [("motion.csv", buf.getvalue().encode()), ("stress.jsonl", raw)]:
        (folder / (name + ".gz")).write_bytes(gzip.compress(data, compresslevel=6, mtime=0))
    results = reports["results"]
    for case in CASES:
        rows = [r for r in results if r["case"] == case]
        print(case, {k: sum(r[k] for r in rows) for k in ("completed", "alerts", "meals", "rests", "visits", "recalls")})
    print("Maximum ticks", {k: max(r[k] for r in results) for k in ("longest_care", "longest_alert", "max_assigned_wait")})
    print("AUDIT_OK 32 household runs, 576000 person-ticks, 24 crop calls, 72000 public samples, 6 negative controls")


if __name__ == "__main__":
    main(Path(sys.argv[1]))
