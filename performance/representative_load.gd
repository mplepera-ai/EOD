extends Node3D
## Benchmark-only visual geometry. No session, commands, events, environment or beliefs.
const Config = preload("res://performance/spike_config.gd")
var _prior_shadows: Dictionary = {}
var _installed: bool = false

func material(color: Color) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 1.0
	return result

func mesh_node(mesh: Mesh, at: Vector3, mat: Material, shadows: bool = false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.material_override = mat
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if shadows else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(node)
	return node

func install(world: Node3D) -> void:
	if _installed: return
	_installed = true
	# Explicit spike policy: 40 body meshes + 24 hut meshes cast shadows.
	refresh_shadow_policy(world)
	var timber: StandardMaterial3D = material(Color("b29266"))
	var roof_mat: StandardMaterial3D = material(Color("705349"))
	var body := CylinderMesh.new(); body.top_radius = 3.0; body.bottom_radius = 3.0; body.height = 4.0; body.radial_segments = 8
	var roof := CylinderMesh.new(); roof.top_radius = 0.0; roof.bottom_radius = 4.0; roof.height = 3.0; roof.radial_segments = 8
	for index: int in range(Config.HUTS):
		var angle: float = index * TAU / Config.HUTS
		var center := Vector3(cos(angle), 0, sin(angle)) * 58.0
		mesh_node(body, center + Vector3(0, 2, 0), timber, true).name = "HutBody" + str(index)
		mesh_node(roof, center + Vector3(0, 5.5, 0), roof_mat, true).name = "HutRoof" + str(index)
	var fence := BoxMesh.new(); fence.size = Vector3(3.0, 1.2, 0.25)
	for index: int in range(Config.FENCES):
		var angle: float = index * TAU / Config.FENCES
		var node: MeshInstance3D = mesh_node(fence, Vector3(cos(angle) * 67, 0.6, sin(angle) * 67), timber)
		node.rotation.y = -angle + PI / 2.0
	var crate := BoxMesh.new(); crate.size = Vector3(2, 2, 2)
	for index: int in range(Config.STORAGE): mesh_node(crate, Vector3(-12 + index * 3.0, 1, 13), timber)
	var stalk := CylinderMesh.new(); stalk.top_radius = 0.1; stalk.bottom_radius = 0.25; stalk.height = 1.5; stalk.radial_segments = 5
	for variant: int in range(2):
		var multimesh := MultiMesh.new()
		multimesh.transform_format = MultiMesh.TRANSFORM_3D
		multimesh.mesh = stalk
		@warning_ignore("integer_division")
		multimesh.instance_count = Config.CROPS / 2
		for index: int in range(multimesh.instance_count):
			@warning_ignore("integer_division")
			var row: int = index / 16
			multimesh.set_instance_transform(index, Transform3D(Basis.IDENTITY, Vector3((index % 16 - 8) * 1.8, 0.75, row * 1.8)))
		var crops := MultiMeshInstance3D.new()
		crops.name = "HealthyCrops" if variant == 0 else "StressedCrops"
		crops.multimesh = multimesh
		crops.material_override = material(Color("6da849") if variant == 0 else Color("b79b42"))
		crops.position = Vector3(-18 if variant == 0 else 18, 0, -10)
		crops.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(crops)
	_particles("Rain", Config.RAIN_PARTICLES, Vector3(0, 22, 0), false)
	_particles("SignSparks", Config.SIGN_PARTICLES, Vector3(0, 7, 20), true)
	var sign := TorusMesh.new(); sign.inner_radius = 2.6; sign.outer_radius = 3.1; sign.rings = 24; sign.ring_segments = 6
	var glow: StandardMaterial3D = material(Color("ffd88b")); glow.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh_node(sign, Vector3(0, 7, 20), glow).rotation.x = PI / 2.0
	var light := OmniLight3D.new(); light.position = Vector3(0, 7, 20); light.light_color = Color("ffd88b"); light.light_energy = 1.0; light.omni_range = 9.0; light.shadow_enabled = false
	add_child(light)

func _particles(label: String, amount: int, at: Vector3, sign: bool) -> void:
	var node := GPUParticles3D.new()
	node.name = label
	node.amount = amount
	node.lifetime = 2.0
	node.preprocess = 2.0
	node.fixed_fps = 30
	node.use_fixed_seed = true
	node.seed = Config.SEED + (1 if sign else 0)
	node.position = at
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.visibility_aabb = AABB(Vector3(-65, -30, -65), Vector3(130, 60, 130))
	var process := ParticleProcessMaterial.new()
	process.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE if sign else ParticleProcessMaterial.EMISSION_SHAPE_BOX
	process.emission_sphere_radius = 3.0
	process.emission_box_extents = Vector3(58, 3, 58)
	process.direction = Vector3.UP if sign else Vector3.DOWN
	process.spread = 15.0 if sign else 0.0
	process.initial_velocity_min = 1.0 if sign else 18.0
	process.initial_velocity_max = 2.0 if sign else 22.0
	process.gravity = Vector3.ZERO
	node.process_material = process
	var drop := BoxMesh.new(); drop.size = Vector3(0.11, 0.11 if sign else 1.5, 0.11)
	var mat: StandardMaterial3D = material(Color("ffe7a1") if sign else Color("abcad3"))
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	drop.material = mat
	node.draw_pass_1 = drop
	add_child(node)

func refresh_shadow_policy(world: Node) -> void:
	# WorldRoot replaces site markers on completed refresh; prune dead IDs first.
	for id: int in _prior_shadows.keys():
		if not is_instance_id_valid(id): _prior_shadows.erase(id)
	for node: Node in world.find_children("*", "GeometryInstance3D", true, false):
		var id: int = node.get_instance_id()
		if not _prior_shadows.has(id): _prior_shadows[id] = node.cast_shadow
		node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if node.name == "Body" else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func uninstall() -> void:
	for id: int in _prior_shadows:
		if is_instance_id_valid(id): instance_from_id(id).cast_shadow = _prior_shadows[id]
	_prior_shadows.clear()
	for child: Node in get_children(): child.free()
	_installed = false

func counts(world: Node) -> Dictionary:
	var result: Dictionary = {"particle_capacity": 0, "crop_instances": 0, "shadow_casters": 0, "lights": 0, "shadow_lights": 0, "spike_nodes": get_child_count()}
	for scope: Node in [world, self]:
		for node: Node in scope.find_children("*", "GeometryInstance3D", true, false):
			if node.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and node.is_visible_in_tree(): result.shadow_casters += 1
		for node: Node in scope.find_children("*", "Light3D", true, false):
			result.lights += 1
			if node.shadow_enabled: result.shadow_lights += 1
	for node: Node in get_children():
		if node is GPUParticles3D: result.particle_capacity += node.amount
		if node is MultiMeshInstance3D: result.crop_instances += node.multimesh.instance_count
	return result
