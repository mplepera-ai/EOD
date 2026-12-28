extends "res://preview/sacred_focus.gd"
## Continuous 1D.3 world. This adapter owns only input, preferences and display.
const Hud = preload("res://presentation/ui/discovery_hud.gd")
const Pointer = preload("res://presentation/interaction/discovery_pointer.gd")
const PREFS := &"discovery_accessibility"
enum Mode { NAVIGATE, INSPECT, AIM, DESTINATION, DRAG, CONFIRM, CANCEL, MODAL }
var mode := Mode.NAVIGATE
var hud := Hud.new()
var pointer := Pointer.new()
var modal := ""
var preferences := {"hints":true,"reduced":false,"large":false,"locked":false,"sensitivity":1.0}
var simulated_safe_area := Rect2()
var details := {}
var cluster := []
var feedback := ""
var feedback_until := 0
var hint := ""
var hint_until := 0
var seen := {}
var held := ""
var retaining_aim := false
var progress := ""
var busy := false
var problem := ""
var result := {}
var enabled := false
var view_open := false
var left := false
var preview_point := Vector2.ZERO
var has_point := false
var field_index := 0

func _ready() -> void:
	super._ready()
	if session == null: return
	# Keep the inherited world, cosmetic cues and scenario. The old comparison
	# HUD never receives a pointer or competes with this scene for space.
	for node in _hud.get_children():
		if node!=attention: node.hide()
	# Worn path from the two west doors to the first row of wheat.
	for i in 11:
		var point := Vector3(-34+i,0.11,-18.8+0.15*i+0.25*sin(i*0.7))
		valley.round_part(valley,point,1.06,1.04,0.05,"d6ae6b",8)
	for i in 3:
		valley.round_part(valley,Vector3(-25,0.12,-20.7+i),1.0,0.96,0.05,"d6ae6b",8)
	# Keep the existing low-poly palette. A softer sun separates the
	# figures from their shadows. Cosmetic paths join the doors and pond.
	$WorldRoot/Sun.shadow_opacity=0.64
	$WorldRoot/Sun.light_energy=1.18
	for path in [
		[Vector2(-34,-19),Vector2(-34,-7),Vector2(-27,0),Vector2(-16,1),Vector2(-11,6)],
		[Vector2(-34,23),Vector2(-29,25),Vector2(-19,24),Vector2(-10,16),Vector2(-11,6)],
		[Vector2(25,-20),Vector2(34,-18),Vector2(34,-6),Vector2(25,2),Vector2(11,2),Vector2(9,15)],
		[Vector2(34,23),Vector2(25,25),Vector2(17,23),Vector2(9,15)]]:
		for i in range(1,path.size()):
			var a: Vector2=path[i-1]
			var b: Vector2=path[i]
			var mid := (a+b)/2
			var strip := valley.box(valley,Vector3(a.distance_to(b)+0.6,0.035,1.55),Vector3(mid.x,0.082,mid.y),"d6ae6b")
			strip.rotation.y=-(b-a).angle()
			strip.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 5:
		var angle := 1.7+0.41*i
		for j in 3:
			var bank := Vector3(-16+cos(angle)*5.1,0.55,9+sin(angle)*5.1)
			var reed := valley.round_part(valley,bank+Vector3(0.27*j,0,0.18*j),0.17,0.06,1.2+0.25*j,"63945b",5)
			reed.rotation.z=0.22*(j-1)
	_hud.add_child(hud)
	hud.setup(GLYPHS)
	preferences=get_tree().root.get_meta(PREFS,preferences).duplicate(true)
	get_viewport().size_changed.connect(_resized)
	selection.hit_radius=29.0
	home_view()
	apply_preferences()
	enabled=true
	_sync()

func home_view() -> void:
	camera_controller._focus=Vector3(-10,0,-7)
	camera_controller._yaw=0.12
	camera_controller._zoom=66.0
	camera_controller.sync_camera()

func apply_preferences() -> void:
	get_tree().root.set_meta(PREFS,preferences.duplicate(true))
	camera_controller.sensitivity=preferences.sensitivity
	camera_controller.rotation_lock=preferences.locked
	fx.set_process(not preferences.reduced)
	valley.set_process(not preferences.reduced)
	if preferences.reduced:
		valley._process(4.0)
		fx.clear(fx.bursts)
		pulses.clear()
		exchanges.clear()
		for id: int in posed:
			var proxy := instance_from_id(posed[id]) as Node3D
			if proxy==null: continue
			proxy.rotation=Vector3.ZERO
			for leg in ["LeftLeg","RightLeg"]: proxy.get_node(leg).rotation.x=0
			proxy.get_node("Head").position.y=2.02
		posed.clear()
		bucket.hide()
		refresh()

func usable_area() -> Rect2:
	var bounds := get_viewport().get_visible_rect()
	if simulated_safe_area.has_area(): return bounds.intersection(simulated_safe_area)
	if OS.has_feature("mobile"):
		var pixels := Rect2(DisplayServer.get_display_safe_area())
		var scale_factor := bounds.size/Vector2(DisplayServer.screen_get_size())
		if pixels.has_area(): return bounds.intersection(Rect2(pixels.position*scale_factor,pixels.size*scale_factor))
	return bounds

func _resized() -> void:
	if enabled:
		pointer.reset(self)
		if power: cancel_mode()
		rebuild()

func _layout() -> void:
	if enabled: rebuild()

func refresh_ui() -> void:
	time_controls.hide()
	var id: int = selection.selected_id()
	_ring.visible=id!=0 and world.pool().mapping().has(id)
	if _ring.visible: _ring.position=world.pool().visual_position(id)+Vector3.UP*0.13
	if enabled:
		details=coordinator.inspection().snapshot()
		rebuild()

func _sync() -> void:
	super._sync()
	if not enabled: return
	if not pending.is_empty() and pending.tick!=fields.tick:
		pointer.reset(self)
		cancel_mode()
		say("Time moved on. Choose a fresh target.")
	if mode==Mode.INSPECT and selected<0 and details.is_empty(): cancel_mode()
	if fields.tick>=feedback_until: feedback=""
	if fields.tick>=hint_until: hint=""
	if problem.begins_with("Ready in") or problem=="Not enough reserve":
		problem=session.preview_power(power,target).get("error","")
		if not problem:
			has_point=false
			target=null
			selected=-1
			markers()
	if fields.tick>0 and fields.summary(0).stressed and mode==Mode.NAVIGATE and not view_open and not feedback:
		suggest("dry","Bent wheat is drying. Tap a field to inspect it.")
	rebuild()

func _update_fields() -> void:
	valley.refresh(fields)
	$WorldRoot/Sun.light_color=Color("fff2d6").lerp(Color("ffc17a"),minf(fields.tick,Spell.DRY_END)/96.0)
	if not enabled: return
	var sign := {}
	for e: Dictionary in fields.history:
		if e.kind=="sign": sign=e
	fx.sign_at(sign,fields.tick)
	if power!="": markers()
	else: valley.focus(selected)
	rebuild()

func _animate() -> void:
	if not preferences.reduced: super._animate()
	else: attention.queue_redraw()

func _process(delta: float) -> void:
	super._process(delta)
	if not enabled: return
	if busy and checkpoint_worker and progress!=condition.text:
		progress=condition.text
		rebuild()
	if coordinator.runner.status().error:
		held=""
		if power: cancel_mode()
		rebuild()
	if enabled and mode==Mode.INSPECT and _ring.visible:
		var screen := camera.unproject_position(_ring.position+Vector3.UP*1.5)
		if hud.regions[-1].has_point(screen):
			left=not left
			rebuild()
	if enabled: attention.queue_redraw()

func _input(e: InputEvent) -> void:
	if not enabled: return
	if e is InputEventScreenTouch or e is InputEventScreenDrag or e is InputEventMouse:
		get_viewport().set_input_as_handled()
		pointer.feed(self,e)
	elif e is InputEventKey and e.keycode in [KEY_ESCAPE,KEY_F7,KEY_F8]:
		# Let the inherited key handler dispatch the two checkpoints once.
		get_viewport().set_input_as_handled()
		if not e.pressed or e.echo or busy: return
		pointer.reset(self)
		if e.keycode==KEY_ESCAPE: cancel_mode()
		else: _unhandled_key_input(e)

func _unhandled_input(_e: InputEvent) -> void:
	pass

func _notification(what: int) -> void:
	if enabled and what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT,NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_WM_SIZE_CHANGED]:
		pointer.reset(self)
		cancel_mode()

func say(copy: String) -> void:
	feedback=copy
	feedback_until=fields.tick+5
	rebuild()

func suggest(key: String, copy: String) -> void:
	if not busy and preferences.hints and not seen.has(key) and hint=="":
		hint=copy
		hint_until=fields.tick+7
		seen[key]=true

func checkpoint(restore: bool) -> void:
	if busy or checkpoint_worker: return
	pointer.reset(self)
	# Both success and failure dismiss inspection. Never reinstate an old quote.
	held=""
	cancel_mode()
	busy=true
	progress="Checking saved history" if restore else "Saving and checking history"
	rebuild()
	await super.checkpoint(restore)
	if checkpoint_closing: return
	pointer.reset(self)
	busy=false
	view_open=false
	progress=""
	say(notice)

func cancel_target() -> void:
	# DivinePowers normally clears a target on speed changes. A preview hold
	# only changes the clock. External cancellations must still work.
	if not retaining_aim: super.cancel_target()

func review_speed(speed: String) -> void:
	retaining_aim=true
	set_speed(speed)
	retaining_aim=false

func hold_review() -> void:
	var speed: String = coordinator.runner.status().speed
	if speed!="Pause":
		held=speed
		review_speed("Pause")

func interrupt() -> void:
	if power!="": cancel_mode()

func cancel_mode() -> void:
	mode=Mode.CANCEL
	if held!="": review_speed(held)
	held=""
	modal=""
	view_open=false
	pending={}
	source=0
	selected=-1
	power=""
	target=null
	problem=""
	has_point=false
	selection.clear()
	cluster.clear()
	hud.page=0
	hint=""
	feedback=""
	result={}
	fx.clear(fx.aim)
	valley.focus(-1)
	mode=Mode.NAVIGATE
	refresh_ui()
	attention.queue_redraw()

func action(key: String) -> void:
	if busy or checkpoint_worker:
		if key not in ["camera","home","in","out","left","right","close"]: return
	if modal and key not in preferences and key not in ["close","help","replay"]: return
	if key in LABELS:
		cancel_mode()
		power=key
		mode=Mode.AIM
		left=false
		markers()
	elif key in ["Pause","1x","Fast"]:
		held=""
		interrupt()
		set_speed(key)
	elif key in preferences:
		if key=="sensitivity":
			preferences.sensitivity=1.5 if preferences.sensitivity==1.0 else 0.6 if preferences.sensitivity>1 else 1.0
		else: preferences[key]=not preferences[key]
		if not preferences.hints: hint=""
		apply_preferences()
	else:
		match key:
			"close","cancel","dismiss": cancel_mode()
			"help":
				var opening := modal==""
				cancel_mode()
				if opening:
					modal="controls"
					mode=Mode.MODAL
			"replay":
				if modal=="replay":
					_replay()
					return
				modal="replay"
			"confirm": confirm()
			"side": left=not left
			"more": hud.page=(hud.page+1)%hud.pages
			"next":
				var index := cluster.find(selection.selected_id())
				inspect_entity(cluster[(index+1)%cluster.size()])
			"lens":
				cancel_mode()
				home_view()
				inspect_field(field_index)
			"camera":
				var show_pad := not view_open
				cancel_mode()
				view_open=show_pad
			"home": home_view()
			"in","out": camera_controller.zoom_by(0.8 if key=="in" else 1.25)
			"left","right": camera_controller.rotate_by(-0.35 if key=="left" else 0.35)
	rebuild()
	attention.queue_redraw()

func ground(p: Vector2) -> Variant:
	return Plane(Vector3.UP,0.2).intersects_ray(camera.project_ray_origin(p),camera.project_ray_normal(p))

func candidates(p: Vector2, kind: String) -> Array:
	var rows := []
	var allowed := {}
	if kind=="heal":
		for v: Dictionary in coordinator.display().world.villagers:
			if v.alive and v.health.acute_urgency_bps>0 and not session.preview_power("heal",v.id).has("error"): allowed[v.id]=true
	if kind=="move":
		for o: Dictionary in coordinator.display().world.spatial.objects:
			if o.movable: allowed[o.entity_id]=true
	for item: Dictionary in selection.projected_candidates(world.pool(),camera):
		if kind!="" and not allowed.has(item.entity_id): continue
		var d: float = p.distance_squared_to(item.screen)
		if kind=="heal":
			var cross := camera.unproject_position(world.pool().visual_position(item.entity_id)+Vector3.UP*4)
			d=minf(d,p.distance_squared_to(cross))
		if d<=selection.hit_radius*selection.hit_radius: rows.append({"id":item.entity_id,"d":d})
	rows.sort_custom(func(a,b):return a.id<b.id if a.d==b.d else a.d<b.d)
	return rows.map(func(row):return row.id)

func nearest(p: Vector2, kind: String) -> int:
	var ids := candidates(p,kind)
	return 0 if ids.is_empty() else ids[0]

func inspect_entity(id: int) -> void:
	var p := camera.unproject_position(world.pool().visual_position(id)+Vector3.UP*1.5)
	selection.resolve(p,[{"entity_id":id,"screen":p,"visible":true}])
	left=p.x>usable_area().get_center().x
	mode=Mode.INSPECT
	hud.page=0
	refresh_ui()

func inspect_field(plot: int) -> void:
	selected=plot
	valley.focus(plot)
	var center: Vector2i = Fields.CENTRES[plot]*Fields.CELL
	left=camera.unproject_position(Vector3(center.x,0,center.y)).x>usable_area().get_center().x
	mode=Mode.INSPECT
	rebuild()

func tap_world(p: Vector2) -> void:
	if busy or checkpoint_worker or modal: return
	if power=="":
		var free := mode==Mode.NAVIGATE and not view_open
		cancel_mode()
		var at: Variant = ground(p)
		cluster=candidates(p,"")
		if not cluster.is_empty(): inspect_entity(cluster[0])
		elif at!=null and fields.plot_at(at)>=0: inspect_field(fields.plot_at(at))
		elif free: suggest("inspect","Tap a villager to see what they’re doing.")
		rebuild()
		return
	if power=="move" and source==0:
		source=nearest(p,"move")
		problem="" if source else "Choose a movable stone."
		mode=Mode.DESTINATION if source else Mode.AIM
		left=p.x>usable_area().get_center().x
		has_point=not source
		preview_point=p
		markers()
		rebuild()
		return
	preview_at(p)

func drag_stone(id: int, p: Vector2, release: bool) -> void:
	source=id
	preview_at(p,not release)

func preview_at(p: Vector2, dragging := false) -> void:
	var at: Variant = ground(p)
	if at==null:
		cancel_mode()
		return
	place=at
	preview_point=p
	has_point=true
	selected=-1
	left=p.x>usable_area().get_center().x
	hud.page=0
	match power:
		"rain","growth":
			selected=fields.plot_at(at)
			target=selected
		"heal": target=nearest(p,"heal")
		"sign","move":
			target={"x_cm":floori(at.x*100),"z_cm":floori(at.z*100)}
			if power=="move": target.entity_id=source
	var quote: Dictionary = session.preview_power(power,target)
	problem=quote.get("error","")
	pending={} if problem else quote
	if dragging:
		hold_review()
		mode=Mode.DRAG
	elif not pending.is_empty():
		mode=Mode.CONFIRM
		hold_review()
	else:
		mode=Mode.DESTINATION if source else Mode.AIM
		if held!="":
			review_speed(held)
			held=""
	markers()
	rebuild()
	attention.queue_redraw()

func confirm() -> void:
	if busy or checkpoint_worker or mode!=Mode.CONFIRM or pending.is_empty(): return
	var request := pending
	var side := left
	var receipt: Dictionary = session.cast_power(request)
	cancel_mode()
	left=side
	if not receipt.ok:
		if refresh(): _sync()
		say("No cast. "+receipt.error)
		return
	result=receipt.event
	if not refresh():
		set_speed("Pause")
		say("Cast complete. View unavailable.")
		return
	_sync()
	if not preferences.reduced: fx.play(result,world.pool(),fields.cells)
	var copy := ""
	match request.power:
		"rain": copy="Rain reached %d beds at %s." % [result.facts.cells.size(),Fields.NAMES[request.target]]
		"growth": copy="%d beds grew at %s." % [request.beds.size(),Fields.NAMES[request.target]]
		"move": copy="Stone %d moved." % request.target.entity_id
		"heal": copy="Villager %d recovered." % request.target
		"sign": copy="A light appeared for %d seconds." % Targets.SIGN_TICKS
	say(copy+"  −%d reserve" % request.cost)

func guide() -> String:
	match power:
		"rain": return "Tap a field to wet its soil."
		"growth": return "Tap recovering crops."
		"heal": return "Tap a villager marked with a cross."
		"sign": return "Tap land to place a light."
		"move": return "Drag a stone or tap one to lift it." if not source else "Tap open ground inside the circle."
	return ""

func forecast() -> String:
	match power:
		"rain": return "%s · Water %d beds." % [Fields.NAMES[selected],pending.beds.size()]
		"growth": return "Advance %d recovering beds." % pending.beds.size()
		"heal": return "Treat Villager %d’s minor injury." % target
		"move": return "Place stone %d here." % source
		"sign": return "Light this spot for %d seconds." % Targets.SIGN_TICKS
	return ""

func power_card(status: Dictionary) -> Dictionary:
	var wait: int = status[power]
	var availability := "Ready"
	if wait>0: availability="Ready in %d s" % wait
	if wait<0: availability="Low reserve"
	var copy := availability+"  ·  Cost "+str(Spell.COST[power])+"\n"
	if fields.reserve<Spell.COST[power]:
		for key: String in status:
			if status[key]==0:
				copy+="Affordable · "+LABELS[key]+"\n"
				break
	var valid := mode==Mode.CONFIRM and not pending.is_empty()
	if problem: copy+="×  "+problem
	elif mode==Mode.DRAG: copy+="Release to preview. No cost yet."
	elif valid: copy+=forecast()
	else: copy+=guide()
	if problem and preferences.hints: copy+="\nTry again or cancel."
	var actions := {"cancel":"Cancel"}
	if valid: actions.confirm="Confirm"
	elif mode!=Mode.DRAG: actions.side="Swap side"
	return {"title":LABELS[power],"copy":copy,"left":left,"valid":valid,"invalid":problem!="","actions":actions}

func inspection_card() -> Dictionary:
	var d := {"left":left,"valid":false,"invalid":false,"actions":{"close":"Close"}}
	if selected>=0:
		var info: Dictionary = fields.summary(selected)
		d.title=Fields.NAMES[selected]
		d.copy="Soil moisture  %d%%\n%d healthy  ·  %d bent\n%d recovering  ·  %d lost" % [
			info.water,info.healthy,info.stressed,info.recovering,info.damaged]
		if info.damaged: d.copy+="\nLost beds cannot recover."
		elif info.stressed: d.copy+="\nThe soil is drying out."
		return d
	d.title=details.label
	if details.kind=="villager":
		d.copy=details.activity+"\nHousehold %d  ·  Health %s\nHunger %s  ·  Fatigue %s" % [
			details.household_id,details.health.to_lower(),details.cues[0].cue.to_lower(),details.cues[1].cue.to_lower()]
		if details.evidence.title!="No story yet":
			d.copy+="\n"+details.evidence.title+"\n"+details.evidence.line
			for line in details.judgment.split("\n"):
				if line.begins_with("Basis") or line.begins_with("Later"): d.copy+="\n"+line
	else: d.copy=details.get("history","A loose stone in the meadow.")
	if cluster.size()>1: d.actions.next="Next"
	return d

func rebuild() -> void:
	if not enabled: return
	var status: Dictionary = coordinator.runner.status()
	var time: String = {"Pause":"Paused","1x":"Playing","Fast":"Fast"}[status.speed]
	if held: time="Aim held"
	if status.catching_up and status.speed!="Pause": time="Catching up"
	if status.error or coordinator.last_error: time="Time error"
	var state := {"time":time,"speed":status.speed,"elapsed":"%d s" % fields.tick,"reserve":"%d / %d" % [fields.reserve,Spell.POWER_RESERVE],
		"counts":counts,"powers":{},"large":preferences.large,"power":power,"camera":view_open,"modal":modal,"left":left}
	state.busy=busy
	state.progress=progress
	state.labels=LABELS
	state.costs=Spell.COST
	if fields.tick>=Spell.DRY_END:
		state.elapsed="After the drought  ·  +%d s" % (fields.tick-Spell.DRY_END)
	else:
		state.elapsed="Dry spell  ·  %d s left" % (Spell.DRY_END-fields.tick)
	state.queued="Queued %d s" % int(status.pending_ticks) if status.catching_up else ""
	for key: String in LABELS:
		var wait: int = maxi(0,fields.divine.ready[key]-fields.tick)
		state.powers[key]=wait if wait else -1 if fields.reserve<Spell.COST[key] else 0
	field_index=0
	var info: Dictionary = fields.summary(0)
	for i in [1,2]:
		var other: Dictionary = fields.summary(i)
		if other.stressed>info.stressed:
			info=other
			field_index=i
	state.field=Fields.NAMES[field_index]
	state.soil="%d%% moisture" % info.water
	if info.stressed: state.soil="%d wilting" % info.stressed
	elif info.recovering: state.soil="%d recovering" % info.recovering
	elif info.damaged: state.soil="%d lost" % info.damaged
	if response.get("harvest",{}):
		state.field="Harvest"
		state.soil="%d / 27 survived" % total(response.harvest)
	if modal:
		state.menu={"hints":"Hints "+("on" if preferences.hints else "off"),
			"reduced":"Motion "+("low" if preferences.reduced else "full"),
			"large":"Text "+("large" if preferences.large else "normal"),
			"locked":"Orbit "+("locked" if preferences.locked else "free"),
			"sensitivity":"Pan %.1f×" % preferences.sensitivity,
			"replay":"Restart now?" if modal=="replay" else "Replay"}
	elif power: state.detail=power_card(state.powers)
	elif mode==Mode.INSPECT and (selected>=0 or not details.is_empty()): state.detail=inspection_card()
	elif busy: state.message=progress
	elif feedback!="": state.message=feedback
	elif hint!="": state.message=hint
	hud.layout(usable_area(),state)

func _draw_attention() -> void:
	if not preferences.reduced: super._draw_attention()
	if not enabled: return
	if mode==Mode.NAVIGATE and not feedback and not view_open and fields.summary(field_index).stressed:
		# Match the crop readout to its existing plot flag.
		var plot: Vector2i = Fields.CENTRES[field_index]*Fields.CELL
		var flag := camera.unproject_position(Vector3(plot.x-7.9,3.4,plot.y+7.7))
		attention.draw_circle(flag,14,Hud.INK)
		attention.draw_texture_rect(hud.icons.lens,Rect2(flag-Vector2(10,10),Vector2(20,20)),false,Hud.GOLD)
	if mode==Mode.INSPECT and _ring.visible:
		var mark := camera.unproject_position(_ring.position+Vector3.UP*1.5)
		attention.draw_arc(mark,16,0,TAU,32,Hud.INK,5,true)
		attention.draw_arc(mark,16,0,TAU,32,Hud.GOLD,2.5,true)
	if power=="move" and source and has_point:
		var from := camera.unproject_position(world.pool().visual_position(source)+Vector3.UP)
		attention.draw_line(from,preview_point,Color("142e32"),6,true)
		attention.draw_dashed_line(from,preview_point,Hud.GOLD,3,8)
	if has_point:
		var p := preview_point
		attention.draw_circle(p,16,Hud.INK)
		attention.draw_arc(p,16,0,TAU,28,Hud.WARN if problem else Hud.SEA,2,true)
		if problem:
			for sign_x in [-1,1]:
				var leg := Vector2(sign_x*7,7)
				attention.draw_line(p-leg,p+leg,Hud.WARN,3,true)
		else:
			attention.draw_polyline(PackedVector2Array([p+Vector2(-8,0),p+Vector2(-2,6),p+Vector2(9,-6)]),Hud.SEA,3,true)
	elif feedback and result and preferences.reduced:
		var center := camera.unproject_position(FX.point(result.location))
		attention.draw_circle(center,19,Hud.INK)
		attention.draw_texture_rect(hud.icons[result.initiating_command],Rect2(center-Vector2(12,12),Vector2(24,24)),false,Hud.SEA)
