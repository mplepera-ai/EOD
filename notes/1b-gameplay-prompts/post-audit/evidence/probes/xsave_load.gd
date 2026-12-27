extends SceneTree
## Load a save written by another build and continue 12 ticks. args: <slot>
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
func _initialize() -> void:
	var slot: String = OS.get_cmdline_user_args()[0]
	var loaded: Dictionary = Save.new("test").load_slot(slot)
	var s = Island.Session.new()
	var restored: bool = loaded.get("ok", false) and s.restore_candidate(loaded.snapshot)
	var cont: bool = restored and s.advance_time(12)
	print("XL ", JSON.stringify({"slot": slot, "loaded": loaded.get("ok", false), "error": loaded.get("error", ""),
		"migrated": loaded.get("migrated", null), "restored": restored, "continued": cont,
		"digest_after_12": Codec.new().encode(s.snapshot()).sha256_text() if cont else ""}))
	quit(0)
