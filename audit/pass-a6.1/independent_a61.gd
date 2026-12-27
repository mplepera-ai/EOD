extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Session = preload("res://app/bootstrap/world_session.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
var failures: int = 0
func verify(ok: bool, label: String) -> void:
	if not ok:
		failures += 1
		print("FAIL ", label)
func digest(v: Variant) -> String:
	return Codec.new().encode(v).sha256_text()
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var original = Starting.create()
	verify(original.advance_time(192), "advance")
	var service = Save.new("test")
	var saved: Dictionary = service.save_snapshot("audit", original.snapshot())
	verify(saved.ok, "save")
	var loaded: Dictionary = service.load_slot("audit", false)
	verify(loaded.ok, "load")
	if not loaded.ok:
		quit(1)
		return
	var restored = Session.new()
	verify(restored.restore_candidate(loaded.snapshot), "restore")
	for t in range(3):
		var a: Dictionary = original.snapshot()
		var b: Dictionary = restored.snapshot()
		verify(digest(a) == digest(b), "snapshot " + str(t))
		verify(var_to_bytes(a.world.rng_streams) == var_to_bytes(b.world.rng_streams), "rng " + str(t))
		verify(digest(a.ledger.events) == digest(b.ledger.events), "events " + str(t))
		verify(original.draw_random("audit") == restored.draw_random("audit"), "draw " + str(t))
		if t < 2:
			verify(original.advance_time(48) and restored.advance_time(48), "continue " + str(t))
	print("INDEPENDENT_SAVE_CONTINUATION failures=", failures)
	quit(1 if failures else 0)
