"""Read-only Android metadata/thermal capture and debug-app result pull; no fabricated values."""
from pathlib import Path
import argparse, subprocess, time, json
p=argparse.ArgumentParser()
p.add_argument('--adb',required=True)
p.add_argument('--serial',required=True)
p.add_argument('--output',type=Path,required=True)
p.add_argument('--package',default='org.echoesdivinity.rendererbench')
a=p.parse_args()
a.output.mkdir(parents=True,exist_ok=False)
def run(*args):
 proc=subprocess.run([a.adb,'-s',a.serial,*args],capture_output=True)
 return {'args':list(args),'returncode':proc.returncode,'stdout':proc.stdout.decode('utf8','replace'),'stderr':proc.stderr.decode('utf8','replace')}
metadata=[run('get-state')]
for key in ['ro.product.manufacturer','ro.product.model','ro.soc.model','ro.hardware','ro.build.version.release','ro.build.version.sdk']:
 metadata.append(run('shell','getprop',key))
metadata.append(run('shell','wm','size'))
(a.output/'device.json').write_text(json.dumps(metadata,indent=2),encoding='utf8')
if metadata[0]['returncode'] or metadata[0]['stdout'].strip()!='device': raise SystemExit('Named authorized device not available')
print('Start the prepared profile C now. Capturing at 0, 2, 5, 8 and 10 minutes.')
start=time.monotonic()
for second in [0,120,300,480,600]:
 while time.monotonic()-start<second: time.sleep(min(1,second-(time.monotonic()-start)))
 sample={'elapsed_seconds':time.monotonic()-start,'wall_utc_seconds':time.time(),'battery':run('shell','dumpsys','battery'),'thermal':run('shell','dumpsys','thermalservice'),'memory':run('shell','dumpsys','meminfo',a.package)}
 (a.output/f'telemetry-{second:03d}.json').write_text(json.dumps(sample,indent=2),encoding='utf8')
 print('Captured',second)
input('After the benchmark has completed and exported its results, press Enter to pull app files: ')
pull=subprocess.run([a.adb,'-s',a.serial,'exec-out','run-as',a.package,'tar','-cf','-','files'],capture_output=True)
(a.output/'pull-status.txt').write_text(f'returncode={pull.returncode}\n'+pull.stderr.decode('utf8','replace'),encoding='utf8')
if pull.returncode==0: (a.output/'device-results.tar').write_bytes(pull.stdout)
else: print('Debug app file pull unavailable; preserve exported user://benchmark files manually.')
