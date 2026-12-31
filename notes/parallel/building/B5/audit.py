"""Run from repository root. Build a second ledger from the 11 B5 histories."""
import csv, gzip, json, sys
from pathlib import Path

base = Path(sys.argv[1])
reference = Path('notes/1e-2/audit-evidence/village/logs/village-rain.log.gz')
with gzip.open(reference, 'rt') as log:
    original = {e[0]: e for row in log if row.startswith('EVENT ') for e in [json.loads(row[6:])]}
assert original[191][2] == 'island.rain'
assert original[491][3:5] == [[6,11,14],[65]]
assert original[504][5] == [491]
assert original[511][2:6] == ['human.focus_built',[6,11,14],[104],[504]]
assert original[511][7:] == [{'stones':3}, {'x_cm':-3400,'z_cm':-600}]
for a, b, person in [(1316,1781,11), (1435,1899,6)]:
    for k in (a, b):
        assert original[k][2:5] == ['human.focus_visited',[person],[104]]
        assert original[k][5][0] == 511
    assert original[b][1] - original[a][1] == 96

expected = dict(hall=(12,8,6,0), home=(6,4,0,1), withdrawn=(2,1,0,0), inspection=(12,7,0,0))
report = json.loads((base/'restart.json').read_text())['runs']
assert set(report) == set(expected) | {'skeptical','quiet','divided','shortage','declined','blocked','interrupted'}
writer = csv.writer(sys.stdout,lineterminator='\n')
writer.writerow(['case','piece','pickup','delivery','installation','stage','final_location'])
total = 0
for case, result in report.items():
    events = [json.loads(row) for row in (base/(case+'.jsonl')).read_text().splitlines()]
    total += len(events)
    assert len(result['fingerprints']) == len(events) + 1
    ids = ['store-%02d' % i for i in range(1,11 if case == 'shortage' else 13)]
    assert events[0]['facts']['opening_inventory'] == ids
    rec = events[0]['facts']['public_record']
    anchor = rec['anchor']
    assert anchor == dict(agreement=491, arrival=504, built=511, clearing=65, object=104,
                          builders=original[511][3], stones=3, **original[511][8])
    assert rec['rain'] == (0 if case=='quiet' else 191)
    where = dict.fromkeys(ids,'yard')
    rights, trail = set(), {k:{} for k in ids}
    labor = places = homes = shift = 0
    def reconcile(b):
        for loc in ['yard','cargo','staged','installed']:
            assert b[loc] == list(where.values()).count(loc), (case, i, loc)
        assert b['held'] == len(rights)
        assert all(where[k]=='yard' for k in rights)
        assert not (b['lost'] or b['stored'] or b['incoming'] or b['storage'])
        assert b['cargo'] <= 2 and b['staged'] <= 4
        assert (b['labor'],b['gathering'],b['shelter']) == (labor,places,homes)
    for i,e in enumerate(events,1):
        assert e['tick'] == e['event_id'] == i
        assert e['parent_event_ids'] == ([i-1] if i>1 else [])
        reconcile(e['state_deltas']['before'])
        f, op = e['facts'], e['event_type'].split('.')[1]
        assert f['cairn']==104 and f['site'] in [91000,91050]
        assert f['labor_delta'] == int(op == 'work')
        if op == 'volunteer':
            assert e['actors']==[6]
            shift = i
        if op == 'claim':
            assert not rights
            rights = set(f['held'])
            assert len(rights) == len(f['logs'])
        if op == 'pause':
            assert set(f['released']) == rights
            rights.clear()
        if op in ['pickup','deliver','work','move']:
            assert e['actors']==[6] and shift and f['decision']==shift
        if op in ['pickup','deliver']:
            assert len(f['logs']) == 2
        if op == 'work':
            assert len(f['logs']) == (2 if labor < (3 if case=='home' else 6) else 0)
            labor += 1
            if f['stage']=='open':
                assert labor == 8 and f['exits_checked'] == 2
                places = f['units']
            if f['stage']=='occupied':
                assert labor == 4
                homes = f['units']
        for k in f['logs']:
            assert f['delivery_receipts'] == [1]
            if op == 'claim': assert where[k]=='yard'
            if op == 'move': assert where[k]=='cargo'
            if op == 'pickup':
                assert where[k]=='yard'
                rights.remove(k)
                where[k] = 'cargo'
            if op == 'deliver':
                assert where[k]=='cargo'
                where[k]='staged'
            if op == 'work':
                assert where[k]=='staged'
                where[k]='installed'
                trail[k]['stage']=f['stage']
            if op in ['pickup','deliver','work']:
                assert op not in trail[k]
                trail[k][op]=i
        reconcile(e['state_deltas']['after'])
    reconcile(result['end'])
    assert not rights and result['end']['cargo']==(2 if case=='interrupted' else 0)
    assert (result['end']['installed'],labor,places,homes)==expected.get(case,(0,0,0,0))
    for k,t in trail.items():
        writer.writerow([case,k,t.get('pickup',''),t.get('deliver',''),t.get('work',''),t.get('stage',''),where[k]])
    print(case,'receipts',len(events),'IDs',len(ids),'work',labor,'places',places,'homes',homes,'PASS',file=sys.stderr)
print('MATCH',total,'receipts, 11 cases, anchored at Village Life event 511',file=sys.stderr)
