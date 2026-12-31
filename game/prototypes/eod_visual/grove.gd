extends Node3D
## Willow Bend. Each pass shares the clearing, water course, paths and planting plan.
## Local origin is the Village Life home focus. All random variation is cosmetic.

const Forms = preload("forms.gd")
const House = preload("timber.gd")
const Woods = preload("woods.gd")
const ALONG := Vector3(-0.6, 0, 0.8)
const ACROSS := Vector3(0.8, 0, 0.6)
const BRIDGE := 10.0
const HUTS := [
	Vector3(-3.5, 0.34, -5.4), Vector3(-30, -0.26, -13),
	Vector3(-17, 0.26, -23), Vector3(36, -0.42, 11)
]

var painted: bool
# Low-frequency contact tint for clustered roots, stones and sills.
const MAP_SIZE := 1024
const MAP_SCALE := 6.0
var shade := Image.create_empty(MAP_SIZE, MAP_SIZE, false, Image.FORMAT_R8)

func pool(p: Vector3, width: float, depth: float, strength: float) -> void:
	var x := int(MAP_SIZE*0.5 + p.x*MAP_SCALE)
	var y := int(MAP_SIZE*0.5 + p.z*MAP_SCALE)
	var w := ceili(width*MAP_SCALE)
	var h := ceili(depth*MAP_SCALE)
	for iy in range(maxi(0,y-h),mini(MAP_SIZE,y+h+1)):
		var dy := float(iy-y)/h
		for ix in range(maxi(0,x-w),mini(MAP_SIZE,x+w+1)):
			var dx := float(ix-x)/w
			var t := maxf(0.0, 1.0-dx*dx-dy*dy)
			var value := maxf(shade.get_pixel(ix,iy).r,t*t*strength)
			shade.set_pixel(ix,iy,Color(value,0,0))


var ground: Forms
var water: Forms
var rng := RandomNumberGenerator.new()
var trails: Array[Curve2D] = []

# Keep the original stand arrays for reversible camera-dependent compaction.
var plots: Dictionary = {}
var last_eye := Transform3D.IDENTITY
var last_size := Vector2.ZERO

func catalog(mm: MultiMesh, stand: Array) -> void:
	plots[mm] = stand
	var box := mm.mesh.get_aabb()
	var bounds: AABB = stand[0]*box
	for xf: Transform3D in stand:
		bounds = bounds.merge(xf*box)
	mm.custom_aabb = bounds

func trim(camera: Camera3D) -> void:
	var size := get_viewport().get_visible_rect().size
	var half := 0.5*camera.size*Vector2(size.x/maxf(size.y,1),1)
	if last_size==half and last_eye==camera.global_transform:
		return
	last_eye = camera.global_transform
	last_size = half
	var local := last_eye.affine_inverse()*global_transform
	for mm: MultiMesh in plots:
		var n := 0
		var box := mm.mesh.get_aabb()
		for xf: Transform3D in plots[mm]:
			var center := local*(xf*box.get_center())
			var r := xf.basis.y.length()*box.size.length()*0.5
			if absf(center.x)<half.x+r and absf(center.y)<half.y+r:
				mm.set_instance_transform(n,xf)
				n += 1
		mm.visible_instance_count = n

func build(surface: Material, river: Material, soft: bool) -> void:
	painted = soft
	ground = Forms.new(surface, soft)
	water = Forms.new(river, soft)
	rng.seed = 12804
	_river()
	rng.seed = 53698
	var head := bank(BRIDGE, -1)
	var tail := bank(BRIDGE, 1)
	_path([Vector2(-70, 14), Vector2(-38, 5), Vector2(-25, 0), Vector2(-14, 0),
		Vector2(-6, 2.2), Vector2(0, 2.8), Vector2(3.5, 5), Vector2(3, 10),
		Vector2(head.x, head.z) - Vector2(2.4, 1.8), Vector2(head.x, head.z)], 1.92)
	_path([Vector2(-31, 2.5), Vector2(-32, -4), Vector2(-31, -11)], 1.38)
	_path([Vector2(-21, 0.4), Vector2(-24, -9), Vector2(-18, -16),
		Vector2(-16, -21)], 1.47)
	_path([Vector2(-3, 2.24), Vector2(-2, 0), Vector2(-2.7, -3)], 1.35)
	_path([Vector2(tail.x, tail.z), Vector2(tail.x+5, tail.z+3),
		Vector2(32, 22), Vector2(35, 14)], 1.6)
	ground.finish(self, "MeadowsAndTrails").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_bridge()
	for i in HUTS.size():
		var plan: Vector3 = HUTS[i]
		ground.frame = Transform3D(Basis(Vector3.UP, plan.y), Vector3(plan.x, 0, plan.z))
		House.cottage(ground, i == 0)
		pool(ground.frame.origin,8.7,7.2,0.85)
		for x in range(-4,4):
			for z in range(-3,3):
				pool(ground.frame*Vector3(x,0,z),3.1,2.44,0.96)
	ground.frame = Transform3D.IDENTITY
	House.cairn(ground, Vector3(5.3, 0, -3.0))
	House.logs(ground)
	pool(Vector3(5.3,0,-3),3.48,2.86,0.84)
	pool(Vector3(-11,0,4.8),2.6,2.49,0.75)
	pool(Vector3(3.4,0,-5.7),3.8,1.87,0.73)
	for i in 6:
		pool(Vector3(-9.5+i,0,5.07+i*0.49),1.96,1.63,0.77)
	ground.finish(self, "Joinery")
	_fields()
	_plant()
	ground.finish(self, "Understory")
	shade.generate_mipmaps()
	surface.set_shader_parameter("contact",ImageTexture.create_from_image(shade))

func center(u: float) -> float:
	return 19.0 - 5.0 * cos(u * 0.145 + 0.6) - 1.6 * cos(u * 0.28)

func radius(u: float) -> float:
	return 5.6 + 0.8 * sin(u * 0.21) + 0.26 * sin(u * 0.9) + 0.12 * sin(u * 1.7)

func bank(u: float, side: float, inland := 0.0) -> Vector3:
	return ALONG * u + ACROSS * (center(u) + side * (radius(u) + inland))

func _river() -> void:
	var grass := Color("91af71") if painted else Color("b8c95f")
	var turf := Color("658d62") if painted else Color("93b14e")
	var sand := Color("d2bc8e") if painted else Color("f6cf86")
	var deep := Color("438b91") if painted else Color("269eae")
	var jade := Color("81b9aa") if painted else Color("60d4bf")
	for i in range(-180, 180):
		var u := i * 0.5
		var v := u + 0.5
		for side: float in [-1.0, 1.0]:
			var a := bank(u, side)
			var b := bank(v, side)
			var c := bank(v, side, 0.56) + Vector3.DOWN * 0.04
			var d := bank(u, side, 0.56) + Vector3.DOWN * 0.04
			var deep_a := bank(u, side, -0.68) + Vector3.DOWN * 0.49
			var deep_b := bank(v, side, -0.68) + Vector3.DOWN * 0.49
			ground.quad(deep_a, deep_b, b, a, sand)
			ground.quad(a, b, c, d, turf)
			ground.quad(c, d, bank(u, side, 110), bank(v, side, 110), grass)
			var a0 := a + Vector3.DOWN * 0.32
			var b0 := b + Vector3.DOWN * 0.32
			var a1 := a0 - ACROSS * side * (1.6 + 0.45 * sin(1.4 * u))
			var b1 := b0 - ACROSS * side * (1.6 + 0.45 * sin(1.4 * v))
			var a2 := a0 - ACROSS * side * radius(u)
			var b2 := b0 - ACROSS * side * radius(v)
			water.quad(a0, b0, b1, a1, jade)
			water.quad(a1, b1, b2, a2, deep)
			if rng.randf() < 0.78:
				var t := Vector3.UP * 0.016 - ACROSS * side * rng.randf_range(0.54, 0.79)
				water.tri(a0+t, b0+t, a0+t-ACROSS*side*0.19, Color("e0f7db"), Vector3.UP)
	for i in 690:
		var u := rng.randf_range(-76, 76)
		var p := ALONG * u + ACROSS * (center(u) + rng.randf_range(-4.8, 4.8))
		p.y = -0.285
		var l := rng.randf_range(0.24, 1.75)
		var s := Vector3(l, 0, -0.11 * l)
		var w := Vector3(0, 0, rng.randf_range(0.026, 0.12))
		water.quad(p-s, p+w, p+s, p-w, deep.lerp(Color("e1fff1"), rng.randf_range(0.26, 0.73 if painted else 0.94)))
	# A few floating pads just inside the slower bank.
	for i in 24:
		var p := bank(0.6 + i%4 + rng.randf_range(-0.6,0.6),-1,rng.randf_range(-3.7,-1.0))
		p.y = -0.265 + i*0.001
		var r := rng.randf_range(0.14,0.43)
		ground.pole(p,p+Vector3.UP*0.023,r,r,Color("609439").lightened((i%4)*0.07),8)
		if i%6==0:
			for j in 6:
				var d := Vector3.RIGHT.rotated(Vector3.UP,j*TAU/6)
				ground.pole(p+Vector3.UP*0.04,p+d*0.25+Vector3.UP*0.24,0.11,0, Color("ffddce"),5)
			ground.ball(p+Vector3.UP*0.21,Vector3.ONE*0.118,Color("ffb941"),6,3)
	water.finish(self, "Current").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func _path(points: Array[Vector2], width: float) -> void:
	var curve := Curve2D.new()
	curve.bake_interval = 0.5
	for i in points.size():
		var tangent := (points[mini(i+1, points.size()-1)] - points[maxi(0, i-1)]) / 6
		curve.add_point(points[i], -tangent, tangent)
	trails.append(curve)
	var earth := Color("d9b483") if painted else Color("edbd77")
	var edge := Color("b9b276") if painted else Color("ddba63")
	var left: Vector3
	var right: Vector3
	var rim := Vector3.ZERO
	var length := curve.get_baked_length()
	var h := trails.size() * 0.008
	for i in range(ceili(length * 2) + 1):
		var d := minf(i * 0.5, length)
		var point := curve.sample_baked(d)
		var dir := (curve.sample_baked(minf(length, d+0.2)) - curve.sample_baked(maxf(0, d-0.2))).normalized()
		var offset := Vector3(dir.y, 0, -dir.x)
		var p := Vector3(point.x, h, point.y)
		var l := p - offset * width * rng.randf_range(0.92, 1.08)
		var r := p + offset * width * rng.randf_range(0.9, 1.1)
		var border := offset * rng.randf_range(0.09, 0.31) * smoothstep(2, 3, d)
		if i > 0:
			ground.quad(left, right, r, l, earth)
			ground.quad(left-rim, left, l, l-border, edge)
			ground.quad(right+rim, right, r, r+border, edge)
		left = l
		right = r
		rim = border
		for j in 3:
			var q := p + offset * width * rng.randf_range(-1.02, 1.02) + Vector3.UP * 0.011
			var size := rng.randf_range(0.036, 0.17)
			ground.ball(q, Vector3(size, 0.022, size*0.53), earth.lightened(rng.randf_range(0.08, 0.42)), 5, 2)

func _bridge() -> void:
	var half := radius(BRIDGE) + 2.3
	var wood := Color("976344") if painted else Color("b66439")
	ground.frame = Transform3D(Basis(Vector3.UP, -atan2(0.6, 0.8)), bank(BRIDGE, 0))
	for i in 28:
		var t := (i + 0.5) / 28
		var p := Vector3(half*(2*t-1), 0.04+0.85*sin(PI*t), 0)
		ground.box(p, Vector3(half/14-0.018, 0.19, 4.3), wood.lightened(0.06*(i%4)))
	for side in [-1, 1]:
		var prev := Vector3.ZERO
		for i in 7:
			var t := i/6.0
			var p := Vector3(half*(2*t-1), 0.04+0.85*sin(PI*t), side*1.96)
			ground.pole(p-Vector3.UP*1.6, p+Vector3.UP*1.36, 0.21, 0.16, wood.darkened(0.29))
			ground.pole(p+Vector3.UP*1.11, p+Vector3.UP*1.24, 0.19, 0.19, Color("efc782"))
			if i:
				ground.beam(prev+Vector3.UP, p+Vector3.UP, 0.22, 0.22, wood)
				ground.beam(prev-Vector3.UP*0.16, p-Vector3.UP*0.16, 0.33, 0.36, wood.darkened(0.1))
			prev = p
	ground.frame = Transform3D.IDENTITY

func _fields() -> void:
	rng.seed = 21631
	var straw := Color("e5c16b") if painted else Color("ffb934")
	for start in [Vector3(-33, 0, 16), Vector3(-4, 0, -22)]:
		ground.frame = Transform3D(Basis(Vector3.UP, 0.16), start)
		ground.box(Vector3.ZERO, Vector3(13.6, 0.09, 10.5), Color("90603d"))
		for row in 12:
			var x := (row-5.5) * 1.08
			ground.box(Vector3(x, 0.09, 0), Vector3(0.9, 0.12, 10.1), Color("ae7646"))
			for k in 24:
				var p := Vector3(x+rng.randf_range(-0.13, 0.13), 0.12, k*0.41-4.7)
				var size := rng.randf_range(0.8, 1.45)
				ground.pole(p, p + Vector3.UP * size, 0.29, 0.44, straw.darkened(0.15), 5)
				for arm in [-1, 0, 1]:
					var tip := p + Vector3(arm*0.33, size + rng.randf_range(0.26, 0.59), 0.12)
					ground.pole(p+Vector3.UP*size*0.86, tip, 0.28, 0, straw.lightened(rng.randf()*0.3), 4)
		for side in [-1, 1]:
			for i in 6:
				var p := Vector3(-7+2.8*i, 0, side*5.42)
				ground.pole(p, p+Vector3.UP*1.36, 0.16, 0.14, Color("78452e"), 6)
				if i > 0:
					ground.beam(p+Vector3.UP, p+Vector3.UP-Vector3.RIGHT*2.8, 0.16, 0.23, Color("ae7039"))
	ground.frame = Transform3D.IDENTITY
	ground.finish(self, "CornAndRails")

func _plant() -> void:
	var woods := Woods.new(ground, painted)
	woods.populate(self)
	rng.seed = 4501
	for i in 380:
		var u := rng.randf_range(-73, 73)
		if absf(u-BRIDGE) < 3.1:
			continue
		var p := bank(u, 1 if rng.randf() < 0.5 else -1, rng.randf_range(-0.88, 1.6))
		woods.shore(p, i)
		pool(p,1.87,1.59,0.43)
	ground.finish(self,"Shore")
	var turf := ground
	var far := Forms.new(ground.material,painted)
	for i in 4250:
		var spread := 17.0 if i < 480 else 68.0
		var p := Vector3(rng.randf_range(-spread, spread), 0, rng.randf_range(-spread, spread))
		var u := ALONG.dot(p)
		if absf(ACROSS.dot(p) - center(u)) < radius(u) + 0.84:
			continue
		var on_path := false
		for path in trails:
			var flat := Vector2(p.x, p.z)
			if path.get_closest_point(flat).distance_to(flat) < 2.0:
				on_path = true
				break
		if not on_path:
			if absf(p.x)<23 and absf(p.z)<18:
				woods.g = turf
				woods.tuft(p, i)
			else:
				# The camera is anchored on this clearing. Keep distant
				# cover as a single spray with no individual blossoms.
				for j in 3:
					var d := Vector3.RIGHT.rotated(Vector3.UP,j*2.4+i)*0.38
					far.tri(p-d*0.35,p+d*0.35,p+d+Vector3.UP*0.49,Color("779742") if j else Color("bed166"),Vector3.UP)
	far.finish(self,"FarGrass")
