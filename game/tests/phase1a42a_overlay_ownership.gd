extends "res://tests/phase1a42a_passa61.gd"
## A read-only root alone does not protect the actor maps on the next fork.
func run() -> void:
	var h: Dictionary = {"session": session_at(132), "tick": 132}
	for tick: int in [144, 192, 276]:
		advance_ticks(h.session, tick - 12 - h.tick)
		h.tick = tick - 12
		var label := "tick " + str(tick)
		var tx := candidate(h.session)
		var event := first_event(tx)
		var actor: int = event.actors[0]
		var key: String = event.facts.need_key
		var child: Dictionary = tx.ledger._latest[actor]
		tx.ledger._latest.make_read_only()
		check(not child.is_read_only(), label + " shallow freeze leaves actor mutable")
		# Isolate the demonstration of the original leak from the rollback checks.
		var probe: RefCounted = session_at(tick - 12)
		var staged := candidate(probe)
		staged.ledger._latest.make_read_only()
		var accepted: bool = probe._commit_tick(probe._world, staged.world, staged.ledger)
		check(not accepted, label + " refuse pre-frozen overlay")
		if accepted:
			var prefix: Dictionary = probe._ledger._latest
			var prior: int = prefix[actor][key]
			var fork: RefCounted = probe._ledger.fork_tick()
			fork.record_threshold_crossing(tick + 12, actor, key, 7400, 7600, "high", "critical")
			print(label, " published ID before=", prior, " after uncommitted fork=", prefix[actor][key])
			check(prefix[actor][key] == prior, label + " uncommitted fork cannot write through")
		expect_rejected(h, func(t: Dictionary) -> void: t.ledger._latest.make_read_only(), label + " shallow freeze")
		expect_accepted(h, label + " retry")
		check(h.session._ledger._latest[actor].is_read_only(), label + " published actor frozen")
	print("OVERLAY_OWNERSHIP checks=", checks, " failures=", failures)
	quit(1 if failures else 0)
