"""Linux: sequential runs pinned to one logical CPU, balanced over six permutations."""
import itertools
import json
import os
from pathlib import Path
import subprocess
import sys

root, output = [Path(x).resolve() for x in sys.argv[1:3]]
cpu = int(sys.argv[3])
os.sched_setaffinity(0, {cpu})
os.environ["XDG_DATA_HOME"] = str(root / "timing")
assert subprocess.check_output(["godot", "--version"]).strip() == b"4.7.2.stable.official.ed1daf0bf"
script = Path(__file__).with_name("measure.gd").resolve()
order = list(itertools.permutations(["A61","fix","A62"]))
with (output / "fresh.jsonl").open("w") as out:
    for block in range(12):
        for version in order[block % 6]:
            command = ["godot", "--headless", "--path", root/version, "--script", script, "--quit-after", "600"]
            with (root / "process.txt").open("w+") as log:
                with subprocess.Popen(command, stdout=log, stderr=subprocess.STDOUT) as proc:
                    _, status, usage = os.wait4(proc.pid, 0)
                    proc.returncode = os.waitstatus_to_exitcode(status)
                log.seek(0)
                text = log.read()
            assert proc.returncode == 0 and "ERROR" not in text and "WARNING" not in text, text
            data = json.loads(text.splitlines()[-1])
            assert len(data["ticks"]) == 288 and len(data["mixed"]) == 3
            data.update(block=block, version=version, cpu=cpu, peak_kib=usage.ru_maxrss,
                        involuntary_switches=usage.ru_nivcsw, minor_faults=usage.ru_minflt)
            print(json.dumps(data, separators=(",",":")), file=out, flush=True)
run = subprocess.run(["godot","--headless","--path",root/"A62","--script",script,"--quit-after","600","--",root],
                     capture_output=True, text=True, timeout=300)
assert not run.returncode and not run.stderr and run.stdout.strip().endswith("PAIRED_OK"), run
(output/"paired.txt").write_text(run.stdout)
