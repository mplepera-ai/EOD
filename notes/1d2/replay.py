"""Reproduce the eight routes and optional matched camera captures in Godot."""
import os
import pathlib
import re
import subprocess
import sys

out = pathlib.Path(sys.argv[1]).resolve()
out.mkdir(parents=True)
if subprocess.check_output(["godot", "--version"], text=True).strip() != "4.7.2.stable.official.ed1daf0bf":
    raise RuntimeError("Expected Godot 4.7.2 stable")

def run(name, args, marker):
    home = out/name
    env = dict(os.environ, XDG_DATA_HOME=str(home), XDG_CACHE_HOME=str(home/"cache"),
               XDG_CONFIG_HOME=str(home/"config"))
    log = out/(name+".txt")
    with log.open("wb") as f:
        proc = subprocess.run(["godot", "--path", "game", *args], stdout=f,
                              stderr=subprocess.STDOUT, env=env, timeout=720)
    text = log.read_text().strip()
    if (proc.returncode or not text.endswith(marker) or text.count(marker) != 1
            or re.search(r"ERROR|WARNING|FATAL|Assertion failed|FAIL", text)):
        raise RuntimeError(f"Check {log}, exit {proc.returncode}")
    print(name, marker, "exit", proc.returncode, flush=True)
    return text

matrix = run("matrix", ["--headless", "--script", "res://tests/drought.gd", "--quit-after", "600"],
             "DROUGHT checks=160 failures=0")
if matrix.count("MATRIX ") != 8:
    raise RuntimeError("Incomplete comparison")
if "--render" in sys.argv:
    images = out/"images"
    images.mkdir()
    trace = run("render", ["--audio-driver", "Dummy", "--rendering-method", "mobile",
                "--resolution", "1280x720", "--script", "res://preview/drought_capture.gd",
                "--quit-after", "900", "--", str(images)], "DROUGHT_CAPTURE_OK")
    for route in ("silence", "early", "late"):
        if f"RESULT {route} " not in trace or not (images/f"harvest-{route}.png").stat().st_size:
            raise RuntimeError(f"Missing {route}")
