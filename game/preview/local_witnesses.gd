extends "res://preview/divine_powers.gd"
## Only visual feedback lives here. A completed observation is the sole trigger.
var attention := Control.new()
var pulses := {}
var consumed := 0
var loading := false

func start_session() -> bool:
	session = StartingIsland.create(true)
	return session != null and session.awaken("witnesses")

func _ready() -> void:
	super._ready()
	if session == null: return
	_title.text = "LOCAL WITNESSES"
	attention.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(attention)
	_hud.move_child(attention,0)
	attention.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	attention.draw.connect(_draw_attention)
	consumed = coordinator.display().ledger.event_next-1

func _update_fields() -> void:
	super._update_fields()
	if not ended and power == "" and selected < 0 and notice == "":
		condition.text = "Watch for a glint above a villager. Tap them to hear what they noticed."

func pick(tap: Vector2, hit: Variant) -> void:
	# Villagers standing among crops remain inspectable. Armed casts still
	# select the same footprint as the original powers scene.
	if power.is_empty():
		var radius: float = selection.hit_radius
		selection.hit_radius = 15.0
		var id: int = selection.select_at(tap,world.pool(),camera)
		selection.hit_radius = radius
		if id:
			cancel_target()
			refresh_ui()
			return
	super.pick(tap,hit)

func checkpoint(load_saved: bool) -> void:
	if checkpoint_worker: return
	loading = load_saved
	if loading:
		pulses.clear()
		attention.queue_redraw()
	await super.checkpoint(load_saved)
	loading = false

func _sync() -> void:
	super._sync()
	var completed: Dictionary = coordinator.display()
	if not loading and effects:
		for e: Dictionary in completed.ledger.events:
			if e.event_id <= consumed or e.source_system != "human.meaning" or e.event_type != "human.observation": continue
			if e.facts.perceived_facts.has("heard_from"): continue
			var id: int = e.actors[0]
			pulses[id] = {"age":0.0,"strength":e.facts.quality_bps/10000.0}
	consumed = completed.ledger.event_next-1

func _process(delta: float) -> void:
	super._process(delta)
	animate_attention(delta)

func animate_attention(delta: float) -> void:
	if pulses.is_empty(): return
	for id: int in pulses.keys():
		pulses[id].age += delta
		if pulses[id].age >= 2.8: pulses.erase(id)
	attention.queue_redraw()

func _draw_attention() -> void:
	for id: int in pulses:
		var pulse: Dictionary = pulses[id]
		var elapsed: float = pulse.age-0.20
		if elapsed < 0.0: continue
		var pos: Vector3 = world.pool().visual_position(id)+Vector3.UP*2.3
		var center: Vector2 = camera.unproject_position(pos)-Vector2(0,12+elapsed*3.5)
		var alpha := minf(1.0,minf(elapsed*5.0,(2.6-elapsed)*1.5))
		var size := 6.0+4.0*float(pulse.strength)
		var tint := Color("ffe196")
		tint.a = alpha
		var border := Color("183733")
		border.a = alpha*0.9
		for i in [-1,0,1]:
			var ray := Vector2.UP.rotated(i*0.86)
			var a := center+ray*2.5
			var b := center+ray*(size+2.5)
			attention.draw_line(a,b,border,5.0,true)
			attention.draw_line(a,b,tint,2.5,true)
		attention.draw_circle(center,2.3,Color(1,1,0.9,alpha))
