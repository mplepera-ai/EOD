extends RefCounted
## Explicit external feasibility input. Re-supply inputs after loading a session.
## No inventory model, spatial search or persisted second source of world authority.
const FLAGS: Array = ["food_available", "rest_available", "safety_destination_available", "care_available"]
var _contexts: Dictionary = {}
var _empty_context: Dictionary

func _init() -> void:
	_empty_context = empty()
	_empty_context.make_read_only()

static func empty() -> Dictionary:
	return {"food_available": false, "rest_available": false, "safety_destination_available": false,
		"social_partner_id": 0, "care_available": false}

static func valid(value: Variant, owner: int, humans: RefCounted) -> bool:
	if not value is Dictionary or value.size() != 5: return false
	for key: String in FLAGS:
		if not value.get(key) is bool: return false
	if not value.get("social_partner_id") is int: return false
	var partner: int = value.social_partner_id
	return partner == 0 or (partner != owner and not humans.read("villagers", partner).is_empty())

func supply(id: int, context: Dictionary) -> void:
	var stored: Dictionary = context.duplicate(true)
	stored.make_read_only()
	var entry: Dictionary = {"context": stored, "idle_only": not stored.food_available and not stored.rest_available \
		and not stored.safety_destination_available and not stored.care_available and stored.social_partner_id == 0}
	entry.make_read_only()
	_contexts[id] = entry

func context_for(id: int) -> Dictionary:
	return (_contexts[id].context if _contexts.has(id) else _empty_context).duplicate(true)

func _maintenance_context_for(id: int) -> Dictionary:
	# Transaction-private read-only access to already validated provider input.
	return _contexts[id].context if _contexts.has(id) else _empty_context

func _maintenance_idle_only(id: int) -> bool:
	return _contexts[id].idle_only if _contexts.has(id) else true
