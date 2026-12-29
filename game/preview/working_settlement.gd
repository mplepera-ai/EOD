extends "res://preview/stories_travel.gd"
## One scene clock animates the existing pool. Visual interpolation is never
## sampled by the executor, perception, command quotes or checkpoints.
var work := []
var posed := {}
var visual_tick := 0.0

func start_session() -> bool:
	session = StartingIsland.create(true,true,true)
	return session != null and session.awaken("settlement")

func _ready() -> void:
	super._ready()
	if session == null: return
	_title.text = "A WORKING SETTLEMENT"
	for site: Dictionary in world.applied_view().sites:
		if site.site_type in ["eat","rest"]: _station(site)
	_sync()

func _station(site: Dictionary) -> void:
	var p := Vector3(site.center_x_cm,0,site.center_z_cm)/100.0
	var north := signf(p.z)
	var hub := Node3D.new()
	valley.add_child(hub)
	hub.position = p
	valley.round_part(hub,Vector3.UP*0.05,2.5,2.5,0.08,"ccac70",12)
	if site.site_type=="eat":
		for side in [-1,1]:
			valley.box(hub,Vector3(0.26,1,0.82),Vector3(1.3*side,0.58,north*1.1),"714331")
		valley.box(hub,Vector3(3.6,0.24,1.25),Vector3(0,1.18,north*1.1),"8b5131")
		valley.box(hub,Vector3(1.3,0.06,1.32),Vector3(0,1.33,north*1.1),"ca6040")
		for i in [-1,0,1]:
			valley.round_part(hub,Vector3(i,1.46,north*1.1),0.2,0.37,0.24,"fff0c5")
			valley.round_part(hub,Vector3(i,1.59,north*1.1),0.29,0.26,0.06,"e88a31")
	else:
		valley.box(hub,Vector3(3.5,0.16,2.3),Vector3.UP*0.16,"275d63")
		for side in [-1,1]:
			valley.box(hub,Vector3(0.24,0.04,2.24),Vector3(side*1.42,0.26,0),"f3cd81")
		valley.box(hub,Vector3(0.75,0.28,1.9),Vector3(0.92,0.36,0),"f6dfae")

func _update_fields() -> void:
	super._update_fields()
	if not ended and power=="" and selected<0 and notice=="":
		field_name.text = "Daily life   ·   %d reserve" % fields.reserve
		condition.text = "Tap a villager to follow their day. Watch for the tables and blue rest mats."

func _sync() -> void:
	super._sync()
	work = coordinator.display().world.spell.jobs
	_animate()

func _process(delta: float) -> void:
	super._process(delta)
	_animate()

func _animate() -> void:
	visual_tick = fields.tick+clampf(coordinator.runner.status().pending_ticks,0.0,0.999)
	var mapping: Dictionary = world.pool().mapping()
	for id: int in posed:
		var old := instance_from_id(posed[id]) as Node3D
		if old==null: continue
		old.rotation = Vector3.ZERO
		old.get_node("LeftLeg").rotation.x = 0
		old.get_node("RightLeg").rotation.x = 0
		old.get_node("Head").position.y = 2.02
	posed.clear()
	for j: Dictionary in work:
		if j.phase not in ["departed","arrived","completed"] or not mapping.has(j.actor): continue
		var proxy := instance_from_id(mapping[j.actor]) as Node3D
		posed[j.actor] = mapping[j.actor]
		var a := Vector3(j.origin[0],0,j.origin[1])/100.0
		var b := Vector3(j.goal[0],0,j.goal[1])/100.0
		if j.phase=="arrived":
			proxy.position = b
			if j.action=="rest":
				proxy.position += Vector3(-0.9,0.76,0)
				proxy.rotation.z = -PI*0.5
			else:
				proxy.rotation.y = PI if b.z<0 else 0.0
				proxy.rotation.x = 0.16
				proxy.get_node("Head").position.y = 1.93+0.09*cos(visual_tick*6.0)
			continue
		var returning: bool = j.phase=="completed"
		var fraction: float = (visual_tick-j.effect)/(j.end-j.effect) if returning else (visual_tick-j.depart)/(j.arrival-j.depart)
		var direction := a-b if returning else b-a
		proxy.position = b.lerp(a,fraction) if returning else a.lerp(b,fraction)
		proxy.rotation.y = atan2(direction.x,direction.z)
		var stride := sin(fraction*TAU*7.0)
		proxy.position.y = absf(stride)*0.1
		proxy.get_node("LeftLeg").rotation.x = stride*0.65
		proxy.get_node("RightLeg").rotation.x = -stride*0.65
	if _ring.visible and mapping.has(selection.selected_id()):
		var point: Vector3 = world.pool().visual_position(selection.selected_id())
		_ring.position = Vector3(point.x,0.13,point.z)
	attention.queue_redraw()

func _draw_attention() -> void:
	super._draw_attention()
	if fields.profile=="village": return
	for j: Dictionary in work:
		if j.phase not in ["departed","arrived"]: continue
		var center: Vector2 = camera.unproject_position(world.pool().visual_position(j.actor)+Vector3.UP*3.0)-Vector2(0,9)
		var color := Color("ffcf77") if j.action=="eat" else Color("91e2e0")
		attention.draw_circle(center,11,Color("193535"))
		if j.action=="eat":
			attention.draw_arc(center+Vector2(0,1),5.5,0,PI,16,color,3,true)
			attention.draw_line(center+Vector2(-6,0),center+Vector2(6,0),color,1.8,true)
			for x in [-2,2]: attention.draw_line(center+Vector2(x,-6),center+Vector2(x,-3),color,1.6,true)
		else:
			attention.draw_circle(center,6.5,color)
			attention.draw_circle(center+Vector2(3,-3),5.9,Color("193535"))
