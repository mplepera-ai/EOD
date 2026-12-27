extends Node3D
## Disposable overlays. Only committed events initiate playback.
var art: Node3D
var aim := Node3D.new()
var bursts := Node3D.new()
var lights := Node3D.new()
var count := 0
var active_sign := -1
var spin := 0.0

func setup(valley: Node3D) -> void:
	art = valley
	add_child(aim)
	add_child(bursts)
	add_child(lights)

static func point(p: Dictionary) -> Vector3:
	return Vector3(p.x_cm,0,p.z_cm)/100.0

func clear(node: Node) -> void:
	for child in node.get_children(): child.free()

func reset() -> void:
	for node in [aim,bursts,lights]: clear(node)
	active_sign = -1

func ring(parent: Node, pos: Vector3, radius: float, tint: String) -> void:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-0.14
	mesh.outer_radius = radius+0.14
	mesh.rings = 48
	mesh.ring_segments = 6
	var m: MeshInstance3D = art.place(parent,mesh,pos+Vector3.UP*0.4,tint)
	m.scale.y = 0.5
	m.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func cross_mark(parent: Node, pos: Vector3) -> void:
	for scale in [Vector3(0.53,2.0,0.53),Vector3(2.0,0.53,0.53),Vector3(0.53,0.53,2.0)]:
		var part: MeshInstance3D = art.box(parent,scale,pos,"7effbe")
		part.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED

func sign_at(entry: Dictionary, tick: int) -> void:
	if entry.is_empty() or tick >= entry.expires:
		clear(lights)
		active_sign = -1
		return
	if entry.tick != active_sign:
		clear(lights)
		active_sign = entry.tick
		lights.position = point(entry.location)
		ring(lights,Vector3.ZERO,2.6,"ffe4a0")
		for i in 2:
			var tip: MeshInstance3D = art.round_part(lights,Vector3.UP*(4+i*3),1.8*i,1.8*(1-i),3.0,"fff5ab",5)
			tip.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		for i in 8:
			var ray := Vector3(4,0,0).rotated(Vector3.UP,i*PI/4)
			var part: MeshInstance3D = art.box(lights,Vector3(0.22,2,0.22),ray+Vector3.UP*5.5,"ffe4a0")
			part.rotation = Vector3(0,-i*PI/4,PI/2)
		var light := OmniLight3D.new()
		light.light_color = Color("ffe4a0")
		light.omni_range = 12
		light.position.y = 4
		lights.add_child(light)
	var fraction: float = (entry.expires-tick)/float(entry.expires-entry.tick)
	lights.scale = Vector3.ONE*(0.35+0.65*fraction)
	lights.get_child(-1).light_energy = 4*fraction

func play(e: Dictionary, pool: Node3D, cells: Array) -> void:
	count += 1
	var p := point(e.location)
	var node := Node3D.new()
	bursts.add_child(node)
	node.position = p
	match e.initiating_command:
		"rain": art.shower(e.facts.command.target)
		"heal":
			cross_mark(node,Vector3.UP*4.0)
			ring(node,Vector3.ZERO,2.4,"7effbe")
		"growth":
			for id in e.facts.command.beds:
				var origin := point(cells[id-1])-p
				for side in [-1,1]:
					art.round_part(node,origin+Vector3(side*0.6,2,0),0.53,0,2.6,"b6f280",5).rotation.z = -side*0.65
		"move":
			var proxy := instance_from_id(pool.mapping()[e.targets[0]]) as Node3D
			var stone := proxy.get_node("Stone") as MeshInstance3D
			var ghost := stone.duplicate() as MeshInstance3D
			node.add_child(ghost)
			stone.hide()
			node.position = point(e.state_deltas.before)
			var glide := node.create_tween()
			glide.tween_property(node,"position",node.position.lerp(p,0.5)+Vector3.UP*3,0.28)
			glide.tween_property(node,"position",p,0.3)
			glide.tween_callback(stone.show)
			node.tree_exiting.connect(stone.show)
			glide.tween_callback(node.queue_free)
			return
		_:
			node.queue_free()
			return
	var tween := node.create_tween()
	tween.tween_property(node,"position:y",3.0,1.1)
	tween.tween_property(node,"scale",Vector3.ONE*0.03,0.45)
	tween.tween_callback(node.queue_free)

func _process(delta: float) -> void:
	spin += delta
	if active_sign >= 0:
		lights.rotation.y = spin*0.75
		lights.position.y = 0.2+0.18*sin(spin*3.0)
