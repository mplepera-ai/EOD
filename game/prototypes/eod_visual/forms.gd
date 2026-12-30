extends RefCounted
## Small batches of vertex-painted solids. Coordinates in metres, Y up.
## All geometry is authored here or in the calling recipes. No imported meshes.

var painted: bool
var material: Material
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var frame := Transform3D.IDENTITY

func _init(surface: Material, soft: bool) -> void:
	material = surface
	painted = soft

func finish(parent: Node3D, label: String) -> MeshInstance3D:
	var data := []
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX] = vertices
	data[Mesh.ARRAY_NORMAL] = normals
	data[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, data)
	mesh.surface_set_material(0, material)
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.name = label
	parent.add_child(node)
	vertices.clear()
	normals.clear()
	colors.clear()
	return node

# Clockwise faces in Godot. The outward hint allows either winding in the recipes.
func tri(a: Vector3, b: Vector3, c: Vector3, tint: Color, out: Vector3,
		na := Vector3.ZERO, nb := Vector3.ZERO, nc := Vector3.ZERO) -> void:
	var n := (c - a).cross(b - a).normalized()
	if n.dot(out) < 0:
		var tmp := b
		b = c
		c = tmp
		tmp = nb
		nb = nc
		nc = tmp
		n = -n
	vertices.append(frame * a)
	vertices.append(frame * b)
	vertices.append(frame * c)
	var blend := 0.84 if painted else 0.14
	if na == Vector3.ZERO:
		na = n
		nb = n
		nc = n
	normals.append(frame.basis * n.lerp(na, blend).normalized())
	normals.append(frame.basis * n.lerp(nb, blend).normalized())
	normals.append(frame.basis * n.lerp(nc, blend).normalized())
	colors.append(tint)
	colors.append(tint)
	colors.append(tint)

func quad(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color, out := Vector3.UP) -> void:
	tri(a, b, c, tint, out)
	tri(a, c, d, tint, out)

# Vertex alpha is unused by opaque pigments. Encode the long grain axis
# only on brown beams or poles, leaving glass (0.5) and clothing alone.
static func _grain(tint: Color, span: Vector3) -> Color:
	if tint.a<0.99 or tint.r<0.34 or tint.r>0.87 or tint.r<tint.g*1.31 or tint.b>tint.g*1.11:
		return tint
	return Color(tint,0.65+span.abs().max_axis_index()*0.10)

func beam(a: Vector3, b: Vector3, width: float, depth: float, tint: Color) -> void:
	var axis := (b - a).normalized()
	tint = _grain(tint,(b-a) if a.distance_to(b)>=maxf(width,depth) else Vector3(width,depth,0))
	var right := Vector3.UP.cross(axis)
	if right.length_squared() < 0.0001:
		right = Vector3.RIGHT
	var x := right.normalized() * width * 0.5
	var y := axis.cross(x).normalized() * depth * 0.5
	quad(a-x-y, a+x-y, a+x+y, a-x+y, tint, -axis)
	quad(b-x-y, b+x-y, b+x+y, b-x+y, tint, axis)
	for sign_x in [-1.0, 1.0]:
		var u: Vector3 = x * sign_x
		var v: Vector3 = y * sign_x
		quad(a+u-y, a+u+y, b+u+y, b+u-y, tint, u)
		quad(a+v-x, a+v+x, b+v+x, b+v-x, tint, v)

func box(p: Vector3, size: Vector3, tint: Color) -> void:
	var half := Vector3.BACK * size.z * 0.5
	beam(p-half, p+half, size.x, size.y, tint)

func pole(a: Vector3, b: Vector3, r: float, end: float, tint: Color, sides := 8) -> void:
	var axis := (b - a).normalized()
	if a.distance_to(b)>r*1.4:
		tint = _grain(tint,b-a)
	var u := axis.cross(Vector3.RIGHT if absf(axis.y) > 0.98 else Vector3.UP).normalized()
	var v := u.cross(axis)
	var prev := u
	for i in range(1, sides + 1):
		var angle := i * TAU / sides
		var next := u * cos(angle) + v * sin(angle)
		var x := a + prev * r
		var y := a + next * r
		var z := b + next * end
		var w := b + prev * end
		var out := (prev + next).normalized()
		tri(a, x, y, tint, -axis)
		tri(x, y, z, tint, out)
		if end > 0:
			tri(x, z, w, tint, out)
			tri(b, z, w, tint, axis)
		prev = next

func ball(p: Vector3, radii: Vector3, tint: Color, sides := 8, rings := 5, rough := 0.0) -> void:
	var lower: Array[Vector3] = []
	for j in range(rings + 1):
		var lat := (float(j) / rings - 0.5) * PI
		var upper: Array[Vector3] = []
		for i in sides:
			var lon := (i + (j % 2) * 0.38) * TAU / sides
			var v := Vector3(cos(lon) * cos(lat), sin(lat), sin(lon) * cos(lat))
			upper.append(v * (1.0 + rough * sin(i * 13.1 + j * 4.1) * cos(lat)))
		if j > 0:
			var shade := tint.darkened(maxf(0, 0.18 - 0.23 * j / rings))
			for i in sides:
				var a := lower[i-1]
				var b := lower[i]
				var c := upper[i]
				var d := upper[i-1]
				if j > 1:
					tri(p+a*radii, p+b*radii, p+c*radii, shade, a+b+c, a, b, c)
				if j < rings:
					tri(p+a*radii, p+c*radii, p+d*radii, shade, a+c+d, a, c, d)
		lower = upper
