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

func inspection_card() -> Dictionary:
	var d:=super.inspection_card()
	if details.get("kind")=="villager" and selected<0 and not details.judgment.begins_with("Basis"):
		var account: String=details.judgment.get_slice("\n",0)
		if account.begins_with("Saw ") or account.begins_with("Heard "): d.copy+="\n"+account
	return d
