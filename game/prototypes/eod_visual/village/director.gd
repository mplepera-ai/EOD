extends Node3D
## G4. An isolated, seekable presentation. No autoloads or simulation writes.
const Camera = preload("res://presentation/interaction/camera_controller.gd")
const Commons = preload("commons.gd")
const Land = preload("land.gd")
const Settlement = preload("settlement.gd")
const Crowd = preload("crowd.gd")
const Ink = preload("daylight.gdshader")
const Overlay = preload("overlay.gd")
const START := 31.5
const WIDE := 66.0
const CLOSE := 25.6
const ANGLE := 0.12
const REFERENCE_HEIGHT := 360.0
const PICK_RADIUS := 12.5 # Include half a reference pixel for rounded pointer positions.
const REPEAT_RADIUS := 6.0
var camera := Camera3D.new()
var controller := Camera.new(camera)
var layout := Commons.new()
var land := Land.new()
var village := Settlement.new()
var people := Crowd.new()
var ui := Overlay.new()
var paints: Array[ShaderMaterial] = []
var clock := START
var frozen := false
var evening := false
var hour := 0
var wet := false
var inspect := false
var field := 0
var selected := -1
var place := -1
var prior_tap := Vector2(-100,-100)
var tap_cycle: Array[int] = []
var _tap_view: Dictionary

func _ready() -> void:
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 201
	camera.far = 571
	camera.current = true
	controller.configure({"width_cm":16000,"depth_cm":16000})
	controller._minimum = 19.2
	controller._maximum = WIDE
	get_viewport().msaa_3d = Viewport.MSAA_2X
	for layer in 6:
		var paint := ShaderMaterial.new()
		paint.shader = Ink
		paint.set_shader_parameter("layer",layer)
		paints.append(paint)
	add_child(land)
	land.build(layout,paints)
	add_child(village)
	village.build(layout,paints)
	add_child(people)
	people.build(paints[4])
	people.camera = camera
	add_child(ui)
	ui.bind(self)
	get_window().title = "Willow Bend   ·   Replay      C  Zoom    K  Light    R  Rain    P  Paths    1–3  Plot    N  Next    Space  Pause    H  HUD    Tab  Back"
	get_viewport().size_changed.connect(_resized)
	view(Vector3.ZERO,WIDE)
	weather(false,false)
	sample(START)

func set_hour(index: int) -> void:
	hour = posmod(index,3)
	weather(hour>0,wet)

func weather(late: bool, raining: bool) -> void:
	evening = late
	hour = maxi(hour,1) if late else 0
	wet = raining
	var p: Vector3 = layout.plots[field]
	village.drops.visible = wet
	village.drops.position = p
	for mat in paints:
		mat.set_shader_parameter("dusk",float(late))
		mat.set_shader_parameter("night",float(hour==2))
		mat.set_shader_parameter("rain",float(wet))
		mat.set_shader_parameter("target",Vector2(p.x,p.z))
	ui.queue_redraw()

func view(p: Vector3, height: float, yaw := ANGLE) -> void:
	controller._focus = p
	controller._zoom = height
	controller._yaw = yaw
	_sync_view()

func _resized() -> void:
	controller.cancel_gesture()
	tap_cycle.clear()
	_sync_view()

func _sync_view() -> void:
	# Keep the complete replay within reach even at the tightest zoom.
	var limit := lerpf(43,8,inverse_lerp(19.2,WIDE,controller._zoom))
	controller._focus.x = clampf(controller._focus.x,-limit,limit)
	controller._focus.z = clampf(controller._focus.z,-limit,limit)
	controller.sync_camera()
	if not tap_cycle.is_empty() and controller.state()!=_tap_view:
		tap_cycle.clear()
	land.trim(camera)
	if people.multimesh and (camera.size<40 or people.precise):
		people.sample(clock,camera.size<40)
	ui.queue_redraw()

func sample(t: float) -> void:
	clock = clampf(t,0,Crowd.LAST)
	people.sample(clock,camera.size<40)
	# Keep the selected identity as the replay moves, but retire the group
	# once any member leaves the original hit area.
	for actor in tap_cycle:
		if actor_pixel(actor).distance_to(prior_tap)>pick_radius():
			tap_cycle.clear()
			break
	village.wheel.rotation.z = -clock*0.38
	for mat in paints:
		mat.set_shader_parameter("seconds",clock)
	if ui.visible:
		ui.queue_redraw()

func _process(delta: float) -> void:
	if not frozen:
		sample(clock+delta)
		frozen = clock>=Crowd.LAST

func ground(pixel: Vector2) -> Vector3:
	var origin := camera.project_ray_origin(pixel)
	var direction := camera.project_ray_normal(pixel)
	return origin-direction*(origin.y/direction.y)

func actor_pixel(index: int) -> Vector2:
	return camera.unproject_position(people.positions[index]+Vector3.UP*1.36)

func pick_radius() -> float:
	# The orthographic camera keeps height. Both the pointer and projected
	# actors use viewport pixels, independent of the 3D rendering scale.
	var height := get_viewport().get_visible_rect().size.y
	return height*maxf(PICK_RADIUS/REFERENCE_HEIGHT,1.07/camera.size)

func candidates(pixel: Vector2) -> Array[int]:
	var near: Array[int] = []
	var radius := pick_radius()
	for i in Crowd.COUNT:
		if actor_pixel(i).distance_to(pixel)<=radius:
			near.append(i)
	near.sort_custom(func(a: int,b: int) -> bool:
		var x := actor_pixel(a).distance_squared_to(pixel)
		var y := actor_pixel(b).distance_squared_to(pixel)
		return a<b if x==y else x<y)
	return near

func tap(pixel: Vector2) -> void:
	# Anchor the whole cycle to the first tap. Small pointer variations
	# must not shift the center, reorder the group or change the label.
	var tolerance := REPEAT_RADIUS*get_viewport().get_visible_rect().size.y/REFERENCE_HEIGHT
	var next := 0
	if tap_cycle.size()>1 and selected in tap_cycle and pixel.distance_to(prior_tap)<tolerance:
		next = (tap_cycle.find(selected)+1)%tap_cycle.size()
	else:
		prior_tap = pixel
		tap_cycle = candidates(pixel)
		_tap_view = controller.state()
	if not tap_cycle.is_empty():
		selected = tap_cycle[next]
		place = -1
	else:
		selected = -1
		place = layout.pick(ground(pixel))
		if place==-1:
			# Roof pick handles pitched projections beyond the sill.
			for i in range(3,13):
				var point := ground(pixel)+camera.global_basis.z*(3.1/camera.global_basis.z.y)
				if layout.pick(point)==i:
					place = i
					break
		if place in [0,1,2]:
			field = place
			weather(evening,wet)
	ui.queue_redraw()

func command(key: Key) -> void:
	if key in [KEY_1,KEY_2,KEY_3,KEY_N,KEY_HOME,KEY_ESCAPE]:
		tap_cycle.clear()
	match key:
		KEY_SPACE:
			if clock>=Crowd.LAST:
				sample(0)
			frozen = not frozen
		KEY_LEFT, KEY_RIGHT:
			frozen = true
			sample(clock+(-0.25 if key==KEY_LEFT else 0.25))
		KEY_1, KEY_2, KEY_3:
			field = key-KEY_1
			place = field
			selected = -1
			view(layout.plots[field],CLOSE)
			weather(evening,wet)
		KEY_N:
			place = -1
			selected = (selected+1)%Crowd.COUNT
			view(people.positions[selected],CLOSE)
		KEY_C:
			if camera.size<40:
				view(Vector3.ZERO,WIDE)
			else:
				var p: Vector3 = people.positions[selected] if selected>=0 else layout.sites[place].p if place>=0 else Vector3(-20,0,-17)
				view(p,CLOSE)
		KEY_HOME:
			view(Vector3.ZERO,WIDE)
			selected = -1
			place = -1
		KEY_ESCAPE:
			selected = -1
			place = -1
		KEY_P: inspect = not inspect
		KEY_R: weather(evening,not wet)
		KEY_K: set_hour(hour+1)
		KEY_D: weather(not evening,wet)
		KEY_H: ui.visible = not ui.visible
		KEY_TAB: get_tree().change_scene_to_file("res://prototypes/eod_visual/showcase.tscn")
	ui.queue_redraw()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and (not event.echo or event.keycode in [KEY_RIGHT,KEY_LEFT]):
			command(event.keycode)
		return
	if event is InputEventMouseButton and event.device!=-1 and event.canceled:
		controller.cancel_gesture()
		return
	var point: Variant = controller.handle(event)
	_sync_view()
	if point is Vector2:
		var key := ui.button_at(point) if ui.visible else KEY_NONE
		if key!=KEY_NONE:
			command(key)
		else:
			tap(point)
