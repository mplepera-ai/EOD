extends RefCounted
## One detached worker per paused checkpoint. Never touch the active scene,
## session or shared codec off the main thread.
const Saves = preload("res://persistence/save_service.gd")
const Session = preload("res://app/bootstrap/world_session.gd")

# A fresh reader per load. The restore itself performs the semantic replay.
# An envelope or metadata failure discards the detached session.
class Reader extends Saves:
	var restored: RefCounted
	func _verify_snapshot(snapshot: Variant) -> bool:
		var candidate := Session.new()
		if not snapshot is Dictionary or not candidate.restore_candidate(snapshot): return false
		restored = candidate
		return true

static func write(slot: String, data: Dictionary) -> Dictionary:
	return Saves.new("development").save_snapshot(slot,data)

static func read(slot: String) -> Dictionary:
	var reader := Reader.new("development")
	var result := reader.load_slot(slot)
	if not result.ok or result.snapshot.world.get("spell",{}).get("profile")!=slot:
		return {"ok":false}
	var session := reader.restored
	return {"ok":true,"recovered":result.recovered,"session":session,"warning":result.warning}
