extends SceneTree
const Session = preload("res://app/bootstrap/world_session.gd")
const Island = preload("res://app/gameplay/starting_island.gd")
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Saves = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Scene = preload("res://preview/first_miracle.tscn")
class Fault extends Session:
	var abort := false
	func _stage_live(data: Dictionary) -> void:
		if abort: data.world.spell.divine.reserve += 1
	func _commit_candidate(data: Dictionary) -> bool:
		_stage_live(data)
		return super._commit_candidate(data)

var checks := 0
var failures := 0
var initial: Dictionary
var disk := Saves.new()
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		print("FAIL ",label)
		failures += 1

func fresh() -> RefCounted:
	var s := Fault.new()
	assert(s.restore_candidate(initial))
	return s

func reject(s: RefCounted, cmd: Variant) -> void:
	var old: Dictionary = s.snapshot()
	var w: RefCounted = s._world
	var l: RefCounted = s._ledger
	var index: Dictionary = l._index
	check(not s.cast_power(cmd).ok and s.snapshot() == old and is_same(w,s._world)
		and is_same(l,s._ledger) and is_same(index,l._index),"reject atomically")

func save_at(s: RefCounted, label: String) -> void:
	var old: Dictionary = s.snapshot()
	var slot := "rain_"+label
	check(disk.save_snapshot(slot,old).ok,"save "+label)
	var read := disk.load_slot(slot,false)
	var a := Session.new()
	var b := Session.new()
	check(read.ok and a.restore_candidate(read.snapshot) and b.restore_candidate(old),"read "+label)
	check(a.snapshot() == old,"exact restore "+label)
	if label == "before":
		for r in [a,b]: check(r.cast_power(r.preview_power("rain",0)).ok,"restored rain")
	for r in [a,b]: check(r.advance_time(72-old.world.tick),"continue")
	check(Codec.new().encode(a.snapshot()) == Codec.new().encode(b.snapshot())
		and var_to_bytes(a._ledger.latest_causes()) == var_to_bytes(b._ledger.latest_causes())
		and a.draw_random("weather.test") == b.draw_random("weather.test"),"same continuation "+label)

func play(plan: Array, expected: int) -> Dictionary:
	var s := fresh()
	for pair: Array in plan:
		check(s.advance_time(pair[0]-s.snapshot().world.tick),"advance")
		check(s.cast_power(s.preview_power("rain",pair[1])).ok,"cast")
	check(s.advance_time(72-s.snapshot().world.tick),"finish")
	var state: Dictionary = s.snapshot()
	var live := 0
	for c in state.world.spell.cells:
		if c.state != "damaged": live += 1
	print("SHOWERS ",plan," survived=",live," events=",state.ledger.events.size())
	check(live == expected,"harvest")
	return state

func tap(g: Node, point: Vector2) -> void:
	for down in [true,false]:
		var e := InputEventScreenTouch.new()
		e.position = point
		e.pressed = down
		g.handle_world_input(e)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var base := Island.create()
	check(not base.snapshot().world.has("spell") and base.awaken(),"opt in")
	initial = base.snapshot()
	var cells: Array = initial.world.spell.cells
	for row in [[-2750,-1750,1],[-2251,-1500,1],[-2250,-1500,2],[-2751,-1750,0],[-1250,-1000,0],[9000,0,0],[0.0,1000,0]]:
		check(Spell.bed_at(cells,row[0],row[1]) == row[2],"edge "+str(row))
	play([],0)
	play([[0,0]],9)
	play([[48,0]],0)
	play([[20,0],[26,0]],9)
	play([[38,1]],9)
	var goal := play([[20,0],[32,1]],18)
	var s := fresh()
	check(s.advance_time(20),"dry")
	save_at(s,"before")
	var cmd: Dictionary = s.preview_power("rain",0)
	for key in ["tick","cost","source","serial","target"]:
		for value in [false,0.0,"0",-1,999,null]:
			var bad := cmd.duplicate(true)
			bad[key] = value
			reject(s,bad)
	for bad in [null,{},[],{"target":true}]: reject(s,bad)
	var forged := cmd.duplicate(true)
	forged.beds[0] = 10
	reject(s,forged)
	s.abort = true
	reject(s,cmd)
	s.abort = false
	var old: Array = s.snapshot().world.spell.cells
	var result: Dictionary = s.cast_power(cmd)
	check(result.ok and result.event.facts.cells.size() == 9 and result.event.parent_event_ids.size()==9,"recovery causes")
	check(s.snapshot().world.spell.cells.slice(9) == old.slice(9),"neighbours")
	reject(s,cmd)
	save_at(s,"immediate")
	check(s.advance_time(2),"two steps")
	save_at(s,"recovering")
	check(s.advance_time(3) and s.preview_power("rain",1).has("error"),"five")
	check(s.advance_time(1) and s.cast_power(s.preview_power("rain",1)).ok,"six")
	check(s.advance_time(7) and s.preview_power("rain",2).has("error"),"empty")
	check(s.advance_time(35),"late")
	save_at(s,"damaged")
	var saturated: Dictionary = initial.world.spell.duplicate(true)
	for c in saturated.cells: c.water = 10000
	check(Spell.quote(saturated,0,"rain",1).error == "Soil saturated","saturation")
	var invalid: Dictionary = s.snapshot()
	invalid.world.spell.cells[0].cause = 0
	check(not s.restore_candidate(invalid),"wrong cause")
	root.size = Vector2i(1152,648)
	var g = Scene.instantiate()
	root.add_child(g)
	g.set_process(false)
	g.effects = false
	g.set_speed("Pause")
	g._process(100.0)
	var first: Vector2 = g.camera.unproject_position(Vector3(-20,0.2,-10))
	tap(g,first)
	check(g.pending.beds == cmd.beds,"footprint")
	g.cancel.pressed.emit()
	g.cast.pressed.emit()
	check(g.fields.reserve == 2 and g.pending.is_empty(),"cancel")
	var person: Vector2 = g.camera.unproject_position(g.world.pool().visual_position(6)+Vector3.UP*1.5)
	tap(g,person)
	check(g.panel.visible and g.selection.selected_id()==6,"inspect")
	g.clear_selection()
	var start: Dictionary = g.camera_controller.state()
	tap(g,first)
	for i in 2:
		var finger := InputEventScreenTouch.new()
		finger.index = i
		finger.position = Vector2(500+i*100,250)
		finger.pressed = true
		g.handle_world_input(finger)
	var drag := InputEventScreenDrag.new()
	drag.index = 1
	drag.position = Vector2(660,280)
	g.handle_world_input(drag)
	for i in 2:
		var up := InputEventScreenTouch.new()
		up.index = i
		up.position = Vector2(500+i*100,250)
		g.handle_world_input(up)
	var moved: Dictionary = g.camera_controller.state()
	check(moved.zoom != start.zoom and moved.yaw != start.yaw and g.pending.is_empty(),"pinch rotate cancel")
	var press := InputEventScreenTouch.new()
	press.pressed = true
	press.position = Vector2(512,321)
	g.handle_world_input(press)
	drag.index = 0
	drag.position = Vector2(528,324)
	g.handle_world_input(drag)
	press.pressed = false
	g.handle_world_input(press)
	check(g.camera_controller.state().focus != start.focus and g.fields.reserve==2,"pan")
	first = g.camera.unproject_position(Vector3(-20,0.2,-10))
	g.set_speed("Fast")
	for i in 5: g._process(1.0)
	tap(g,first)
	g.cast.pressed.emit()
	g.cast.pressed.emit()
	check(g.fields.reserve == 1 and g.valley.showers.is_empty(),"exactly once without VFX")
	for i in 3: g._process(1.0)
	tap(g,g.camera.unproject_position(Vector3(0,0.2,10)))
	g.cast.pressed.emit()
	for i in 10: g._process(1.0)
	check(g.ended and g.session.snapshot()==goal,"single steps vs jumps")
	g.queue_free()
	await process_frame
	g = Scene.instantiate()
	root.add_child(g)
	g.set_process(false)
	for t in range(72):
		g._process(0.25)
		g._process(0.75)
		if t in [19,31]:
			var pos := Vector3(-20,0.2,-10) if t==19 else Vector3(0,0.2,10)
			tap(g,g.camera.unproject_position(pos))
			g.cast.pressed.emit()
	check(g.ended and g.session.snapshot()==goal,"normal varied frames with effects")
	print("DRY_SPELL checks=",checks," failures=",failures)
	quit(int(failures>0))
