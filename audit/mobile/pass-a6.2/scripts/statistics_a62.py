import csv
import json
import math
from pathlib import Path
from statistics import median, mean
import sys

root = Path(sys.argv[1])
versions = ["A61","fix","A62"]
fresh = [json.loads(row) for row in (root/"fresh.jsonl").read_text().splitlines()]
paired = (root/"paired.txt").read_text().splitlines()
assert paired[-1] == "PAIRED_OK"
batches = [json.loads(row) for row in paired if row.startswith("{")]
assert len(fresh) == 36 and len(batches) == 216
assert len({tuple(r["digests"]) for r in fresh}) == 1
writer = csv.writer(sys.stdout, lineterminator="\n")
writer.writerow(["version","unit","group","n","mean","median","p95","p99","max","upper_Tukey_outliers",">10ms"])

def report(version, unit, name, xs):
    values = sorted(xs)
    def q(p):
        return values[math.ceil(p*len(values))-1]
    upper = q(.75) + 1.5*(q(.75)-q(.25))
    writer.writerow([version, unit, name, len(values), *[round(x, 6) for x in
                     (mean(values),median(values),q(.95),q(.99),max(values))],
                     sum(x > upper for x in values),sum(x > 10 for x in values) if unit == "ms" else ""])

for v in versions:
    runs = [r for r in fresh if r["version"] == v]
    assert [r["block"] for r in runs] == list(range(12))
    for label, indexes in [("all",range(1,289)),("ordinary",[x for x in range(24,289,12) if x not in [144,192,276]]),
                           ("threshold",[144,192,276]),("mixed",[1,2,3]),("first",[12]),
                           ("144",[144]),("192",[192]),("276",[276])]:
        field = "mixed" if label == "mixed" else "ticks"
        report(v,"ms",label,[r[field][i-1]/1000 for r in runs for i in indexes])
    for i,t in enumerate([0,156,288]):
        report(v,"MiB",f"static{t}",[r["memory"][i]/2**20 for r in runs])
        report(v,"count",f"objects{t}",[r["objects"][i] for r in runs])
    report(v,"MiB","peakRSS",[r["peak_kib"]/1024 for r in runs])
    for key in ("involuntary_switches","minor_faults"):
        report(v,"count",key,[r[key] for r in runs])
    for mixed in (False, True):
        for t in (144,192,276):
            subset = [r for r in batches if r["version"]==v and r["mixed"]==mixed and r["tick"]==t]
            assert [r["block"] for r in subset] == list(range(12)) and all(len(r["us"])==12 for r in subset)
            report(v,"ms",("mixed" if mixed else "threshold")+"Validator"+str(t),
                   [x/1000 for r in subset for x in r["us"]])
