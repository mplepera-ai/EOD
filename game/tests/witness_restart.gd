extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Session = preload("res://app/bootstrap/world_session.gd")
const Saves = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const STREAM := "checkpoint.probe"

func digest(value: Variant) -> String:
	return Codec.new().encode(value).sha256_text()

func report(s: RefCounted) -> void:
	var data: Dictionary = s.snapshot()
	var anchors := []
	for v: Dictionary in data.world.villagers:
		anchors.append([v.id,v.memory_ids,v.beliefs])
	print("tick=",data.world.tick," events=",data.ledger.events.size()," memories=",data.world.memories.size(),
		" ledger=",digest(data.ledger)," anchors=",digest(anchors)," rng=",digest(data.world.rng_streams),
		" authority=",digest(data))

func _initialize() -> void:
	var mode := OS.get_cmdline_user_args()[0]
	var s := Session.new()
	var disk := Saves.new()
	if mode in ["write","repeat"]:
		s = Island.create(true)
		assert(s.awaken("witnesses"))
		s.draw_random(STREAM)
		assert(s.advance_time(20))
		if mode == "write": assert(disk.save_snapshot("before",s.snapshot()).ok)
	else:
		assert(mode in ["before","after"])
		var loaded := disk.load_slot(mode,false)
		assert(loaded.ok and s.restore_candidate(loaded.snapshot))
	if mode != "after":
		assert(s.cast_power(s.preview_power("rain",0)).ok)
		if mode == "write": assert(disk.save_snapshot("after",s.snapshot()).ok)
	report(s)
	assert(s.cast_power(s.preview_power("growth",0)).ok)
	assert(s.cast_power(s.preview_power("heal",9)).ok)
	assert(s.advance_time(52))
	report(s)
	print("next=",s.draw_random(STREAM))
	print("WITNESS_RESTART_OK")
	quit()
