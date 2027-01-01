"""Bound the intended change to a single receipt and its history fingerprints."""
import json
from pathlib import Path
import sys

old, new = map(Path, sys.argv[1:])
assert __debug__
prior = json.loads((old / 'restart.json').read_text())
fresh = json.loads((new / 'restart.json').read_text())
assert len(prior['runs']) == 11
checked = 0
for case in sorted(prior['runs']):
    path = case + '.jsonl'
    lines = (old / path).read_bytes().splitlines(keepends=True)
    current = (new / path).read_bytes().splitlines(keepends=True)
    changes = [i for i, pair in enumerate(zip(lines, current), 1) if pair[0] != pair[1]]
    assert len(lines) == len(current) and changes == ([14] if case == 'home' else [])
    checked += len(lines)
    if case == 'home':
        assert lines[13].replace(b'"holds":["shelter","timber"]',
                                 b'"holds":["shelter","timber","labor"]', 1) == current[13]
        for row in map(json.loads, current):
            if row['event_type'] != 'building.work':
                continue
            paid = row['state_deltas']['after']
            reasons = [] if paid['shelter'] else ['shelter']
            if paid['yard'] - paid['held'] < 12:
                reasons.append('timber')
            if 8 - paid['labor'] < 8:
                reasons.append('labor')
            assert reasons == row['facts']['holds']
            print('Home work',row['event_id'],'unspent', 8-paid['labor'], 'holds', reasons)
        prev = prior['runs'][case]['fingerprints']
        now = fresh['runs'][case]['fingerprints']
        assert len(prev) == len(now) == 36
        assert [t for t in range(36) if prev[t] != now[t]] == list(range(14, 36))
        prev[14:] = now[14:]
    print(case, 'receipts', len(lines), 'changed', changes)
assert checked == 230 and prior == fresh
print('MATCH all 230 receipts except home 14 holds, all restart fields except home fingerprints 14 through 35')
