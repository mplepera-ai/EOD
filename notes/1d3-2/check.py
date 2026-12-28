"""Check recorded debug logs and generate the tables in measurements.md."""
from pathlib import Path
from statistics import median
from math import ceil
import json
import re
import sys

root = Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).parent/'evidence'
marks = [56,108,300,600,1080,1800]
routes = [p+'_'+r for p in ('focus','drought') for r in ('rain20','silence')]
def read(name):
    log = (root/(name+'.log')).read_text()
    assert log.startswith('Godot Engine v4.7.2.stable.official.ed1daf0bf') and log.endswith('EXIT 0\n'),name
    assert not re.search('ERROR:|WARNING:|FAIL:|FATAL|Assertion failed',log),name
    return log

def rows(log, prefix, n):
    found=[json.loads(line[len(prefix)+1:]) for line in log.splitlines() if line.startswith(prefix+' ')]
    assert len(found)==n,(prefix,n,len(found))
    return found

def table(title, header):
    print('\n## '+title+'\n\n| '+header+' |')
    print('|'+'---|'*(header.count('|')+1))

def row(*args):
    print('| '+' | '.join(map(str,args))+' |')

def stats(us):
    times=sorted(t/1000 for t in us)
    return [len(times),round(median(times),3),round(times[ceil(len(times)*.95)-1],3),round(max(times),3)]

print('# Desktop results\n\nTimes are wall milliseconds. Nearest-rank p95. All samples and per-route hashes are in evidence.')
table('Unmodified audit probe', 'Route | Tick | Parent step | Corrected step | Parent bytes | Stored bytes | Corrected overwrite | Full verification probe')
hashes={}
for route in routes:
    for rev in ('before','after'):
        log=read(f'{rev}/{route}/growth')
        assert log.count('H2_DONE')==1 and all(rows(log,'H2_RELOAD',1)[0].values())
        result=rows(read(f'{rev}/{route}/reload'),'H2_FRESH',1)[0]
        assert all(result[k] for k in ('loaded','restored','continued_12','resave_ok')) and result['tick']==1800
        points=rows(log,'H2',6)
        assert [r['tick'] for r in points]==marks
        for sample in points: assert sample['advance_ok'] and sample['save_ok']
        if rev=='before': parent=points
    for a,b in zip(parent,points):
        for k in ['events','memories','frames','gatherings','snapshot_bytes','parts','reserve','object']:
            assert a[k]==b[k],(route,k)
        assert b['file_bytes']<2000000
        row(route,a['tick'],a['one_tick_ms'],b['one_tick_ms'],a['file_bytes'],b['file_bytes'],b['save_ms'],b['validate_ms'])

table('Fresh slots and separate reader processes', 'Route | Tick | Raw | Stored | Save total | Write and flush | Temp verification | Load | Restore | First 12 SHA digits')
for route in routes:
    parent=read(f'before/m-{route}/oracle')
    write=read(f'after/m-{route}/write')
    load=read(f'after/m-{route}/read')
    for mode,log in [('parent',parent),('write',write),('read',load)]:
        assert log.count('MATRIX_OK '+route+' '+mode)==1
    matrix=rows(parent,'HASH',7)
    assert matrix==rows(write,'HASH',7)==rows(load,'HASH',7)
    assert [r['mark'] for r in matrix]==marks+[1812]
    hashes[route]={r['mark']:r['state'] for r in matrix}
    suffix=lambda l:[line for line in l.splitlines() if line.startswith('CONTINUE ')]
    assert len(suffix(write))==6 and suffix(write)==suffix(load)
    assert suffix(write)[-1].endswith(matrix[-1]['state'])
    for m,a,b in zip(marks,rows(write,'SAVE',6),rows(load,'LOAD',6)):
        assert m==a['mark']==b['mark'] and a['bytes']<2000000
        row(route,m,a['raw'],a['bytes'],*[round(t/1000,2) for t in (a['total_us'],a['write_us'],a['verify_us'],b['load_us'],b['restore_us'])],hashes[route][m][:12])

table('Matched parent and corrected single steps', 'Build | Tick | Previous | Exact | Next | Refresh at tick')
for rev in ['before','after']:
    tc=rows(read(rev+'/original/tc'),'TC',7)
    assert [r['tick'] for r in tc]==[26,58,110,202,302,452,602]
    log=read(rev+'/timed/timed')
    assert 'MEASURE_OK 1801' in log
    point={r['tick']:r for r in rows(log,'STEP',18)}
    for t in marks:
        assert f"DIGEST {t} {hashes['focus_rain20'][t]}" in log
        row(rev,t,*[point[k]['advance_us']/1000 for k in [t-1,t,t+1]],point[t]['refresh_us']/1000)

table('Three repeats in 25-tick windows','Route | Center | Exact median | Ordinary median | Maintenance median | All n | Median | p95 | Max | Refresh p95')
for route in routes:
    samples=[]
    for trial in range(1,4):
        log=read(f'after/repeat-{route}/trial{trial}')
        assert 'MEASURE_OK 1812' in log
        steps=rows(log,'STEP',150)
        assert [r['tick'] for r in steps]==[t for m in marks for t in range(m-12,m+13)]
        for r in steps:
            assert r['maintenance']==(r['tick']%12==0)
            for key in ['stage','proof','published']: assert r['work'][key]['collected']==0
        for t in marks: assert f'DIGEST {t} {hashes[route][t]}' in log
        samples+=steps
    for m in marks:
        window=[r for r in samples if abs(r['tick']-m)<=12]
        times=lambda group:[r['advance_us'] for r in window if group(r)]
        row(route,m,*[stats(times(fn))[1] for fn in [lambda r:r['tick']==m,lambda r:not r['maintenance'],lambda r:r['maintenance']]],
            *stats(times(lambda r:True)),stats([r['refresh_us'] for r in window])[2])

table('Advance, refresh and casts across repeated windows','Route | Work | n | Median | p95 | Max')
for route in routes:
    trials=[read(f'after/repeat-{route}/trial{n}') for n in range(1,4)]
    samples=[r for log in trials for r in rows(log,'STEP',150)]
    for label,key in [('Ordinary','advance_us'),('Maintenance','advance_us'),('Display','refresh_us')]:
        row(route,label,*stats([s[key] for s in samples if label=='Display' or s['maintenance']==(label=='Maintenance')]))
    for key in ['INVALID','CAST']:
        values=[int(t) for log in trials for t in re.findall('^'+key+r' us=(\d+)',log,re.M)]
        if key=='CAST' and 'silence' in route: assert not values
        else:
            assert len(values)==3
            row(route,key,*stats(values))

trace=read('trace')
assert 'TRACE_OK' in trace and len(re.findall(r'^TRACE \d+ \[1, 76, 68, 0\]',trace,re.M))==7
assert read('faults').count('REJECT ')==16 and 'FAULTS_OK' in read('faults')
assert 'STORAGE_OK malformed=20 failures=4 retry=1' in read('storage/bad')
assert 'RECOVERY_OK' in read('storage/recovery')
for label in ['forgeries','containers']:
    forgery=rows(read('xsave/'+label),'FG',9)
    assert len({r['case'] for r in forgery})==9
    assert [r['case'] for r in forgery if r['loaded']]==['control_unchanged']
for stage in ['current','clean']:
    run=(root/(stage+'.log')).read_text()
    assert run.endswith('VERIFIED\n') and 'gameplay SUMMARY groups=56 checks=5177 failures=0 exit 0' in run
    assert 'android SUMMARY groups=56 checks=5177 failures=1 exit 1' in run
    tests=re.findall(r'^(?:preview|tests)/.* checks=(\d+) failures=0 exit 0',run,re.M)
    assert len(tests)==11 and sum(map(int,tests))==1367
assert 'CORRECTION_OK' in (root/'startup.log').read_text()
assert 'FOCUS_CAPTURE_OK' in read('shots')
assert 'FEEDBACK_OK 1800' in read('feedback')
for name,mode in [('desktop','1x'),('fast','Fast')]:
    log=read(name)
    assert log.count('DESKTOP_OK')==1
    summary=rows(log,'SUMMARY',1)[0]
    assert summary['mode']==mode
    if mode=='1x':
        assert summary['elapsed_us']>=1800000000 and summary['ticks']==1800
        assert 'DIGEST 1800 '+hashes['focus_rain20'][1800] in log
print('\nAll four routes matched at six checkpoints and 1812, including the ordered ledger, edges, RNG, memories, inspection and WHY. Every twelve-tick restart suffix matched the uninterrupted candidate.')
