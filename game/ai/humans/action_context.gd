extends RefCounted
## Explicit external feasibility input. Re-supply inputs after loading a session.
## No inventory model, spatial search or persisted second source of world authority.
const FLAGS: Array = ["food_available", "rest_available", "safety_destination_available", "care_available"]
var _contexts: Dictionary = {}

static func empty() -> Dictionary:
	return {"food_available": false, "rest_available": false, "safety_destination_available": false,
		"social_partner_id": 0, "care_available": false}

const SACRED := ["attend_focus","construct_sacred_focus","pray"]

static func valid_work(value: Variant, focus := false, village := false) -> bool:
	if not value is Dictionary or value.size()!=3: return false
	return (value.get("action") in ["fetch_water","tend_crops"] or (village and value.get("action")=="set_table") or (focus and value.get("action") in SACRED)) \
		and value.get("site") is int and value.site>0 and value.get("evidence") is int and value.evidence>0

static func valid(value: Variant, owner: int, humans: RefCounted, drought := false, focus := false, village := false) -> bool:
	if not value is Dictionary: return false
	if value.has("field"):
		if not drought or value.size()!=6 or not valid_work(value.field,focus,village): return false
	elif value.size()!=5: return false
	for key: String in FLAGS:
		if not value.get(key) is bool: return false
	if not value.get("social_partner_id") is int: return false
	var partner: int = value.social_partner_id
	return partner == 0 or (partner != owner and not humans.read("villagers", partner).is_empty())

func supply(id: int, context: Dictionary) -> void:
	_contexts[id] = context.duplicate(true)

func context_for(id: int) -> Dictionary:
	return _contexts.get(id, empty()).duplicate(true)
