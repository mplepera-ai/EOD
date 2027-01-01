"""Compare the checked-in track to V1's archived quiet run. Run at the repo root."""
import csv
import gzip
import hashlib
import io
import json
import subprocess
from pathlib import Path

PIN = "7b96eb8b3472c5b00e53ca0d7a4bf6a14c26632e"


def read_trace(name, digest):
    obj = f"{PIN}:notes/parallel/villagers/v1/quiet.{name}.gz"
    data = subprocess.check_output(["git", "show", obj])
    if hashlib.sha256(data).hexdigest() != digest:
        raise ValueError(f"V1 evidence changed in {obj}")
    return gzip.decompress(data).decode("utf-8")


source = read_trace("csv", "1e706325cfc2d27398f62bc7a502ffc62cec8d008dda3361bb9397bd38ae3b88")
report = read_trace("json", "c6a293f73a4f6adaff9f3a0012854c3a20f7fbb2c909f1132252193136b62273")
job, = [j for j in json.loads(report)["walking"] if j["decision"] == 211 and j["actor"] == 15]
if job["action"] != "fetch_water" or job["pickup"] != 47 or job["arrival"] != 69:
    raise ValueError("Unexpected V1 job")
rows = [r for r in csv.DictReader(io.StringIO(source)) if r["mode"] == "walking"
        and r["decision"] == "211" and r["actor"] == "15"]


def points(first, last, loaded):
    out = []
    for tick in range(first, last + 1):
        row, = [r for r in rows if int(r["tick"]) == tick]
        leg = [list(map(int, p.split())) for p in row["path_cm_xz"].split("|")]
        if int(row["loaded"]) != loaded or (out and out[-1][-1] != leg[0]):
            raise ValueError(f"V1 discontinuity at {tick}")
        out.append(leg)
    return out


expected = dict(source=PIN, scenario="quiet", actor=15, decision=211, action="fetch_water",
                walk=points(25, 28, 0), loaded_walk=points(57, 66, 1))
path = Path("game/prototypes/eod_visual/labor/motion.json")
if json.loads(path.read_text()) != expected:
    raise ValueError(f"{path} differs from V1")
print("G2_TRACE_OK quiet actor 15 decision 211 | 4 empty and 10 loaded intervals")
