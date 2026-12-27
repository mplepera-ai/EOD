extends SceneTree
## Run first on #9 with 'write', then on the correction with 'read' in the same isolated home.
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")

func digest(d: Dictionary) -> String:
	return Codec.new().encode(d).sha256_text()

func _initialize() -> void:
	var s := Island.create(true,true,true,true)
	assert(s.awaken("drought"))
	assert(s.cast_power(s.preview_power("move",{"entity_id":67,"x_cm":1600,"z_cm":700})).ok)
	assert(s.advance_time(4))
	assert(s.cast_power(s.preview_power("sign",{"x_cm":1200,"z_cm":-500})).ok)
	assert(s.advance_time(62))
	var disk := Save.new()
	var d: Dictionary = s.snapshot()
	print("LIVE tick=66 ",digest(d))
	if OS.get_cmdline_user_args()[0]=="write":
		assert(disk.save_snapshot("legal",d).ok)
		assert(s.advance_time(30))
		print("PREFIX tick=96 ",digest(s.snapshot()))
	else:
		var saved := disk.load_slot("legal",false)
		var restored := Island.Session.new()
		assert(saved.ok and restored.restore_candidate(saved.snapshot))
		var old: Dictionary = restored.snapshot()
		assert(old==saved.snapshot)
		print("OLD tick=66 ",digest(old))
		# Compare detached copies only. Never rewrite or re-sign either route.
		for e: Dictionary in d.ledger.events:
			if e.event_type=="island.move":
				assert(e.facts.command.placement_version==2)
				e.facts.command.erase("placement_version")
		assert(d==old)
		assert(restored.advance_time(30))
		var prior: Dictionary = restored.snapshot()
		print("PREFIX tick=96 ",digest(prior))
		assert(s.advance_time(30))
		var now: Dictionary = s.snapshot()
		print("LIVE tick=96 ",digest(now))
		for e: Dictionary in now.ledger.events:
			if e.event_type=="island.move": e.facts.command.erase("placement_version")
		assert(now==prior)
	print("LEGAL_MOVE_OK")
	quit()
