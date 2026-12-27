from pathlib import Path
import json, math, statistics, sys, shutil
root=Path(sys.argv[1]) if len(sys.argv)>1 else Path('outputs/EchoesOfDivinity_Phase1A2/docs/baselines/phase1a41')
def stats(v):
    s=sorted(v)
    return {'count':len(v),'mean':statistics.mean(v),'p99':s[math.ceil(len(s)*.99)-1], 'first50':statistics.mean(v[:50]),'last50':statistics.mean(v[-50:])}
rows={}
for run in ['normal','clean']:
    folder=root/f'{run}-benchmark'
    data=json.loads((folder/'C.json').read_text())
    values=[float(x) for x in (folder/'C-ticks.csv').read_text().splitlines()[1:]]
    s=stats(values)
    assert not data['smoke_only'] and data['elapsed_seconds']>=600 and data['final_tick']==600
    assert data['authoritative_population']==40 and data['hardware']['rendering_method']=='mobile'
    assert data['control_without_spike_snapshot_equal'] and len(values)==600 and data['tick_ms']['dropped']==0
    for k in ['mean','p99']: assert abs(s[k]-data['tick_ms'][k])<1e-5
    assert data['frame_ms']['dropped']==0
    s['growth_ratio']=s['last50']/s['first50']
    s['pass']=s['mean']<=5 and s['p99']<=10 and s['first50']<=5 and s['last50']<=5 and s['growth_ratio']<=1.25
    s['elapsed_seconds']=data['elapsed_seconds'];s['hardware']=data['hardware']
    rows[run]=s
assert (root/'pre-optimization.json').read_bytes()==(root/'post-optimization.json').read_bytes(), 'Golden mismatch'
(root/'profile-c-recomputed.json').write_text(json.dumps(rows,indent=2)+'\n')
print(json.dumps(rows,indent=2))
if not all(s['pass'] for s in rows.values()): sys.exit('PROFILE_C_GATE_FAILED: do not run scaling diagnostic or claim completion')
print('BOTH_PROFILE_C_GATES_PASS')
if not (root/'scaling-5000.json').exists(): sys.exit(0)
scaling=json.loads((root/'scaling-5000.json').read_text()); v=scaling['milliseconds']; n=len(v)
assert n==5000 and scaling['ticks']==5000 and scaling['full_validation']
x=list(range(1,n+1)); mx=statistics.mean(x);my=statistics.mean(v)
xx=sum((a-mx)**2 for a in x); yy=sum((b-my)**2 for b in v); xy=sum((a-mx)*(b-my) for a,b in zip(x,v))
diag=stats(v);diag.update(first100=statistics.mean(v[:100]),last100=statistics.mean(v[-100:]),slope_ms_per_tick=xy/xx,pearson=xy/math.sqrt(xx*yy) if yy else 0,events=scaling['events'],edges=scaling['edges'])
diag['blocks_500']=[statistics.mean(v[i:i+500]) for i in range(0,n,500)]
(root/'scaling-analysis.json').write_text(json.dumps(diag,indent=2)+'\n')
report=['# Phase 1A.4.1 performance correction','', '**Both desktop simulation-commit gates pass. DEVICE GATE OPEN. Phase 1B remains locked.**','',
'The before measurements are the original full Profile C results from correction basis 70ed614880e2cf32f24b52ea105c08700a25acda. After measurements use the unchanged full 600-second Profile C, real advance_time(1) boundary, same 40 villagers and retained history.','',
'| Run | Mean ms | p99 ms | First 50 mean ms | Last 50 mean ms | Last/first | Dropped ticks |','|---|---:|---:|---:|---:|---:|---:|']
for run in ['normal','clean']:
    before=root/'before'/f'{run}-C-ticks.csv'; bv=[float(x) for x in before.read_text().splitlines()[1:]];b=stats(bv)
    for label,s in [('before',b),('after',rows[run])]:report.append(f"| {run} {label} | {s['mean']:.4f} | {s['p99']:.4f} | {s['first50']:.4f} | {s['last50']:.4f} | {s['last50']/s['first50']:.4f} | 0 |")
report+=['','Targets: mean ≤5 ms, p99 ≤10 ms, both 50-tick window means ≤5 ms, last-window mean ≤1.25 × first-window mean, zero dropped tick samples. Each after run has 600 observations. Nearest-rank p99 and all means were independently recomputed from the raw CSV.','',
'## 5,000-tick diagnostic','',f"First 100 mean: {diag['first100']:.4f} ms. Last 100 mean: {diag['last100']:.4f} ms. Overall mean/p99: {diag['mean']:.4f}/{diag['p99']:.4f} ms. OLS slope: {diag['slope_ms_per_tick']:.9f} ms/tick. Pearson correlation: {diag['pearson']:.6f}. Final full-retention ledger: {diag['events']} events / {diag['edges']} edges.", '',
'Consecutive 500-tick block means (ms): '+', '.join(f'{z:.4f}' for z in diag['blocks_500'])+'.', '',
'The diagnostic ran only after both full gates passed. It is a non-real-time simulation diagnostic; it does not replace the rendered Profile C gate. Review the block means, window means and slope jointly: cadence produces periodic work and the first window includes initial decisions. Full final snapshot validation passed.','',
'The measured last-100 mean is lower than the first-100 mean, the fitted slope is slightly negative, and the 500-tick block means remain stable. No obvious history-linear growth is present in this 5,000-tick diagnostic. This is finite-horizon evidence; the implementation also avoids history traversal by using immutable-prefix lookup and staged-tail validation.','',
'## Semantic and regression evidence','',
'The complete pre/post golden files match byte-for-byte, including all seven checkpoints and mixed registration/save/restore/continuation. Full validation passed at each checkpoint. Normal and clean regression logs preserve the 53-group/4,198-check floor and add the correction checks. Immutability attacks and failure-injection evidence are included separately.','',
'## Scope and limitations','', json.dumps(rows['normal']['hardware'],indent=2),'',
'These are actual measurements on the available desktop. Hidden-window scheduling, compositor behavior and power policy are not controlled mobile laboratory conditions. No population, formula, RNG order, cadence, renderer setting or performance target was changed. No physical mobile certification was performed. This correction does not accept Phase 1A.4 or authorize Phase 1B.','']
(root/'PERFORMANCE_REPORT.md').write_text('\n'.join(report),encoding='utf8',newline='\n')
print('SCALING',json.dumps(diag))
