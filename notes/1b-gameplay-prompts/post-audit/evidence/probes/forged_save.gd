extends SceneTree
## Re-signed but semantically forged saves must not load. args: <source slot>
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
func write_forged(disk, slot: String, snap: Dictionary) -> void:
	var text: String = Codec.new().encode(disk.make_envelope(snap))
	var f := FileAccess.open(disk.slot_path(slot), FileAccess.WRITE)
	f.store_string(text)
	f.close()
func _initialize() -> void:
	var src: String = OS.get_cmdline_user_args()[0]
	var disk = Save.new("test")
	var base: Dictionary = disk.load_slot(src)
	assert(base.ok)
	var cases := {
		"reserve_plus_one": func(s): s.world.spell.divine.reserve += 1,
		"cell_water_plus_one": func(s): s.world.spell.cells[0].water += 1,
		"water_unit_free_plus_one": func(s): s.world.spell.response.free += 1,
		"drop_last_event": func(s): s.ledger.events.pop_back(),
		"villager_moved_1cm": func(s): s.world.spatial.presences[6].x_cm += 1,
		"belief_devotion_plus_one": func(s):
			for v in s.world.villagers:
				if not v.beliefs.is_empty():
					v.beliefs[0].devotion_bps += 1
					return,
		"rng_state_changed": func(s):
			var k = s.world.rng_streams.keys()[0]
			s.world.rng_streams[k].state += 1,
		"float_tick": func(s): s.world.tick = float(s.world.tick),
		"control_unchanged": func(s): pass,
	}
	for name in cases:
		var snap: Dictionary = base.snapshot.duplicate(true)
		cases[name].call(snap)
		write_forged(disk, "forged_" + name, snap)
		var r: Dictionary = disk.load_slot("forged_" + name, false)
		print("FG ", JSON.stringify({"case": name, "loaded": r.get("ok", false), "error": r.get("error", "")}))
	quit(0)
