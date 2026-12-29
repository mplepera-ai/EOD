"""Independent rerun entry point. Run on Linux with Godot 4.7.2 on PATH."""
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1]
NOTES = HERE.parent
PIN = "4.7.2.stable.official.ed1daf0bf"
MARKS = [56, 108, 300, 600, 1080, 1800]


def require(test, message):
    if not test:
        raise SystemExit(message)


def compare(route, writer, reader):
    oracle = (NOTES / "1d3-3" / "evidence" / (route + "-oracle.log")).read_text()

    def hashes(log):
        return [json.loads(row[5:]) for row in log.splitlines() if row.startswith("HASH ")]

    def continued(log):
        return [row.split()[1:] for row in log.splitlines() if row.startswith("CONTINUE ")]

    expected = hashes(oracle)
    require([r["mark"] for r in expected] == MARKS + [1812], "Invalid oracle " + route)
    for label, log in (("write", writer), ("read", reader)):
        got = hashes(log)
        require(len(got) == len(expected), route + " missing rows " + label)
        for a, b in zip(expected, got):
            require(a == b, f"{route} {label} diverges at {a['mark']}")
    pairs = continued(writer)
    require([int(row[0]) for row in pairs] == MARKS, "Missing continuations " + route)
    require(pairs == continued(reader), route + " continuation mismatch")
    require(pairs[-1][1] == expected[-1]["state"], route + " 1812 mismatch")
    print(route, "7 parent hashes and 6 continuation pairs matched")


def main():
    require(sys.platform.startswith("linux"), "Run in a disposable Linux checkout")
    require(len(sys.argv) == 2, "Usage: python3 notes/1d3-3a/verify.py NEW_OUTPUT_DIR")
    version = subprocess.check_output(["godot", "--version"], text=True).strip()
    require(version == PIN, f"Expected {PIN}, found {version}")
    out = Path(sys.argv[1]).resolve()
    out.mkdir(parents=True, exist_ok=False)
    game = ROOT / "game"

    def run(name, script, marker, *args, profile=None, project=game, launcher=False):
        home = out / ("home-" + (profile or name))
        home.mkdir(exist_ok=True)
        env = dict(os.environ, HOME=str(home), XDG_DATA_HOME=str(home / "data"),
                   XDG_CONFIG_HOME=str(home / "config"), XDG_CACHE_HOME=str(home / "cache"))
        cmd = ["godot", "--headless", "--path", str(project), "--script", str(script),
               "--quit-after", "600", "--", *args]
        log = out / (name + ".log")
        with log.open("w") as stream:
            p = subprocess.run(cmd, env=env, timeout=3600, stdout=stream, stderr=subprocess.STDOUT)
            print("EXIT", p.returncode, file=stream)
        text = log.read_text()
        require(p.returncode == int(launcher), f"{name} unexpected exit, see {log}")
        require(text.count(marker) == 1, f"{name} missing or duplicate {marker}")
        require(not re.search(r"ERROR:|WARNING:|Assertion failed|FATAL", text), f"{name} error")
        fail = [line for line in text.splitlines() if "FAIL:" in line]
        expected = ["FAIL: production gameplay shell runnable from project"] if launcher else []
        require(fail == expected, f"{name} unexpected failures {fail}")
        print(name, marker, flush=True)
        return text

    for mode, marker in [("write", "SCENARIO_OK"), ("read", "RESTART_OK drought")]:
        result = run("scenario-" + mode, HERE / "scenario.gd", marker, mode, profile="scenario")
        if mode == "read":
            require(result.count("RESTART_OK") == 2, "Missing restart")
    run("forgeries", HERE / "forgeries.gd", "FORGERIES_OK")
    for folder, probe, marker in [("1d3-3","readback","READBACK_OK"), ("1d3-3","clock","CLOCK_OK"),
                                  ("1d3-2","faults","FAULTS_OK")]:
        run(probe, NOTES / folder / (probe + ".gd"), marker)
    for mode, marker in [("write","STORAGE_OK"), ("read","RECOVERY_OK")]:
        run("storage-" + mode, NOTES / "1d3-2/storage.gd", marker, mode, profile="storage")
    counts = dict(decision_commit=32, drought=160, drought_boundaries=134, dry_spell=115,
                  power_input=9, powers=372, sacred_focus=122, settlement=157,
                  stories=91, witnesses=149, test_miracle=26)
    for name, count in counts.items():
        folder = "preview" if name == "test_miracle" else "tests"
        run(name, f"res://{folder}/{name}.gd", f"checks={count} failures=0")
    # Daily Life adds one domain/simulation source to both dependency scans.
    def boundaries(log):
        for marker in ("SCAN simulation files=14 violations=[]", "boundary_files=20 reverse_dependency_negative_control=PASS",
                       "P1A3_BOUNDARIES files=20 negative_controls=PASS"):
            require(log.count(marker)==1, "Missing boundary check " + marker)

    boundaries(run("benchmark", "res://tests/run.gd", "SUMMARY groups=56 checks=5179 failures=1", launcher=True))
    gameplay = out / "gameplay"
    shutil.copytree(game, gameplay, ignore=shutil.ignore_patterns(".godot"))
    cfg = gameplay / "project.godot"
    cfg.write_text(cfg.read_text().replace("performance/android_launcher", "app/gameplay/gameplay_shell")
                   .replace("Echoes of Divinity Renderer Benchmark", "Echoes of Divinity Phase 0A"))
    boundaries(run("history", "res://tests/run.gd", "SUMMARY groups=56 checks=5179 failures=0", project=gameplay))
    for kind in ["focus","drought"]:
        for event in ["rain20","silence"]:
            route = kind + "_" + event
            pair = [run(route + "-" + mode, NOTES / "1d3-3/matrix.gd",
                        "MATRIX_OK " + route + " " + mode, kind, event, mode, profile=route)
                    for mode in ["write","read"]]
            compare(route, *pair)
    for mode in ["write","read"]:
        run("limit-" + mode, HERE / "horizon.gd", "HORIZON_OK " + mode, mode, profile="horizon")
    print("D1_VERIFIED", version)


if __name__ == "__main__":
    main()
