extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
var disk := Save.new()
var initial: Dictionary

func target(id: int,x: int,z: int) -> Dictionary:
	return {"entity_id":id,"x_cm":x,"z_cm":z}

func session(d: Dictionary) -> RefCounted:
	var s := Island.Session.new()
	assert(s.restore_candidate(d))
	return s

func refuse(s: RefCounted, request: Dictionary) -> void:
	var before: Dictionary = s.snapshot()
	var index: Dictionary = s._ledger._index
	assert(not s.cast_power(request).ok)
	assert(s.snapshot()==before and is_same(index,s._ledger._index))

func service(kind: String, stone: int, step: Dictionary, direction: Vector2i) -> void:
	var s := session(initial)
	if step:
		assert(s.cast_power(s.preview_power("move",step)).ok and s.advance_time(2))
	var before: Dictionary = s.snapshot()
	var geometry: Dictionary = before.world.spatial
	var site: Dictionary = geometry.sites.filter(func(row):return row.site_type==kind)[-1 if kind in ["eat","rest"] else 0]
	var center := Vector2i(site.center_x_cm,site.center_z_cm)
	var radius: int = site.radius_cm
	if kind=="eat":
		assert(Spell.Targets.Queries.containing_sites(geometry,center.x,center.y)==[40,58])
	for r in [0,radius-1,radius,radius+1]:
		var p: Vector2i = center+direction*r
		var t := target(stone,p.x,p.y)
		var quote: Dictionary = s.preview_power("move",t)
		assert(s.snapshot()==before)
		if r<=radius:
			assert(quote.get("error")==Spell.Targets.PROTECTED[kind],str([kind,r,quote]))
			var old := Spell.quote(before.world.spell,before.world.tick,"move",t,before.world,true)
			if old.has("error"): old={"power":"move","target":t}
			refuse(s,old)
			old.placement_version=2
			refuse(s,old)
		else:
			assert(quote.get("placement_version")==2,str([kind,p,quote]))
			var control := session(before)
			var fresh: Dictionary = control.preview_power("move",t)
			assert(fresh==quote)
			var untagged := quote.duplicate(true)
			untagged.erase("placement_version")
			refuse(s,untagged)
			assert(s.cast_power(quote).ok and control.cast_power(fresh).ok)
			refuse(s,quote)
			assert(s.advance_time(2) and control.advance_time(2))
			assert(s.snapshot()==control.snapshot())
			print("SITE ",kind," center=",center," inclusive=",radius," allowed=",p)
			var stale: Dictionary = s.preview_power("move",step if step else target(stone,-900,0))
			assert(not stale.has("error") and s.advance_time(1))
			refuse(s,stale)
			assert(s.cast_power(s.preview_power("move",stale.target)).ok)

func legacy() -> void:
	var blob := FileAccess.get_file_as_bytes("res://tests/fixtures/1d3-oldtable.json.gz")
	var raw := blob.decompress_dynamic(1000000,FileAccess.COMPRESSION_GZIP)
	assert(DirAccess.make_dir_recursive_absolute(disk.slot_path("table").get_base_dir())==OK)
	var f := FileAccess.open(disk.slot_path("table"),FileAccess.WRITE)
	f.store_buffer(raw)
	f.close()
	var loaded := disk.load_slot("table",false)
	assert(loaded.ok and Codec.new().encode(loaded.envelope).to_utf8_buffer()==raw)
	var d: Dictionary = loaded.snapshot
	var moves: Array = d.ledger.events.filter(func(e):return e.event_type=="island.move")
	assert(moves.size()==2 and moves[1].facts.command.target==target(68,820,2250))
	for mutation in ["downgrade","version","boolean","relabel"]:
		var copy := d.duplicate(true)
		var first: Dictionary = copy.ledger.events[moves[0].event_id-1].facts.command
		var second: Dictionary = copy.ledger.events[moves[1].event_id-1].facts.command
		match mutation:
			"downgrade": first.placement_version=2
			"version": second.placement_version=3
			"boolean": second.placement_version=true
			"relabel": second.placement_version=2
		assert(not disk.validate(disk.make_envelope(copy)).ok)
	var s := session(d)
	assert(s.snapshot()==d and s.advance_time(2))
	var remove: Dictionary = s.preview_power("move",target(68,1100,1300))
	assert(remove.placement_version==2 and s.cast_power(remove).ok)
	assert(s.snapshot().ledger.events.slice(0,d.ledger.events.size())==d.ledger.events)
	assert(disk.save_snapshot("mixed",s.snapshot()).ok)
	var r := session(disk.load_slot("mixed",false).snapshot)
	for branch in [s,r]:
		assert(branch.advance_time(2))
		assert(branch.preview_power("move",target(68,820,2250)).error=="Keep the table clear")
		assert(branch.advance_time(12))
	assert(s.snapshot()==r.snapshot())
	print("OLD_OK table at 2, moved away at 4, mixed history reload to 18 ",Codec.new().encode(r.snapshot()).sha256_text())

func _initialize() -> void:
	var s := Island.create(true,true,true,true,true)
	assert(s.awaken("focus"))
	initial=s.snapshot()
	service("eat",68,target(68,1100,1300),Vector2i.UP)
	service("rest",68,target(68,1100,1300),Vector2i.RIGHT)
	service("field",66,target(66,-2250,90),Vector2i.DOWN)
	service("water",66,{},Vector2i.UP)
	service("clearing",66,target(66,-2250,90),Vector2i.DOWN)
	legacy()
	print("PLACEMENT_OK services=5 probes=20 forged=4")
	quit()
