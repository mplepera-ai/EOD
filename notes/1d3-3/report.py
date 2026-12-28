"""Regenerate the tables, rejecting missing markers, log errors and drift."""
from pathlib import Path
from math import ceil
from statistics import median
import re, json
from collections import defaultdict

if not __debug__: raise RuntimeError("Enable assertions to check receipts")
root=Path(__file__).resolve().parent/'evidence'
marks=[56,108,300,600,1080,1800]
routes=[p+'_'+r for p in ['focus','drought'] for r in ['rain20','silence']]
builds=['before','after']
def log(name,marker=None):
    data=(root/(name+'.log')).read_text()
    assert data.startswith('Godot Engine v4.7.2.stable.official.ed1daf0bf') and data.endswith('EXIT 0\n'),name
    assert not re.search(r'ERROR:|WARNING:|Assertion failed|FATAL|FAIL:',data),name
    if marker: assert data.count(marker)==1,(name,marker)
    return data
def lines(text,tag):
    return [l[len(tag)+1:] for l in text.splitlines() if l.startswith(tag+' ')]
def records(text,tag,n):
    rows=[json.loads(l) for l in lines(text,tag)]
    assert len(rows)==n,(tag,len(rows))
    return rows
def table(title,labels):
    print('\n## '+title+'\n\n| '+labels+' |')
    print('|'+'---|'*(labels.count('|')+1))
def row(*cells):
    print('| '+' | '.join(str(v) for v in cells)+' |')
def ms(us):return round(us/1000,3)
def stats(us):
    xs=sorted(us)
    return '/'.join(str(ms(n)) for n in [median(xs),xs[ceil(.95*len(xs))-1],max(xs)])
print('# Verification tables\n\nBefore is PR #12. After is this game tree. Times are milliseconds except where stated. Triples are median / nearest-rank p95 / maximum. See the run record for renderer and host load.')
for name,marker in [('clock','CLOCK_OK'),('faults','FAULTS_OK'),('bad','STORAGE_OK malformed=20 failures=4 retry=1'),
        ('recovery','RECOVERY_OK'),('trace','TRACE_OK'),('after180','AFTERMATH_OK')]:
    log(name,marker)
for name in ['forgeries','containers']:
    rows=records(log(name),'FG',9)
    assert len({r['case'] for r in rows})==9 and [r['case'] for r in rows if r['loaded']]==['control_unchanged']
for case in ['move','cards','table']:
    assert log('eleven-'+case)==log('after-'+case)
log('readback','READBACK_OK')
log('final-workers','WORKERS_OK')
log('final-clock','CLOCK_OK')
for tree in ['current','clean','full']:
    text=(root/(tree+'.log')).read_text()
    assert text.endswith('VERIFIED\n') and 'gameplay SUMMARY groups=56 checks=5177 failures=0 exit 0' in text
    assert 'android SUMMARY groups=56 checks=5177 failures=1 exit 1' in text
    checks=re.findall(r'^(?:preview|tests)/.* checks=(\d+) failures=0 exit 0',text,re.M)
    assert len(checks)==11 and sum(map(int,checks))==1367
    assert [l for l in (root/tree/'android/output.txt').read_text().splitlines() if l.startswith('FAIL')]==[
        'FAIL: production gameplay shell runnable from project','FAIL P1A3 Gameplay shell and boundaries (60 checks)']
assert (root/'review.log').read_text().endswith('REVIEW_OK\n')
for suite in ['startup','final-startup']:
    assert 'CORRECTION_OK' in (root/(suite+'.log')).read_text()
for v,n in zip(['1c1','1c2','1d1','1d2','1d3'],[4,5,5,5,6]):
    assert (root/f'restart-{v}.log').read_text().count('exit 0 matches uninterrupted run')==n
for fixture in ['powers20','settlement24','drought30','drought42']:
    folder=root/'crosscheck'/fixture
    a=records((folder/'xsave_write.log').read_text(),'XW',1)[0]
    b=records((folder/'xsave_load.log').read_text(),'XL',1)[0]
    assert a['ok'] and a['continued'] and b['loaded'] and b['restored'] and b['continued'] and a['digest_after_12']==b['digest_after_12']

for v in ['1c1','1c2','1d1','1d2','1d3']:
    transcripts=list((root/f'restart-{v}').glob('*.txt'))
    assert transcripts
    for path in transcripts:
        assert path.read_bytes()==(root.parents[1]/'1d3-2/evidence'/path.relative_to(root)).read_bytes()
assert 'FORGERY_OK controls=8 accepted=1' in (root/'cross.log').read_text()
for tag in ['REFUSAL_OK','MISSING_OK','STALE_OK']:assert tag in log('final-workers')
for name in ['final-clock','clock']:
    for key in ['delays','regular_alternating','stall','mixed','suspended','drain','reverse','reject','retry']:
        samples=lines(log(name),'CLOCK '+key)
        assert len(samples)==2
        for sample in samples:
            data=dict(word.split('=',1) for word in sample.split() if '=' in word)
            assert data['requested']==data['credited']
            if key=='delays':assert data['tick']=='4' and data['requested']=='4000000'
table('Calls per exact step across both forks','Route | Tick | Build | Human reads | Human snapshots | Spatial reads | Spatial snapshots | Evidence | Decisions | Trace checks')
for route in routes:
    pair=[log(v+'-count-'+route.replace('_','-'),'READS_OK') for v in builds]
    for tick in [600,1800]:
        rows=[records(t,'READS '+str(tick),1)[0] for t in pair]
        for field in ['human_maintenance_decide','utility_selector_valid_trace']:assert rows[0][field]==rows[1][field]
        for v,r in zip(builds,rows):
            row(route,tick,v,*[r.get(k,0) for k in ['human_store_read','human_store_snapshot','spatial_store_read','spatial_store_snapshot','sacred_focus_evidence','human_maintenance_decide','utility_selector_valid_trace']])

table('Slots and continuations','Route | Tick | Decoded bytes | Stored bytes | Save | Write+flush | Readback | Load | Restore | State SHA prefix')
hashes={}
for route in routes:
    logs=[log(route+'-'+key,'MATRIX_OK '+route) for key in ['oracle','write','read']]
    ref,write,read=logs
    expected=records(ref,'HASH',7)
    archived=root.parents[1]/'1d3-2/evidence/before'/('m-'+route)/'oracle.log'
    assert expected==records(archived.read_text(),'HASH',7)
    assert expected==records(write,'HASH',7)==records(read,'HASH',7)
    assert [r['mark'] for r in expected]==marks+[1812]
    hashes[route]={r['mark']:r['state'] for r in expected}
    continued=lines(write,'CONTINUE')
    assert len(continued)==6 and continued==lines(read,'CONTINUE')
    assert continued[-1].endswith(expected[-1]['state'])
    for t,w,r in zip(marks,records(write,'SAVE',6),records(read,'LOAD',6)):
        assert w['mark']==t==r['mark'] and w['bytes']<2000000 and w['verify_us']>0
        row(route,t,w['raw'],w['bytes'],ms(w['total_us']),ms(w['write_us']),ms(w['verify_us']),ms(r['load_us']),ms(r['restore_us']),hashes[route][t][:12])
    growth=log(route+'-growth','H2_DONE')
    assert all(records(growth,'H2_RELOAD',1)[0].values())
    for m,x in zip(marks,records(growth,'H2',6)):
        assert x['profile']+'_'+x['route']==route
        assert x['object']==(105 if route=='focus_rain20' else 0)
        assert x['tick']==m and x['save_ok'] and x['advance_ok'] and x['file_bytes']<2000000
    fresh=records(log(route+'-reload'),'H2_FRESH',1)[0]
    assert fresh['tick']==1800 and all(fresh[k] for k in ('loaded','restored','continued_12','resave_ok'))
bracket=log('limit-write','LIMIT_OK')
sizes=[tuple(map(int,s.split())) for s in lines(bracket,'SIZE')]
assert lines(bracket,'LAST')==['4223 16774119 530171']
assert sizes[-1]==(4224,16827571) and 'REFUSED 4224' in bracket
assert [t for t,b in sizes]==list(range(4200,sizes[-1][0]+1))
assert max(b for t,b in sizes[:-1])<=2**24<sizes[-1][1]
assert lines(bracket,'CONTINUATION')==lines(log('limit-read','LIMIT_READ_OK'),'CONTINUATION')
print('\nFocus rain decoded sizes at adjacent ticks are '+', '.join(f'{t} → {b:,} B' for t,b in sizes)+'.')

table('Command samples at tick 20','Route | Build | Invalid cast (n=3) | Accepted rain (n=3)')
for route in routes:
    for v in builds:
        samples=[log(v+'-'+route.replace('_','-')+'-'+str(j),'MEASURE_OK 1812') for j in (1,2,3)]
        def commands(tag):
            return [int(s.removeprefix('us=')) for t in samples for s in lines(t,tag)]
        rejected,accepted=commands('INVALID'),commands('CAST')
        assert len(rejected)==3 and len(accepted)==(3 if 'rain20' in route else 0)
        row(route,v,stats(rejected),stats(accepted) if accepted else '—')

table('Serial 25-tick windows','Route | Build | Center | Exact n=3 | All n=75 | Ordinary median | Maintenance median | Display at center | Display n=75')
for route in routes:
    for v in builds:
        rows=[]
        for j in [1,2,3]:
            t=log(v+'-'+route.replace('_','-')+'-'+str(j),'MEASURE_OK 1812')
            steps=records(t,'STEP',150)
            assert [r['tick'] for r in steps]==[n for m in marks for n in range(m-12,m+13)]
            for m in marks: assert f"DIGEST {m} {hashes[route][m]}" in t
            for r in steps:
                assert r['maintenance']==(r['tick']%12==0)
                for k in ['stage','proof','published']: assert r['work'][k]['collected']==0
            rows+=steps
        for m in marks:
            window=[r for r in rows if abs(r['tick']-m)<=12]
            exact=[r for r in window if r['tick']==m]
            fields=lambda group,key='advance_us':[r[key] for r in group]
            row(route,v,m,stats(fields(exact)),stats(fields(window)),*[ms(median([r['advance_us'] for r in window if r['maintenance']==flag])) for flag in [False,True]],stats(fields(exact,'refresh_us')),stats(fields(window,'refresh_us')))
for v in builds:
    assert [r['tick'] for r in records(log(v+'-solo'),'TC',7)]==[26,58,110,202,302,452,602]

table('F7 and F8 until usable','Build | Tick | Start | Action | Elapsed | First feedback | Frames | Largest gap | Replays | Stored bytes¹')
phases=[]
for m in [56,600,1800]:
    for temp in ['cold','warm','reader']+(['isolated'] if m==1800 else []):
        for v in builds:
            name=f'{v}-isolated' if temp=='isolated' else f'{v}-{m}-{temp}' if temp!='reader' else f'{v}-reader-{m}'
            data=log(name,'CHECKPOINTS_OK' if temp!='reader' else 'COLD_READ_OK')
            blocks=data.split('\nSTART ')[1:]
            kinds=['fresh','primary','replacement','recovery'] if temp!='reader' else ['first_read']
            assert len(blocks)==len(kinds)
            for block,kind in zip(blocks,kinds):
                rec=records(block,'IO',1)[0]
                assert rec['kind']==kind and rec['mark']==m and rec['feedback']>0
                work=defaultdict(list)
                for tag in lines(block.split('\nIO ')[0],'P'):
                    key,cost=tag.split()
                    work[key].append(int(cost))
                n=len(work['valid'])
                assert n==({'fresh':2,'replacement':4}.get(kind,2) if v=='before' else (2 if kind=='replacement' else 1))
                row(v,m,temp,kind,ms(rec['elapsed']),ms(rec['feedback']),rec['frames'],ms(rec['gap']),n,rec['bytes'])
                phases.append((v,m,temp,kind,work))
print('\n¹ Recovery rows show the damaged primary length. Each backup was compared to the original bytes before damage. Reader denotes a fresh F8 process.')
table('Inclusive stage times, summed per action','Build | Tick | Start | Action | Snapshot | Verify | Replay | Encode | Pack | Read | Unpack | Decode | Write | Flush | Renames | Restore | Refresh + sync')
for v,m,temp,kind,work in phases:
    row(v,m,temp,kind,*[ms(sum(work[k])) for k in ['snapshot','valid_snapshot','valid','encode','pack','read','unpack','decode','write','flush','_replace','restore_candidate']],ms(sum(work['refresh']+work['_sync'])))
print('\nStage timers nest. Do not sum columns. Uninstrumented work, frame scheduling and presentation are included in total elapsed time.')
table('Joining a running F7 worker','Build | Tick | Wait on exit')
for m in [56,600,1800]:
    for v in builds:
        if v=='before':
            t=(root/f'{v}-quit-{m}.log').read_text()
            assert t.endswith('EXIT 0\n') and f'QUIT_OK {m}' in t
            assert t.count('ERROR:')==1 and "ERROR: Resumed function '_continuous_checkpoint()' after await" in t
        else:
            t=log(f'{v}-quit-{m}','QUIT_OK')
        row(v,m,ms(int(lines(t,'JOIN')[0].split()[-1])))
print("\nPR #12 reported a dead coroutine after the successful join. These parent runs are failures despite exit 0. Candidate logs must be clean.")
for case,marker in [('workers' ,'WORKERS_OK'),('focus_capture','FOCUS_CAPTURE_OK'),('drought_capture','DROUGHT_CAPTURE_OK'),('paired','PAIRED_OK'),('table_capture','TABLE_OK')]:
    log(case,marker)

failed=(root/'fast-crossed-input.log').read_text()
assert 'SCRIPT ERROR: Assertion failed' in failed and 'RAIN 20' not in failed
assert [int(l.split()[5]) for l in lines(failed,'F')][-2:]==[17,21]
frames={}
initial={}
print('\n## Continuous scene timing\n\nThe first Fast trial failed to schedule the exact rain input when a four-step frame crossed 17 → 21. The following Fast candidate row is a fresh retry. Both logs are retained.')
table('First completed frame at the deadline','Run | Elapsed s | Ticks | Debt | Engine s | End tick commit s | Peak steps/frame | Backlog frames | Max whole debt | Frame gaps | Simulation on stepping frames | Other node work on stepping frames')
for name in ['before-1x-0','after-1x-0','before-Fast-0','after-Fast-0','desktop']:
    data=log(name,'SCENE_OK')
    fs=[list(map(float,l.split())) for l in lines(data,'F')]
    frames[name]=fs
    initial[name]=0 if name.startswith('before') else int(lines(data,'INITIAL')[0].split()[0])
    assert all(f[11]==0 and 0<=f[7]<=4 for f in fs)
    assert sum(f[7] for f in fs)==fs[-1][5] and len(fs)==fs[-1][0]
    for j,f in enumerate(fs):
        prev=fs[j-1] if j else [0]*14
        assert f[0]==j+1 and f[1]-prev[1]==f[2] and f[5]-prev[5]==f[7]
    if name=='desktop':assert max(f[6] for f in fs)<1 and fs[-1][5]==1800
    if not name.startswith('before'):
        for x in lines(data,'ACCOUNT'):
            frame,active,paused,inactive,requested,admitted=map(int,x.split())
            assert inactive==0 and requested==admitted==initial[name]+(active-initial[name])*(4 if 'Fast' in name else 1)
            fr=fs[frame-1]
            assert admitted==round((fr[5]+fr[6])*1e6)
        assert len(lines(data,'ACCOUNT'))>=sum(a[7]>0 for a in fs)
        requested,debt=map(float,lines(data,'STOP')[0].split())
        assert requested==round((fs[-1][5]+debt)*1e6)
        speed=4 if 'Fast' in name else 1
        for fr in fs:
            lag=fr[1]-((fr[5]+fr[6])*1e6-initial[name])/speed
            assert -1<=lag<=fr[2]+1000
    target=1800 if name=='desktop' else 27 if 'Fast' in name else 40
    deadline=next(f for f in fs if f[1]>=target*1000000)
    assert int(lines(data,'DEADLINE')[0].split()[0])==deadline[0]
    f=deadline
    ticking=[a for a in fs if a[7]>0]
    row(name,f[1]/1e6,int(f[5]),round(f[6],6),round(f[4],6),int(lines(data,'END')[0].split()[1])/1e6,int(max(a[7] for a in fs)),sum(a[6]>=1 for a in fs),int(max(a[6] for a in fs)),stats([a[2] for a in fs]),stats([a[8] for a in ticking]),stats([a[9] for a in ticking]))
    assert 'RAIN 20' in data
    if name=='desktop':
        assert 'DIGEST 1800 '+hashes['focus_rain20'][1800] in data
        cards=lines(data,'CARD')
        assert [int(l.split()[0]) for l in cards]==[60,600,1080]
        assert cards[1].split(' ',1)[1]==cards[2].split(' ',1)[1]
    elif 'Fast' in name: assert 'DIGEST 108 '+hashes['focus_rain20'][108] in data
table('Presentation and scheduling','Run | Frames | Over 150 ms | Over 250 ms | Over 500 ms | Over 1 s | Render tail | Longest gap after tick | Largest uncredited interval at presentation (ms)')
for name,fs in frames.items():
    rate=4 if 'Fast' in name else 1
    peak=max(range(len(fs)),key=lambda i:fs[i][2])
    lag=max(a[1]-((a[5]+a[6])*1e6-initial[name])/rate for a in fs)
    row(name,len(fs),*[sum(a[2]>x*1000 for a in fs) for x in (150,250,500,1000)],stats([a[10] for a in fs]),int(fs[peak-1][5]) if peak else 0,ms(lag))
print('\nRender tail runs from the later process sample to frame_post_draw. Uncredited time includes all work since the latest clock sample.')
print('\nOn PR #12 the interval column includes cumulative missing time. On this candidate it covers the interval to the next clock sample. The scene initially runs at 1× until the test pauses it. The opening balance is included in total due, separately from active time since the speed button.')
table('First completed frame at intervals','Run | Target s | Observed s | Engine s | Opening ticks | Due at observation (ticks) | Committed | Debt | Due less committed and debt (ticks) | Gap')
for name,fs in frames.items():
    rate=4 if 'Fast' in name else 1
    for s in (list(range(60,1801,60)) if name=='desktop' else [5,10,15,20,25,27] if rate==4 else [10,20,30,40]):
        a=next(x for x in fs if x[1]>=s*1e6)
        due=(initial[name]+a[1]*rate)/1e6
        row(name,s,a[1]/1e6,round(a[4],6),initial[name]/1e6,round(due,6),int(a[5]),round(a[6],6),round(due-a[5]-a[6],6),ms(a[2]))
table('Action frames','Run | Tick | Commit s | Advance | Other node work | Render tail | Gap | Next frame gap')
for name,fs in frames.items():
    for i,a in enumerate(fs):
        if a[7] and a[5] in (1,20,56,60,66,108,600,606,1080,1086,1800):
            row(name,int(a[5]),a[12]/1e6,*[ms(a[j]) for j in (8,9,10,2)],ms(fs[i+1][2]) if i+1<len(fs) else '—')
table('Sixteen loaded frames','Speed | Build | Elapsed s | Rate-weighted seconds | Opening ticks | Credited during window | Engine seconds')
for speed,rate in [('1x',1),('Fast',4)]:
    for v in builds:
        t=log(f'{v}-{speed}-250','SCENE_OK')
        wall,credited=map(float,lines(t,'LOADED')[0].split())
        prior=0 if v=='before' else int(lines(t,'INITIAL')[0].split()[0])/1e6
        row(speed,v,wall/1e6,wall*rate/1e6,prior,round(credited-prior,6),round(float(lines(t,'F')[15].split()[4]),6))
print('\nRecorded state checks agree across all 28 checkpoints and 24 restart suffixes. Timing and usability gates are evaluated separately.')
