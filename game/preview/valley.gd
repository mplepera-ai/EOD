extends Node3D
const Fields = preload("res://preview/fields.gd")
const STEM := {"healthy":"7da438", "stressed":"cba55d", "recovering":"5f9d76", "damaged":"8c6142"}
const EAR := {"healthy":"efce64", "stressed":"dcac65", "recovering":"b8c859", "damaged":"a47855"}
var mats := {}
var beds := []
var rotors: Node3D
var outline: Node3D
var showers := []

func paint(hex: String) -> StandardMaterial3D:
	if not mats.has(hex):
		var material := StandardMaterial3D.new()
		material.albedo_color = Color(hex)
		material.roughness = 0.94
		mats[hex] = material
	return mats[hex]

func place(parent: Node3D, mesh: Mesh, pos: Vector3, tint: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = paint(tint)
	parent.add_child(part)
	part.position = pos
	return part

func box(parent: Node3D, size: Vector3, pos: Vector3, tint: String) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return place(parent,mesh,pos,tint)

func round_part(parent: Node3D, pos: Vector3, bottom: float, top: float, height: float, color: String, sides := 8) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = bottom
	mesh.top_radius = top
	mesh.height = height
	mesh.radial_segments = sides
	mesh.rings = 1
	return place(parent, mesh, pos, color)

func tree_at(pos: Vector3, i: int) -> void:
	var h := 2.3 + (i % 5) * 0.42
	round_part(self,pos + Vector3.UP*h*0.48, 0.39, 0.25, h, "714331")
	for tier in range(3):
		round_part(self,pos + Vector3.UP*h*(0.94+tier*0.43), h*(0.8-tier*0.14), 0.08, h*1.23,
			["28574a","377257","5c9457"][tier], 7).rotation.y = tier*0.44

func house(pos: Vector3, roof: String) -> void:
	box(self,Vector3(5,3.4,4.4),pos+Vector3.UP*1.7,"f4d399")
	for sign_x in [-1,1]:
		box(self,Vector3(3.75,0.48,5.65),pos+Vector3(sign_x*1.49,4.05,0),roof).rotation.z = -sign_x*0.52
		box(self,Vector3(0.87,0.92,0.16),pos+Vector3(1.54*sign_x,1.75,2.25),"497076")
	box(self,Vector3(1.1,2.15,0.2),pos+Vector3(0,1.08,2.21),"70402e")
	box(self,Vector3(0.8,2.5,0.8),pos+Vector3(1.45,4.36,-1.22),"a0664b")

func mill() -> void:
	var p := Vector3(0,0,-12)
	round_part(self,p + Vector3.UP*4,3.2,2.1,8,"f3dfb4",12)
	round_part(self,p + Vector3.UP*9.5,3.05,0.13,3.7,"a54b39",12)
	box(self,Vector3(1.5,2.3,0.6),p+Vector3(0,1.15,2.98),"5b4134")
	rotors = Node3D.new()
	add_child(rotors)
	rotors.position = p + Vector3(0,7,3.25)
	for i in range(4):
		var blade := Node3D.new()
		rotors.add_child(blade)
		blade.rotation.z = i * PI/2
		box(blade,Vector3(0.23,6.05,0.18),Vector3(0,3,0),"6a4436")
		box(blade,Vector3(1.22,4.6,0.09),Vector3(0.7,3.69,0),"fff0c9")
	round_part(rotors,Vector3.ZERO,0.68,0.6,0.8,"8c4931").rotation.x = PI/2

func crop_rows(parent: Node3D, head: bool) -> MultiMeshInstance3D:
	var m := MultiMesh.new()
	m.transform_format = MultiMesh.TRANSFORM_3D
	var stalk := CylinderMesh.new()
	stalk.radial_segments = 5
	stalk.rings = 1
	stalk.height = 0.58 if head else 1.35
	stalk.bottom_radius = 0.27 if head else 0.19
	stalk.top_radius = 0.05 if head else 0.13
	m.mesh = stalk
	m.instance_count = 25
	for i in range(25):
		var offset := Vector3((i%5-2)*0.95,1.56 if head else 0.84,(floori(i/5.0)-2)*0.94+0.11*sin(i))
		m.set_instance_transform(i,Transform3D(Basis.IDENTITY,offset))
	var node := MultiMeshInstance3D.new()
	node.multimesh = m
	parent.add_child(node)
	return node

func build(fields: RefCounted) -> void:
	for c in fields.cells:
		var p := Node3D.new()
		add_child(p)
		p.position = Vector3(c.xy.x*Fields.CELL,0,c.xy.y*Fields.CELL)
		var bed := box(p,Vector3(4.97,0.23,4.97),Vector3.UP*0.1,"976543")
		beds.append([bed,crop_rows(p,false),crop_rows(p,true)])
	for center in Fields.CENTRES:
		for side in [-1,1]:
			for n in range(-2,3):
				box(self,Vector3(0.25,1.45,0.25),Vector3(center.x*5+side*7.85,0.7,center.y*5+n*3.6),"734833")
			box(self,Vector3(0.21,0.25,14.6),Vector3(center.x*5+side*7.85,1.1,center.y*5),"c59058")
	for i in range(52):
		var angle := i*2.39996
		var radius := 39.0 + i%6*3.0
		tree_at(Vector3(sin(angle),0,cos(angle))*radius,i)
	for x in [-1,1]:
		for z in [-1,1]:
			house(Vector3(25*x,0,22*z-6), "b65337" if x*z>0 else "406972")
			house(Vector3(33*x,0,22*z+1), "915241")
	mill()
	outline = Node3D.new()
	add_child(outline)
	for sign_x in [-1,1]:
		box(outline,Vector3(0.29,0.15,15.6),Vector3(sign_x*7.6,0.3,0),"ffec8c")
		box(outline,Vector3(15.6,0.15,0.29),Vector3(0,0.3,sign_x*7.6),"ffec8c")
	outline.hide()
	refresh(fields)

func focus(plot: int) -> void:
	outline.visible = plot >= 0
	if plot >= 0:
		var p: Vector2i = Fields.CENTRES[plot]
		outline.position = Vector3(p.x,0,p.y)*Fields.CELL

func refresh(fields: RefCounted) -> void:
	for i in range(beds.size()):
		var c: Dictionary = fields.cells[i]
		var bed: Array = beds[i]
		var earth := "513f38" if c.water >= 7000 else ("936242" if c.water >= 3500 else "d49a61")
		bed[0].material_override = paint(earth)
		bed[1].material_override = paint(STEM[c.state])
		bed[2].material_override = paint(EAR[c.state])
		var h: float = {"healthy":1.0, "recovering":0.82, "damaged":0.24, "stressed":0.57}[c.state]
		for part in [bed[1],bed[2]]:
			part.scale.y = h
			part.position.y = 0.2*(1.0-h)
			part.rotation.z = (1.0-h)*0.52

func shower(plot: int) -> void:
	var p: Vector2i = Fields.CENTRES[plot]
	var rain := Node3D.new()
	add_child(rain)
	rain.position = Vector3(p.x,0,p.y)*Fields.CELL
	var streak := BoxMesh.new()
	streak.size = Vector3(0.075,1.32,0.075)
	var drops := MultiMesh.new()
	drops.transform_format = MultiMesh.TRANSFORM_3D
	drops.mesh = streak
	drops.instance_count = 225
	var node := MultiMeshInstance3D.new()
	node.multimesh = drops
	node.material_override = paint("caf3ff")
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	rain.add_child(node)
	showers.append({"root":rain, "drops":drops, "age":0.0})

func _process(delta: float) -> void:
	rotors.rotation.z -= delta*0.38
	for i in range(showers.size()-1,-1,-1):
		var s: Dictionary = showers[i]
		s.age += delta
		if s.age >= 3.4:
			s.root.queue_free()
			showers.remove_at(i)
			continue
		for j in range(225):
			var y := fposmod(j*6.821 - s.age*19.0, 12.0)
			var v := Vector3(j%15-7 + 0.23*sin(j),y+1.0,floori(j/15.0)-7 + 0.26*cos(j))
			s.drops.set_instance_transform(j,Transform3D(Basis(Vector3.BACK,0.12),v))
