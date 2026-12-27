"""Use the real engine and isolated projects. Require the intended failure for each case."""
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from preflight import verify, HERE

source = Path(sys.argv[1]).resolve()
config = "project.godot"
spike = "performance/spike_config.gd"
check = "probe.gd"
cases = [
    ("digest", check, "381ff58f", "deadbeef", "digest"),
    ("scene", config, "performance/benchmark.tscn", "app/gameplay/gameplay_shell.tscn", "main scene"),
    ("renderer", config, 'method.mobile="mobile"', 'method.mobile="gl_compatibility"', "renderer"),
    ("warmup", spike, "float = 10.0", "float = 1.0", "warmup"),
    ("duration", spike, '"C": 156.0', '"C": 300.0', "duration"),
    ("stages", "performance/benchmark.gd", "diagnostics(TARGET / 12)", "diagnostics(12)", "stage count"),
    ("tick", check, "if tick != target", "if tick != target + 1", "terminal tick"),
    ("missing scene", "performance/benchmark.tscn", None, None, "missing res://performance/benchmark.tscn"),
    ("missing script", "performance/bounded_runner.gd", None, None, "missing res://performance/bounded_runner.gd"),
    ("script error", check, 'call_deferred("run")', 'quit(0)\n\tvar empty := []\n\tprint(empty[4])', "SCRIPT ERROR"),
    ("engine error", check, 'call_deferred("run")', 'push_error("injected engine error")\n\tquit(0)', "injected engine error"),
    ("missing marker", check, "print(SUCCESS)", 'print("missing")', "duplicate marker"),
    ("duplicate marker", check, "print(SUCCESS)", 'print(SUCCESS)\n\tprint(SUCCESS)', "duplicate marker"),
    ("timeout", check, 'call_deferred("run")', 'pass', "timeout"),
    ("terminated", check, 'call_deferred("run")', 'quit(23)', "exit 23"),
    ("premature zero", check, 'call_deferred("run")', 'print(SUCCESS)\n\tquit(0)', "incomplete results"),
]
for case, file, old, new, reason in cases:
    print("NEGATIVE", case, flush=True)
    with tempfile.TemporaryDirectory(dir=source.parent) as folder:
        project = Path(folder) / "project"
        shutil.copytree(source, project)
        probe = Path(folder) / check
        shutil.copyfile(HERE / "pixel_check.gd", probe)
        path = probe if file == check else project / file
        if old is None:
            path.unlink()
        else:
            text = path.read_text()
            if text.count(old) != 1:
                raise RuntimeError((file, old))
            path.write_text(text.replace(old, new))
        try:
            verify(project, 156, script=probe, timeout=2 if case == "timeout" else 60)
        except subprocess.TimeoutExpired:
            if reason != "timeout": raise
        except ValueError as error:
            print("rejected:", error)
            if reason in ["duplicate marker", "exit 23", "incomplete results"]:
                if reason not in str(error): raise
            elif reason not in str(error):
                raise
        else:
            raise RuntimeError("false pass " + case)
        print("CONTROL_REJECTED", case, flush=True)
print("CLEAN_REPEAT", flush=True)
verify(source, 156)
