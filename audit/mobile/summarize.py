"""Verified timing rows, pooled nearest ranks and within-block contrasts."""
import json
import math
from pathlib import Path
from statistics import mean, median
import subprocess
import sys


def stats(xs):
    xs = sorted(xs)
    return [round(x, 5) for x in [mean(xs), median(xs), xs[math.ceil(.95*len(xs))-1],
                                  xs[math.ceil(.99*len(xs))-1], max(xs)]]


def metrics(run):
    ticks = dict(enumerate(run["tick_us"], 1))
    groups = {"all": list(ticks.values()), "short156": list(ticks.values())[:156],
              "ordinary": [x for t, x in ticks.items() if t % 12 == 0 and t not in run["event_ticks"]],
              "threshold": [ticks[t] for t in [144, 192, 276]]}
    for tick in run["event_ticks"]:
        groups[str(tick)] = [ticks[tick]]
    for tick, us in run["validator_batch_us"].items():
        groups["validation" + tick] = [us/run["calls"]]
    return {key: [x/1000 for x in values] for key, values in groups.items()}


raw = [json.loads(line) for line in Path(sys.argv[1]).read_text().splitlines()]
assert len(raw) == 48 and len({r["digest"] for r in raw}) == 1
print("288 snapshot", raw[0]["digest"])
print("Pooled ms: group count mean median p95 p99 max | min..max run means")
by_version = {}
for version in ["A5", "A6", "A61", "fix"]:
    runs = [row for row in raw if row["version"] == version]
    assert [r["block"] for r in runs] == list(range(1, 13))
    by_version[version] = [metrics(r) for r in runs]
    print(version)
    for key in metrics(runs[0]):
        samples = [m[key] for m in by_version[version]]
        means = list(map(mean, samples))
        pooled = sum(samples, [])
        print(key, len(pooled), *stats(pooled), "|", round(min(means), 5), round(max(means), 5))
    print("Mean static memory MiB at 0,156,288", *[round(mean(xs)/2**20, 3) for xs in zip(*(r["static_bytes"] for r in runs))])
    print("Separate stage means ms", *runs[0]["stage_names"])
    for name, threshold in [("ordinary", False), ("threshold", True)]:
        rows = [row[1:] for run in runs for row in run["stages_us"]
                if row[0] != 12 and (row[0] in run["event_ticks"]) == threshold]
        for method in (mean, median):
            print(name, method.__name__, *[round(method(col)/1000, 5) for col in zip(*rows)])
print("Paired fix minus A61 run means (ms), median, min, max, # faster")
for key in by_version["fix"][0]:
    delta = [mean(f[key])-mean(b[key]) for f, b in zip(by_version["fix"], by_version["A61"])]
    print(key, round(median(delta), 5), round(min(delta), 5), round(max(delta), 5), sum(d < 0 for d in delta))
src = "c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3:test-results/18-phase1a4-pixel11-device-gate/benchmark/C-ticks.csv"
pixel = list(map(float, subprocess.check_output(["git", "show", src]).splitlines()[1:]))
assert [i for i, v in enumerate(pixel, 1) if v > 10] == list(range(12, 601, 12))
print("Prior 1A.4.1 Pixel C (ms)", len(pixel), *stats(pixel), "cadence mean", mean(pixel[11::12]))

paired = Path(sys.argv[2]).read_text().splitlines()
assert paired[-1] == "PAIRED_OK" and not any("ERROR" in line or "WARNING" in line for line in paired)
for tick in [192, 276]:
    records = [json.loads(line) for line in paired if line.startswith("{")]
    records = [row for row in records if row["tick"] == tick]
    assert len(records) == 24
    a, b = [[r[field] / (1000*r["calls"]) for r in records] for field in ("a61_us", "fix_us")]
    delta = [y-x for x, y in zip(a, b)]
    print("Same process", tick, "ms A61", *stats(a), "fix", *stats(b),
          "median paired delta", round(median(delta), 5), "faster", sum(d < 0 for d in delta))
