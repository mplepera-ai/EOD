"""Read the raw desktop observations. Nearest-rank milliseconds."""
from csv import DictReader
from math import ceil
from pathlib import Path
import sys

rows = list(DictReader(Path(sys.argv[1]).open()))
assert len(rows) == 384
for view in ("close", "wide"):
    runs = []
    for number in ("1", "2", "both"):
        group = [r for r in rows if r["view"] == view and (number == "both" or r["pass"] == number)]
        if number != "both":
            assert list(range(96)) == [int(r["index"]) for r in group]
            runs.append([(r["draws"], r["primitives"]) for r in group])
        ms = sorted(int(r["us"])/1000 for r in group)
        def bounds(field):
            v = [int(r[field]) for r in group]
            return str(min(v))+"–"+str(max(v))
        print(view, number, "n", len(ms), "p50/p95/p99/max",
              *[round(ms[ceil(q*len(ms))-1],2) for q in (0.50,0.95,0.99,1)],
              "draws", bounds("draws"), "primitives", bounds("primitives"))
    print("Counter mismatches", sum(a!=b for a,b in zip(*runs)))
