"""Independent checks of V1 geometry, leases and the pinned Village Life observations."""
import csv
import gzip
import itertools
import json
import math
import sys
from collections import Counter, defaultdict
from pathlib import Path

HERE = Path(__file__).resolve().parent
LOGS = HERE.parents[1] / "1e-1b/evidence/logs"
EDGES = [0.75, 1, 1.2, 1.4, 1.6, 2, 4, 8, 12, 16, 21]
MODES = ("original", "walking")


def write_csv(file, rows):
    with file.open("w", newline="") as f:
        out = csv.DictWriter(f, fieldnames=list(rows[0]), lineterminator="\n")
        out.writeheader()
        out.writerows(rows)


def hit(a, b, center, radii):
    low, high = 0, 1
    for x, y, mid, r in zip(a, b, center, radii):
        if x == y:
            if abs(x - mid) > r:
                return False
        else:
            i, j = sorted(((mid - r - x)/(y-x), (mid + r - x)/(y-x)))
            low, high = max(low, i), min(high, j)
    return low <= high


def crossings(a, b):
    for side in (-1, 1):
        for end in (-1, 1):
            if hit(a, b, (820*side, 2250*end), (93, 213)):
                yield "table"
            for x, z in [(2500, end*2200-100), (3400, end*2200+100)]:
                if hit(a, b, (x*side, z), (290, 260)):
                    yield "cottage"
        for x, z in [(-2000, -1000), (0, 1000), (2000, -1000)]:
            if hit(a, b, (x + side*785, z), (40, 755)):
                yield "fence"
    for x, z, rad in [(0,-1200,355), (-1600,900,490), (-900,0,135), (0,0,135), (900,0,135)]:
        dx, dz = b[0]-a[0], b[1]-a[1]
        u = min(1, max(0, ((x-a[0])*dx + (z-a[1])*dz) / (dx*dx + dz*dz)))
        if math.dist((x,z), (a[0]+u*dx, a[1]+u*dz)) < rad:
            yield "stone or landmark"


def legacy(scenario, window):
    # Only this comparison uses prior evidence. All measurements use fresh samples.
    log = "village-" + ("silence" if scenario == "quiet" else "rain") + ".log.gz"
    with gzip.open(LOGS / log, "rt") as f:
        ticks = {}
        for line in f:
            if line.startswith("SAMPLE "):
                _, t, row = line.split(" ", 2)
                ticks[int(t)] = {v[0]: tuple(v[5]) for v in json.loads(row)}
                if int(t) == window:
                    break
        assert len(ticks) == window + 1
        return ticks


def measure(scenario, mode, data, samples, hist, timings, per_tick):
    limit = data["window"]
    frames = defaultdict(dict)
    by_job = defaultdict(list)
    speeds, starts, near, duplicates = [], Counter(), Counter(), Counter()
    contacts = Counter()
    for r in samples:
        if r["mode"] != mode:
            continue
        t, person, key = int(r["tick"]), int(r["actor"]), int(r["decision"])
        path = [tuple(map(int, xy.split())) for xy in r["path_cm_xz"].split("|")]
        assert person not in frames[t]
        if t:
            assert path[0] == frames[t-1][person], (mode,t,person,"jump")
        frames[t][person] = path[-1]
        pairs = list(itertools.pairwise(path))
        length = sum(math.dist(a,b) for a,b in pairs)
        for a, b in pairs:
            for kind in crossings(a, b):
                contacts[kind] += 1
                assert mode == "original", (kind, t, person, a, b)
        if mode == "walking":
            assert length <= int(r["budget_cm"]) + 1e-6
        if length:
            assert key, (t, person, path)
            if t <= limit:
                speeds.append((length / 100, t, person, key))
        if key:
            by_job[key].append((t, length, path[-1], int(r["loaded"]), r["reason"]))
    end = limit if mode == "original" else data["drain"]
    assert len(frames) == end+1 and all(len(f) == 40 for f in frames.values())
    if mode == "original":
        for t, frame in legacy(scenario, limit).items():
            assert frame == frames[t], (scenario, "legacy divergence", t)
    else:
        assert frames[end] == frames[0]
    for t in range(1,limit+1):
        for a,b in itertools.combinations(frames[t].values(),2):
            near[t] += math.dist(a,b) < 100
            duplicates[t] += a == b

    late = equal = missed_return = arrived = waited = 0
    for row in data["walking"]:
        key = row["decision"]
        source = data["original"][str(key)]
        assert source["actor"] == row["actor"] and source["action"] == row["action"]
        trace = by_job[key]
        moves = [x for x in trace if x[1]]
        depart = moves[0][0]-1 if moves else -1
        if depart != -1:
            starts[depart] += 1
        goal = tuple(source["goal"])
        if mode == "walking" and row["action"] == "set_table":
            goal = (goal[0], goal[1] - int(math.copysign(20, goal[1])))
        arrival = next((t for t, _, p, _, _ in trace if p == goal), -1)
        finish = moves[-1][0] if moves and moves[-1][2] == frames[0][row["actor"]] else -1
        result = source["reason"] or "round trip"
        if mode == "walking":
            result = row["result"]
            assert depart == row["depart"] and arrival == row["arrival"], (row, depart, arrival)
            if result == "round trip":
                assert finish == row["finish"] and arrival > depart
            assert sum(bool(r[4]) for r in trace) == row["wait_ticks"]
            waited += row["wait_ticks"] > 0
            if row["pickup"] >= 0:
                assert all(bool(cargo) == (row["pickup"] < t <= arrival)
                           for t, _, _, cargo, _ in trace)
        status = "no arrival"
        if arrival >= 0:
            arrived += 1
            late += arrival > source["end"]
            equal += arrival == source["end"]
            status = "late" if arrival > source["end"] else "boundary" if arrival == source["end"] else "early"
        missed_return += finish > source["end"]
        timings.append(dict(route=scenario, mode=mode, decision=key, actor=row["actor"],
            name=data["names"][str(row["actor"])], action=row["action"], start=source["start"],
            release=row["release"] if mode == "walking" else "", depart=depart, arrival=arrival,
            elapsed_s=arrival-depart if arrival >= 0 and depart >= 0 else "",
            end=source["end"], lease=status, home=finish,
            outbound_m=round(sum(x[1] for x in moves if x[0] <= arrival)/100, 3) if arrival >= 0 else "",
            laden_m=round(sum(x[1] for x in moves if x[3])/100, 3),
            total_m=round(sum(x[1] for x in moves)/100, 3),
            wait_ticks=row["wait_ticks"] if mode == "walking" else 0, result=result))

    counts = [sum(starts[t] for t in range(k, limit, 12)) for k in range(12)]
    for t in range(limit):
        per_tick.append(dict(route=scenario, mode=mode, interval_start=t,
                             departures=starts[t], near_at_end=near[t+1], same_at_end=duplicates[t+1]))
    for k,n in enumerate(counts):
        hist.append(dict(route=scenario, mode=mode, measure="departure modulo 12", bin=k, count=n))
    values = sorted(x[0] for x in speeds)
    for low, high in zip([0]+EDGES, EDGES):
        hist.append(dict(route=scenario, mode=mode, measure="m/s", bin=f"({low} {high}]",
                         count=sum(low < n <= high for n in values)))
    peak, t, person, key = max(speeds)
    assert peak <= EDGES[-1]
    if mode == "original":
        assert sum(counts[3:]) == 0 and peak == (15.5 if scenario == "quiet" else 20.9)
    else:
        assert peak <= 1.6 and all(counts) and not sum(duplicates.values())
    return dict(route=scenario, mode=mode, trips=sum(counts), peak_departures=max(starts.values()),
                first_three=sum(counts[:3]), moving_seconds=len(values), path_m=round(sum(values), 2),
                **{f"p{p}":round(values[math.ceil(len(values)*p/100)-1],3) for p in (50,90,95,99)},
                max_mps=round(peak,3), peak_start=t-1, peak_actor=person, near=sum(near.values()),
                same=sum(duplicates.values()), table_crossings=contacts["table"], blocked_trips=waited,
                arrivals=arrived, late=late, at_expiry=equal, home_late=missed_return)


def main(raw, out):
    assert __debug__
    out.mkdir(exist_ok=True, parents=True)
    summary, hist, timings, per_tick = [], [], [], []
    for scenario in ("quiet","rain"):
        data = json.loads((raw / f"{scenario}.json").read_text())
        with (raw / f"{scenario}.csv").open() as f:
            samples = list(csv.DictReader(f))
        for mode in MODES:
            summary.append(measure(scenario, mode, data, samples, hist, timings, per_tick))
        # Keep the full ordered interval polylines and source reservation IDs.
        for ext in ("csv", "json"):
            file = raw / f"{scenario}.{ext}"
            (out / (file.name + ".gz")).write_bytes(gzip.compress(file.read_bytes(), mtime=0))
    write_csv(out / "summary.csv", summary)
    write_csv(out / "histograms.csv", hist)
    write_csv(out / "ticks.csv", per_tick)
    write_csv(out / "trips.csv", timings)
    write_csv(out / "expiry.csv", [r for r in timings if r["lease"] in ("late", "boundary")])
    print("ANALYSIS_OK", len(timings), "trip records", len(per_tick), "interval groups")


if __name__ == "__main__":
    main(*map(Path, sys.argv[1:]))
