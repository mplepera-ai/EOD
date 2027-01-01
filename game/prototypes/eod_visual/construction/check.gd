extends SceneTree
## Functional checks for the isolated study. Never call gameplay or persistence.
const Show = preload("../showcase.tscn")
const Sequence = preload("sequence.gd")
const Yard = preload("yard.gd")
var scene: Node3D
var failures := 0
var checks := 0
var max_slip := 0.0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures<=6:
			push_error(label)

func key(code: Key) -> void:
	var input := InputEventKey.new()
	input.keycode = code
	input.pressed = true
	current_scene._unhandled_input(input)

func signature() -> Array:
	var result := [scene.home.stage,scene.camera.transform,scene.camera.size,
		scene.terrain.get_shader_parameter("house"),scene.terrain.get_shader_parameter("loose"),
		scene.terrain.get_shader_parameter("timber"),scene.terrain.get_shader_parameter("worker")]
	for n in scene.find_children("*","MeshInstance3D",true,false):
		if n.is_visible_in_tree():
			result.append([n.get_instance_id(),n.global_transform])
	return result

func stages() -> void:
	var plan: Dictionary = Sequence.Example.data
	check(plan.fixture=="eod.first-home.v1" and plan.home.id==501,"shared example")
	check(plan.carry_limit==2 and plan.trees[2].control,"limit and control")
	var camera: Transform3D
	var totals := [0,3,6,9,10]
	for i in 5:
		key(KEY_1+i)
		check(scene.home.stage==i and scene.frozen,"direct stage")
		if i==0:
			camera = scene.camera.transform
		check(scene.camera.transform==camera and is_equal_approx(scene.camera.size,15.86),"matched camera")
		check(scene.state.installed==plan.home.stages[i][1] and scene.state.work==plan.home.stages[i][2],"tuple")
		check(scene.home.survey.visible==(i==0),"stakes")
		check(scene.home.details.visible==(i==4),"settled props")
		check(scene.home.props.visible==(i in [1,2,3]),"temporary props")
		var ref := signature()
		scene._process(5.1)
		check(signature()==ref,"pause")
		key(KEY_V)
		check(not scene.home.props.visible and not scene.home.details.visible,"decor off")
		for j in scene.home.courses.size():
			check(scene.home.courses[j].visible==(j<totals[i]),"structure without decorations")
		key(KEY_V)
		check(signature()==ref,"toggle reversible")
		var input := Sequence.portrait(i)
		input.erase("course")
		scene.present(input)
		check(signature()==ref,"complete snapshot without reveal")
		input.trees[2] = 1
		check(scene.state.trees[2]==0,"detached state")
	for installed in range(7):
		for work in range(5):
			var expected := mini(3,mini(installed/2,work))
			if installed==6 and work==4:
				expected = 4
			check(Sequence.stage({"installed":installed,"work":work})==expected,"both thresholds required")
	key(KEY_T)
	check(scene.state.shot=="pile","timber gallery")
	var pile := signature()
	key(KEY_A)
	check(scene.overhead and scene.frozen and scene.camera.size>20,"access plan")
	key(KEY_A)
	check(signature()==pile,"return from plan")
	key(KEY_F)
	check(scene.sun.shadow_enabled and root.msaa_3d==Viewport.MSAA_4X,"optional shadows")
	key(KEY_F)
	check(not scene.sun.shadow_enabled and root.msaa_3d==Viewport.MSAA_2X and pile==signature(),"default profile")
	key(KEY_H)
	check(not scene.ui.visible,"hide labels")
	key(KEY_H)
	key(KEY_R)
	key(KEY_SPACE)
	key(KEY_RIGHT)
	check(scene.frozen and is_equal_approx(scene.clock,1.0/24),"pause and step")
	key(KEY_LEFT)
	check(scene.clock==0,"step back")

func replay() -> void:
	var materials := {}
	var mesh_ids := {}
	var count := scene.find_children("*","MeshInstance3D",true,false).size()
	for part in scene.find_children("*","MeshInstance3D",true,false):
		materials[part.mesh.surface_get_material(0).get_instance_id()] = true
		mesh_ids[part.mesh.get_instance_id()] = true
	check(materials.size()<=4,"shared paints")
	var seen := {}
	var previous := [null,null]
	var porter: Node3D = scene.yard.porter
	var old_stage := 0
	for frame in int(Sequence.END*48)+1:
		var t := frame/48.0
		scene.sample(t)
		var s: Dictionary = scene.state
		seen[s.cut] = true
		check(scene.home.stage>=old_stage,"forward sequence")
		old_stage = scene.home.stage
		check(scene.bend.trunks[2].visible and scene.bend.trunks[2].rotation==Vector3.ZERO,"untouched tree")
		check(s.pairs.count("moving")<=1 and s.pairs.count("site")<=1,"two at most")
		check(s.pairs.count("installed")*2==s.installed,"visual accounting")
		check(not porter.bundle.is_visible_in_tree(),"no duplicate held mesh")
		for i in 3:
			var pair: MeshInstance3D = scene.yard.bundles[i]
			var loc: String = s.pairs[i]
			check(pair.visible==(loc in ["moving","site","pile"]),"bundle visibility")
			if loc in ["site","pile"]:
				var anchor := Yard.source(i) if loc=="pile" else Yard.LANDING
				check(pair.position.is_equal_approx(anchor+Vector3.UP*0.24),"stable timber")
			if loc=="moving":
				check(porter.visible and pair.transform==porter.transform*porter.bundle.transform,"attachment")
				check(pair.position.y<=0.2561 or porter.gripping,"no unsupported load")
				for p: Vector3 in [Vector3(1.68,0,0),Vector3(-1.68,0,0)]:
					var world := pair.global_transform*p
					check(world.z>=3.05 and world.z<=6.66,"load inside haul lane")
					check(scene.camera.is_position_in_frustum(world),"framed ends")
		if porter.visible:
			check(porter.reach_error<0.00002,"arm and leg reach")
			for i in 2:
				var p: Vector3 = porter.boots[i].global_position
				if previous[i]!=null and porter.planted[i]:
					max_slip = maxf(max_slip,p.distance_to(previous[i]))
				previous[i] = p if porter.planted[i] else null
		else:
			previous = [null,null]
		if frame%37==0 or frame%48==0:
			var ref := signature()
			var saved: Dictionary = JSON.parse_string(JSON.stringify(s,"",true,true))
			scene.sample(Sequence.END-t)
			scene.present(saved)
			check(signature()==ref,"direct restore at %d" % frame)
			scene.present(saved)
			check(signature()==ref,"duplicate display state")
	check(seen.size()==Sequence.CUTS.size() and old_stage==4,"every shot")
	check(max_slip<0.00002,"foot contact")
	check(scene.find_children("*","MeshInstance3D",true,false).size()==count,"no geometry churn")
	for part in scene.find_children("*","MeshInstance3D",true,false):
		check(mesh_ids.has(part.mesh.get_instance_id()),"same meshes")
	print("G3 frames=2065 shots=",seen.size()," paints=",materials.size()," mesh_instances=",count,
		" distinct_meshes=",mesh_ids.size()," max_support_m=",max_slip)
	for hz: int in [30,60,144]:
		key(KEY_R)
		for j in 43*hz+1:
			scene._process(1.0/hz)
		check(scene.clock==43 and scene.frozen and scene.home.stage==4,"playback completion")
		var end := signature()
		scene._process(0.3)
		check(end==signature(),"last frame held")

func run() -> void:
	check(OS.is_debug_build(),"assertions")
	var initial := JSON.stringify(Sequence.Example.data)
	check(change_scene_to_packed(Show)==OK,"launcher")
	await scene_changed
	key(KEY_B)
	await scene_changed
	scene = current_scene
	scene.set_process(false)
	stages()
	replay()
	check(JSON.stringify(Sequence.Example.data)==initial,"unchanged example")
	key(KEY_TAB)
	await scene_changed
	check(current_scene.scene_file_path==Show.resource_path,"back to G1")
	print("G3 checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
