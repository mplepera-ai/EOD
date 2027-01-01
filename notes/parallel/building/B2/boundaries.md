# Restart and interruption sweep

This supplemental check ran against [the B2 game tree](https://github.com/mplepera-ai/EOD/tree/a8b792d4c672ca25414fa512692a0a36cacdbbb3/game/prototypes/eod_build) with assertions enabled. It uses new run instances inside one process. The [separate writer and reader](restart.txt) independently cover the mid-haul process boundary.

Every B2 boundary from the shortage at 34 through the final delivery at 133 was restored. Each restored run had to match the reference fingerprint immediately and at every later tick. The fingerprint includes the full ledger and retry history. All **100 restores** and **4,950 subsequent comparisons** passed.

A second branch of the check replaces the next action at each eligible haul step with a blocked path or a meal. Before pickup, the task must be ready for reassignment. After pickup, the original holder must retain the logs while permission to move is suspended. These branches then use the quiet adapter to avoid a second scripted interruption. All **56 pre-pickup** and **84 loaded** branches ended with the same delivered IDs and tree states.

## Repeat from the repository root

Use the same engine as the [handoff](../HANDOFF.md). The script is extracted into a temporary directory so it cannot change the production test list.

```sh
tmp="$(mktemp -d)"
awk '/^```gdscript$/{copy=1;next} /^```$/{copy=0} copy' notes/parallel/building/B2/boundaries.md > "$tmp/boundaries.gd"
XDG_DATA_HOME="$tmp/data" XDG_CONFIG_HOME="$tmp/config" XDG_CACHE_HOME="$tmp/cache" \
  godot --headless --path game --script "$tmp/boundaries.gd"
```

## Recorded output

Exit 0 with the following output.

```text
Godot Engine v4.7.2.stable.official.ed1daf0bf - https://godotengine.org

B2 restart boundaries=100 matched later ticks=4950
B2 injected interruptions before pickup=56 after pickup=84 all finished
```

## Executed check

```gdscript
extends SceneTree
const Run = preload("res://prototypes/eod_build/supply_run.gd")
const Crew = preload("res://prototypes/eod_build/supply_workers.gd")
func _initialize() -> void:
	assert(OS.is_debug_build())
	seed(104)
	var main := Run.new()
	var packets := {}
	var hashes := {}
	for tick: int in 134:
		if tick >= 34:
			packets[tick] = main.snapshot()
			hashes[tick] = main.fingerprint()
		if tick < 133:
			var accepted := main.step(Crew.order(main.view()))
			assert(accepted.ok)
	var suffix := 0
	var released := 0
	var held := 0
	for tick: int in range(34, 134):
		var run := Run.new()
		assert(run.restore(packets[tick], hashes[tick]))
		assert(run.fingerprint() == hashes[tick])
		var start := run.view()
		for later: int in range(tick + 1, 134):
			var result := run.step(Crew.order(run.view()))
			assert(result.ok and run.fingerprint() == hashes[later])
			suffix += 1
		if start.task.kind != "haul" or start.phase not in ["approach", "load", "to_plot"]: continue
		for cause: String in ["blocked_path", "meal"]:
			assert(run.restore(packets[tick], hashes[tick]))
			var cmd := Crew.order(start)
			cmd.kind = cause
			cmd.pos = start.workers[cmd.worker].pos
			assert(run.step(cmd).ok)
			var stopped := run.view()
			assert(stopped.cargo == start.cargo and stopped.carrier == start.carrier)
			assert(stopped.loose == start.loose and stopped.delivered == start.delivered)
			assert(stopped.reserved.is_empty() and stopped.claim.is_empty())
			if start.phase == "to_plot":
				assert(stopped.custody.permit == 0 and stopped.task.owner == start.carrier)
				held += 1
			else:
				assert(stopped.task.owner == 0 and stopped.phase == "reassign")
				released += 1
			for n: int in 180:
				var order := Crew.order(run.view(), "quiet")
				if order.is_empty(): break
				assert(run.step(order).ok)
			assert(run.view().delivered == main.view().delivered and run.view().trees == main.view().trees)
	print("B2 restart boundaries=", packets.size(), " matched later ticks=", suffix)
	print("B2 injected interruptions before pickup=", released, " after pickup=", held, " all finished")
	quit()
```
