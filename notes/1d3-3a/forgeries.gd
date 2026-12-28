extends SceneTree
## Exercise the existing eight forged-save cases through both representations.
const Save = preload("res://persistence/save_service.gd")
const Job = preload("res://app/gameplay/checkpoint_job.gd")
const Island = preload("res://app/gameplay/starting_island.gd")
func _initialize() -> void:
	if not OS.is_debug_build() or DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")):
		printerr("Use debug and an empty profile")
		quit(2)
		return
	var disk := Save.new("development")
	var s := Island.create(true,true,true,true,true)
	assert(s.awaken("focus") and s.advance_time(20))
	assert(s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(36))
	var original: Dictionary = s.snapshot()
	assert(Job.write("focus",original).ok)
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
		var snap: Dictionary = original.duplicate(true)
		cases[name].call(snap)
		var control: bool = name=="control_unchanged"
		assert((original==snap)==control or name=="float_tick")
		var codec := Save.Codec.new()
		var plain: PackedByteArray
		if name=="float_tick":
			# The encoder refuses floats. Mutate the wire representation so
			# this actually tests the decoder rather than an empty envelope.
			var wire: Dictionary = JSON.parse_string(codec.encode(disk.make_envelope(original)))
			wire.snapshot.world.tick = snap.world.tick
			plain = JSON.stringify(wire).to_utf8_buffer()
			codec.decode(plain.get_string_from_utf8())
			assert("Untagged JSON numbers" in codec.error)
		else:
			var envelope := disk.make_envelope(snap)
			assert(not envelope.is_empty() and Save.Integrity.verify(envelope))
			plain = codec.encode(envelope).to_utf8_buffer()
		for data in [plain,Save.Storage.pack(plain)]:
			assert(not data.is_empty() and disk._write_buffer(disk.slot_path("focus"),data))
			var result := Job.read("focus")
			assert(result.ok==control)
			if control: assert(not result.recovered and result.session.snapshot()==original)
		print("CASE ",name," plain+compressed accepted=",control)
	print("FORGERIES_OK")
	quit()
