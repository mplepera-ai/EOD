extends SceneTree
## Fast fixture checks. No rendering, gameplay, save slots or world services required.
const Show = preload("showcase.tscn")
var scene: Node3D
var failures := 0
var count := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failures += 1
		push_error(label)

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	scene._unhandled_input(event)

func sample() -> Array:
	var grove: Node3D = scene.looks[scene.choice]
	var data := [scene.camera.transform, scene.camera.size, scene.sun.transform,
		scene.elapsed, scene.river_materials[scene.choice].get_shader_parameter("seconds")]
	for role in ["Forester", "Porter"]:
		var actor: Node3D = grove.get_node(role)
		data.append(actor.global_transform)
		for piece in [actor.body, actor.legs[0], actor.legs[1], actor.arms[0], actor.arms[1]]:
			data.append(piece.global_transform)
	return data

func planting(grove: Node3D) -> Array[Transform3D]:
	var trees: Array[Transform3D] = []
	for node in grove.get_children():
		if node is MultiMeshInstance3D:
			for i in node.multimesh.instance_count:
				trees.append(node.multimesh.get_instance_transform(i))
	return trees

func run() -> void:
	scene = Show.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	check(scene.looks.size()==2, "two treatments")
	check(scene.camera.projection==Camera3D.PROJECTION_ORTHOGONAL, "orthographic camera")
	check(scene.camera.size==66.0, "home zoom")
	check(scene.camera.position.is_equal_approx(Vector3(18.73093,300.0,231.2741)), "Village Life eye")
	check(scene.camera.transform.basis.z.is_equal_approx(Vector3(0.074784,0.780869,0.620203)), "view axis")
	check(scene.sun.rotation_degrees.is_equal_approx(Vector3(-53,-28,0)), "sun direction")
	var planting_a := planting(scene.looks[0])
	check(planting_a.size()>0 and planting_a==planting(scene.looks[1]), "identical tree placements")
	var opening := sample()
	key(KEY_SPACE)
	scene._process(1.5)
	check(scene.frozen and sample()==opening, "freeze")
	key(KEY_C)
	check(is_equal_approx(scene.camera.size,25.6), "inspection zoom")
	key(KEY_O)
	key(KEY_SPACE)
	scene._process(1.0)
	check(scene.orbit and scene.elapsed==1.0 and scene.camera.transform!=opening[0], "orbit")
	var first := sample()
	for frame in 384:
		var t := frame/24.0
		key(KEY_1)
		scene.pose(t)
		var a := sample()
		key(KEY_2)
		check(scene.looks[1].visible and not scene.looks[0].visible, "exclusive look")
		check(a==sample(), "camera, pose and time differ at frame %d" % frame)
		var p: Transform3D = a[5]
		var q: Transform3D = a[11]
		check(p.origin.distance_to(q.origin)>1.8, "actor overlap at frame %d" % frame)
	scene.pose(1.0)
	check(first==sample(), "repeat pose after orbit")
	key(KEY_1)
	key(KEY_R)
	check(not scene.orbit and sample()==opening, "reset opening pose")
	print("G1 checks=",count," failures=",failures," trees=",planting_a.size())
	quit(1 if failures else 0)
