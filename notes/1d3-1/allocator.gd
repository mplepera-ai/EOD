extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")

func _initialize() -> void:
	var disk := Save.new()
	var profiles := ["plain","rain","powers","witnesses","stories","settlement","drought","focus"]
	for i in profiles.size():
		var profile: String = profiles[i]
		var s := Island.create(i>=2,i>=4,i>=5,i>=6,i>=7)
		if i: assert(s.awaken(profile))
		s.draw_random("audit.continuation")
		assert(s.advance_time(4))
		var before: Dictionary = s.snapshot()
		var control := Island.Session.new()
		assert(control.restore_candidate(before))
		var id: int = s.allocate_entity()
		if i:
			assert(id==0 and s.snapshot()==before)
		else:
			assert(id==before.world.entity_next and id==control.allocate_entity())
		var d: Dictionary = s.snapshot()
		assert(d.world.entity_next==before.world.entity_next+int(i==0))
		assert(d.ledger==before.ledger and d.world.rng_streams==before.world.rng_streams)
		assert(disk.save_snapshot(profile,d).ok)
		var read := disk.load_slot(profile,false)
		var restored := Island.Session.new()
		assert(read.ok and restored.restore_candidate(read.snapshot) and restored.snapshot()==d)
		for session in [s,restored,control]:
			assert(session.advance_time(16))
			if i: assert(session.cast_power(session.preview_power("rain",0)).ok)
			assert(session.advance_time(36 if profile=="focus" else 4))
		assert(control.snapshot()==s.snapshot() and restored.snapshot()==s.snapshot())
		if profile=="focus": assert(s.snapshot().world.spell.sacred.object==105)
		print("ALLOC ",profile," id=",id," next=",d.world.entity_next," continued=",Codec.new().encode(s.snapshot()).sha256_text())
	print("ALLOCATOR_OK profiles=8")
	quit()
