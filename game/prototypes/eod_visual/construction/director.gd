extends Node3D
## G3. A deterministic, read-only construction study.
const Bend = preload("bend.gd")
const Cottage = preload("cottage.gd")
const Yard = preload("yard.gd")
const Sequence = preload("sequence.gd")
const Wash = preload("wash.gdshader")
const Strip = preload("strip.gd")
const FOCUS := Vector3(0,2.684,0.48)
const EYE := Vector3(0.508,0.725,1)
var camera := Camera3D.new()
const Light = preload("../atelier/light.gd")
var paints: Array[ShaderMaterial] = []
var hour := 0
var sun := DirectionalLight3D.new()
var bend := Bend.new()
var home := Cottage.new()
var yard := Yard.new()
var ui := Strip.new()
var terrain := ShaderMaterial.new()
var clock := 0.0
var frozen := false
var overhead := false
var decorate := true
var extra := false
var state: Dictionary

func set_hour(index: int) -> void:
	hour = posmod(index,3)
	Light.apply(sun,paints,hour)

func _ready() -> void:
	add_child(camera)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.near = 1
	camera.far = 98
	camera.current = true
	add_child(sun)
	sun.rotation_degrees = Vector3(-52,-32,0)
	sun.light_color = Color(1,0.935,0.827)
	sun.light_energy = 1.17
	sun.shadow_opacity = 0.86
	sun.directional_shadow_max_distance = 98
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sun.shadow_bias = 0.035
	sun.shadow_normal_bias = 0.46
	terrain.shader = Wash
	var canopy := ShaderMaterial.new()
	canopy.shader = Wash
	var wood := ShaderMaterial.new()
	wood.shader = Wash
	terrain.set_shader_parameter("terrain",true)
	add_child(bend)
	bend.build(terrain,canopy,wood)
	add_child(home)
	home.build(wood)
	add_child(yard)
	var fabric: ShaderMaterial = wood.duplicate()
	fabric.set_shader_parameter("costume",true)
	yard.build(wood,fabric)
	paints = [terrain,wood,canopy,fabric]
	add_child(ui)
	ui.bind(self)
	quality(false)
	sample(0)

func quality(rich: bool) -> void:
	extra = rich
	sun.shadow_enabled = rich
	get_viewport().msaa_3d = Viewport.MSAA_4X if rich else Viewport.MSAA_2X
	get_window().title = "Willow Bend   /   First home     ·     %s     |     1–5  Stage     R  Film     Space  Pause     A  Access     F  Shadows     V  Decor     H  Labels     K  Light    Tab  Back" % ("Live shadows" if rich else "Painted shade")
	ui.queue_redraw()

func _look(aim: Vector3, bearing: Vector3, size: float) -> void:
	camera.size = size
	camera.position = aim+bearing.normalized()*45.0
	camera.look_at(aim)

func compose() -> void:
	if overhead:
		_look(Vector3(-3.5,0,1.56),Vector3(0,1,0.001),20.6)
	elif state.shot=="fell":
		var pos: Vector3 = Bend.TREES[state.cut-1]
		_look(pos+Vector3(-2.12,4.1,0),Vector3(-0.238,0.515,1),13.41)
	elif state.shot=="pile":
		_look(Vector3(-14.54,0.82,3.47),Vector3(0.138,1.08,1),10.94)
	elif state.shot=="haul":
		var pan := smoothstep(0.02,0.935,state.progress)
		var aim := yard.porter.position+Vector3(1.01,1.48,0)
		_look(aim,Vector3(0.43+pan*0.125,0.71,1),lerpf(7.72,10.89,pan))
	elif state.shot=="site":
		_look(Vector3(-2.52,1.2,3.97),Vector3(0.32,0.75,1),10.82)
	else:
		_look(FOCUS,EYE,15.86)

# This entry point does not consult the clock or advance the timeline.
func present(snapshot: Dictionary) -> void:
	state = snapshot.duplicate(true)
	var stage := Sequence.stage(state)
	home.show_stage(stage,decorate,int(state.get("course",3)))
	yard.apply(state,bend)
	terrain.set_shader_parameter("seconds",clock)
	terrain.set_shader_parameter("occupied",float(stage==4))
	terrain.set_shader_parameter("house",0.38 if stage==0 else 0.96)
	var p := yard.actor.position if yard.actor else Vector3(-100,0,-100)
	terrain.set_shader_parameter("worker",Vector2(p.x,p.z))
	terrain.set_shader_parameter("timber",yard.load_center)
	terrain.set_shader_parameter("loose",Vector3(float(state.pairs[0]=="pile"),float(state.pairs[1]=="pile"),float(state.pairs[2]=="pile")))
	compose()
	ui.queue_redraw()

func sample(t: float) -> void:
	clock = clampf(t,0,Sequence.END)
	present(Sequence.at(clock))

func jump(t: float, pause := true) -> void:
	overhead = false
	frozen = pause
	sample(t)

func _process(delta: float) -> void:
	if not frozen:
		sample(clock+delta)
		frozen = clock>=Sequence.END

func _unhandled_input(event: InputEvent) -> void:
	if not event is InputEventKey or not event.pressed:
		return
	if event.echo and event.keycode not in [KEY_LEFT,KEY_RIGHT]:
		return
	if event.keycode>=KEY_1 and event.keycode<=KEY_5:
		jump(Sequence.PORTRAITS[event.keycode-KEY_1])
	match event.keycode:
		KEY_R: jump(0,false)
		KEY_K: set_hour(hour+1)
		KEY_SPACE:
			overhead = false
			frozen = not frozen
			compose()
		KEY_LEFT, KEY_RIGHT: jump(clock+(-1.0 if event.keycode==KEY_LEFT else 1.0)/24)
		KEY_T: jump(8.2)
		KEY_H: ui.visible = not ui.visible
		KEY_F: quality(not extra)
		KEY_V:
			decorate = not decorate
			present(state)
		KEY_A:
			frozen = true
			overhead = not overhead
			ui.visible = true
			compose()
		KEY_TAB: get_tree().change_scene_to_file("res://prototypes/eod_visual/showcase.tscn")
	ui.queue_redraw()
