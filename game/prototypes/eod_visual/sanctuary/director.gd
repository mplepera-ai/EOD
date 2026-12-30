extends Node3D
## Read-only study. A camera or weather change never advances the gallery.
const Exhibit = preload("exhibit.gd")
const Grounds = preload("grounds.gd")
const Crowd = preload("../village/crowd.gd")
const Camera = preload("res://presentation/interaction/camera_controller.gd")
const Ink = preload("../village/daylight.gdshader")
const Building = preload("architecture.gd")
const Strip = preload("strip.gd")
const EYES := [
	[Vector3(-34,3.125,-1.67),16.5,3.951,0.562],
	[Vector3(-3,0,-0.6),66.0,PI-0.12,1.25],
	[Vector3(-34,3.086,-1.93),14.63,2.905,0.437],
	[Vector3(-33.65,0,-3.63),22.4,PI,25.0]
]
var camera := Camera3D.new()
var controller := Camera.new(camera)
var site := Building.new()
var land := Grounds.new()
var village := Grounds.Hamlet.new()
var people := Crowd.new()
var hud := Strip.new()
var paints: Array[ShaderMaterial] = []
var clock := 31.5
var stage := Exhibit.QUIET
var frozen := false
var evening := false
var hour := 0
var cut := false
var history := false
var orbit := false
var lens := 0
var pitch := 0.51
var fixed_poses: Array[Transform3D] = []
var clothing := PackedColorArray()

func _ready() -> void:
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 237
	camera.far = 556
	camera.current = true
	controller.configure({"width_cm":16000,"depth_cm":16000})
	controller._minimum = 6.8
	controller._maximum = 66
	get_viewport().msaa_3d = Viewport.MSAA_2X
	for layer in 6:
		var paint := ShaderMaterial.new()
		paint.shader = Ink
		paint.set_shader_parameter("layer",layer)
		paints.append(paint)
	var layout := Grounds.clearing()
	add_child(land)
	land.build(layout,paints)
	add_child(village)
	village.build(layout,paints)
	village.drops.hide()
	add_child(people)
	people.build(paints[4])
	people.sample(31.5,false)
	# Static G4 background sample. Keep the same scale as the R4 slots.
	for i in Crowd.COUNT:
		var base := people.multimesh.get_instance_transform(i)
		fixed_poses.append(Transform3D(base.basis.scaled(Vector3.ONE*0.61),people.positions[i]))
		var data := people.multimesh.get_instance_custom_data(i)
		clothing.append(Color(data.r,0,data.b,data.a))
	add_child(site)
	site.build(paints,people.close)
	add_child(hud)
	hud.bind(self)
	get_viewport().size_changed.connect(sync)
	get_window().title = "Stone clearing   ·   Left / Right   Stages     C  Camera     I  Stones     P  Plan     X  Roof     O  Orbit     K  Light     H  Hide     Tab  Back"
	preset(0)
	present(stage)
	light(false)
	pose(clock)

func view(p: Vector3, height: float, yaw: float, ratio: float) -> void:
	controller._focus = p
	controller._zoom = height
	controller._yaw = yaw
	pitch = ratio
	sync()

func sync() -> void:
	controller.sync_camera()
	var yaw: float = controller._yaw
	var aim: Vector3 = controller._focus
	camera.position = aim+Vector3(sin(yaw),pitch,cos(yaw)).normalized()*385
	camera.look_at(aim)
	site.detail(camera.size>=32,people.wide if camera.size>=32 else people.close)
	if land.trim(camera)>=0:
		var n := 0
		var local := camera.global_transform.affine_inverse()
		var rect := get_viewport().get_visible_rect().size
		var half := camera.size*0.5*Vector2(rect.x/maxf(1,rect.y),1)
		for i in fixed_poses.size():
			var q := local*(fixed_poses[i].origin+Vector3.UP*0.84)
			if absf(q.x)<half.x+1.4 and absf(q.y)<half.y+1.4:
				people.multimesh.set_instance_transform(n,fixed_poses[i])
				people.multimesh.set_instance_custom_data(n,clothing[i])
				n += 1
		people.multimesh.visible_instance_count = n
	hud.queue_redraw()

func preset(i: int) -> void:
	orbit = false
	lens = i
	var params: Array = EYES[i]
	view(params[0],params[1],params[2],params[3])
	present(stage)

func present(i: int) -> void:
	stage = clampi(i,0,Exhibit.STAGES.size()-1)
	site.display(stage,cut or history or lens==3)
	for mat in paints:
		mat.set_shader_parameter("eaves",float(site.sections.Joinery.visible))
		mat.set_shader_parameter("hall",Vector2(site.hall.x,site.hall.z))
	hud.queue_redraw()

func set_hour(index: int) -> void:
	hour = posmod(index,3)
	light(hour>0)

func light(late: bool) -> void:
	evening = late
	hour = maxi(hour,1) if late else 0
	for mat in paints:
		mat.set_shader_parameter("dusk",float(late))
		mat.set_shader_parameter("night",float(hour==2))
	hud.queue_redraw()

func pose(time: float) -> void:
	clock = time
	village.wheel.rotation.z = -time*0.38
	for mat in paints:
		mat.set_shader_parameter("seconds",time)

func _process(delta: float) -> void:
	if not frozen:
		pose(clock+delta)
		if orbit:
			controller._yaw += delta*0.18
			sync()

func stones() -> void:
	history = not history
	present(stage)

func command(code: Key) -> void:
	match code:
		KEY_1: present(0)
		KEY_2: present(2)
		KEY_3: present(8)
		KEY_4: present(Exhibit.QUIET)
		KEY_5: present(Exhibit.GROUP)
		KEY_LEFT: present(stage-1)
		KEY_RIGHT: present(stage+1)
		KEY_C: preset((lens+1)%3)
		KEY_P: preset(0 if lens==3 else 3)
		KEY_HOME:
			history = false
			cut = false
			preset(0)
		KEY_X:
			history = false
			cut = not cut
			present(stage)
		KEY_I: stones()
		KEY_O:
			if not orbit:
				preset(0)
				pitch = 0.89
			orbit = not orbit
		KEY_K: set_hour(hour+1)
		KEY_D: light(not evening)
		KEY_H: hud.visible = not hud.visible
		KEY_SPACE: frozen = not frozen
		KEY_TAB: get_tree().change_scene_to_file("res://prototypes/eod_visual/showcase.tscn")
	hud.queue_redraw()

func tap(q: Vector2) -> void:
	if hud.visible and hud.activate(q):
		return
	var center := camera.unproject_position(site.stone+Vector3.UP*1.18)
	if q.distance_to(center)<maxf(14,2.0*get_viewport().get_visible_rect().size.y/camera.size):
		stones()
	elif history:
		stones()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey:
		if event.pressed and not event.echo:
			command(event.keycode)
		return
	var point: Variant = controller.handle(event)
	if event is InputEventScreenDrag or event is InputEventMouseMotion and event.button_mask:
		orbit = false
	sync()
	if point is Vector2:
		tap(point)
