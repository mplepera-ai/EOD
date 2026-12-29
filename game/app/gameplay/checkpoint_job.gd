extends RefCounted
## One detached worker per paused checkpoint. Never touch the active scene,
## session or shared codec off the main thread.
const Saves = preload("res://persistence/save_service.gd")
const Session = preload("res://app/bootstrap/world_session.gd")

# Only continuous development checkpoints bind a slot to a scenario.
class Continuous extends Saves:
	func _accepts_slot(slot: String, snapshot: Dictionary) -> bool:
		if slot not in ["focus", "drought", "village"]: return false
		var world: Variant = snapshot.get("world")
		if not world is Dictionary: return false
		var spell: Variant = world.get("spell")
		return spell is Dictionary and spell.get("profile") is String and spell.profile == slot

# A fresh reader per load. The restore itself performs the semantic replay.
# An envelope or metadata failure discards the detached session.
class Reader extends Continuous:
	var restored: RefCounted
	func _verify_snapshot(snapshot: Variant) -> bool:
		var candidate := Session.new()
		if not snapshot is Dictionary or not candidate.restore_candidate(snapshot): return false
		restored = candidate
		return true

static func write(slot: String, data: Dictionary) -> Dictionary:
	return Continuous.new("development").save_snapshot(slot,data)

static func read(slot: String) -> Dictionary:
	var reader := Reader.new("development")
	var result := reader.load_slot(slot)
	if not result.ok or result.snapshot.world.get("spell",{}).get("profile")!=slot:
		return {"ok":false}
	var session := reader.restored
	return {"ok":true,"recovered":result.recovered,"session":session,"warning":result.warning}
