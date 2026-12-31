extends RefCounted
## A shared planting plan, two crown and needle treatments.
const Forms = preload("forms.gd")
const UP := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK

var g: Forms
var painted: bool
var detail := RandomNumberGenerator.new()

func _init(batch: Forms, soft: bool) -> void:
	g = batch
	painted = soft

func populate(grove: Node3D) -> void:
	var layout := RandomNumberGenerator.new()
	layout.seed = 268
	var entries := [{}, {}, {}, {}, {}, {}]
	var points: Array[Vector3] = []
	var hero := [
		Vector3(-12.5,1.09,-6), Vector3(3,0.88,-12), Vector3(-15.3,0.95,8.9),
		Vector3(-9.5,0.8,-13.2), Vector3(8.1,0.65,-9.3), Vector3(-18.8,1.13,-6.0),
		Vector3(-20.2,0.98,13.0), Vector3(-7.8,0.82,19.8), Vector3(-12.2,0.75,20.5)]
	for i in 1460:
		var p := Vector3(layout.randf_range(-69,69),0,layout.randf_range(-58,58))
		var scale := layout.randf_range(0.55,1.35)
		var index := layout.randi_range(0,5)
		if i < hero.size():
			p = hero[i]
			scale = p.y
			p.y = 0
			index = i % 6
		else:
			var u: float = p.dot(grove.ALONG)
			if absf(p.dot(grove.ACROSS) - grove.center(u)) < grove.radius(u) + 2.4:
				continue
			if p.length() < 21 or (p-Vector3(-9,0,0)).length() < 16:
				continue
			if absf(p.z-16)<9 and absf(p.x+33)<10 or absf(p.z+22)<9 and absf(p.x+4)<10:
				continue
			if not _open(p, points, grove, scale):
				continue
		points.append(p)
		grove.pool(p,3.1*scale,3.1*scale,0.89)
		grove.pool(p-Vector3(1.9,0,2.2)*scale,5.5*scale,5.1*scale,1.14)
		var basis := Basis(UP, layout.randf()*TAU).scaled(Vector3.ONE*scale)
		var tile := Vector2i(roundi(p.x/28),roundi(p.z/28))
		if not entries[index].has(tile):
			entries[index][tile] = []
		entries[index][tile].append(Transform3D(basis,p))
	for kind in entries.size():
		detail.seed = 713 + kind
		_tree(kind)
		var source := g.finish(grove, "Pattern")
		# Bound each stand separately so close views can cull the distant trees.
		for stand: Array in entries[kind].values():
			var instances := MultiMesh.new()
			instances.transform_format = MultiMesh.TRANSFORM_3D
			instances.mesh = source.mesh
			instances.instance_count = stand.size()
			for j in stand.size():
				instances.set_instance_transform(j,stand[j])
			var group := MultiMeshInstance3D.new()
			group.multimesh = instances
			group.name = "Copse%d" % kind
			grove.add_child(group,true)
			grove.catalog(instances,stand)
		source.free()
	detail.seed = 9803

func _open(p: Vector3, points: Array[Vector3], grove: Node3D, scale: float) -> bool:
	for hut in grove.HUTS:
		if Vector3(hut.x,0,hut.z+2.1).distance_to(p)<9.9:
			return false
	for path in grove.trails:
		var flat := Vector2(p.x,p.z)
		if path.get_closest_point(flat).distance_to(flat) < 3.5 + scale:
			return false
	for q in points:
		if p.distance_squared_to(q) < 22.0 * scale:
			return false
	return true

func _tree(kind: int) -> void:
	var small := [Color("e68a23"), Color("97bd32"), Color("358660"), Color("f6b42e"), Color("91af34"), Color("277966")]
	var soft := [Color("86a94b"), Color("658d46"), Color("266953"), Color("c2b455"), Color("62934f"), Color("377460")]
	var leaf: Color = soft[kind] if painted else small[kind]
	var bark := Color("70412c") if not painted else Color("655040")
	var height := 7.9 + 0.5*(kind%3)
	g.pole(Vector3.ZERO, UP*height*0.83, 0.61, 0.18, bark, 8)
	for i in 5:
		g.pole(UP*1.3, X.rotated(UP, 1.26*i)*1.38, 0.36,0.12,bark,5)
	if kind % 3 == 2:
		_pine(leaf, height)
		return
	for i in 6:
		var dir := X.rotated(UP, i*2.4)
		var p := dir * (1.97 if i < 5 else 0.2) + UP * (height + (1.68 if i==5 else sin(3.5*i)-1.28))
		var tint := leaf.lightened(0.045*i)
		g.pole(UP*(2.41+0.51*i),p,0.32,0.125,bark,7)
		var radius := Vector3(2.51,2.14+0.15*i,2.44)
		g.ball(p,radius,tint,8,5,0.21)
		if painted:
			for j in 12:
				var normal := Vector3(cos(j*2.6),detail.randf_range(-0.72,1),sin(j*2.6)).normalized()
				var q := p + normal*radius*0.87
				var size := detail.randf_range(0.48,1.24)
				var color := tint.lightened(detail.randf_range(0,0.19))
				g.ball(q,Vector3(1,0.78,1.13)*size,color,6,3,0.28)
				for k in 6:
					var offset := X.rotated(UP,1.05*k)*size
					var a := q + offset
					g.tri(a+UP*size*0.42,a+offset*0.44-UP*0.09,a+offset.cross(UP)*0.45,color,UP+offset)
		else:
			# A small cluster of contrasting painted chips per carved lobe.
			for j in 4:
				var q := p + UP*radius.y*0.86 + X.rotated(UP, j*1.6)*0.79
				g.ball(q,Vector3(0.38,0.23,0.33),tint.lightened(0.32),5,3)

func _pine(leaf: Color, height: float) -> void:
	for i in 4:
		var p := UP*(2.0+i*1.85)
		var r := 3.48-i*0.57
		var tip := p+UP*(height*0.52-i*0.24)
		var tint := leaf.lightened(0.09*i)
		if painted:
			g.pole(p,tip,r*0.75,0.0,tint,10)
			for j in 15:
				var dir := X.rotated(UP, TAU*j/15+i)
				var point := p+dir*r*detail.randf_range(0.7,1.16)-UP*detail.randf_range(0,1.05)
				var cross := dir.cross(UP)*r*0.32
				g.tri(tip,point-cross,point+cross,tint.lightened(detail.randf()*0.13),dir)
				g.tri(tip,point+dir*0.23-UP*0.52,p+cross,tint,dir)
		else:
			g.pole(p,tip,r,0.0,tint,9)
			g.pole(p-UP*0.44,p,r*0.75,r,tint.darkened(0.19),9)

func shore(p: Vector3, i: int) -> void:
	if i % 3 == 0:
		for j in 6:
			var offset := X.rotated(UP,j*2.4)*detail.randf()*0.73
			var top := p+offset*1.6+UP*detail.randf_range(0.6,1.7)
			g.pole(p+offset-UP*0.43,top,0.106,0.037,Color("608448"),4)
			if j%2==0:
				g.pole(top,top+UP*0.44,0.118,0.076,Color("944d2e"),5)
	else:
		var tint := Color("75878a") if painted else Color("ad9281")
		var size := detail.randf_range(0.25,1.31)
		g.ball(p-UP*0.17,Vector3(1,0.74,0.82)*size,tint.lightened(0.1*(i%4)),7,4,0.27)

func tuft(p: Vector3, i: int) -> void:
	var grass := Color("648d43") if painted else Color("86a633")
	if i%3 == 0:
		grass = Color("c7cb75") if painted else Color("f3db68")
	var flower := Color("fdf4d3") if i%2 else Color("e35431")
	var size := detail.randf_range(0.23,0.68)
	for j in 5:
		var offset := X.rotated(UP,j*2.4)*size
		var base := p+offset*0.6
		var side := offset.cross(UP)*0.24
		var top := p+offset+UP*detail.randf_range(0.18,0.55)
		var bend := base.lerp(top,0.62)-offset*0.132
		g.quad(base-side,base+side,bend+side*0.46,bend-side*0.46,grass.darkened(0.11),UP)
		g.tri(bend-side*0.46,bend+side*0.46,top,grass.lightened(0.14),UP)
		if i%9 == 0 and j<3:
			g.ball(top,Vector3(0.14,0.11,0.144),flower,5,2)
	if i%18==0:
		g.ball(p+UP*0.08,Vector3(0.7,0.3,0.51)*size,Color("cdc290"),5,3,0.16)
