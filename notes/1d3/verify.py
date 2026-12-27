"""Run from the checkout root with Python 3 and the pinned Godot on PATH."""
import concurrent.futures as cf
import os, pathlib, re, shutil, subprocess, sys
out = pathlib.Path(sys.argv[1]).resolve()
out.mkdir(parents=True)
engine = subprocess.check_output(["godot","--version"],text=True).strip()
assert engine == "4.7.2.stable.official.ed1daf0bf"
print(engine)
suites = {"preview/test_miracle":("FIRST_MIRACLE",26),"tests/dry_spell":("DRY_SPELL",115),
          "tests/decision_commit":("DECISION_COMMIT",32),"tests/powers":("DIVINE_POWERS",372),
          "tests/power_input":("POWER_INPUT",9)}
delta = 3 if pathlib.Path("game/simulation/humans/local_sight.gd").exists() else 0
if pathlib.Path("game/simulation/humans/story_exchange.gd").exists(): delta += 1
if pathlib.Path("game/simulation/humans/settlement_routine.gd").exists(): delta += 1
if pathlib.Path("game/simulation/humans/field_response.gd").exists(): delta += 1
if pathlib.Path("game/simulation/humans/sacred_focus.gd").exists():
    delta += 1
    suites["tests/sacred_focus"]=("SACRED_FOCUS",92)
for m in ("gameplay","android"):
    suites[m] = ("SUMMARY groups=56",5163 + 2*delta)
if pathlib.Path("game/tests/witnesses.gd").exists():
    suites["tests/witnesses"]=("WITNESSES",149)
if pathlib.Path("game/tests/stories.gd").exists():
    suites["tests/stories"]=("STORIES",91)
if pathlib.Path("game/tests/settlement.gd").exists():
    suites["tests/settlement"]=("SETTLEMENT",157)
suites["tests/drought"]=("DROUGHT",160)
suites["tests/drought_boundaries"]=("BOUNDARIES",134)
def check(name):
    folder=out/name.split("/")[-1]
    folder.mkdir()
    project=pathlib.Path("game")
    history=name in ("gameplay","android")
    if name=="gameplay":
        project=folder/"game"
        shutil.copytree("game",project,ignore=shutil.ignore_patterns(".godot"))
        p=project/"project.godot"
        p.write_text(p.read_text().replace("performance/android_launcher","app/gameplay/gameplay_shell").replace("Echoes of Divinity Renderer Benchmark","Echoes of Divinity Phase 0A"))
    command=["godot","--headless","--path",str(project),"--script","res://"+("tests/run" if history else name)+".gd","--quit-after","600"]
    env=dict(os.environ,XDG_DATA_HOME=str(folder/"data"),XDG_CONFIG_HOME=str(folder/"config"),XDG_CACHE_HOME=str(folder/"cache"))
    with (folder/"output.txt").open("w") as log:
        result=subprocess.run(command,stdout=log,stderr=subprocess.STDOUT,timeout=900,env=env)
    lines=(folder/"output.txt").read_text().strip().splitlines()
    expected=int(name=="android")
    print(name, lines[-1], "exit",result.returncode,flush=True)
    fails=[l for l in lines if l.startswith("FAIL")]
    assert not any(l.startswith('FAIL ') for l in lines if not expected), name
    assert fails==([] if not expected else ["FAIL: production gameplay shell runnable from project", f"FAIL P1A3 Gameplay shell and boundaries ({53+delta} checks)"]),fails
    assert result.returncode==expected and not any(re.search("ERROR|WARNING|Assertion failed|FATAL",l) for l in lines),name
    prefix,n=suites[name]
    marker=re.fullmatch(prefix+r" checks=(\d+) failures="+str(expected),lines[-1])
    assert marker and int(marker[1])==n and sum(l.startswith(prefix+" checks=") for l in lines)==1,name
with cf.ThreadPoolExecutor(4) as pool:
    list(pool.map(check,["gameplay","android"]+[s for s in suites if "/" in s]))
print("VERIFIED")
