extends RefCounted
## The original three studies use a single diffuse key. Keep shadow mode
## separate so switching the palette never turns on a shadow pass.
static func apply(sun: DirectionalLight3D, paints: Array[ShaderMaterial], hour: int) -> void:
	if not sun.has_meta("day"):
		sun.set_meta("day",[sun.light_color,sun.light_energy,sun.basis])
	var day: Array = sun.get_meta("day")
	sun.light_color = [day[0],Color(1,0.607,0.318),Color(0.48,0.71,1)][hour]
	sun.light_energy = [day[1],1.042,0.399][hour]
	sun.basis = day[2] if hour==0 else Basis.from_euler(Vector3(deg_to_rad(-24 if hour==1 else -50),deg_to_rad(-56 if hour==1 else -32),0))
	for mat in paints:
		mat.set_shader_parameter("dusk",float(hour>0))
		mat.set_shader_parameter("night",float(hour==2))

static func props(mat: ShaderMaterial, who: Node3D, block: Node3D, bench: Node3D) -> void:
	var log_at: Vector3 = who.bundle.global_position
	var axis: Vector3 = who.bundle.global_basis.x
	var lift := maxf(0,log_at.y-0.24)
	mat.set_shader_parameter("load_lift",lift)
	var post := block.global_transform*Vector3(0,0,1.74)
	if bench and bench.visible:
		post = bench.global_transform*Vector3(0.33,0,1.46)
	elif not block.visible:
		post = Vector3(500,0,500)
	mat.set_shader_parameter("post",Vector2(post.x,post.z))
	mat.set_shader_parameter("load_pose",Vector4(log_at.x,log_at.z,axis.x,axis.z) if who.bundle.visible else Vector4(500,500,1,0))

static func contacts(mat: ShaderMaterial, a: Node3D, b: Node3D = null) -> void:
	var p := a.global_position
	var q := b.global_position if b else Vector3(500,0,500)
	mat.set_shader_parameter("feet",Vector4(p.x,p.z,q.x,q.z))
