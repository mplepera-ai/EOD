"""Verify or regenerate the read-only drawing fixture from Session 3. Run at repo root."""
import csv
import gzip
import hashlib
import io
import json
from pathlib import Path
import subprocess
import sys

SOURCE = "78acea6970698661c3a3b020ad3d356456bd2454"
blob = subprocess.check_output(["git", "show", SOURCE+":notes/parallel/villagers/v1/quiet.csv.gz"])
raw = gzip.decompress(blob)
assert hashlib.sha256(raw).hexdigest() == "e0684debd18e41b3d0eb444a9339bb6c8e18c116258ebbc46efb2ae9ee81289d"
frames = [[] for _ in range(157)]
actions, phases, ids, last = [], [], [], {}
for row in csv.DictReader(io.StringIO(raw.decode())):
    if row["mode"] != "walking":
        continue
    tick, actor = int(row["tick"]), int(row["actor"])
    if tick == 0:
        ids.append(actor)
    assert ids[len(frames[tick])] == actor
    points = [list(map(int, p.split())) for p in row["path_cm_xz"].split("|")]
    assert tick == 0 or last[actor] == points[0], (tick, actor)
    last[actor] = points[-1]
    for key, values in [("action", actions), ("phase", phases)]:
        if row[key] not in values:
            values.append(row[key])
    # Each interval ends at tick. Retain every bend, including the entrance to a service site.
    frames[tick].append([actions.index(row["action"]), phases.index(row["phase"]), int(row["loaded"]),
                         *[v for pair in points for v in pair]])
assert len(set(ids)) == 40 and all(len(frame)==40 for frame in frames)
header = dict(source=SOURCE, scenario="quiet", ids=ids, actions=actions, phases=phases)
text = json.dumps(header)[:-1]+', "frames": [\n'+',\n'.join(json.dumps(f, separators=(',',':')) for f in frames)+'\n]}\n'
fixture = Path("game/prototypes/eod_visual/village/quiet.json")
if sys.argv[1:] == ["--write"]:
    fixture.write_text(text)
assert fixture.read_text() == text
print('G4_TRACE_OK',len(frames),'frames',len(ids),'actors',hashlib.sha256(text.encode()).hexdigest())
