extends "res://preview/drought_silence.gd"
const Focus = preload("res://simulation/humans/sacred_focus.gd")
var sacred := {}
var counts := {}
var presence := Label.new()

func start_session() -> bool:
	session=StartingIsland.create(true,true,true,true,true)
	return session != null and session.awaken("focus")

func _ready() -> void:
	super._ready()
	if session == null: return
	_title.text="SACRED FOCUS"
	_hud.add_child(presence)
	presence.mouse_filter=Control.MOUSE_FILTER_IGNORE
	presence.add_theme_font_size_override("font_size",15)
	presence.add_theme_constant_override("outline_size",5)
	presence.add_theme_color_override("font_outline_color",Color("173737"))
	presence.position=Vector2(20,95)
	_sync()

func _sync() -> void:
	var data: Dictionary = coordinator.completed_snapshot().world
	sacred=data.spell.sacred
	counts=Focus.totals(data.villagers,data.spell.divine.god)
	super._sync()
	var d: Dictionary = fields.divine
	presence.text="Recognition %d/%d   ·   Devotion %d/%d" % [counts.recognition,counts.living,counts.devotion,counts.living]
	if d.earned: presence.text+="\n+%d reserve from presence" % d.earned
	var mapping: Dictionary = world.pool().mapping()
	if not mapping.has(sacred.object): return
	var proxy := instance_from_id(mapping[sacred.object]) as Node3D
	if proxy.has_node("Cairn"): return
	proxy.get_node("Stone").hide()
	var stones := Node3D.new()
	stones.name="Cairn"
	proxy.add_child(stones)
	valley.round_part(stones,Vector3(0,0.23,0),1.9,1.75,0.14,"b8975f",11)
	for i in 3:
		var p := Vector3([0.0,-0.11,0.09][i],0.66+0.72*i,0)
		var slab := valley.round_part(stones,p,1.48-0.36*i,1.25-0.35*i,0.76,["645951","b9a080","f6d999"][i],7)
		slab.scale.z=0.74
		slab.rotation.y=0.45*i-0.45
		slab.rotation.z=0.06*(i-1)
	for side in [-1,1]:
		valley.round_part(stones,Vector3(side*1.21,0.56,0.72),0.07,0.03,0.6,"627738")
		valley.round_part(stones,Vector3(side*1.21,0.91,0.72),0.09,0.23,0.23,"ffb329",6)

func _update_fields() -> void:
	super._update_fields()
	if sacred.is_empty() or notice!="" or power!="" or selected>=0: return
	var j: Dictionary = sacred.pending
	if not j.is_empty() and j.phase!="returning":
		if j.action==Focus.BUILD: condition.text="People are gathering stones west of the fields.\nTap a walker to follow their story."
		elif j.phase=="arrived":
			condition.text="A visitor bows beside the stones." if j.action=="pray" else "A visitor pauses beside the stones."
		else: condition.text="A visitor is heading to the stones.\nTap the clearing to see who built it."
	elif sacred.object and fields.tick<Spell.DRY_END:
		condition.text="Three stones now stand west of the fields.\nTap them to trace the story."

func _animate() -> void:
	super._animate()
	if sacred.is_empty() or sacred.pending.is_empty(): return
	var j: Dictionary = sacred.pending
	var mapping: Dictionary = world.pool().mapping()
	var age: int = fields.tick-j.start
	for i in j.people.size():
		var row: Dictionary = j.people[i]
		if not mapping.has(row.id): continue
		var proxy := instance_from_id(mapping[row.id]) as Node3D
		posed[row.id]=mapping[row.id]
		var a := Focus.waypoint(row,i,age,j.site)
		var b := Focus.waypoint(row,i,age+1,j.site)
		var start := Vector3(a.x_cm,0,a.z_cm)/100.0
		var end := Vector3(b.x_cm,0,b.z_cm)/100.0
		proxy.position=start.lerp(end,visual_tick-fields.tick)
		if j.phase=="arrived":
			var to := Vector3(Focus.CENTER.x,0,Focus.CENTER.y)/100.0-start
			proxy.rotation.y=atan2(to.x,to.z)
			proxy.rotation.x=(0.12 if j.action=="attend_focus" else 0.42)*sin((visual_tick-j.start-6)*PI/2)
		else:
			var stride := sin(visual_tick*TAU*1.6)
			proxy.rotation.y=atan2(end.x-start.x,end.z-start.z)
			proxy.get_node("LeftLeg").rotation.x=stride*0.65
			proxy.get_node("RightLeg").rotation.x=-stride*0.65
		if _ring.visible and selection.selected_id()==row.id: _ring.position=proxy.position+Vector3.UP*0.13

func _draw_attention() -> void:
	super._draw_attention()
	if sacred.is_empty(): return
	var j: Dictionary = sacred.pending
	if j.is_empty() or j.phase=="returning": return
	for row: Dictionary in j.people:
		var point: Vector2 = camera.unproject_position(world.pool().visual_position(row.id)+Vector3.UP*3.6)
		attention.draw_circle(point,11,Color("293436"))
		for i in 3:
			var half := Vector2(6-2*i,0)
			var mid := point+Vector2(0,4-i*4)
			attention.draw_line(mid-half,mid+half,Color("ffdc9a"),2.5,true)
