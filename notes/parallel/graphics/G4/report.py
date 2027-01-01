"""Show observed CSV distributions. Percentiles use nearest rank."""
import csv
from math import ceil
from pathlib import Path
import sys

for filename in sys.argv[1:]:
    path = Path(filename)
    with path.open() as src:
        rows = list(csv.DictReader(src))
    assert len(rows)==480
    print(path.name, 'post-draw intervals in ms')
    print('zoom  pass   n      p50      p95      p99      max    draws    primitives   3D materials')
    for zoom in ['wide', 'close']:
        runs = []
        for run in ['1', '2', 'both']:
            subset = [r for r in rows if r['zoom']==zoom and (run=='both' or r['pass']==run)]
            if run!='both':
                assert [int(r['index']) for r in subset]==list(range(120))
                runs.append([(r['draws'],r['primitives'],r['materials']) for r in subset])
            intervals = sorted(int(r['us'])/1000 for r in subset)
            def quantile(q):
                return intervals[ceil(q*len(intervals))-1]
            def extent(field):
                values = [int(r[field]) for r in subset]
                a, b = min(values), max(values)
                return str(a) if a==b else f'{a}-{b}'
            stats = " ".join(f'{quantile(q):8.2f}' for q in (.50,.95,.99,1))
            print(f'{zoom:5} {run:>4} {len(subset):3} {stats} {extent("draws"):>8} {extent("primitives"):>15} {extent("materials"):>6}')
        print('repeat counter differences', sum(a!=b for a,b in zip(*runs)))
