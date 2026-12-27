"""Sequential, balanced four-way timing. Run after all correctness jobs exit."""
import json
import os
from pathlib import Path
import subprocess
import sys

root = Path(sys.argv[1]).resolve()
cpu = int(sys.argv[2])
os.sched_setaffinity(0, {cpu})
assert subprocess.check_output(["godot", "--version"]).strip() == b"4.7.2.stable.official.ed1daf0bf"
versions = ["A5", "A6", "A61", "fix"]
orders = [(0, 1, 3, 2), (1, 2, 0, 3), (2, 3, 1, 0), (3, 0, 2, 1)]
for block in range(12):
    for index in orders[block % 4]:
        version = versions[index]
        command = ["godot", "--headless", "--path", root / version, "--script",
                   Path(__file__).with_name("timing.gd").resolve(), "--quit-after", "600"]
        run = subprocess.run(command, capture_output=True, text=True, timeout=90,
                             env=dict(os.environ, XDG_DATA_HOME=str(root / "timing")))
        if run.returncode or run.stderr or "ERROR" in run.stdout:
            raise RuntimeError((run.returncode, run.stdout, run.stderr))
        data = json.loads(run.stdout.splitlines()[-1])
        assert data["event_ticks"] == [12, 144, 192, 276]
        assert len(data["tick_us"]) == 288 and len(data["stages_us"]) == 24
        print(json.dumps(dict(data, version=version, block=block+1, cpu=cpu),
                         separators=(",", ":")), flush=True)
