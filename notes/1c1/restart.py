"""Four separate processes. Only the last two read the writer's slots."""
import os, pathlib, re, subprocess, sys
out = pathlib.Path(sys.argv[1]).resolve()
out.mkdir(parents=True)
for mode in ("write","repeat","before","after"):
    home = out/("fresh" if mode=="repeat" else "shared")
    env = dict(os.environ, XDG_DATA_HOME=str(home), XDG_CONFIG_HOME=str(home/"config"), XDG_CACHE_HOME=str(home/"cache"))
    path = out/(mode+".txt")
    with path.open("wb") as log:
        run = subprocess.run(["godot","--headless","--path","game","--script","res://tests/witness_restart.gd",
                              "--quit-after","600","--",mode],env=env,timeout=300,stdout=log,stderr=subprocess.STDOUT)
    data = path.read_bytes()
    assert not run.returncode and not re.search(b"ERROR|WARNING|Assertion failed|FATAL|FAIL",data),mode
    assert data.strip().endswith(b"WITNESS_RESTART_OK") and data.count(b"authority=")==2,mode
    assert data==(out/"write.txt").read_bytes(),mode
    print(mode,"exit",run.returncode,"matches uninterrupted run")
