extends "res://preview/working_settlement.gd"
## A comparison belongs to the local play session, outside the saved world.
const LAST := &"eod_drought_comparison"
const Response = preload("res://simulation/humans/field_response.gd")
var previous := {}
var response := {}
var trips := []
var bucket: Node3D

func start_session() -> bool:
	session=StartingIsland.create(true,true,true,true)
	return session != null and session.awaken("drought")

func _ready() -> void:
	previous=get_tree().root.get_meta(LAST,{}).duplicate(true)
	super._ready()
	if session == null: return
	_title.text="DROUGHT AND SILENCE"
	clock.max_value=Spell.DRY_END
	# A short wooden landing at the north-east edge of the irrigation pond.
	for i in 5:
		valley.box(valley,Vector3(2.4,0.21,0.47),Vector3(-12.6,0.34,4.6+i*0.5),"ad7340")
	for side in [-1,1]:
		valley.round_part(valley,Vector3(-12.6+side,0.67,6.6),0.17,0.17,1.25,"633e28",7)
	bucket=Node3D.new()
	valley.add_child(bucket)
	valley.round_part(bucket,Vector3.ZERO,0.43,0.58,0.92,"9b512a",8)
	valley.round_part(bucket,Vector3.UP*0.47,0.5,0.5,0.08,"69deff",8)
	_sync()

func _replay() -> void:
	if checkpoint_worker: return
	if not response.harvest.is_empty():
		get_tree().root.set_meta(LAST,response.harvest.duplicate(true))
	get_tree().reload_current_scene()

func _sync() -> void:
	response=coordinator.display().world.spell.response
	trips=response.trips
	super._sync()

func _layout() -> void:
	super._layout()
	if fields==null or not card.is_inside_tree(): return
	var left: int = Spell.DRY_END-fields.tick
	var when := "Dry spell  ·  %d s left" % left if left>0 else "After the drought  ·  +%d s" % -left
	_hint.text="%s   ·   %d reserve" % [when,fields.reserve]

func _update_fields() -> void:
	super._update_fields()
	if not card.is_inside_tree(): return
	$WorldRoot/Sun.light_color=Color("fff2d6").lerp(Color("ffc17a"),minf(fields.tick,Spell.DRY_END)/96.0)
	_layout()
	if notice!="": return
	var stats: Dictionary = fields.summary(selected)
	if selected>=0:
		if stats.damaged and power=="rain" and not pending.is_empty():
			condition.text="Lost beds · %d. Rain wets soil but cannot undo the loss." % stats.damaged
		return
	if power!="" or response.is_empty(): return
	var h: Dictionary = response.harvest
	if not h.is_empty():
		field_name.text="Harvest   ·   %d of 27 beds survived" % total(h)
		condition.text="Deliveries %d   ·   Showers %d   ·   Healed %d\n" % [h.delivered,h.showers,h.healed]
		condition.text+="Last time   ·   Beds %d   ·   Deliveries %d   ·   Healed %d" % [total(previous),previous.delivered,previous.healed] if previous else "Life goes on. Replay to compare a different choice."
		return
	field_name.text="Dry soil   ·   %d stressed   ·   %d lost" % [stats.stressed,stats.damaged]
	if stats.stressed+stats.damaged==0:
		field_name.text="The valley   ·   %d%% soil moisture" % stats.water
	condition.text="The pond holds %d loads for the fields.\nTap a villager or a field to look closer." % Spell.WATER_UNITS
	if response.carried:
		condition.text="Water is on its way. One load can reach %d beds." % Spell.ROW_SIZE
	elif response.held:
		condition.text="Follow the blue drop to the pond."
	elif response.delivered:
		condition.text="Deliveries %d   ·   Loads left at the pond %d\nLost beds cannot recover." % [response.delivered,response.free]
	elif stats.stressed:
		condition.text="Stalks are bending in the heat.\nWater loads left at the pond · %d" % response.free

func total(h: Dictionary) -> int:
	return h.beds[0]+h.beds[1]+h.beds[2]

func _animate() -> void:
	super._animate()
	if bucket==null: return
	bucket.hide()
	var mapping: Dictionary = world.pool().mapping()
	for j: Dictionary in trips:
		if j.phase in ["blocked","home"] or not mapping.has(j.actor): continue
		var proxy := instance_from_id(mapping[j.actor]) as Node3D
		posed[j.actor]=mapping[j.actor]
		var age: int = fields.tick-j.start
		var at := Response.waypoint(j,age,0)
		var to := Response.waypoint(j,age+1,0)
		var a := Vector3(at.x_cm,0,at.z_cm)/100.0
		var b := Vector3(to.x_cm,0,to.z_cm)/100.0
		var stride := sin(visual_tick*TAU*1.6)
		proxy.position=a.lerp(b,visual_tick-fields.tick)+Vector3.UP*absf(stride)*0.10
		proxy.rotation.y=atan2(b.x-a.x,b.z-a.z)
		proxy.get_node("LeftLeg").rotation.x=stride*0.68
		proxy.get_node("RightLeg").rotation.x=-stride*0.68
		if j.phase=="pickup":
			bucket.show()
			bucket.position=proxy.position+Vector3(0.94,1.05,0)
		if _ring.visible and selection.selected_id()==j.actor:
			_ring.position=proxy.position+Vector3.UP*0.13

func _draw_attention() -> void:
	super._draw_attention()
	for j: Dictionary in trips:
		if j.phase not in ["reserved","pickup","completed"]: continue
		var center: Vector2 = camera.unproject_position(world.pool().visual_position(j.actor)+Vector3.UP*3.2)-Vector2(0,9)
		attention.draw_circle(center,14,Color("13363b"))
		if j.action=="fetch_water":
			var blue := Color("63e3ff") if j.phase!="reserved" else Color("d4f8ff")
			attention.draw_colored_polygon(PackedVector2Array([center+Vector2(-6,2),center+Vector2(0,-10),center+Vector2(6,2)]),blue)
			attention.draw_circle(center+Vector2(0,2),6,blue)
			attention.draw_circle(center+Vector2(-2,3),1.6,Color("2688a1"))
		else:
			attention.draw_line(center+Vector2(0,8),center-Vector2(0,4),Color("ceee75"),2)
			for side in [-1,1]: attention.draw_circle(center+Vector2(side*4,-3),4.5,Color("ceee75"))
