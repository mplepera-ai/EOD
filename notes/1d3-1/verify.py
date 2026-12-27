"""From checkout root, run focused regressions against both working and archived game trees."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

here = Path(__file__).resolve().parent
out = Path(sys.argv[1]).resolve()
out.mkdir(parents=True)
audit = Path(sys.argv[2]).resolve()  # post-audit/evidence, as archived from docs
assert __debug__ and subprocess.check_output(["godot", "--version"], text=True).strip() == "4.7.2.stable.official.ed1daf0bf"
subprocess.run([sys.executable, str(here / "assertions.py")], check=True)
with (out / "source.tar").open("wb") as stream:
    subprocess.run(["git", "archive", "HEAD", "game"], stdout=stream, check=True)
subprocess.run(["tar", "-xf", str(out / "source.tar"), "-C", str(out)], check=True)
clean = out / "game"
stripped = out / "proxy"
shutil.copytree(clean, stripped)
with (out / "strip.log").open("w") as log:
    subprocess.run([sys.executable, str(audit / "tools/strip_asserts.py"), str(stripped)], stdout=log, check=True)

def run(name, game, script, marker, args=(), shared=None):
    home = out / (shared or name)
    home.mkdir(exist_ok=True)
    env = dict(os.environ, HOME=str(home), XDG_DATA_HOME=str(home / "data"),
               XDG_CACHE_HOME=str(home / "cache"), XDG_CONFIG_HOME=str(home / "config"))
    path = out / (name + ".log")
    with path.open("w") as log:
        result = subprocess.run(["godot", "--headless", "--path", str(game), "--script", str(script),
                                 "--quit-after", "600", "--", *args], env=env, timeout=900,
                                stdout=log, stderr=subprocess.STDOUT)
    text = path.read_text()
    print(name, "exit", result.returncode, text.strip().splitlines()[-1], flush=True)
    assert not result.returncode and not re.search("WARNING|ERROR|FAIL|FATAL|Assertion failed", text), name
    assert text.strip().endswith(marker) and text.count(marker) == 1, name
    return text

expected = (here / "evidence/before/startup.log").read_text()
for label, project in (("working", "game"), ("clean", clean), ("suppressed", stripped)):
    assert run(label, project, here / "startup.gd", "STARTUP_OK profiles=8 fallback=1") == expected
    assert "H1_FIELDS " in run("h1-" + label, project, audit / "probes/h1_release_init.gd", "H1_DONE")
    assert "H1 " in (out / ("h1-" + label + ".log")).read_text()
    assert (out / ("h1-" + label + ".log")).read_text() == (here / "evidence/before/h1.log").read_text()
    run("failure-" + label, project, here / "failure.gd", "REFUSAL_OK failed stone 2, no publication, clean retry")
for name, marker in [("allocator", "ALLOCATOR_OK profiles=8"),
                     ("cards", "CARDS_OK 4 villagers, cairn, reload, continuation, missing links and unrelated memory"),
                     ("placement", "PLACEMENT_OK services=5 probes=20 forged=4")]:
    run(name, clean, here / (name + ".gd"), marker)
profiles = "plain rain powers witnesses stories settlement drought focus".split()
h3 = run("h3", clean, audit / "probes/h3_allocator.gd", "H3_DONE", profiles)
rows = [json.loads(line[3:]) for line in h3.splitlines() if line.startswith("H3 ")]
assert [r["profile"] for r in rows] == profiles
for row in rows:
    plain = row["profile"] == "plain"
    assert row["allocated"] == (55 if plain else 0)
    assert row["valid_after_alloc"] and row["advance_1"] and row["advance_12"] and row["save_ok"]
    assert row["cast_after"] == (not plain)
print("CORRECTION_OK")
