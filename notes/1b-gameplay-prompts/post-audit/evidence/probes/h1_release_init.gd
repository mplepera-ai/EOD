extends SceneTree
## H1 · startup state with and without assert evaluation (run in both trees).
const Island = preload("res://app/gameplay/starting_island.gd")
const Fields = preload("res://preview/fields.gd")
func _initialize() -> void:
	for profile in ["plain", "rain", "focus"]:
		var c := Callable(Island, "create")
		var flags := [true, true, true, true, true] if profile == "focus" else []
		var s = c.callv(flags.slice(0, mini(flags.size(), c.get_argument_count())))
		var w: Dictionary = s.snapshot().world
		var awake := false
		if profile != "plain": awake = s.awaken(profile)
		var w2: Dictionary = s.snapshot().world
		print("H1 ", JSON.stringify({"profile": profile, "island": w.spatial.island != null, "sites": w.spatial.sites.size(),
			"presences": w.spatial.presences.size(), "objects": w.spatial.objects.size(), "villagers": w.villagers.size(),
			"awaken": awake, "spell": w2.has("spell"), "advance": s.advance_time(1)}))
	# The rain preview data path, exactly as the scene constructs it.
	var f = Fields.new()
	print("H1_FIELDS ", JSON.stringify({"has_spell": f.session.snapshot().world.has("spell")}))
	print("H1_DONE")
	quit(0)
