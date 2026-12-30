extends Node3D
## G1 only. Isolated camera and cosmetic playback, no session or game clock.
const CameraController = preload("res://presentation/interaction/camera_controller.gd")
const Grove = preload("grove.gd")
const Walker = preload("walker.gd")
const Pigment = preload("pigment.gdshader")
const FOCUS := Vector3(-10, 0, -7)
const YAW := 0.12
const PLAY := 66.0
const CLOSE := 25.6
const SUN := Vector3(-53, -28, 0)

var camera := Camera3D.new()
var controller := CameraController.new(camera)
const Light = preload("atelier/light.gd")
var paints: Array[ShaderMaterial] = []
var hour := 0
var sun := DirectionalLight3D.new()
var looks: Array[Node3D] = []
var river_materials: Array[ShaderMaterial] = []
var texture: ImageTexture
var choice := 0
var elapsed := 0.0
var orbit := false
var frozen := false

func set_hour(index: int) -> void:
	hour = posmod(index,3)
	Light.apply(sun,paints,hour)

func _ready() -> void:
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	# Keep the visible plane of the island inside a tight depth interval.
	# The default key has no shadow map.
	camera.near = 309
	camera.far = 470
	camera.current = true
	controller.configure({"width_cm":16000, "depth_cm":16000})
	# This small study only has scenery around the home view.
	controller._maximum = PLAY
	add_child(sun)
	sun.rotation_degrees = SUN
	sun.light_energy = 1.18
	sun.light_color = Color(1.0,0.93,0.8)
	sun.shadow_enabled = false
	sun.shadow_opacity = 0.94
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.directional_shadow_max_distance = 470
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
	# Keep both versions resident so a paused switch never has to regenerate terrain.
	for i in 2:
		var grove := Grove.new()
		grove.name = "Watercolour" if i else "Miniature"
		add_child(grove)
		grove.position = FOCUS
		looks.append(grove)
		var stream := _surface(i==1)
		stream.set_shader_parameter("stream",true)
		river_materials.append(stream)
		grove.build(_surface(i==1),stream,i==1)
		var fabric := _surface(i==1)
		fabric.set_shader_parameter("cloth",true)
		for role in ["Forester","Porter"]:
			var walker := Walker.new()
			walker.name = role
			grove.add_child(walker)
			walker.build(fabric,i==1,role=="Porter")
	set_look(0)
	home(PLAY)
	pose(0.0)

func _surface(painted: bool) -> ShaderMaterial:
	var surface := ShaderMaterial.new()
	surface.shader = Pigment
	surface.set_shader_parameter("painted",painted)
	surface.set_shader_parameter("pigment",texture)
	paints.append(surface)
	return surface

func home(size: float) -> void:
	controller._focus = FOCUS
	controller._yaw = YAW
	controller._zoom = size
	controller.sync_camera()
	orbit = false
	looks[choice].trim(camera)

func set_look(index: int) -> void:
	choice = index
	for i in looks.size():
		looks[i].visible = i == index
	get_window().title = "Willow Bend   ·   %s    |    M  People    K  Light    S  Temple    V  Village    B  Build    L  Labor    1 / 2  Look    C  Zoom    O  Orbit    Space  Hold    R  Reset" % looks[index].name
	pose(elapsed)

func pose(seconds: float) -> void:
	elapsed = seconds
	river_materials[choice].set_shader_parameter("seconds",seconds)
	looks[choice].get_node("Forester").pose(seconds)
	looks[choice].get_node("Porter").pose(seconds)
	Light.contacts(looks[choice].ground.material,looks[choice].get_node("Forester"),looks[choice].get_node("Porter"))
	if orbit:
		controller._yaw = YAW + 0.71 * sin(TAU * seconds / 27.0)
		controller.sync_camera()
	looks[choice].trim(camera)

func _process(delta: float) -> void:
	if not frozen:
		pose(elapsed + delta)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_1: set_look(0)
			KEY_2: set_look(1)
			KEY_L: get_tree().change_scene_to_file("res://prototypes/eod_visual/labor.tscn")
			KEY_B: get_tree().change_scene_to_file("res://prototypes/eod_visual/construction.tscn")
			KEY_V: get_tree().change_scene_to_file("res://prototypes/eod_visual/village.tscn")
			KEY_M: get_tree().change_scene_to_file("res://prototypes/eod_visual/atelier/river.tscn")
			KEY_S: get_tree().change_scene_to_file("res://prototypes/eod_visual/sanctuary.tscn")
			KEY_K: set_hour(hour+1)
			KEY_SPACE: frozen = not frozen
			KEY_C: home(CLOSE if camera.size > CLOSE+0.01 else PLAY)
			KEY_O: orbit = not orbit
			KEY_R:
				home(PLAY)
				pose(0.0)
	else:
		controller.handle(event)
		var focus := controller._focus
		controller._focus = FOCUS + (focus - FOCUS).limit_length(10.0)
		if focus != controller._focus:
			controller.sync_camera()
		looks[choice].trim(camera)
