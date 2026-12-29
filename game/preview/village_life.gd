extends "res://preview/touch_discovery.gd"

const Daily=preload("res://simulation/humans/daily_life.gd")
var places:={}
var outfits:={}
var conversations:={}
var settings:={}

func start_session() -> bool:
	session=StartingIsland.create(true,true,true,true,true,true)
	return session!=null and session.awaken("village")

func _station(site: Dictionary) -> void:
	var hub:=Node3D.new()
	valley.add_child(hub)
	hub.position=Vector3(site.center_x_cm,0,site.center_z_cm)/100.0
	valley.round_part(hub,Vector3.UP*0.05,2.45,2.45,0.08,"ccac70",12)
	if site.site_type=="rest":
		for side in [-1,1]:
			var p:=Vector3(side*0.95,0,0)
			valley.box(hub,Vector3(1.65,0.21,2.95),p+Vector3.UP*0.2,"28686d")
			for x in [-0.65,0.65]:
				valley.box(hub,Vector3(0.15,0.05,2.96),p+Vector3(x,0.32,0),"f6d589")
			valley.box(hub,Vector3(1.15,0.22,0.65),p+Vector3(0,0.42,-0.97),"ffedc1")
		return
	for side in [-1,1]:
		valley.box(hub,Vector3(0.94,1.0,0.28),Vector3(0,0.58,side*1.25),"643e2d")
	valley.box(hub,Vector3(1.35,0.19,3.75),Vector3.UP*1.1,"955737")
	valley.box(hub,Vector3(1.39,0.04,1.15),Vector3.UP*1.21,"c45136")
	for i in [-1,0,1]:
		var dish:=Node3D.new()
		hub.add_child(dish)
		dish.position=Vector3(0,1.32,i*1.33)
		valley.round_part(dish,Vector3.ZERO,0.28,0.51,0.26,"fff5ce")
		valley.round_part(dish,Vector3.UP*0.16,0.43,0.35,0.1,"ec993f")
		if i==0: places[str(site.site_id)]=dish

# Accessories are attached once to pooled proxies. No timers or scripts on actors.
func dress(actor: Node3D,id: int) -> Dictionary:
	var head:=actor.get_node("Head") as Node3D
	var trim: String=["7b372b","ffca61","337269","f49850","dddebd"][id%5]
	valley.round_part(head,Vector3(0,0.20,0),0.43,0.31,0.30,"5b392d",7)
	valley.round_part(head,Vector3(0,0.11,0),0.46,0.46,0.10,trim,8)
	if id%3==0: valley.round_part(head,Vector3(0,0.34,-0.12),0.21,0.15,0.26,"633a2a")
	valley.box(head,Vector3(0.16,0.14,0.16),Vector3(0,-0.03,0.33),"d4915d")
	var arms:=[]
	for side in [-1,1]:
		var arm:=Node3D.new()
		actor.add_child(arm)
		arm.position=Vector3(0.46*side,1.53,0)
		valley.round_part(arm,Vector3.DOWN*0.26,0.15,0.20,0.53,trim,6)
		valley.round_part(arm,Vector3.DOWN*0.62,0.14,0.14,0.32,"c08356",6)
		arms.append(arm)
	var bowl:=Node3D.new()
	actor.add_child(bowl)
	valley.round_part(bowl,Vector3.ZERO,0.26,0.46,0.28,"fff1c6")
	valley.round_part(bowl,Vector3.UP*0.14,0.39,0.33,0.08,"ee9735")
	var cloth:=valley.box(arms[1],Vector3(0.59,0.16,0.44),Vector3.DOWN*0.77,"fbe7ac")
	return {"body":actor,"arms":arms,"head":head,"bowl":bowl,"cloth":cloth,
		"legs":[actor.get_node("LeftLeg"),actor.get_node("RightLeg")]}

func _sync() -> void:
	super._sync()
	var d: Dictionary=coordinator.display()
	settings=d.world.spell.daily.ready
	conversations={}
	for e: Dictionary in d.ledger.events:
		if e.event_type=="human.claim_shared" and fields.tick==e.tick:
			conversations[e.actors[0]]=[e.targets[0],true]
			conversations[e.targets[0]]=[e.actors[0],false]
	_animate()

func _walk(r: Dictionary,a: Dictionary,b: Dictionary,id: int) -> void:
	var start:=Vector3(a.x_cm,0,a.z_cm)/100.0
	var end:=Vector3(b.x_cm,0,b.z_cm)/100.0
	var actor: Node3D=r.body
	actor.position=start.lerp(end,visual_tick-fields.tick)
	if start==end: return
	actor.rotation.y=atan2(end.x-start.x,end.z-start.z)
	if preferences.reduced: return
	var stride:=sin(visual_tick*TAU*1.6+id*1.3)
	for i in 2:
		var angle:=stride*(1 if i==0 else -1)
		r.legs[i].rotation.x=0.64*angle
		r.arms[i].rotation.x=-0.55*angle
	actor.position.y=absf(stride)*0.08

func _talk(r: Dictionary,peer: Vector3,speaking: bool,wave: float) -> void:
	var d: Vector3=peer-r.body.position
	r.body.rotation.y=atan2(d.x,d.z)
	if speaking:
		r.arms[1].rotation=Vector3(-1.75+wave*0.50,0,0.5)
		r.arms[0].rotation.x=-0.93
	else:
		r.head.rotation.x=0.26+wave*0.21
		r.body.rotation.x=0.12

func _daily(j: Dictionary,r: Dictionary,wave: float) -> void:
	if j.phase in ["home","cancelled"]: return
	var at:=Daily.waypoint(j,fields.tick)
	var to:=Daily.waypoint(j,fields.tick+1)
	_walk(r,at,to,j.actor)
	if j.phase!="arrived": return
	var actor: Node3D=r.body
	match j.action:
		"socialize":
			var first: bool=visual_tick<(j.arrival+j.effect)*0.5
			_talk(r,outfits[j.target].body.position,first==(j.actor<j.target),wave)
		"eat":
			actor.rotation.y=-signf(actor.position.x)*PI*0.5
			r.bowl.show()
			r.bowl.position=Vector3(0,1.49+0.19*wave,0.56)
			r.head.rotation.x=0.31-0.14*wave
			for i in 2: r.arms[i].rotation=Vector3(-1.52-0.3*wave,0.39 if i==0 else -0.39,0)
		"rest":
			actor.position+=Vector3(0,0.94,1.07)
			actor.rotation.x=-PI*0.5
			for arm in r.arms: arm.rotation.x=-0.64
		"set_table":
			actor.rotation=Vector3(0.28,PI if actor.position.z<0 else 0.0,0)
			r.arms[1].rotation=Vector3(-1.58,-0.42+wave*0.41,0)
			r.cloth.show()

func _field(j: Dictionary,r: Dictionary,wave: float) -> void:
	if j.phase in ["blocked","home"]: return
	var age: int=fields.tick-j.start
	var a:=Response.waypoint(j,age,0)
	var b:=Response.waypoint(j,age+1,0)
	_walk(r,a,b,j.actor)
	var actor: Node3D=r.body
	if j.phase!="cancelled" and ([a.x_cm,a.z_cm]==j.goal and [b.x_cm,b.z_cm]==j.goal):
		var field: Vector2i=Spell.CENTRES[j.plot]*Spell.CELL_CM
		actor.rotation=Vector3(0.52+wave*0.12,atan2(field.x-a.x_cm,field.y-a.z_cm),0)
		for arm in r.arms: arm.rotation.x=-0.98
	if j.phase=="pickup" and bucket!=null:
		bucket.show()
		r.arms[1].rotation=Vector3(-0.95,0,0.51)
		bucket.position=r.arms[1].to_global(Vector3(0,-0.73,0))-Vector3.UP*0.53
		bucket.rotation=Vector3.ZERO
		if age==Response.DELIVERY-1: bucket.rotation.z=0.85

func _animate() -> void:
	visual_tick=fields.tick+clampf(coordinator.runner.status().pending_ticks,0.0,0.999)
	var mapping: Dictionary=world.pool().mapping()
	if bucket!=null: bucket.hide()
	for key in places: places[key].visible=settings.has(key)
	for id: int in mapping:
		var actor:=instance_from_id(mapping[id]) as Node3D
		if not actor.has_node("Body"): continue
		if not outfits.has(id): outfits[id]=dress(actor,id)
		var r: Dictionary=outfits[id]
		actor.rotation=Vector3.ZERO
		actor.position.y=0
		r.head.rotation=Vector3.ZERO
		r.bowl.hide()
		r.cloth.hide()
		for i in 2:
			r.legs[i].rotation=Vector3.ZERO
			r.arms[i].rotation=Vector3.ZERO
	for j: Dictionary in work:
		_daily(j,outfits[j.actor],0.0 if preferences.reduced else sin(visual_tick*4.3+j.actor))
	for j: Dictionary in trips:
		_field(j,outfits[j.actor],0.0 if preferences.reduced else sin(visual_tick*4.0+j.actor))
	for id: int in conversations:
		_talk(outfits[id],outfits[conversations[id][0]].body.position,conversations[id][1],
			0.0 if preferences.reduced else sin(visual_tick*TAU))
	if not sacred.is_empty() and not sacred.pending.is_empty():
		var j: Dictionary=sacred.pending
		for i in j.people.size():
			var row: Dictionary=j.people[i]
			var r: Dictionary=outfits[row.id]
			var age: int=fields.tick-j.start
			_walk(r,Focus.waypoint(row,i,age,j.site),Focus.waypoint(row,i,age+1,j.site),row.id)
			if j.phase=="arrived":
				var point:=Vector3(Focus.CENTER.x,0,Focus.CENTER.y)/100.0
				var d: Vector3=point-r.body.position
				r.body.rotation=Vector3(0.35,atan2(d.x,d.z),0)
				for arm in r.arms: arm.rotation.x=-1.2
	if _ring.visible and mapping.has(selection.selected_id()):
		_ring.position=world.pool().visual_position(selection.selected_id())+Vector3.UP*0.13
	attention.queue_redraw()

const Book=preload("res://presentation/read_models/village_book.gd")
const VillageHud=preload("res://presentation/ui/village_hud.gd")
const CAPTIONS={"why":"Why?","beliefs":"Beliefs","account":"Memory","values":"Levels","follow":"View",
	"older":"Older","newer":"Newer","builders":"Builders","another":"Next","visits":"Visits"}
var book:=Book.new()
var reading:=[]
var trail:=[]
var _links:={}
var _rendered:={}
var _address:=[]
var _revision:={}

func _ready() -> void:
	hud.free()
	hud=VillageHud.new()
	super._ready()

func _clear_book() -> void:
	reading.clear()
	trail.clear()
	_links.clear()
	_rendered={}
	_address=[]
	_revision={}

func cancel_mode() -> void:
	_clear_book()
	super.cancel_mode()

func checkpoint(restore: bool) -> void:
	if busy or checkpoint_worker: return
	_clear_book()
	book=Book.new()
	await super.checkpoint(restore)

func inspect_entity(id: int) -> void:
	_clear_book()
	super.inspect_entity(id)

func inspection_card() -> Dictionary:
	if selected>=0 or (details.get("kind")!="villager" and details.get("object_type")!="sacred_focus"):
		return super.inspection_card()
	var d: Dictionary=coordinator.display()
	var id: int=selection.selected_id()
	if book.bind(session,d):
		_clear_book()
		hud.page=0
	var face: bool=details.kind=="villager"
	var at:=reading if reading else Book.address("person" if face else "site",id)
	if not is_same(d,_revision) or at!=_address:
		_rendered=book.page(at) if id==at[1] and details.entity_id==id else book.missing()
		_address=at.duplicate()
		_revision=d
	_links=_rendered.links.duplicate(true)
	var actions:={"close":"Close"}
	if trail: actions.back="Back"
	for key: String in _links:
		var link: Array=_links[key]
		if key=="follow" and link[1]!=id:
			actions[key]="View "+book.name_of(link[1]) if link[0]!="site" else "Cairn"
		elif key=="follow" and link[0]=="memory": actions[key]="Memory"
		elif key=="follow" and link[0]=="beliefs": actions[key]="Beliefs"
		else: actions[key]=CAPTIONS[key]
	if not trail and cluster.size()>1: actions.next="Next"
	return {"left":left,"face":id if face else 0,"valid":false,"invalid":false,
		"title":_rendered.title,"chapter":_rendered.chapter,"copy":_rendered.copy,"actions":actions}

func _focus_person(id: int) -> void:
	if selection.selected_id()==id: return
	var pos: Vector3=world.pool().visual_position(id)
	var screen:=camera.unproject_position(pos+Vector3.UP*1.5)
	if not usable_area().grow(-88).has_point(screen):
		camera_controller._focus=Vector3(pos.x,0,pos.z)
		camera_controller.sync_camera()
	cluster=[id]
	super.inspect_entity(id)

func _back() -> void:
	if not trail:
		cancel_mode()
		return
	var old: Dictionary=trail.pop_back()
	if not world.pool().mapping().has(old.id):
		cancel_mode()
		return
	reading=old.at
	camera_controller._focus=old.focus
	camera_controller._yaw=old.yaw
	camera_controller._zoom=old.zoom
	camera_controller.sync_camera()
	cluster=old.cluster
	super.inspect_entity(old.id)
	hud.page=old.page
	rebuild()

func action(key: String) -> void:
	if mode!=Mode.INSPECT or busy or checkpoint_worker or power or modal:
		super.action(key)
		return
	if key=="back":
		_back()
		return
	if not _links.has(key):
		super.action(key)
		return
	var dest: Array=book.pin(_links[key].duplicate())
	if not Book.valid(dest[1]) or not world.pool().mapping().has(dest[1]):
		cancel_mode()
		say("That person or place is no longer here.")
		return
	for i in trail.size():
		if trail[i].at==dest:
			trail.resize(i+1)
			_back()
			return
	if trail.size()>=Book.LIMIT: trail.remove_at(1)
	trail.append({"id":selection.selected_id(),"at":_address.duplicate(),"page":hud.page,
		"cluster":cluster.duplicate(),"focus":camera_controller._focus,
		"zoom":camera_controller._zoom,"yaw":camera_controller._yaw})
	reading=dest
	hud.page=0
	_focus_person(dest[1])
	rebuild()

func _input(e: InputEvent) -> void:
	if enabled and mode==Mode.INSPECT and e is InputEventKey and e.keycode in [KEY_ESCAPE,KEY_BACK]:
		get_viewport().set_input_as_handled()
		if e.pressed and not e.echo and not busy:
			pointer.reset(self)
			_back()
		return
	super._input(e)
