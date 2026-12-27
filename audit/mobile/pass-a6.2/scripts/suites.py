"""Run with a clean sibling workspace populated by prepare.py and A62 game sources."""
from pathlib import Path
import subprocess, sys, os, re
root, out = map(lambda path: Path(path).resolve(), sys.argv[1:3])
out.mkdir(parents=True, exist_ok=True)
suites = dict(zip(("phase1a42a", "phase1a42a_passa4", "phase1a42a_passa5", "phase1a42a_passa6",
                   "phase1a42a_passa61", "phase1a42a_overlay_ownership", "numeric_types"), (1601,47,57,49,387,57,10)))
suites["phase1a42a_passa62"] = 973
suites.update(gameplay=5161, android=5161)
for name in sys.argv[3:] or suites:
    expected = suites[name]
    history = name in ("gameplay", "android")
    project = root / ("A62-gameplay" if name == "gameplay" else "A62")
    script = "res://tests/" + ("run" if history else name) + ".gd"
    if name == "numeric_types":
        script = str(Path("docs/pass-a6/numeric_types.gd").resolve())
    result = subprocess.run(["godot", "--headless", "--path", project, "--script", script, "--quit-after", "600"],
                            stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True, timeout=600,
                            env=dict(os.environ, XDG_DATA_HOME=str(root / ("home-"+name))))
    log = result.stdout
    (out/(name+".txt")).write_text(log + f"exit={result.returncode}\n")
    android = name == "android"
    assert not re.search(r"ERROR|WARNING", log), name
    assert result.returncode == int(android) and "4.7.2.stable.official.ed1daf0bf" in log, name
    if android:
        assert re.findall(r"^FAIL.*", log, re.M) == ["FAIL: production gameplay shell runnable from project",
                                                     "FAIL P1A3 Gameplay shell and boundaries (51 checks)"]
    else:
        assert not re.search(r"^FAIL",log,re.M), name
    if history:
        assert f"SUMMARY groups=56 checks=5161 failures={int(android)}" in log
    else:
        assert f"checks={expected} failures=0" in log, name
    print(name, log.strip().splitlines()[-1], flush=True)
