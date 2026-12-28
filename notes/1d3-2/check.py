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

print('# Desktop results\n\nTimes are wall milliseconds. Nearest-rank p95. All samples and per-route hashes are in evidence. Initial H2, timed and reader jobs shared the host. See solo and serial repeats for isolated step timings. H2 writes a new slot at 56 and replaces it thereafter.')
table('Unmodified audit probe', 'Route | Tick | Parent step | Corrected step | Parent bytes | Stored bytes | Parent save | Corrected save | Corrected full validation')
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
        row(route,a['tick'],a['one_tick_ms'],b['one_tick_ms'],a['file_bytes'],b['file_bytes'],a['save_ms'],b['save_ms'],b['validate_ms'])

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

table('Archived fresh process at 1800', 'Route | Build | Load | Re-saved at 1812 (bytes)')
for route in routes:
    for rev in ('before','after'):
        rec=rows(read(f'{rev}/{route}/reload'),'H2_FRESH',1)[0]
        row(route,rev,rec['load_ms'],rec['resave_bytes'])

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
        log=read(f'after/repeat-{route.replace("_","-")}/trial{trial}')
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
    trials=[read(f'after/repeat-{route.replace("_","-")}/trial{n}') for n in range(1,4)]
    samples=[r for log in trials for r in rows(log,'STEP',150)]
    for label,key in [('Ordinary','advance_us'),('Maintenance','advance_us'),('Display','refresh_us')]:
        row(route,label,*stats([s[key] for s in samples if label=='Display' or s['maintenance']==(label=='Maintenance')]))
    for key in ['INVALID','CAST']:
        values=[int(t) for log in trials for t in re.findall('^'+key+r' us=(\d+)',log,re.M)]
        if key=='CAST' and 'silence' in route: assert not values
        else:
            assert len(values)==3
            row(route,key,*stats(values))

table('Solo audit step windows', 'Last tick | Events | Parent median | Corrected median')
solo=[rows(read(rev+'/solo/tc'),'TC',7) for rev in ('before','after')]
for a,b in zip(*solo):
    assert a['events']==b['events'] and a['tick']==b['tick'] and min(a['ms_min'],b['ms_min'])>=0
    row(a['tick'],a['events'],a['ms_med'],b['ms_med'])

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
    # Reviewed launcher mismatch is the only allowed failure.
    benchmark=(root/stage/'android/output.txt').read_text()
    assert [line for line in benchmark.splitlines() if line.startswith('FAIL')]==[
        'FAIL: production gameplay shell runnable from project',
        'FAIL P1A3 Gameplay shell and boundaries (60 checks)']
assert 'CORRECTION_OK' in (root/'startup.log').read_text()
assert 'FOCUS_CAPTURE_OK' in read('shots')
for name,marker in [('paired','PAIRED_OK'),('table_capture','TABLE_OK'),('drought_capture','DROUGHT_CAPTURE_OK'),
        ('after180/after180','AFTERMATH_OK'),('before/trial/finaltrial','TRIAL_OK')]:
    assert marker in read(name)
for name in ['old/move','stone/table','cards/cards']:
    assert read('before/'+name)==read('after/'+name)
for v,n in zip(['1c1','1c2','1d1','1d2','1d3'],[4,5,5,5,6]):
    assert (root/f'restart-{v}.log').read_text().count('exit 0 matches uninterrupted run')==n
for fixture in ['powers20','settlement24','drought30','drought42']:
    home=root/'crosscheck'/fixture
    writer=rows((home/'xsave_write.log').read_text(),'XW',1)[0]
    reader=rows((home/'xsave_load.log').read_text(),'XL',1)[0]
    assert writer['ok'] and writer['continued'] and reader['loaded'] and reader['restored'] and reader['continued']
    assert writer['digest_after_12']==reader['digest_after_12']
for name in ['window/horizon','after/m-focus_rain20/horizon']:
    extra=read(name)
    assert [r['mark'] for r in rows(extra,'SAVE',3)]==[2400,3600,4200]
    assert 'LIMIT 4400 raw=17491735' in extra and 'MATRIX_OK focus_rain20 horizon' in extra
table('Checkpoint input during full replay', 'Run | Key | Total | Frames | Max frame gap')
for name in ['feedback','warm']:
    log=read(name)
    assert 'FEEDBACK_OK 1800' in log
    ops=re.findall(r'^IO (\d+) elapsed_us=(\d+) frames=(\d+) max_gap_us=(\d+) label=(.+) notice=(.+)$',log,re.M)
    assert len(ops)==2
    for i,(key,duration,frames,gap,label,notice) in enumerate(ops):
        assert 'Paused' in label and int(frames)>3
        assert notice==['Checkpoint saved','Checkpoint restored'][i]
        assert (root/name/f'feedback-{key}.png').is_file()
        row(name,['F7','F8'][i],int(duration)/1000,frames,int(gap)/1000)

table('Rendered scene with injected input', 'Speed | Elapsed | Ticks | Frames | Backlog frames | Median gap | p95 gap | Max gap | Gaps ≥150 ms')
for name,mode in [('desktop','1x'),('fast','Fast')]:
    log=read(name)
    assert log.count('DESKTOP_OK')==1
    summary=rows(log,'SUMMARY',1)[0]
    assert summary['mode']==mode
    steps=[line.split() for line in log.splitlines() if line.startswith('T ')]
    assert [int(step[1]) for step in steps]==list(range(1,summary['ticks']+1))
    assert all(int(a[2])<int(b[2]) and int(a[4])<int(b[4]) for a,b in zip(steps,steps[1:]))
    assert int(steps[-1][2])<=summary['elapsed_us']
    assert 'CARD 60 ' in log
    gaps=[int(line.split()[2]) for line in log.splitlines() if line.startswith('GAP ')]
    assert min(gaps)>=150000 and max(gaps)==summary['max_us']
    row(mode,summary['elapsed_us']/1000,summary['ticks'],summary['frames'],summary['backlog_frames'],
        *[summary[name+'_us']/1000 for name in ['median','p95','max']],len(gaps))
    if mode=='Fast':
        assert summary['ticks']==108 and 'DIGEST 108 '+hashes['focus_rain20'][108] in log
    if mode=='1x':
        cards=[s.split(' ',2)[2] for s in log.splitlines() if s.startswith(('CARD 600 ','CARD 1080 '))]
        assert len(cards)==2 and cards[0]==cards[1] and json.loads(cards[0])['entity_id']==105
        assert int(steps[1650][2])<=1800000000<int(steps[1651][2])
        assert summary['elapsed_us']>=1800000000 and summary['ticks']==1800
        assert 'DIGEST 1800 '+hashes['focus_rain20'][1800] in log
print('\nAll four routes matched at six checkpoints and 1812, including the ordered ledger, edges, RNG, memories, inspection and WHY. Every twelve-tick restart suffix matched the uninterrupted candidate.')
