"""Run Godot with a wall-clock deadline and require a complete, clean transcript."""
import argparse
from hashlib import sha256
from pathlib import Path
import re
import subprocess
import sys
from pixel import DIGEST, HERE

VERSION = "4.7.2.stable.official.ed1daf0bf"
MARK = "A62_PREFLIGHT_OK"
CASES = ["60fps", "30fps", "variable", "hitch", "backlog", "four", "three",
         "two", "2.1s", "large", "reject", "refresh"]


def verify(project, ticks, engine="godot", suite=False, timeout=240, script=HERE/"pixel_check.gd"):
    version = subprocess.run([engine, "--version"], capture_output=True, text=True, timeout=15, check=True)
    if version.stdout.strip() != VERSION or version.stderr.strip():
        raise ValueError(f"engine version {version.stdout} {version.stderr}")
    print("ENGINE", VERSION)
    args = [engine, "--headless", "--path", project, "--script", script, "--", str(ticks)]
    run = subprocess.run(args + (["suite"] if suite else []), capture_output=True, text=True, timeout=timeout)
    log = run.stdout
    print(log.replace(MARK, "[Godot marker received]"), end="")
    if run.stderr:
        print(run.stderr, end="", file=sys.stderr)
    print("PROCESS_EXIT", run.returncode)
    if run.returncode:
        raise ValueError(f"exit {run.returncode} {run.stderr.strip()}".rstrip())
    if run.stderr.strip() or re.search(r"ERROR|WARNING|FAIL|Assertion failed|FATAL", log, re.I):
        raise ValueError("unclean transcript " + run.stderr.strip())
    lines = [line.strip() for line in log.splitlines() if line.strip()]
    if lines.count(MARK) != 1 or lines[-1] != MARK:
        raise ValueError("missing, misplaced or duplicate marker")
    tests = CASES if suite else CASES[:1]
    expected = [f"Godot Engine v{VERSION} - https://godotengine.org", f"CONFIG_OK A6.2-8939e9e-C{ticks}"]
    for test in tests:
        if test in ("reject", "refresh"):
            expected.append(f"CASE {test} rejected")
        else:
            expected.append(f"CASE {test} tick={ticks} samples={ticks} rows={ticks//12} pending=# control=true finishes=1")
    expected.extend([f"VERIFIED target={ticks} cases={len(tests)} digest={DIGEST[ticks]}", MARK])
    if [re.sub(r"pending=[0-9]+(?:\.[0-9]+)?(?:e[+-]?\d+)? ", "pending=# ", line) for line in lines] != expected:
        raise ValueError("incomplete results")
    for line in (HERE.parent/f"C{ticks}.sha256").read_text().splitlines():
        digest, name = line.split("  ")
        if sha256((project/name).read_bytes()).hexdigest() != digest:
            raise ValueError("manifest mismatch " + name)
    print("MANIFEST_OK", ticks)
    print(MARK)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("project", type=Path)
    parser.add_argument("ticks", type=int, choices=DIGEST)
    parser.add_argument("--engine", default="godot")
    parser.add_argument("--suite", action="store_true")
    parser.add_argument("--timeout", type=float, default=240)
    options = parser.parse_args()
    try:
        verify(options.project.resolve(), options.ticks, options.engine, options.suite, options.timeout)
    except (ValueError, OSError, subprocess.SubprocessError) as error:
        sys.exit(f"Preflight rejected: {error}")
