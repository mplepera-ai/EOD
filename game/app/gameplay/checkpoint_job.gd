extends RefCounted
## One detached worker per paused checkpoint. Never touch the active scene,
## session or shared codec off the main thread.
const Saves = preload("res://persistence/save_service.gd")
const Session = preload("res://app/bootstrap/world_session.gd")

static func write(slot: String, data: Dictionary) -> Dictionary:
	return Saves.new("development").save_snapshot(slot,data)

static func read(slot: String) -> Dictionary:
	var result := Saves.new("development").load_slot(slot)
	if not result.ok or result.snapshot.world.get("spell",{}).get("profile")!=slot:
		return {"ok":false}
	var session := Session.new()
	if not session.restore_candidate(result.snapshot): return {"ok":false}
	return {"ok":true,"recovered":result.recovered,"session":session,"warning":result.warning}
