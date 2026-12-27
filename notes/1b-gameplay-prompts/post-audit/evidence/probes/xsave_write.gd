extends SceneTree
## Write a save with this build. args: <profile> <tick> <slot> [rain_tick]
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
func _initialize() -> void:
	var a: Array = OS.get_cmdline_user_args()
	var profile: String = a[0]
	var tick: int = int(a[1])
	var rain_tick: int = int(a[3]) if a.size() > 3 else -1
	var flags: Array = {"rain": [], "powers": [true], "witnesses": [true], "stories": [true, true], "settlement": [true, true, true],
		"drought": [true, true, true, true], "focus": [true, true, true, true, true]}[profile]
	var c := Callable(Island, "create")
	var s = c.callv(flags.slice(0, mini(flags.size(), c.get_argument_count())))
	var aw := Callable(s, "awaken")
	assert(aw.callv([profile] if aw.get_argument_count() > 0 else []))
	if rain_tick >= 0:
		assert(s.advance_time(rain_tick))
		assert(s.cast_power(s.preview_power("rain", 0)).ok)
	assert(s.advance_time(tick - s.snapshot().world.tick))
	var r: Dictionary = Save.new("test").save_snapshot(a[2], s.snapshot())
	var cont: bool = s.advance_time(12)
	print("XW ", JSON.stringify({"slot": a[2], "ok": r.get("ok", false), "bytes": r.get("bytes", 0), "tick": tick,
		"continued": cont, "digest_after_12": Codec.new().encode(s.snapshot()).sha256_text()}))
	quit(0)
