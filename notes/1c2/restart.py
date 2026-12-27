"""Compare independent process output to the matching uninterrupted suffix."""
import os, pathlib, re, subprocess, sys
out = pathlib.Path(sys.argv[1]).resolve()
out.mkdir(parents=True)
for mode in ("write","repeat","before","after","expiry"):
    home = out/("fresh" if mode=="repeat" else "shared")
    env = dict(os.environ, XDG_DATA_HOME=str(home), XDG_CONFIG_HOME=str(home/"config"), XDG_CACHE_HOME=str(home/"cache"))
    path = out/(mode+".txt")
    with path.open("wb") as log:
        run = subprocess.run(["godot","--headless","--path","game","--script","res://tests/story_restart.gd",
                              "--quit-after","600","--",mode],env=env,timeout=300,stdout=log,stderr=subprocess.STDOUT)
    data = path.read_bytes()
    assert not run.returncode and not re.search(b"ERROR|WARNING|Assertion failed|FATAL|FAIL",data),mode
    assert data.strip().endswith(b"STORIES_RESTART_OK") and data.count(b"STORIES_RESTART_OK")==1,mode
    baseline = (out/"write.txt").read_bytes()
    assert baseline.count(b"authority=")==4 and b"tick=72" in baseline
    label = b"BOUNDARY " + (mode.encode() if mode in ("after","expiry") else b"before")
    assert data.index(b"BOUNDARY")==data.index(label)
    assert data[data.index(label):]==baseline[baseline.index(label):],mode
    print(mode,"exit",run.returncode,"matches uninterrupted run")
