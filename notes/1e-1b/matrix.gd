extends SceneTree
## One process per route and direction. Save every mark to its own disposable
## generic slot, and also exercise the actual development slot at 1800.
const Island=preload("res://app/gameplay/starting_island.gd")
const Save=preload("res://persistence/save_service.gd")
const Job=preload("res://app/gameplay/checkpoint_job.gd")
const View=preload("res://presentation/read_models/inspection_view_builder.gd")
const Same=preload("res://persistence/snapshots/meaning_validation.gd")
const MARKS:=[0,2,5,7,20,24,28,33,56,108,300,600,1800]

func digest(data: Variant) -> String:
	var raw:=Save.Codec.new().encode(data)
	assert(not raw.is_empty())
	return raw.sha256_text()

func report(s: RefCounted,d: Dictionary) -> void:
	var display: Dictionary=s.display_state()
	var cards:=[]
	var why:=[]
	for v in d.world.villagers:
		var card: Dictionary=View.build(d,v.id).snapshot()
		assert(Same.same_data(card,View.build(display,v.id).snapshot()))
		cards.append(card)
		why.append(s.why_current_intent(v.id))
		for id in v.memory_ids: why.append(s.why_memory(v.id,id))
		for b in v.beliefs: why.append(s.why_belief(v.id,b.subject_id))
	var spell: Dictionary=d.world.spell
	print("HASH ",JSON.stringify({"tick":d.world.tick,"authority":digest(d),"ledger":digest(d.ledger),
		"edges":digest(d.ledger.edges),"rng":digest(d.world.rng_streams),"spell":digest(spell),
		"jobs":digest([spell.daily,spell.jobs,spell.response,spell.sacred]),"cards":digest(cards),"why":digest(why),
		"memories":digest(d.world.memories),"events":d.ledger.events.size(),"next":d.world.entity_next}))

func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	if not OS.is_debug_build() or args.size()!=2 or args[0] not in ["silence","rain"] or args[1] not in ["write","read","limit"]:
		quit(2)
		return
	var disk:=Save.new()
	if args[1]=="limit":
		var last:=Job.read("village")
		assert(last.ok and last.session.display_state().world.tick==1800)
		refusal(last.session)
		quit()
		return
	var write: bool=args[1]=="write"
	var s:=Island.Session.new()
	if write:
		assert(not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles")))
		s=Island.create(true,true,true,true,true,true)
		assert(s.awaken("village"))
	var previous:=0
	for t: int in MARKS:
		var slot:="village_"+str(t)
		if write:
			assert(s.advance_time(t-previous))
			if t==20 and args[0]=="rain": assert(s.cast_power(s.preview_power("rain",0)).ok)
			var saved:=Job.write("village",s.snapshot()) if t==1800 else disk.save_snapshot(slot,s.snapshot())
			assert(saved.ok and saved.compressed and saved.bytes<2000000 and saved.raw_bytes<=Save.Storage.MAX_DECODED)
			print("SAVE ",t," ",saved.raw_bytes," ",saved.bytes)
		elif t==1800:
			var loaded:=Job.read("village")
			assert(loaded.ok and not loaded.recovered)
			s=loaded.session
		else:
			var loaded:=disk.load_slot(slot,false)
			s=Island.Session.new()
			assert(loaded.ok and not loaded.recovered and s.restore_candidate(loaded.snapshot))
		var d: Dictionary=s.snapshot()
		assert(d.world.tick==t)
		report(s,d)
		if write:
			previous=t
		else:
			assert(s.advance_time(12))
			print("CONTINUE ",t," ",digest(s.snapshot()))
		if write:
			var clone:=Island.Session.new()
			assert(clone.restore_candidate(d) and clone.advance_time(12))
			print("CONTINUE ",t," ",digest(clone.snapshot()))
	print("MATRIX_OK ",args)
	quit()

func refusal(s: RefCounted) -> void:
	var store:=Job.Continuous.new("development")
	var path:=store.slot_path("village")
	var original:=FileAccess.get_file_as_bytes(path)
	for t in [1920,2040,2160,2280,2400,2640,3000]:
		assert(s.advance_time(t-s.display_state().world.tick))
		var d: Dictionary=s.snapshot()
		var raw:=Save.Codec.new().encode(store.make_envelope(d)).to_utf8_buffer().size()
		print("SIZE ",t," ",raw)
		if raw<=Save.Storage.MAX_DECODED: continue
		var failed:=Job.write("village",d)
		assert(not failed.ok and "decoded safety limit" in failed.error and s.snapshot()==d)
		assert(original==FileAccess.get_file_as_bytes(path) and s.advance_time(12))
		var recovery:=Job.read("village")
		assert(recovery.ok and recovery.session.display_state().world.tick==1800)
		print("LIMIT_OK ",t," ",failed.error," continued=",s.display_state().world.tick)
		quit()
		return
	assert(false,"No measured refusal")
