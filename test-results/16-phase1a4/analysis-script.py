from pathlib import Path
import json, math, statistics, sys
root=Path(sys.argv[1]) if len(sys.argv)>1 else Path('outputs/EchoesOfDivinity_Phase1A2/docs/baselines/phase1a4')
def stats(values):
 if not values:return None
 v=sorted(values)
 return dict(mean=statistics.mean(v),median=v[math.ceil(len(v)*.5)-1],p95=v[math.ceil(len(v)*.95)-1],p99=v[math.ceil(len(v)*.99)-1],max=max(v),count=len(v))
def fmt(value): return 'unavailable' if value is None else f'{value:.2f}'
report=['# Phase 1A.4 performance decision','', '**Technical recommendation: STOP / OPTIMIZE. DEVICE GATE OPEN.** Do not begin Phase 1B. This is a measured candidate, not Phase 1A.4 acceptance.','',
'The final full-duration normal and fresh clean-export runs use the same accepted production shell, 40 villagers / three objects, deterministic seeds, Godot 4.7.2 Mobile and identical source bytes. They ran sequentially on the available desktop, with ten seconds of warm-up before each profile. No physical mobile device was tested.','',
'## Full desktop results','', '| Run | Profile / seconds | Effective FPS | Frame median / p95 / p99 ms | Tick mean / p99 ms | Scripted input p99 ms | Launcher to first post-draw ms |', '|---|---|---:|---|---|---:|---:|']
all_results={}; initial_digests=set()
for run in ['normal','clean']:
 results={}
 for profile,duration in zip('ABCD',[60,180,600,60]):
  folder=root/f'{run}-benchmark'; data=json.loads((folder/f'{profile}.json').read_text()); assert not data['smoke_only'] and data['elapsed_seconds']>=duration
  assert data['hardware']['rendering_method']=='mobile' and data['authoritative_population']==40 and data['control_without_spike_snapshot_equal']
  initial_digests.add(data['initial_snapshot_digest'])
  if profile in 'AB':assert data['authority_unchanged'] and data['final_tick']==0
  if profile=='C':assert data['final_tick']==600
  if profile!='A':assert data['caps']['particle_capacity']==560 and data['caps']['crop_instances']==256 and data['caps']['shadow_casters']<=64 and data['caps']['lights']==2
  computed={}
  for kind,key in [('frames','frame_ms'),('ticks','tick_ms'),('input','input_to_post_draw_ms')]:
   values=[float(s) for s in (folder/f'{profile}-{kind}.csv').read_text().splitlines()[1:]]
   computed[kind]=stats(values)
   assert data[key]['dropped']==0 and len(values)==data[key]['count']
   if values:
    for k in ['mean','median','p95','p99','max']:assert abs(computed[kind][k]-data[key][k])<1e-5,(profile,kind,k)
  if profile=='D':
   assert {item['action'] for item in data['input_events']}=={'pan','zoom','rotate','select','clear','Pause','1x','Fast'}
   assert all(i['selected']>0 for i in data['input_events'] if i['action']=='select')
  assert len(data['samples'])<=640
  frames=[float(s) for s in (folder/f'{profile}-frames.csv').read_text().splitlines()[1:]]
  minute_counts={}; elapsed=0.0
  for ms in frames:
   elapsed+=ms/1000; bucket=int(min(elapsed, duration-1e-9)//60);minute_counts[bucket]=minute_counts.get(bucket,0)+1
  minutes=[minute_counts.get(i,0)/60 for i in range(duration//60)]
  cpu=stats([s['viewport_render_cpu_ms'] for s in data['samples'] if s['viewport_render_cpu_ms'] is not None])
  gpu=stats([s['viewport_render_gpu_ms'] for s in data['samples'] if s['viewport_render_gpu_ms'] is not None])
  rss=json.loads((folder/f'{profile}-process-memory.json').read_text(encoding='utf-8-sig'))
  results[profile]={'original':data,'computed':computed,'minute_fps':minutes,'viewport_cpu':cpu,'viewport_gpu':gpu,'rss':rss}
  f=data['frame_ms']; tick=data['tick_ms']
  report.append(f"| {run} | {profile} / {data['elapsed_seconds']:.2f} | {data['effective_fps']:.2f} | {f['median']:.2f} / {f['p95']:.2f} / {f['p99']:.2f} | {fmt(tick['mean'])} / {fmt(tick['p99'])} | {fmt(data['input_to_post_draw_ms']['p99'])} | {fmt(data['launcher_to_first_post_draw_ms'])} |")
 all_results[run]=results
assert len(initial_digests)==1
assert any(all_results[run]['C']['original']['tick_ms']['mean']>5 or all_results[run]['C']['original']['tick_ms']['p99']>10 for run in all_results), 'Review recommendation if tick budget no longer fails'
hardware=all_results['normal']['C']['original']['hardware']
report+=['','A is the accepted shell, B adds the representative load, C adds the camera tour plus 1x fixed ticks for ten minutes, and D exercises production interaction/time-control paths under load. A/B have no tick samples because they are paused; their null values are not zero-cost claims.','',
'## Decision basis','',
'The measured fixed-tick path exceeds the frozen mean <=5 ms and p99 <=10 ms targets. The 60 FPS / 16.67 ms target is also not established by these desktop runs. Desktop frame measurements cannot establish the sustained >=30 FPS / <=33.3 ms physical mobile proceed floor. Keep feature/art expansion and Phase 1B stopped pending profiling and approved optimization followed by remeasurement. Do not alter authoritative work, reduce population or raise budgets to obtain a pass.','',
'No production optimization was applied. The representative spike starts with an explicit 64-caster / two-light policy; baseline A preserves the accepted shell settings. Thus A/B comparison includes the intended spike shadow policy as well as added geometry/VFX, and is not evidence of a separately measured optimization. Any further optimization must retain this evidence as its before-measurement.','',
'## Hardware and measurement limits','',json.dumps(hardware,indent=2),'',
'Desktop windows were launched hidden by the automated harness. Foreground/window-compositor behavior, other machine activity and power policy were not controlled as a reference-device laboratory test. These numbers are real harness measurements on the available machine, not predictions for Galaxy A35 or iPhone 13 hardware.','',
'Frame CSVs are actual monotonic process-callback intervals after warm-up. Effective FPS is 1000 / mean interval; percentiles use nearest rank and were independently recomputed from every bounded raw CSV. All buffers report zero dropped observations. The 120 FPS ceiling is declared in the configuration, above the 60 FPS target. Captures occur before timed sampling to avoid screenshot readback contaminating measured frames.','',
'CPU viewport-render and GPU viewport-render timings are available Godot monitor stages in milliseconds, not a synthesized total CPU frame. Engine process time is retained separately in the raw one-second records. Zero/unavailable viewport timing is recorded as null. Definitions: [Godot RenderingServer timing API](https://docs.godotengine.org/en/stable/classes/class_renderingserver.html#class-renderingserver-method-viewport-get-measured-render-time-cpu).','',
'Input-to-post-draw is a deterministic scripted engine response proxy. It does not measure physical touch-to-photon latency or certify perceived responsiveness. Load timing reports both scene construction and launcher-wall-time to the first post-draw callback; physical display latency remains unmeasured. Process RSS/private bytes come from Windows process counters sampled every five seconds, separately from Godot static/video memory.','',
'## Sustained and memory timeline','', '| Run | C one-minute effective FPS, minutes 1–10 | RSS start / end / max MiB | Static-memory start / end MiB |', '|---|---|---|---|']
for run,results in all_results.items():
 c=results['C']; rows=c['rss'];samples=c['original']['samples'];rss=[row['working_set_bytes']/2**20 for row in rows]
 report.append(f"| {run} | "+', '.join(f'{v:.2f}' for v in c['minute_fps'])+f" | {rss[0]:.1f} / {rss[-1]:.1f} / {max(rss):.1f} | {samples[0]['static_memory_bytes']/2**20:.1f} / {samples[-1]['static_memory_bytes']/2**20:.1f} |")
report+=['','These are desktop memory/frame trends, not thermal measurements. Memory includes the bounded sampler plus accepted authoritative simulation/ledger growth and rendering allocations; ten minutes alone cannot establish absence of all future leaks. No temperature or mobile thermal state was synthesized.','',
'## Available rendering counters','', '| Run/profile | Viewport CPU mean / p95 ms | GPU mean / p95 ms | Draw calls min–max | Visible objects min–max | Primitives min–max |', '|---|---|---|---|---|---|']
for run,results in all_results.items():
 for profile,c in results.items():
  samples=c['original']['samples'];cpu=c['viewport_cpu'];gpu=c['viewport_gpu']
  def pair(s):return 'unavailable' if s is None else f"{s['mean']:.3f} / {s['p95']:.3f}"
  def span(k):return f"{min(s[k] for s in samples):.0f}–{max(s[k] for s in samples):.0f}"
  report.append(f'| {run}/{profile} | {pair(cpu)} | {pair(gpu)} | {span("draw_calls")} | {span("visible_objects")} | {span("primitives")} |')
report+=['','## Device gate and next required evidence','',
'DEVICE GATE OPEN: no physical reference-class device was tested. ADB/Java were not on PATH, the checked default Android SDK and Godot 4.7.2 export-template directories were absent, and WMI hardware queries were denied. Engine-reported hardware metadata is preserved above. An Android-debug export preparation helper creates an equivalent standalone runnable benchmark project with a preset; no APK or iOS build is falsely claimed.','',
'Use `performance/DEVICE_PROCEDURE.md`, `prepare_mobile.py` and `capture_android.py`. The procedure records actual device/SoC/OS/resolution and thermal/battery/memory at 0, 2, 5, 8 and 10 minutes. Obtain physical reference-class C and D evidence, profile the failing tick/response stages within separately approved scope, remeasure against unchanged targets, then seek chief-developer acceptance. Phase 1B has not begun.','']
(root/'PERFORMANCE_REPORT.md').write_text('\n'.join(report),encoding='utf8',newline='\n')
compact={run:{p:{k:v for k,v in data.items() if k not in ['original','rss']} for p,data in results.items()} for run,results in all_results.items()}
(root/'recomputed-summary.json').write_text(json.dumps(compact,indent=2),newline='\n')
print('\n'.join(report[:18]))
