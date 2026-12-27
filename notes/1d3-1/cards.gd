extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const View = preload("res://presentation/read_models/inspection_view_builder.gd")
const Save = preload("res://persistence/save_service.gd")

func cards(d: Dictionary) -> Dictionary:
	var out := {}
	for id in [6,7,12,13,105]:
		out[id]=View.build(d,id).snapshot()
	assert("Heard" in out[6].judgment and "keeper" in out[6].judgment and "Saw" not in out[6].judgment)
	assert("unsure" in out[7].judgment and "No belief" in out[7].judgment)
	assert("Saw rain" in out[12].judgment and "keeper" in out[12].judgment.get_slice("\n",0))
	assert("13" in out[12].judgment and "unsure" in out[12].judgment.get_slice("\n",1))
	assert("Saw rain" in out[13].judgment and "keeper" in out[13].judgment)
	assert("12 · saw · devotion" in out[105].history)
	return out

func _initialize() -> void:
	var s := Island.create(true,true,true,true,true)
	assert(s.awaken("focus") and s.advance_time(20))
	assert(s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(40))
	var d: Dictionary = s.snapshot()
	var live := cards(d)
	assert(s.snapshot()==d)
	var disk := Save.new()
	assert(disk.save_snapshot("cards60",d).ok)
	var r := Island.Session.new()
	var saved := disk.load_slot("cards60",false)
	assert(saved.ok and r.restore_candidate(saved.snapshot) and cards(r.snapshot())==live)
	assert(r.advance_time(4) and s.advance_time(4) and r.snapshot()==s.snapshot())
	for id in live: print(id," ",live[id].get("judgment",live[id].get("history","")))
	for event in [176,201,202,203,204]:
		var missing := d.duplicate(true)
		missing.ledger.events[event-1].event_type="human.other"
		assert("incomplete" in View.build(missing,12).snapshot().judgment)
	var copy := d.duplicate(true)
	copy.world.memories=copy.world.memories.filter(func(m):return m.id!=83)
	assert("incomplete" in View.build(copy,12).snapshot().judgment)
	copy=d.duplicate(true)
	copy.ledger.events[383].event_type="human.other"
	assert("unsure" not in View.build(copy,12).snapshot().judgment)
	# In the real older clearing route 12 sees a stone move at tick 50,
	# after both accounts of the rain. Neither account belongs to that move.
	var bytes := FileAccess.get_file_as_bytes("res://tests/fixtures/1d3-clearing.json.gz")
	var raw := bytes.decompress_dynamic(1000000,FileAccess.COMPRESSION_GZIP)
	var old := disk.validate(preload("res://persistence/codecs/canonical_json.gd").new().decode(raw.get_string_from_utf8()))
	assert(old.ok and old.snapshot.world.tick==50)
	var unrelated: Array = old.snapshot.world.memories.filter(func(m):return m.owner_id==12 and m.created_tick==50)
	assert(unrelated.size()==1 and unrelated[0].encoded_facts.sight=="displacement")
	assert(View.build(old.snapshot,12).snapshot().judgment==live[12].judgment)
	print("UNRELATED_OK memory=",unrelated[0].id," tick=50")
	print("CARDS_OK 4 villagers, cairn, reload, continuation, missing links and unrelated memory")
	quit()
