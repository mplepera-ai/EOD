extends RefCounted
const View = preload("res://presentation/read_models/inspection_view_state.gd")
## Explicit, bounded public physical cues; never infer motives or copy private arrays.
static func build(snapshot: Dictionary, entity_id: int) -> RefCounted:
	var world: Dictionary = snapshot.world
	var presence: Dictionary = {}
	for item: Dictionary in world.spatial.presences:
		if item.entity_id == entity_id: presence = item
	if presence.is_empty(): return View.new()
	var card: Dictionary = {"entity_id": entity_id, "selected": true, "site_id": presence.site_id, "state": str(presence.state).left(64)}
	for villager: Dictionary in world.villagers:
		if villager.id != entity_id: continue
		card.kind = "villager"
		card.label = "Villager " + str(entity_id)
		card.household_id = villager.household_id
		card.settlement_id = villager.settlement_id
		card.alive = villager.alive
		card.action = "No current intent" if villager.current_intent == null else str(villager.current_intent.action_key).left(64)
		card.health = "Good" if villager.health.condition_bps >= 7500 else ("Reduced" if villager.health.condition_bps >= 3500 else "Poor")
		card.cues = []
		for key: String in ["hunger", "energy", "safety", "social"]:
			var value: int = villager.needs[key + "_bps"]
			card.cues.append({"label": key.capitalize() + " need", "cue": "Low" if value < 3500 else ("Raised" if value < 7500 else "Urgent")})
		card.cues.append({"label": "Health urgency", "cue": "Low" if villager.health.acute_urgency_bps < 3500 else ("Raised" if villager.health.acute_urgency_bps < 7500 else "Urgent")})
		return View.new(card)
	for item: Dictionary in world.spatial.objects:
		if item.entity_id == entity_id:
			card.kind = "world_object"
			card.object_type = str(item.object_type).left(64)
			card.label = card.object_type.capitalize() + " " + str(entity_id)
			return View.new(card)
	return View.new()
