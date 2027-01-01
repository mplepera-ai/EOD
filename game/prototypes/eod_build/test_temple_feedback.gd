extends SceneTree
## Check the receipt against the paid balance and the caption against the
## following command. A visually identical stage can still have a different fate.
const Crew = preload("res://prototypes/eod_build/temple_workers.gd")
var show: Node
var checks := 0
var failures := 0
var payments := 0
var captions := 0

func _initialize() -> void:
	call_deferred("_test")

func _check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", show.profile, " ", show.state.tick, " ", label)

func _payment(cmd: Dictionary) -> void:
	var s: Dictionary = show.state
	var event: Dictionary = s.receipt
	var after: Dictionary = event.state_deltas.after
	var expected := ["timber", "labor"] if after.shelter else ["shelter", "timber", "labor"]
	payments += 1
	_check(after == s.balance and after.labor == payments and event.facts.labor_delta == 1, "work debit")
	_check(s.holds == expected and 8 - after.labor < s.record.quote.labor, "temple needs eight units")
	_check(event.facts.holds == expected, "receipt must include every post-payment hold")
	var twin := Crew.start("home")
	var mark: String = show.run.fingerprint()
	_check(twin.restore(show.run.snapshot(), mark), "restore")
	_check(twin.view() == s and twin.history() == show.run.history(), "identical restored state")
	_check(twin.view().receipt.facts.holds == twin.view().holds, "restored receipt agrees with view")
	var retry := twin.step(cmd)
	_check(retry.ok and retry.replay and retry.receipt == s.tick and twin.fingerprint() == mark,
		"replay cannot charge twice")
	print("HOME ", s.tick, " left=", 8 - after.labor, " receipt=", event.facts.holds,
		" live=", s.holds, " restored=", twin.view().holds)

func _caption(next: String, title: String, phrase: String) -> void:
	var lines: Array = show.strip._story()
	var action: String = show.order.get("kind", "stop")
	captions += 1
	_check(action == next, "next command " + next)
	_check(lines[0] == title and phrase in lines[1], "expected " + title + " / " + phrase)
	print("CAPTION ", show.profile, " ", show.state.tick, " next=", action, " ", lines)

func _review() -> void:
	var s: Dictionary = show.state
	match [show.profile, s.tick]:
		["home", 24], ["hall", 14]:
			_caption("move", "Walls in place" if show.profile == "home" else "Sills in place", "next load")
		["home", 34]:
			_check(s.balance.installed == 6 and s.cards[Crew.HOUSE].next_cost == 0, "all logs installed")
			_caption("work", "Roof in place", "before move-in")
		["home", 35]:
			_check(s.balance.shelter == 1 and s.balance.yard == 6, "home occupied without another load")
			_caption("stop", "A family has a home", "six more logs")
		["withdrawn", 14]:
			_check(s.balance.installed == 2 and s.balance.held == 10, "sills paid, claims still held")
			_caption("pause", "Sills in place", "10 logs remain in the store")
		["withdrawn", 15]:
			_check(s.balance.held == 0 and s.balance.yard == 10, "ten released")
			_caption("stop", "Elio withdrew his support", "ten logs are free")
		["inspection", 80]:
			_caption("pause", "Awaiting inspection", "stays closed")
		["hall", 80]:
			_caption("work", "Checking both exits", "stays closed")
		["inspection", 81]:
			_check(s.balance.gathering == 0 and s.balance.labor == 7, "no capacity")
			_caption("stop", "Roof secured, hall closed", "still need inspection")
		["hall", 81]:
			_check(s.balance.gathering == 6 and s.balance.labor == 8, "inspected")
			_caption("stop", "The temple is open", "two open exits")
	var collecting: bool = s.shift != 0 and s.balance.cargo == 0 and s.balance.staged == 0 \
		and show.order.get("kind") in ["move", "pickup"] and s.cards[s.shift].next_cost > 0
	_check("next load" not in show.strip._story()[1] or collecting,
		"another load requires an actual collection trip")

func _test() -> void:
	assert(OS.is_debug_build())
	var scene := preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	scene._chapter = PackedStringArray(["--b5"])
	root.add_child(scene)
	show = scene.get_node("Temple")
	show.set_process(false)
	for example in ["home", "withdrawn", "inspection", "hall"]:
		show._reset(example)
		for i in 100:
			var cmd: Dictionary = show.order
			if cmd.is_empty(): break
			show._process(show._duration() - show.elapsed + 0.000001)
			if cmd.kind == "work" and cmd.site == Crew.HOUSE: _payment(cmd)
			_review()
		_check(show.order.is_empty(), "terminated")
	_check(payments == 4 and captions == 10, "covered the expected boundaries")
	print("B5a feedback payments=", payments, " captions=", captions, " checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
