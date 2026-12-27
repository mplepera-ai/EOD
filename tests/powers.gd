extends "res://tests/dry_spell.gd"
const Powers = preload("res://preview/divine_powers.tscn")
const Targets = Spell.Targets
const Integrity = preload("res://persistence/integrity.gd")
var stone: int
var patient: int
var scene: Node

func snapshot_check(s: RefCounted, slot: String) -> void:
	var data: Dictionary = s.snapshot()
	check(disk.save_snapshot("powers_"+slot,data).ok,"disk write "+slot)
	var loaded := disk.load_slot("powers_"+slot,false)
	var a := Session.new()
	var b := Session.new()
	check(loaded.ok and a.restore_candidate(loaded.snapshot) and b.restore_candidate(data),"restore "+slot)
	check(a.snapshot()==data and a._ledger._record(data.ledger.event_next-1).facts.is_read_only(),"frozen "+slot)
	for r in [a,b]: check(r.advance_time(72-data.world.tick),"continue "+slot)
	check(Codec.new().encode(a.snapshot())==Codec.new().encode(b.snapshot()) and
		var_to_bytes(a._ledger.latest_causes())==var_to_bytes(b._ledger.latest_causes()),"canonical events IDs RNG "+slot)
	check(a.draw_random("test.weather")==b.draw_random("test.weather") and a.snapshot()==b.snapshot(),"draw "+slot)

func cast(s: RefCounted, key: String, target: Variant) -> Dictionary:
	var cmd: Dictionary = s.preview_power(key,target)
	check(not cmd.has("error"),"valid "+key+" "+str(cmd))
	var old: Dictionary = s.snapshot()
	for field in ["source","serial","cost","tick","target"]:
		for value in ["1",true,1.0,null]:
			var malformed := cmd.duplicate(true)
			malformed[field] = value
			reject(s,malformed)
	var stale := fresh()
	check(stale.restore_candidate(old) and stale.advance_time(1),"advance stale")
	reject(stale,cmd)
	s.abort = true
	reject(s,cmd)
	s.abort = false
	var receipt: Dictionary = s.cast_power(cmd)
	check(receipt.ok,"publish "+key)
	var e: Dictionary = receipt.event
	var d: Dictionary = s.snapshot().world.spell.divine
	check(d.reserve == old.world.spell.divine.reserve-Spell.COST[key] and d.ready[key]==e.tick+Spell.DELAY[key],"cost and cooldown "+key)
	check(e.event_id==old.ledger.event_next and e.facts.command==cmd and e.actors==[d.god],"provenance "+key)
	check(s.preview_power(key,target).has("error"),"unavailable "+key)
	check(s._ledger._record(e.event_id).facts.command.is_read_only(),"frozen command")
	reject(s,cmd)
	snapshot_check(s,key)
	return e

func migration() -> void:
	var bytes := FileAccess.get_file_as_bytes("res://tests/fixtures/1b1-recovering.json.gz")
	var source: Dictionary = Codec.new().decode(bytes.decompress_dynamic(1000000,FileAccess.COMPRESSION_GZIP).get_string_from_utf8())
	var old := source.duplicate(true)
	var converted := disk.validate(source)
	check(source == old and converted.ok and converted.snapshot.world.spell.version == 2,"detached migration")
	var expected: Dictionary = old.snapshot.duplicate(true)
	expected.world.spell.version = 2
	expected.world.spell.profile = "rain"
	check(converted.snapshot == expected and Integrity.verify(converted.envelope),"only profile and version")
	var s := Session.new()
	check(s.restore_candidate(converted.snapshot) and s.advance_time(50),"migrated continuation")
	check(s.preview_power("heal",patient).has("error"),"rain only")
	source.snapshot.world.spell.divine.reserve = 9
	check(not disk.validate(source).ok and not disk.validate(Integrity.sign_envelope(source)).ok,"checksum and semantic rejection")

func dest(x: Variant, z: Variant) -> Dictionary:
	return {"entity_id":stone,"x_cm":x,"z_cm":z}

func invalid(s: RefCounted, key: String, target: Variant) -> void:
	var request: Dictionary = s.preview_power(key,target)
	check(request.has("error"),"ineligible "+key+str(target))
	reject(s,request)

func commands() -> void:
	var s := fresh()
	snapshot_check(s,"before")
	for key in Spell.COST:
		for value in [null,false,"1",0.0,-1,99999]: invalid(s,key,value)
	invalid(s,"growth",0)
	invalid(s,"heal",6)
	invalid(s,"sign",{"x_cm":7800,"z_cm":7800})
	invalid(s,"sign",{"x_cm":false,"z_cm":10})
	for t in [dest(900,0),dest(900,0.0),dest(0,0),dest(9000,0),dest(2350,0),dest(1500,-650),dest(0,-1200),dest(2000,1550)]:
		invalid(s,"move",t)
	var fixed: Dictionary = initial.world.duplicate(true)
	fixed.spatial.objects[-1].movable = false
	check(Targets.blocked(fixed,fixed.spell.cells,dest(1600,700))!="","immovable")
	fixed.villagers[3].alive = false
	check(Targets.details(fixed,[],"heal",patient).has("error"),"dead")
	check(not s.preview_power("move",dest(2300,0)).has("error"),"inclusive radius")
	check(s.advance_time(20),"stress")
	invalid(s,"growth",0)
	snapshot_check(s,"before_rain")
	var rain := cast(s,"rain",0)
	var original: Dictionary = s.snapshot()
	var growth := cast(s,"growth",0)
	var updated: Dictionary = s.snapshot()
	check(growth.facts.cells.size()==9 and growth.parent_event_ids.size()==9 and growth.event_id>rain.event_id,"growth lineage")
	for i in 27:
		var a: Dictionary = original.world.spell.cells[i]
		var b: Dictionary = updated.world.spell.cells[i]
		check(a.water==b.water and (a.recovery==5 and b.recovery==2 if i<9 else a==b),"growth only")
	var v: Dictionary = s.read_human("villagers",patient)
	var heal := cast(s,"heal",patient)
	var after: Dictionary = s.read_human("villagers",patient)
	check(heal.targets==[patient] and heal.tick==rain.tick and heal.event_id>growth.event_id and after.health.condition_bps==9400 and after.needs.health_bps==0,"heal order")
	v.needs.health_bps=0
	check(v.needs==after.needs and v.current_intent==after.current_intent,"no forced intent")
	check(s.advance_time(2) and s.snapshot().world.spell.cells[0].state=="healthy","growth in two")
	var alone := Session.new()
	check(alone.restore_candidate(original) and alone.advance_time(2) and alone.snapshot().world.spell.cells[0].state=="recovering","alone in five")
	check(s.advance_time(4) and s.why_current_intent(patient).decision.event_id==after.current_intent.decision_event_id,"ordinary decision")
	for key in Spell.COST: invalid(s,key,0)
	check(s.advance_time(46),"remaining harvest")
	var live := 0
	for c in s.snapshot().world.spell.cells:
		if c.state!="damaged": live += 1
	check(live==9,"competing reserve")
	s = fresh()
	check(s.advance_time(48),"damage")
	check(s.cast_power(s.preview_power("rain",0)).ok,"wet lost plants")
	invalid(s,"growth",0)
	s = fresh()
	var move := cast(s,"move",dest(1600,700))
	check(move.targets==[stone] and s.spatial_within_radius(1600,700,0)==[stone] and not s.spatial_within_radius(900,0,0).has(stone),"moved query")
	var site: int = s.read_spatial("presences",stone).site_id
	check(site>0 and s.spatial_at_site(site).has(stone),"site")
	var prior: Dictionary = s.snapshot().world
	var light := cast(s,"sign",{"x_cm":1600,"z_cm":700})
	var now: Dictionary = s.snapshot().world
	check(prior.villagers==now.villagers and prior.spell.cells==now.spell.cells and prior.spatial==now.spatial and light.facts.expires==4,"light only")
	check(s.advance_time(4),"expire")
	snapshot_check(s,"expired")
	check(s.cast_power(s.preview_power("sign",light.location)).ok,"cooldown boundary")
	var bad: Dictionary = s.snapshot()
	bad.world.spatial.objects[-1].x_cm += 1
	bad.world.spatial.presences[-1].x_cm += 1
	check(not s.restore_candidate(bad),"forged physical state")

func aim(key: String, pos: Vector3) -> void:
	scene.buttons[key].pressed.emit()
	tap(scene,scene.camera.unproject_position(pos))

func accept(key: String) -> void:
	var start: int = scene.fx.count
	check(scene.pending.get("power")==key and not scene.cast.disabled,"aim "+key)
	scene.cast.pressed.emit()
	scene.cast.pressed.emit()
	check(scene.fx.count == start+1 and scene.pending.is_empty(),"one effect "+key)

func scene_checks() -> void:
	root.size = Vector2i(1280,720)
	scene = Powers.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_speed("Pause")
	var first := Vector3(-20,0.2,-10)
	aim("rain",first)
	scene.cancel.pressed.emit()
	check(scene.pending.is_empty() and scene.fields.reserve==5,"cancel")
	aim("move",Vector3(9,1,0))
	tap(scene,scene.camera.unproject_position(Vector3(16,0.2,7)))
	accept("move")
	scene.checkpoint(false)
	scene.checkpoint(true)
	var pos: Vector3 = scene.world.pool().visual_position(stone)
	tap(scene,scene.camera.unproject_position(pos+Vector3.UP*1.5))
	check(scene.panel.card().entity_id==stone and pos.distance_to(Vector3(16,0,7))<0.03,"restored selection")
	aim("heal",Vector3(-20,1.5,-28.5))
	accept("heal")
	tap(scene,scene.camera.unproject_position(Vector3(-20,1.5,-28.5)))
	check(scene.panel.card().health=="Good","inspection")
	aim("sign",Vector3(12,0.2,-5))
	accept("sign")
	check(scene.fx.active_sign==0 and "Sign" in scene.recent.text,"sign shown")
	scene.set_speed("Fast")
	scene._process(1)
	scene.checkpoint(false)
	scene.checkpoint(true)
	check(scene.fx.active_sign==-1 and scene.fx.lights.get_child_count()==0,"no sign replay")
	scene.queue_free()
	await process_frame
	scene = Powers.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.set_speed("Fast")
	for i in 5: scene._process(1)
	aim("rain",first)
	accept("rain")
	aim("growth",first)
	accept("growth")
	var goal: Dictionary = scene.session.snapshot()
	scene.queue_free()
	await process_frame
	scene = Powers.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	scene.effects = false
	scene.camera_controller.rotate_by(0.1)
	for i in 40: scene._process(0.5)
	for key in ["rain","growth"]:
		aim(key,first)
		scene.cast.pressed.emit()
	check(scene.session.snapshot()==goal and scene.fx.count==0,"speed camera and effects independent")

func run() -> void:
	var base := Island.create(true)
	assert(base.awaken("powers"))
	initial = base.snapshot()
	stone = initial.world.spatial.objects[-1].entity_id
	patient = initial.world.villagers[3].id
	migration()
	commands()
	await scene_checks()
	print("DIVINE_POWERS checks=",checks," failures=",failures)
	quit(int(failures>0))
