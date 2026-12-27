extends SceneTree
## Who knows what, and why, after rain on West Ridge at tick 20 (focus profile).
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
func card(s, id: int) -> Dictionary:
	var v: Dictionary = s.read_human("villagers", id)
	var mems := []
	for m in v.memory_ids:
		var r: Dictionary = s.read_human("memories", m)
		var src: Dictionary = s.event(r.source_event_id)
		mems.append({"id": m, "source": r.source_event_id, "source_type": src.event_type, "tick": src.tick,
			"facts": r.encoded_facts, "reading": s.event(r.interpretation_event_id).facts.get("selected_key")})
	var b := {}
	for x in v.beliefs: b = {"subject": x.subject_id, "recognition": x.recognition_bps, "devotion": x.devotion_bps,
		"reverence": x.reverence_bps, "trust": x.trust_bps, "fear": x.fear_bps, "dependence": x.dependence_bps}
	return {"id": id, "memories": mems, "belief": b}
func _initialize() -> void:
	var stop: int = int(OS.get_cmdline_user_args()[0]) if OS.get_cmdline_user_args().size() else 60
	var s = Island.create(true, true, true, true, true)
	assert(s.awaken("focus"))
	assert(s.advance_time(20))
	assert(s.cast_power(s.preview_power("rain", 0)).ok)
	for t in range(21, stop + 1): assert(s.advance_time(1))
	var god: int = s.snapshot().world.spell.divine.god
	print("K god=", god, " legend=", s.snapshot().world.spell.legend, " tick=", s.snapshot().world.tick)
	for id in [6, 7, 8, 9, 12, 13, 14, 30]: print("K ", JSON.stringify(card(s, id)))
	quit(0)
