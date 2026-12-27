extends "res://app/bootstrap/world_session.gd"
var mode: String = ""
var oracle_rejected: bool = false
var staged_changed: bool = false
var staged_edges: int = 0
func _commit_tick(before_world: RefCounted, world: RefCounted, ledger: RefCounted) -> bool:
	staged_changed = not ledger.staged_events().is_empty()
	# Retry the real maintenance fork. A save/restore round trip would detach
	# shared fields and unfreeze decision intents even with no injected fault.
	if mode.is_empty(): return super._commit_tick(before_world, world, ledger)
	var data: Dictionary = world.snapshot()
	match mode:
		"abort":
			var extra: Dictionary = ledger.staged_events()[-1].duplicate(true); extra.erase("event_id")
			extra.parent_event_ids = [1]; ledger.record_event(extra)
			staged_edges = ledger.snapshot().edges.size() - _ledger.snapshot().edges.size()
			world.rng.draw("injected.failure"); world.issue_identity()
			return false
		"identity": data.identities.pop_back()
		"entity_next": data.entity_next = 1
		"age": data.villagers[0].birth_tick = data.tick + 1
		"needs": data.villagers[0].needs.hunger_bps = true
		"health": data.villagers[0].needs.health_bps = 10000
		"intent": data.villagers[0].current_intent.decision_event_id = 999999
		"intent_owner": data.villagers[0].current_intent.decision_event_id = data.villagers[1].current_intent.decision_event_id
		"household": data.villagers[0].household_id = 99999
		"spatial": data.spatial.presences[0].entity_id = 99999
		"rng": data.rng_streams[""] = {"seed": 1, "state": 0}
		"event_actor", "event_tick", "event_meaning", "event_trace", "event_parent", "event_depth", "event_input":
			var draft: Dictionary = ledger.staged_events()[-1].duplicate(true); draft.erase("event_id")
			match mode:
				"event_actor": draft.actors = [99999]
				"event_tick": draft.tick = data.tick + 1
				"event_meaning": draft.source_system = "human.meaning"
				"event_trace": draft.facts.selected_action = "invalid"
				"event_input": draft.facts.input = 1
				"event_parent": draft.parent_event_ids = [ledger.next_id()]
				"event_depth":
					draft.source_system = "human.maintenance"
					var nested: Dictionary = {}
					for depth: int in range(30): nested = {"nested": nested}
					draft.facts = nested
			if mode == "event_parent":
				# Bypass append's early rejection solely to exercise the validator.
				draft.event_id = ledger._allocator.allocate(); ledger._append(draft); ledger._tail.append(draft)
			else: ledger.record_event(draft)
	# Ledger attacks must reach validation with an otherwise valid world.
	if not mode.begins_with("event_"): world.restore_validated(data)
	oracle_rejected = not Validation.valid_snapshot({"world": data, "ledger": ledger.snapshot()})
	return super._commit_tick(before_world, world, ledger)
