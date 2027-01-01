# B4 · Check the receipts and the rendered worksite

## Rebuild the material table

The [audit](audit.txt) reads the original [B2 supplier ledger](../B2/receipts.jsonl), follows the six harvested IDs through all five B4 histories, and checks each before and after balance. It runs without Godot. The script derives transfers from the events and calculates labor from the operations in these five cases. It compares its own final balances against [the restart report](restart.json) and prints [one row per log](materials.csv). It also lists [each paid work step](labor.csv), including teardown and commissioning. A claim changes collection rights only.

From the evidence revision at the repository root, run Python 3.9+ with assertions enabled.

```sh
set -eu
dir=notes/parallel/building/B4
out="$(mktemp -d)"
awk '/^```python$/{p=1;next} /^```$/{p=0} p' "$dir/review.md" > "$out/audit.py"
python3 "$out/audit.py" "$out/labor.csv" > "$out/materials.csv" 2> "$out/audit.txt"
cmp "$out/materials.csv" "$dir/materials.csv"
cmp "$out/labor.csv" "$dir/labor.csv"
cmp "$out/audit.txt" "$dir/audit.txt"
```

```python
import csv
import json
import sys
from collections import Counter
from pathlib import Path

folder = Path("notes/parallel/building")
evidence = folder / "B4"
summary = json.loads((evidence / "restart.json").read_text())
harvest, origin, arrival = {}, {}, {}
for event in map(json.loads, (folder / "B2/receipts.jsonl").read_text().splitlines()):
    facts = event["facts"]
    if event["event_type"] == "timber.harvest":
        for log in facts["logs"]:
            assert log not in harvest and log.startswith(str(facts["source"]) + "-")
            harvest[log] = event["event_id"]
    if event["event_type"] == "timber.deliver":
        for log in facts["logs"]:
            assert log in harvest and log not in origin and facts["site"] == 501
            origin[log] = event["event_id"]
            arrival[log] = event["tick"]
assert set(harvest) == set(origin) == {f"{tree}-{i}" for tree in (301, 302) for i in (1, 2, 3)}
assert origin == summary["origins"] and summary["seed"] == 104

# Each row sets an expectation independently of the recorded balance.
# Supply tick, receipts, work units, shelter places, operational storage slots.
cases = {"six": (133, 28, 4, 1, 0), "late": (132, 39, 3, 0, 3),
         "partial": (133, 12, 1, 0, 0), "cancel": (133, 43, 5, 0, 3),
         "repair": (132, 42, 4, 0, 3)}
output, payments = {}, []
for name, (start, count, work, homes, slots) in cases.items():
    record = summary["runs"][name]
    assert record["decision_tick"] == start and len(record["fingerprints"]) == count + 1
    rows = (evidence / (name + ".jsonl")).read_text().splitlines()
    assert len(rows) == count
    place = {k: "yard" if arrival[k] <= start else "incoming" for k in origin}
    held = set()
    labor = shelter = storage = 0

    def balance():
        c = Counter(place.values())
        assert len(place) == 6 and c["cargo"] <= 2 and c["stored"] <= storage
        assert all(place[k] in ("yard", "staged") for k in held)
        return dict(incoming=c["incoming"], yard=c["yard"], held=len(held),
                    cargo=c["cargo"], staged=c["staged"], installed=c["cottage"] + c["shed"],
                    stored=c["stored"], lost=c["lost"], labor=labor, storage=storage,
                    shelter=shelter, shortfall=1 - shelter)

    def move(ids, source, target):
        for k in ids:
            assert place[k] == source, (name, n, k, place[k], source)
            place[k] = target

    for n, e in enumerate(map(json.loads, rows), 1):
        assert e["event_id"] == e["tick"] == n
        assert e["parent_event_ids"] == ([n-1] if n > 1 else [])
        assert e["state_deltas"]["before"] == balance()
        f = e["facts"]
        kind = e["event_type"].removeprefix("building.")
        ids, job, site = f["logs"], f["job"], f["site"]
        building = {501: "cottage", 502: "shed"}[site]
        assert len(ids) == len(set(ids))
        assert f["delivery_receipts"] == list(dict.fromkeys(origin[k] for k in ids))
        assert f["labor_delta"] == int(kind in ("work", "cancel"))
        if f["labor_delta"]:
            assert e["actors"] == [202]
            assert e["location"] == {"x_cm": 400 if site == 501 else 625, "z_cm": 400}
            labor += 1
            payments.append([name, n, site, 202, f["cause"], f["stage"], 1, labor,
                             " ".join(ids), " ".join(f["salvaged"]), " ".join(f["lost"]),
                             " ".join(map(str, f["delivery_receipts"]))])
        if kind in ("claim", "store"):
            assert not held and ids and all(place[k] == "yard" for k in ids)
            held.update(ids)
            if n == 5:
                assert (site, len(ids), f["cause"]) == (
                    (501, 6, "need_priority") if start == 133 else (502, 3, "shortage"))
        elif kind == "unload":
            assert n == 6 and e["actors"] == [201] and ids == ["302-3"]
            move(ids, "incoming", "yard")
        elif kind == "pickup":
            assert ids and set(ids) <= held and "cargo" not in place.values()
            held.difference_update(ids)
            move(ids, "staged" if job == "salvage" else "yard", "cargo")
        elif kind == "move":
            assert set(ids) == {k for k in place if place[k] == "cargo"}
        elif kind == "deliver":
            assert ids and set(ids) == {k for k in place if place[k] == "cargo"}
            move(ids, "cargo", {"store": "stored", "salvage": "yard"}.get(job, "staged"))
        elif kind == "work":
            move(ids, "staged", building)
            if f["cause"] in ("commission", "repair"):
                assert list(place.values()).count(building) == (6 if site == 501 else 3)
                assert ids == ([] if f["cause"] == "commission" else ["302-1"])
                if site == 501:
                    assert not shelter and f["owner"] == 101
                    shelter = 1
                else:
                    assert not storage
                    storage = 3
        elif kind == "damage":
            assert storage == 3 and ids == f["lost"] == ["301-3"]
            move(ids, "shed", "lost")
            storage = 0
        elif kind == "cancel":
            assert f["lost"] == ["301-2"] and f["salvaged"] == ["301-1"]
            assert ids == f["salvaged"] + f["lost"]
            move(f["lost"], "cottage", "lost")
            move(f["salvaged"], "cottage", "staged")
            held = set(f["salvaged"])
        else:
            assert kind in ("pause", "propose", "reserve") and not ids
        assert e["state_deltas"]["after"] == balance(), (name, n)
    assert (labor, shelter, storage) == (work, homes, slots)
    assert balance() == record["end"]
    for part in ("cottage", "shed", "stored", "yard", "lost"):
        assert sorted(record[part]) == sorted(k for k in place if place[k] == part)
    output[name] = place
    print(f"{name} receipts={count} work={work} shelter={homes} storage={slots} OK", file=sys.stderr)

writer = csv.writer(sys.stdout, lineterminator="\n")
writer.writerow(["log", "B2 harvest", "B2 delivery", "B2 arrival tick", *cases])
for k in sorted(origin):
    writer.writerow([k, harvest[k], origin[k], arrival[k], *(output[name][k] for name in cases)])

with open(sys.argv[1], "w", newline="") as out:
    jobs = csv.writer(out, lineterminator="\n")
    jobs.writerow(["run", "receipt", "plot", "worker", "cause", "stage", "work", "work to date",
                   "timber affected", "salvaged", "lost", "B2 deliveries"])
    jobs.writerows(payments)
```

## Negative controls

Six independent edits to temporary copies each caused an assertion failure and exit 1. The unchanged files passed with exit 0 both before and after. To repeat, run the Python block from a scratch directory containing copies of `notes/parallel/building/B2/receipts.jsonl` and the B4 histories and `restart.json` in their original relative paths. Change one field in the named row, rerun the script, then restore that row before the next case.

| Run and row | Edit in the temporary copy |
| --- | --- |
| Six, 11 | Replace `facts.logs` with `["301-1", "301-1"]` |
| Repair, 33 | Set `facts.labor_delta` to 0 |
| Late, 6 | Replace `facts.delivery_receipts` with `[10]` |
| Cancel, 12 | Empty `facts.lost` |
| Partial, 5 | Set `state_deltas.after.held` to 10 |
| Late, 39 | Remove the last line |

## Recreate the control test

The [inspection transcript](inspection.txt) records real viewport images from a separate run. This driver advances the scene in the same order as the worksite, stopping after specific receipts. It clicks the controls through the viewport, checks pause and replay, switches from six to late, and opens and closes the ledger 16 times. It selects the remaining examples directly. The [film](shared-timber.mp4) uses ordinary playback without this driver.

Use the display setup in [the reproduction guide](reproduce.md). The first argument is a fresh output directory. Assertions must be enabled.

```gdscript
extends SceneTree
var yard: Node
var out: String
var toggles := 0

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	call_deferred("_run")

func _capture(label: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	var result := img.save_png(out.path_join(label + ".png"))
	assert(result == OK)
	var s: Dictionary = yard.state
	print(label, " ", img.get_size(), " tick=", s.tick, " ", s.balance)

func _click(action: String) -> void:
	var pos: Vector2 = yard.strip.targets[action].get_center()
	for value: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = pos
		event.pressed = value
		root.push_input(event, true)

func _advance(tick: int) -> void:
	for i: int in 90:
		if yard.order.is_empty() or yard.state.tick == tick: break
		yard._process(yard._duration() - yard.elapsed)
	yard._process(0.49)

func _run() -> void:
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	yard = scene.get_node("Yard")
	yard.set_process(false)
	_advance(5)
	await _capture("award")
	_click("pause")
	var paused_hash: String = yard.run.fingerprint()
	yard._process(20.0)
	assert(yard.paused and yard.run.fingerprint() == paused_hash)
	_click("pause")
	_advance(90)
	await _capture("cottage")
	assert(yard.state.balance.shelter == 1)
	_click("late")
	assert(yard.profile == "late" and yard.state.tick == 0)
	_advance(5)
	await _capture("shortage")
	_advance(11)
	await _capture("staged")
	_advance(90)
	await _capture("shed")
	assert(yard.state.stored.size() == 3)
	var digest: String = yard.run.fingerprint()
	for i: int in 32:
		_click("inspect")
		assert(yard.inspect == (i % 2 == 0))
		if i == 0: await _capture("ledger")
		toggles += 1
	assert(yard.run.fingerprint() == digest)
	print("Ledger toggles=", toggles, " unchanged=", digest)
	_click("reset")
	assert(yard.state.tick == 0 and yard.profile == "late")
	for profile: String in ["partial", "cancel", "repair"]:
		yard._reset(profile)
		if profile == "cancel":
			_advance(12)
			await _capture("salvage")
		if profile == "repair":
			_advance(23)
			await _capture("damage")
		_advance(90)
		await _capture(profile)
	print("VIEWPORT_OK")
	quit()
```
