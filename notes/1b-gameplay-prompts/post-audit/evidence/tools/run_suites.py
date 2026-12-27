"""Independent suite runner for the EOD audit.

usage: run_suites.py <worktree> <outdir> <suite> [<suite> ...]
A suite is a res:// path without extension (tests/powers) or the special
names history-gameplay / history-android. Each run gets fresh XDG dirs,
a hard timeout, full stdout+stderr capture, and strict parsing of the final
line. Results are written to <outdir>/results.json and printed.
"""
import json, os, pathlib, re, shutil, subprocess, sys, time
from concurrent.futures import ThreadPoolExecutor

GODOT = "/home/claude/godot/Godot_v4.7.2-stable_linux.x86_64"
TIMEOUT = 900
wt = pathlib.Path(sys.argv[1]).resolve()
out = pathlib.Path(sys.argv[2]).resolve()
suites = sys.argv[3:]
out.mkdir(parents=True, exist_ok=False)
MARK = re.compile(r"^(?P<prefix>[A-Z_ ]*?(?:SUMMARY groups=\d+|[A-Z_]+)) checks=(?P<n>\d+) failures=(?P<f>\d+)$")
BAD = re.compile(r"(SCRIPT ERROR|ERROR:|WARNING:|Assertion failed|FATAL|Parse Error|Invalid call|Invalid access)")

def run(suite):
    name = suite.replace("/", "_")
    folder = out / name
    folder.mkdir()
    project = wt / "game"
    script = suite
    if suite.startswith("history-"):
        script = "tests/run"
        if suite == "history-gameplay":
            project = folder / "game"
            shutil.copytree(wt / "game", project, ignore=shutil.ignore_patterns(".godot"))
            p = project / "project.godot"
            text = p.read_text()
            assert "performance/android_launcher" in text and "Echoes of Divinity Renderer Benchmark" in text
            p.write_text(text.replace("performance/android_launcher", "app/gameplay/gameplay_shell")
                         .replace("Echoes of Divinity Renderer Benchmark", "Echoes of Divinity Phase 0A"))
    env = dict(os.environ, XDG_DATA_HOME=str(folder / "data"), XDG_CONFIG_HOME=str(folder / "config"),
               XDG_CACHE_HOME=str(folder / "cache"), HOME=str(folder / "home"))
    cmd = [GODOT, "--headless", "--path", str(project), "--script", f"res://{script}.gd", "--quit-after", "600"]
    t0 = time.time()
    try:
        r = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, timeout=TIMEOUT, env=env)
        code, so, se, to = r.returncode, r.stdout.decode(errors="replace"), r.stderr.decode(errors="replace"), False
    except subprocess.TimeoutExpired as e:
        code, so, se, to = None, (e.stdout or b"").decode(errors="replace"), (e.stderr or b"").decode(errors="replace"), True
    dt = round(time.time() - t0, 1)
    (folder / "stdout.txt").write_text(so)
    (folder / "stderr.txt").write_text(se)
    lines = so.strip().splitlines()
    last = lines[-1] if lines else ""
    m = MARK.match(last)
    fails = [l for l in lines if l.startswith("FAIL")]
    bad = [l for l in (so + "\n" + se).splitlines() if BAD.search(l)]
    markers = sum(1 for l in lines if MARK.match(l))
    res = {"suite": suite, "exit": code, "timeout": to, "seconds": dt, "last": last,
           "checks": int(m["n"]) if m else None, "failures": int(m["f"]) if m else None,
           "marker_count": markers, "fail_lines": fails[:20], "error_lines": bad[:20],
           "stderr_bytes": len(se.strip())}
    print(json.dumps(res), flush=True)
    return res

with ThreadPoolExecutor(2) as pool:
    results = list(pool.map(run, suites))
(out / "results.json").write_text(json.dumps(results, indent=1))
