extends SceneTree
## Independent production control. No timber IDs, mock replies or checkpoints.
const Island = preload("res://app/gameplay/starting_island.gd")

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	var session := Island.create(true)
	check(session != null and session.awaken("witnesses"), "new production island")
	if not failures:
		exercise_move(session)
	print("M1_STONE production control checks=", checks, " failures=", failures)
	quit(int(failures > 0))

func exercise_move(session: RefCounted) -> void:
	var start: Dictionary = session.snapshot()
	var stone: int = start.world.spatial.objects[-1].entity_id
	var destination := {"entity_id":stone, "x_cm":1600, "z_cm":700}
	var occupied := {"entity_id":stone, "x_cm":0, "z_cm":0}
	var blocked: Dictionary = session.preview_power("move", occupied)
	check(blocked.has("error") and not session.cast_power(blocked).ok, "occupied origin of middle stone")
	var edge := {"entity_id":stone, "x_cm":2300, "z_cm":0}
	check(session.preview_power("move", edge).get("cost") == 1, "14 m inclusive")
	edge.x_cm += 1
	check(session.preview_power("move", edge).has("error"), "one cm too far")
	var quote: Dictionary = session.preview_power("move", destination)
	check(quote.get("cost") == 1 and quote.get("before") == {"x_cm":900, "z_cm":0}, "price and origin")
	check(session.snapshot() == start, "no mutation on refusal or preview")
	var result: Dictionary = session.cast_power(quote)
	check(result.ok, "production Move published")
	if not result.ok:
		return
	var moved: Dictionary = session.snapshot()
	var event: Dictionary = result.event
	var budget: Dictionary = moved.world.spell.divine
	check(event.event_id == start.ledger.event_next and event.event_type == "island.move"
		and event.facts.command == quote and event.targets == [stone], "linked physical record")
	check(session.spatial_within_radius(1600,700,0) == [stone]
		and not session.spatial_within_radius(900,0,0).has(stone), "same stone moved")
	check(start.world.spell.divine.reserve == 5 and budget.reserve == 4
		and budget.ready.move == event.tick + 2, "one charge and two ticks")
	var witnesses := []
	for memory: Dictionary in moved.world.memories:
		if memory.source_event_id != event.event_id:
			continue
		var observation: Dictionary = session.event(memory.observation_event_id)
		check(observation.parent_event_ids == [event.event_id]
			and memory.encoded_facts == {"sight":"displacement"}, "only public movement seen")
		witnesses.append(memory.owner_id)
	check(not witnesses.is_empty(), "local evidence")
	check(not session.cast_power(quote).ok and session.snapshot() == moved, "retry refused atomically")
	var restored := Island.Session.new()
	check(restored.restore_candidate(moved) and restored.snapshot() == moved, "validated production replay")
	var forged := moved.duplicate(true)
	forged.ledger.events[event.event_id - 1].facts.command.cost = 0
	check(not restored.restore_candidate(forged) and restored.snapshot() == moved, "forged cost refused")
	var back := {"entity_id":stone, "x_cm":900, "z_cm":0}
	check(restored.advance_time(1) and restored.preview_power("move", back).has("error"), "cooling down")
	check(restored.advance_time(1) and restored.preview_power("move", back).get("cost") == 1, "ready again")
	print("Move stone=", stone, " event=", event.event_id, " tick=", event.tick,
		" reserve=", budget.reserve, " ready=", budget.ready.move, " witnesses=", witnesses)
