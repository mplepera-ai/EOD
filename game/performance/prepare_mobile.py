"""Create a disposable benchmark-only export project; never alter production config."""
from pathlib import Path
import argparse, shutil
p=argparse.ArgumentParser()
p.add_argument('destination',type=Path)
p.add_argument('--profile',choices=list('ABCD'),default='C')
a=p.parse_args()
source=Path(__file__).resolve().parent.parent
target=a.destination.resolve()
if target.exists(): raise SystemExit('Destination must not already exist')
if target==source or source in target.parents: raise SystemExit('Destination must be outside the source tree')
target.mkdir(parents=True)
for root in ['app','ai','core','domain','events','persistence','simulation','presentation','performance']:
 shutil.copytree(source/root,target/root,ignore=shutil.ignore_patterns('__pycache__','*.pyc'))
project=(source/'project.godot').read_text()
project=project.replace('res://app/gameplay/gameplay_shell.tscn','res://performance/android_launcher.tscn')
project=project.replace('Echoes of Divinity Phase 0A','Echoes of Divinity Renderer Benchmark')
(target/'project.godot').write_text(project,newline='\n')
driver=target/'performance/benchmark.gd'
driver.write_text(driver.read_text().replace('var _profile: String = "C"',f'var _profile: String = "{a.profile}"'),newline='\n')
(target/'export_presets.cfg').write_text('''[preset.0]
name="Android Benchmark Debug"
platform="Android"
runnable=true
export_filter="all_resources"
include_filter=""
exclude_filter="*.py,*.ps1"
export_path="benchmark-debug.apk"

[preset.0.options]
custom_template/debug=""
custom_template/release=""
gradle_build/use_gradle_build=false
architectures/armeabi-v7a=false
architectures/arm64-v8a=true
architectures/x86=false
architectures/x86_64=false
package/unique_name="org.echoesdivinity.rendererbench"
package/name="Echoes Renderer Benchmark"
package/signed=true
screen/orientation=0
version/code=1
version/name="1A4"
''',newline='\n')
print(f'Prepared {target}; profile {a.profile}, full frozen duration. Open in Godot 4.7.2 Mobile.')
print('Install matching export templates and configure Android SDK/JDK/debug keystore in Godot before exporting.')
