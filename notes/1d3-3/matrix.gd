extends SceneTree
## Write and read are different processes sharing one isolated profile per route.
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Cards = preload("res://presentation/read_models/inspection_view_builder.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const MARKS := [56,108,300,600,1080,1800]

class Timed extends Save:
	var verify := 0
	var write := 0
	func _verified_copy(path: String, bytes: PackedByteArray, envelope: Dictionary, original: Dictionary) -> bool:
		var t := Time.get_ticks_usec()
		var r := super._verified_copy(path,bytes,envelope,original)
		verify=Time.get_ticks_usec()-t
		return r
	func _write_buffer(path: String, bytes: PackedByteArray) -> bool:
		var t := Time.get_ticks_usec()
		var r := super._write_buffer(path,bytes)
		write=Time.get_ticks_usec()-t
		return r

func digest(value: Variant) -> String:
	var text := Codec.new().encode(value)
	assert(not text.is_empty())
	return text.sha256_text()

func report(s: RefCounted, data: Dictionary, mark: int) -> void:
	var why := []
	for v in data.world.villagers:
		why.append(s.why_current_intent(v.id))
		for id in v.memory_ids: why.append(s.why_memory(v.id,id))
		for b in v.beliefs: why.append(s.why_belief(v.id,b.subject_id))
	var cards := []
	var display: Dictionary = s.display_state() if s.has_method("display_state") else data
	for p in data.world.spatial.presences:
		var card: Dictionary = Cards.build(data,p.entity_id).snapshot()
		assert(card==Cards.build(display,p.entity_id).snapshot())
		cards.append(card)
	var rows := {"mark":mark,"state":digest(data),"ledger":digest(data.ledger),"edges":digest(data.ledger.edges),
		"rng":digest(data.world.rng_streams),"cards":digest(cards),"why":digest(why),
		"memories":digest(data.world.memories),"next":data.ledger.event_next}
	print("HASH ",JSON.stringify(rows))

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var route := args[0]+"_"+args[1]
	var mode := args[2]
	var disk := Timed.new()
	var s := Island.Session.new()
	var marks := MARKS.duplicate()
	var now := 20
	if mode=="write":
		s=Island.create(true,true,true,true,args[0]=="focus")
		assert(s.awaken(args[0]) and s.advance_time(20))
		if args[1]=="rain20": assert(s.cast_power(s.preview_power("rain",0)).ok)
	if mode=="parent": marks.append(1812)
	if mode=="horizon":
		var base := disk.load_slot(route+"_1800",false)
		assert(base.ok and s.restore_candidate(base.snapshot))
		now=1800
		marks=[2400,3600,4200,4400]
	for t in marks:
		var slot := route+"_"+str(t)
		if mode in ["write","horizon"]:
			assert(s.advance_time(t-now))
			var data: Dictionary = s.snapshot()
			assert(data.world.tick==t)
			if mode=="write": report(s,data,t)
			var start := Time.get_ticks_usec()
			var result := disk.save_snapshot(slot,data)
			var end := Time.get_ticks_usec()
			if mode=="horizon" and not result.ok:
				assert("decoded safety limit" in result.error)
				print("LIMIT ",t," raw=",Codec.new().encode(disk.make_envelope(data)).to_utf8_buffer().size()," ",result.error)
				assert(s.advance_time(12) and s.snapshot().world.tick==t+12)
				break
			assert(result.ok and result.compressed and result.bytes==FileAccess.get_file_as_bytes(result.path).size())
			if t<=1800: assert(result.bytes<2000000 and not result.warning)
			print("SAVE ",JSON.stringify({"mark":t,"bytes":result.bytes,"raw":result.raw_bytes,
				"total_us":end-start,"write_us":disk.write,"verify_us":disk.verify}))
		else:
			var start := Time.get_ticks_usec()
			var result := disk.load_slot(slot,false)
			var loaded := Time.get_ticks_usec()
			assert(result.ok and not result.recovered and result.snapshot.world.tick==t)
			assert(s.restore_candidate(result.snapshot))
			var restored := Time.get_ticks_usec()
			var snap: Dictionary = s.snapshot()
			assert(Same.same_data(snap,result.snapshot))
			print("LOAD ",JSON.stringify({"mark":t,"load_us":loaded-start,"restore_us":restored-loaded}))
			report(s,snap,t)
			if mode=="parent": continue
		assert(s.advance_time(12))
		now=t+12
		print("CONTINUE ",t," ",digest(s.snapshot()))
		if t==1800: report(s,s.snapshot(),1812)
	print("MATRIX_OK ",route," ",mode)
	quit()
