extends Node3D
## G2. Use D for the continuous delivery or 1..9,0 for a single action.
const Controller = preload("res://presentation/interaction/camera_controller.gd")
const Pigment = preload("../pigment.gdshader")
const Site = preload("worksite.gd")
const Delivery = preload("delivery.gd")
const Worker = preload("worker.gd")
const Block = preload("block.gd")
const Forms = preload("../forms.gd")
const FOCUS := Vector3(-10,0,-7)
const DURATION := [2.4,4.0,10.0,1.6,2.2,2.4,2.2,1.2,2.4,3.2]
var camera := Camera3D.new()
var controller := Controller.new(camera)
const Light = preload("../atelier/light.gd")
var paints: Array[ShaderMaterial] = []
var hour := 0
var sun := DirectionalLight3D.new()
var site := Site.new()
var delivery := Delivery.new()
var studio := Node3D.new()
var model := Worker.new()
var block := Block.new()
var bench := Block.new()
var model_floor: ShaderMaterial
var path: ShaderMaterial
var stream: ShaderMaterial
var texture: ImageTexture
var selected := -1
var view := 0
var clock := 0.0
var frozen := false

func set_hour(index: int) -> void:
	hour = posmod(index,3)
	Light.apply(sun,paints,hour)

func _ready() -> void:
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.current = true
	controller.configure({"width_cm":16000,"depth_cm":16000})
	add_child(sun)
	sun.rotation_degrees = Vector3(-53,-28,0)
	sun.light_color = Color(1,0.93,0.8)
	sun.light_energy = 1.18
	sun.shadow_enabled = false
	sun.shadow_opacity = 0.88
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 0.55
	get_viewport().msaa_3d = Viewport.MSAA_2X
	var noise := FastNoiseLite.new()
	noise.seed = 306
	noise.frequency = 0.036
	noise.fractal_octaves = 4
	var paper := noise.get_seamless_image(512,512)
	paper.generate_mipmaps()
	texture = ImageTexture.create_from_image(paper)
	var wood := _paint()
	var fabric := _paint()
	fabric.set_shader_parameter("cloth",true)
	stream = _paint(true)
	stream.set_shader_parameter("stream",true)
	add_child(site)
	site.position = FOCUS
	path = _paint(true)
	site.hybrid(path,stream,wood)
	site.add_child(delivery)
	delivery.build(fabric,wood)
	add_child(studio)
	studio.add_child(model)
	model.build(fabric)
	studio.add_child(block)
	block.build(wood,false)
	studio.add_child(bench)
	bench.build(wood,true)
	_studio_floor()
	select(-1)

func _paint(soft := false) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = Pigment
	material.set_shader_parameter("painted",soft)
	material.set_shader_parameter("pigment",texture)
	paints.append(material)
	return material

func _studio_floor() -> void:
	model_floor = _paint()
	var g := Forms.new(model_floor,false)
	g.box(Vector3(0,-0.11,0),Vector3(55,0.212,55),Color("729c8b"))
	for side: int in [-1,1]:
		for j in range(-7,22):
			g.box(Vector3(side*1.14,0,j*0.5),Vector3(0.146 if j%2==0 else 0.068,0.01,0.022),Color("c8d7ad"))
	g.finish(studio,"HalfMetreMarks")

func select(index: int) -> void:
	selected = index
	studio.visible = index>=0
	site.visible = index<0
	frozen = false
	view = 0
	sample(0.0)
	_title()

func _title() -> void:
	var title: String = "Delivery" if selected<0 else Worker.ACTIONS[selected].capitalize()
	get_window().title = "Willow Bend    /    %s      ·      D  Delivery     1–0  Actions     C  Camera     Space  Pause     ← →  Step     R  Replay     K  Light    Tab  Looks" % title

func _lens(focus: Vector3, offset: Vector3, height: float) -> void:
	camera.near = 2.0
	camera.far = 66
	sun.directional_shadow_max_distance = 66
	camera.size = height
	camera.position = focus + offset.normalized()*32.0
	camera.look_at(focus)

func sample(t: float) -> void:
	if selected>=0:
		_sample_action(t)
		return
	clock = clampf(t,0,Delivery.END)
	delivery.sample(clock)
	Light.contacts(path,delivery.forester,delivery.porter)
	Light.props(path,delivery.porter,delivery.block,null)
	stream.set_shader_parameter("seconds",clock)
	if view==0:
		# Keep the chopping block and the approaching worker together, then
		# travel with the load to the threshold. Sampling backwards is identical.
		var move := smoothstep(2.35,6.8,clock)
		var center := Vector3(-10.57,1.22,1.07).lerp(Vector3(-8.1,1.16,2.2),move)
		center += Delivery.FORWARD * delivery.loaded.at(clock-Delivery.DEPART)
		var yaw := 0.43+0.18*move-0.26*smoothstep(13.5,19.2,clock)
		_lens(FOCUS+center,Vector3(sin(yaw),lerpf(0.95,0.62,move),cos(yaw)),lerpf(8.4,5.9,move))
	else:
		camera.near = 309
		camera.far = 470
		sun.directional_shadow_max_distance = 470
		controller._focus = FOCUS
		controller._yaw = 0.12
		controller._zoom = 25.6 if view==1 else 66.0
		controller.sync_camera()
	site.trim(camera)

func _sample_action(t: float) -> void:
	clock = clampf(t,0,DURATION[selected])
	var action: StringName = Worker.ACTIONS[selected]
	var phase: float = clock/DURATION[selected]
	var track: RefCounted = delivery.loaded if selected==2 else delivery.empty
	var distance: float = track.at(clock) if selected in [1,2] else 0.0
	model.position = Vector3.BACK*distance
	model.pose(action,phase,distance,track.length)
	Light.contacts(model_floor,model)
	block.visible = action==&"chop"
	bench.visible = action==&"hammer"
	Light.props(model_floor,model,block,bench)
	if block.visible:
		block.strike(phase)
	var aim := model.position + Vector3(0,1.46,0.49 if selected in [3,4,5,6,7] else 0.14)
	var bearing := [Vector3(-0.87,0.47,0.66),Vector3(-1,0.23,0),Vector3(0,0.32,1)]
	_lens(aim,bearing[view],4.33)

func _process(delta: float) -> void:
	if frozen:
		return
	var last: float = Delivery.END if selected<0 else DURATION[selected]
	if clock+delta>=last:
		if selected in [0,3,5,7,8,9]:
			sample(fposmod(clock+delta,last))
		else:
			sample(last)
			frozen = true
	else:
		sample(clock+delta)

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return
	if event.echo and event.keycode not in [KEY_LEFT,KEY_RIGHT]:
		return
	if event.keycode>=KEY_0 and event.keycode<=KEY_9:
		select((event.keycode-KEY_0+9)%10)
	match event.keycode:
		KEY_D: select(-1)
		KEY_TAB: get_tree().change_scene_to_file("res://prototypes/eod_visual/showcase.tscn")
		KEY_R:
			sample(0)
			frozen = false
		KEY_C:
			view = (view+1)%3
			sample(clock)
		KEY_K: set_hour(hour+1)
		KEY_SPACE: frozen = not frozen
		KEY_LEFT, KEY_RIGHT:
			frozen = true
			sample(clock+(1.0 if event.keycode==KEY_RIGHT else -1.0)/24.0)
