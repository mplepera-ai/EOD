extends SceneTree
## Can one player action (moving a stone onto a meal table) block a household's meals indefinitely?
const Island = preload("res://app/gameplay/starting_island.gd")
func run(move: bool) -> Dictionary:
	var s = Island.create(true, true, true, true, true)
	assert(s.awaken("focus"))
	var stone: int = s.snapshot().world.spatial.objects[2].entity_id
	var log := []
	if move:
		var q1: Dictionary = s.preview_power("move", {"entity_id": stone, "x_cm": 1100, "z_cm": 1300})
		log.append(q1.get("error", "ok"))
		if not q1.has("error"): log.append(s.cast_power(q1).ok)
		assert(s.advance_time(2))
		var q2: Dictionary = s.preview_power("move", {"entity_id": stone, "x_cm": 820, "z_cm": 2250})
		log.append(q2.get("error", "ok"))
		if not q2.has("error"): log.append([s.cast_power(q2).ok, q2.get("site")])
	var target := 108
	assert(s.advance_time(target - s.snapshot().world.tick))
	var snap: Dictionary = s.snapshot()
	var done := {}
	var blocked := {}
	for e in snap.ledger.events:
		if e.source_system != "human.routine" or not e.event_type.begins_with("human.task_"): continue
		var a: int = e.actors[0]
		if e.facts.action != "eat": continue
		var house: int = (a - snap.world.villagers[0].id) / 10
		if e.event_type == "human.task_completed": done[house] = done.get(house, 0) + 1
		if e.event_type in ["human.task_blocked", "human.task_cancelled"]: blocked[house] = blocked.get(house, 0) + 1
	var hunger := []
	for v in snap.world.villagers.slice(30, 40): hunger.append(v.needs.hunger_bps)
	return {"move": move, "log": log, "eat_completed_by_household": done, "eat_blocked_by_household": blocked, "household4_hunger": hunger}
func _initialize() -> void:
	print("ST ", JSON.stringify(run(false)))
	print("ST ", JSON.stringify(run(true)))
	quit(0)
