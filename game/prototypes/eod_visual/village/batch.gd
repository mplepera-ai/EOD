extends "../forms.gd"
## One vertex-coloured surface per spatial batch. UV holds an animation
## group and weight instead of an atlas address. See daylight.gdshader.
var flags := PackedVector2Array()

func mark(group: float, weight := 0.0) -> void:
	var value := Vector2(group,weight)
	while flags.size()<vertices.size():
		flags.append(value)

func bake() -> ArrayMesh:
	mark(0)
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = colors
	data[Mesh.ARRAY_TEX_UV] = flags
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	result.surface_set_material(0,material)
	vertices.clear()
	normals.clear()
	colors.clear()
	flags.clear()
	return result

func seal(parent: Node3D, label: String) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.name = label
	part.mesh = bake()
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(part,true)
	return part

func repeat(parent: Node3D, label: String, transforms: Array[Transform3D]) -> MultiMeshInstance3D:
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = bake()
	mm.instance_count = transforms.size()
	for i in transforms.size():
		mm.set_instance_transform(i,transforms[i])
	var node := MultiMeshInstance3D.new()
	node.multimesh = mm
	node.name = label
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node,true)
	return node
