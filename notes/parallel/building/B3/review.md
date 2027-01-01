# Additional B3 verification

Run from the repository root at this notes revision. The checks below use only the pinned fixture, the published evidence and the [tested worksite](https://github.com/mplepera-ai/EOD/tree/466ecf999197423dbd54e8a7111ee2ef491be6a9/game/prototypes/eod_build). The small scripts are included verbatim for reproduction. Neither is a production dependency.

## Reconcile each installed log

This check follows IDs through both receipt streams, reconstructs the available stock after each project event and checks the cumulative fixture row. It also checks the delivery references and the single shelter grant. The output must match [materials.csv](materials.csv). The timber input comes from the preserved B2 evidence. The B3 rerun of that supplier matched it byte for byte.

```sh
tmp="$(mktemp -d)"
guide=notes/parallel/building/B3/review.md
awk '/^```python$/{copy=1;next} /^```$/{copy=0} copy' "$guide" > "$tmp/audit.py"
python3 "$tmp/audit.py" > "$tmp/materials.csv"
cmp "$tmp/materials.csv" notes/parallel/building/B3/materials.csv
```

```python
import json
import csv
import sys
from pathlib import Path

root = Path("notes/parallel/building")
fixture = json.loads(Path("game/prototypes/eod_build/first-home.json").read_text())
timber = [json.loads(line) for line in (root/"B2/receipts.jsonl").read_text().splitlines()]
home = [json.loads(line) for line in (root/"B3/construction.jsonl").read_text().splitlines()]
expected = {stage: (n, work) for stage, n, work in fixture["home"]["stages"]}
stock = set()
used = set()
items = {}
positions = {}
sources = set()
for event in timber:
    kind = event["event_type"]
    f = event["facts"]
    if kind == "timber.harvest":
        assert f["source"] in (301, 302) and f["source"] not in sources
        assert len(f["logs"]) == 3
        sources.add(f["source"])
        for log in f["logs"]:
            assert log not in items
            positions[log] = "loose"
            items[log] = dict(log=log, tree=f["source"], harvest=event["event_id"])
    elif kind == "timber.pickup":
        for log in f["logs"]:
            assert positions[log] == "loose"
            positions[log] = event["actors"][0]
            items[log].update(pickup=event["event_id"], carrier=positions[log])
    elif kind == "timber.deliver":
        for log in f["logs"]:
            assert positions[log] == event["actors"][0] and f["site"] == fixture["home"]["id"]
            positions[log] = "delivered"
            items[log].update(delivery=event["event_id"], delivered_tick=event["tick"])
assert len(items) == 6 and set(positions.values()) == {"delivered"}
previous = None
for i, event in enumerate(home, 1):
    assert event["event_id"] == i
    assert event["parent_event_ids"] == ([i-1] if i > 1 else [])
    before, after = (event["state_deltas"][key] for key in ("before", "after"))
    assert not previous or previous == before
    f = event["facts"]
    assert f["household"] == fixture["household"]["id"] and f["site"] == fixture["home"]["id"]
    if event["event_type"] == "cottage.delivery":
        source = timber[f["delivery_receipt"]-1]
        assert source["event_type"] == "timber.deliver" and source["tick"] == event["tick"]
        assert f["logs"] == source["facts"]["logs"] and event["actors"] == source["actors"]
        for log in f["logs"]:
            assert log in items and log not in stock | used
            stock.add(log)
    if f["labor_delta"]:
        assert f["labor_delta"] == 1 and event["actors"] == [202]
        assert len(f["logs"]) == f["installed_delta"]
        assert sorted({items[x]["delivery"] for x in f["logs"]}) == f["delivery_receipts"]
        for log in f["logs"]:
            assert log in stock and log not in used
            stock.remove(log)
            used.add(log)
            items[log].update(install=i, installed_tick=event["tick"], stage=after["stage"], builder=202)
    if after["stage"] in expected:
        assert (after["installed"], after["labor"]) == expected[after["stage"]]
    assert len(stock) == after["on_site"] and len(used) == after["installed"]
    assert after["labor"] == before["labor"] + f["labor_delta"]
    assert after["shortfall"] + after["shelter"] == fixture["household"]["shelter_shortfall"]
    assert after["shelter"] == int(after["stage"] == "occupied")
    previous = after
assert not stock and used == set(items) and previous["labor"] == 4 and previous["shelter"] == 1
assert sum(e["facts"]["shelter_delta"] for e in home) == 1
writer = csv.DictWriter(sys.stdout, fieldnames=list(items["301-1"]), lineterminator="\n")
writer.writeheader()
for log in sorted(items):
    writer.writerow(items[log])
```

## Inspect the rendered worksite

This supplemental check renders selected committed states with Godot Mobile, opens and closes the actual inspection card through the viewport, and compares a fingerprint before and after 32 clicks. It uses the same scene in each control. The scripted frame steps speed up this inspection. The separate [continuous capture](first-home.mp4) uses normal scene processing without input.

Use an X11 display and the same engine as the [handoff](../HANDOFF.md). The output folder must be disposable. [Recorded display and results](inspection.txt).

```sh
tmp="$(mktemp -d)"
guide=notes/parallel/building/B3/review.md
awk '/^```gdscript$/{copy=1;next} /^```$/{copy=0} copy' "$guide" > "$tmp/inspect.gd"
mkdir "$tmp/shots"
XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" \
  godot --path game --display-driver x11 --rendering-method mobile --rendering-driver vulkan \
  --audio-driver Dummy --resolution 1280x720 --fixed-fps 20 --disable-vsync \
  --script "$tmp/inspect.gd" -- "$tmp/shots"
```

```gdscript
extends SceneTree
var scene: Node3D
var out: String
var count := 0

func _initialize() -> void:
	out = OS.get_cmdline_user_args()[0]
	call_deferred("_review")

func _capture(name: String) -> void:
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	assert(img.save_png(out.path_join(name + ".png")) == OK)
	var h: Dictionary = scene._view.home
	print(name, " ", img.get_size(), " tick=", h.tick, " stage=", h.stage,
		" site=", h.on_site, " used=", h.installed, " labor=", h.labor, " shelter=", h.shelter, " reason=", h.reason)

func _click() -> void:
	var where: Vector2 = scene.get_node("HUD/Strip").inspect_area.get_center()
	var before := bool(scene._inspect)
	for pressed: bool in [true, false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = where
		event.pressed = pressed
		root.push_input(event, true)
	assert(scene._inspect != before)
	count += 1

func _review() -> void:
	scene = preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	await _capture("opening")
	for i: int in 102: scene._process(1.0)
	var digest: String = scene._home.fingerprint()
	await _capture("finished")
	_click()
	await _capture("occupied")
	for i: int in 31: _click()
	assert(scene._home.fingerprint() == digest and scene._view.home.shelter == 1)
	print("Pointer toggles=", count, " unchanged=", digest)
	for profile: String in ["no-timber", "five", "blocked", "paused", "no-access", "zero-need"]:
		scene._chapter = PackedStringArray(["--" + profile])
		scene._reset()
		scene._present()
		for i: int in 102: scene._process(1.0)
		await _capture(profile)
	quit()
```
