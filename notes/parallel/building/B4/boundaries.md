# Can the crew stop here?

The [results](boundaries.txt) cover all 23 active building boundaries on the cottage path and 17 on the shed path. At each one, the test starts from an independent copy and attempts to cancel. It includes the time before the first pickup, sites with uncut deliveries, and the interval between the final installation and opening.

| Outcome | Cases | Requirement |
| --- | ---: | --- |
| Accepted | 13 | Release an unused plot at once. Otherwise charge for dismantling and keep the site reserved through the return haul. |
| Carry in progress | 20 | Finish the trip before cancellation. Keep the original cargo and fingerprint. |
| Away from the building | 7 | Return to the plot to dismantle. Keep the original fingerprint. |

After each accepted cancellation the test retries the command, restores the teardown receipt in a fresh instance and follows the crew through every remaining salvage transfer. It verifies that the other site stays reserved. Across these **independent** cases the crew recovered 26 pieces, recorded eight cut joints lost and took 92 further steps. Each separate world contains just six pieces of timber.

Run from the B4 evidence revision with assertions enabled. Check both the exit and the final marker because a failed GDScript assertion can stop a function before it prints the marker.

```bash
set -euo pipefail
out="$(mktemp -d)"
export XDG_DATA_HOME="$out/data" XDG_CONFIG_HOME="$out/config" XDG_CACHE_HOME="$out/cache"
mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
awk '/^```gdscript$/{p=1;next} /^```$/{p=0} p' notes/parallel/building/B4/boundaries.md > "$out/sweep.gd"
for pass in 1 2; do
    timeout 240 godot --headless --path game --script "$out/sweep.gd" > "$out/$pass.txt" 2>&1
    grep CANCEL_OK "$out/$pass.txt"
    cmp "$out/$pass.txt" notes/parallel/building/B4/boundaries.txt
done
```

```gdscript
extends SceneTree

const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
var tested := 0
var accepted := 0
var in_hand := 0
var away := 0
var recovered := 0
var lost := 0
var steps := 0

func _attempt(source: Run.Source, example: String, original: Run) -> void:
	var run := Crew.start(source, example)
	assert(run.restore(original.snapshot(), original.fingerprint()))
	var s := run.view()
	var site: int = s.job.site
	var p: Dictionary = s.projects[site]
	var cmd := Run.command(s, "cancel", site)
	var result := run.step(cmd)
	tested += 1
	var paid: int = int(not p.stock.is_empty() or not p.used.is_empty())
	if not s.cargo.is_empty() or (paid and s.pos != p.plan.work):
		var denial := "finish_carry" if not s.cargo.is_empty() else "return_to_site"
		assert(not result.ok and result.reason == denial)
		assert(run.fingerprint() == original.fingerprint())
		if denial == "finish_carry": in_hand += 1
		else: away += 1
		return
	assert(result.ok and not result.replay)
	accepted += 1
	var broken: Array = p.used.slice(-1) if not p.used.is_empty() else []
	var saved: Array = p.stock + p.used.slice(0, p.used.size() - broken.size())
	var facts: Dictionary = run.view().receipt.facts
	assert(facts.lost == broken and facts.salvaged == saved)
	assert(facts.labor_delta == paid)
	var digest := run.fingerprint()
	assert(run.step(cmd).replay and run.fingerprint() == digest)
	# Close and reopen at the teardown receipt before moving a single piece.
	var resume := Crew.start(source, example)
	assert(resume.restore(run.snapshot(), digest))
	recovered += saved.size()
	lost += broken.size()
	for i: int in 60:
		var v := resume.view()
		var all: Array = v.incoming + v.yard + v.cargo + v.lost + v.projects[site].stock
		all.sort()
		assert(all == source.after.delivered and v.lost == broken)
		assert(v.balance.shelter == 0 and v.balance.storage == 0)
		assert(v.balance.labor == s.balance.labor + paid)
		assert(v.projects[site].used.is_empty() and v.cargo.size() <= 2)
		if v.job.is_empty():
			assert(not v.cards[site].reserved and v.projects[site].stock.is_empty())
			assert(v.cargo.is_empty() and v.balance.held == 0)
			for k: String in saved: assert(k in v.yard)
			var other := Run.Plans.HOME if site == Run.Plans.SHED else Run.Plans.SHED
			assert(v.cards[other].reserved)
			assert(resume.step(cmd).replay and resume.view() == v)
			return
		assert(v.job.kind == "salvage" and v.cards[site].reserved)
		var order := Crew.order(v, example)
		assert(order.kind in ["move", "pickup", "deliver"])
		assert(resume.step(order).ok)
		steps += 1
	assert(false, "uncompleted salvage")

func _initialize() -> void:
	assert(OS.is_debug_build())
	var source := Run.Source.new()
	for example: String in ["six", "late"]:
		var run := Crew.start(source, example)
		var start := tested
		var previous := accepted
		for i: int in 60:
			var s := run.view()
			if s.job.get("kind") == "build": _attempt(source, example, run)
			var cmd := Crew.order(s, example)
			if cmd.is_empty(): break
			assert(run.step(cmd).ok)
		print(example, " build boundaries=", tested - start, " accepted=", accepted - previous)
	print("Cancel boundaries=", tested, " accepted=", accepted,
		" busy carrying=", in_hand, " away from plot=", away)
	print("Across independent cases recovered=", recovered, " lost=", lost, " salvage ticks=", steps)
	assert(tested == accepted + in_hand + away and tested == 40)
	print("CANCEL_OK")
	quit()
```
