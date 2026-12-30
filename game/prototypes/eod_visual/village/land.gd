extends Node3D
const Batch = preload("batch.gd")
const Commons = preload("commons.gd")
const Y := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const PIXELS := 1024
const PX := PIXELS/144.0
const SAND := Color("d1b37d")
const ROOT := Color("724630")
const FOLIAGE := [Color("689846"),Color("438059"),Color("92a943"),Color("287065"),Color("afaf44")]
var atlas: Image
var rng := RandomNumberGenerator.new()
var trees: Array[Vector3] = []
var stands := [[],[],[],[],[]]
var batches: Array[MultiMesh] = []
var summer: Array[ArrayMesh] = []
var distant: Array[ArrayMesh] = []
var grass: MultiMesh
var clusters: Array[Transform3D] = []
var previous := Transform3D.IDENTITY
var extent := Vector2.ZERO
var sizes: Array[float] = []
var layout: Commons
var g: Batch

func _noise(seed_value: int, frequency: float, pixels: int, tile: bool) -> Image:
	var n := FastNoiseLite.new()
	n.seed = seed_value
	n.frequency = frequency
	n.fractal_octaves = 3
	return n.get_seamless_image(pixels,pixels) if tile else n.get_image(pixels,pixels)

func _create_paper() -> ImageTexture:
	var broad := _noise(306,0.12,256,true)
	var fine := _noise(268,0.46,256,true)
	var image := Image.create_empty(256,256,false,Image.FORMAT_RG8)
	for j in 256:
		for i in 256:
			image.set_pixel(i,j,Color(broad.get_pixel(i,j).r,fine.get_pixel(i,j).r,0))
	image.generate_mipmaps()
	return ImageTexture.create_from_image(image)

# Red = static shade, green = worn ground, blue = wash, alpha = lanterns.
func stamp(p: Vector3, w: float, h: float, shade: float, wear := 0.0, lamp := 0.0) -> void:
	var x := (p.x+72)*PX
	var z := (p.z+72)*PX
	var rx := PX*w
	var rz := PX*h
	for j in range(maxi(0,floori(z-rz)),mini(PIXELS,ceili(z+rz))):
		var dz := (j-z)/rz
		var line := 1.0-dz*dz
		for i in range(maxi(0,floori(x-rx)),mini(PIXELS,ceili(x+rx))):
			var dx := (i-x)/rx
			var value := line-dx*dx
			if value<=0:
				continue
			var c := atlas.get_pixel(i,j)
			c.r = maxf(c.r,value*value*shade)
			c.g = maxf(c.g,value*wear)
			c.a = maxf(c.a,value*value*lamp)
			atlas.set_pixel(i,j,c)

func build(plan: Commons, materials: Array[ShaderMaterial]) -> void:
	layout = plan
	rng.seed = 268
	atlas = _noise(53698,0.009,PIXELS,false)
	atlas.convert(Image.FORMAT_RGBA8)
	# Swizzle one low-frequency wash into the blue channel.
	var packed := atlas.get_data()
	for i in range(0,packed.size(),4):
		packed[i] = 0
		packed[i+1] = 0
		packed[i+3] = 0
	atlas.set_data(PIXELS,PIXELS,false,Image.FORMAT_RGBA8,packed)
	g = Batch.new(materials[0],false)
	g.quad(Vector3(-150,0,-150),Vector3(150,0,-150),Vector3(150,0,150),Vector3(-150,0,150),Color.WHITE)
	g.seal(self,"Meadow")
	g = Batch.new(materials[1],false)
	_trails()
	_bank()
	g.seal(self,"PathsAndStone")
	g = Batch.new(materials[3],false)
	_water()
	g.seal(self,"Irrigation")
	g = Batch.new(materials[2],true)
	_woods()
	_verge()
	var paper := _create_paper()
	atlas.generate_mipmaps()
	var map := ImageTexture.create_from_image(atlas)
	for mat in materials:
		mat.set_shader_parameter("atlas",map)
		mat.set_shader_parameter("grain",paper)
	atlas = null

func _trails() -> void:
	for path in layout.routes:
		for i in range(1,path.size()):
			var a := path[i-1]
			var b := path[i]
			var n := ceili(a.distance_to(b)/0.68)
			for j in n+1:
				var p := a.lerp(b,j/float(n))
				var q := Vector3(p.x,0,p.y)
				var r := rng.randf_range(1.67,2.26)
				stamp(q,r,r,0,1.13)
				if rng.randf()<0.21:
					var width := rng.randf_range(0.084,0.256)
					g.ball(q+Vector3(rng.randf_range(-0.84,0.84),0.005,rng.randf_range(-0.7,0.7)),
						Vector3(width,0.017,width*0.57),SAND.lightened(rng.randf()*0.31),5,2,0.11)
	for p in layout.homes:
		stamp(p-X*1.05-Z*1.18,6.9,6.36,1.05)
		# Broad eave silhouette and a soft edge against the footpath.
		for ix in range(-3,3):
			for iz in range(-4,3):
				stamp(p+Vector3(ix*0.98-0.39,0,iz*0.927-0.15),2.8,2.7,0.91)
		for i in range(-2,3):
			for s: int in [-1,1]:
				stamp(p+Vector3(i,0,s*2.1),2.45,1.59,0.7)
		stamp(p+Z*2.66,4.7,4.1,0,0.81,1)
	for p in layout.sites:
		if p.round:
			stamp(p.p,4.1,4.36,0.43,1.23,0.81)
	stamp(Commons.MILL-Vector3(2,0,2.6),8.56,9.11,1.0)
	stamp(Commons.MILL+Z*3.29,5.2,6.81,0.54,1.36,1)
	for x in [-34,34]:
		var crossing := bridge_x(x)
		stamp(Vector3(crossing-0.53,0,stream(crossing)),4.91,7.8,0.88)
		for side: int in [-1,1]:
			for end: float in [2.85,12.604]:
				var q := Vector3(crossing+1.877*side,0,end+(3.38 if crossing< -40 else 0.0))
				stamp(q,3.14,3.64,0.58,0.0,0.95)

func bridge_x(x: float) -> float:
	return signf(x)*34

func stream(x: float) -> float:
	return 7.29+1.83*sin(x*0.247)+0.67*sin(x*0.413)

static func radius(x: float) -> float:
	return 2.42+0.49*cos(x*0.31)+0.23*sin(x*0.795)

func _water() -> void:
	# Three shallow-to-deep bands. The left channel widens into the pond.
	for side: int in [-1,1]:
		for i in range(24,174):
			var x := side*i*0.62
			var xx := x+side*0.62
			for s: int in [-1,1]:
				var a := Vector3(x,0.037,stream(x))
				var b := Vector3(xx,0.037,stream(xx))
				var da := Z*s*radius(x)
				var db := Z*s*radius(xx)
				g.quad(a,b,b+db*0.665,a+da*0.665,Color("317b90"))
				g.quad(a+da*0.665,b+db*0.665,b+db*0.898,a+da*0.898,Color("459e9c"))
				g.quad(a+da*0.898,b+db*0.898,b+db,a+da,Color("74c6a8"))
	var pond := Commons.POND+Y*0.049
	for i in 42:
		var a := X.rotated(Y,i*TAU/42)
		var b := X.rotated(Y,(i+1)*TAU/42)
		g.tri(pond,pond+a*3.91,pond+b*3.91,Color("2d8191"),Y)
		g.quad(pond+a*3.91,pond+b*3.91,pond+b*4.84,pond+a*4.84,Color("459fa1"))
		g.quad(pond+a*4.84,pond+b*4.84,pond+b*5.24,pond+a*5.24,Color("68bfa6"))
	var a := Vector3(15,0.037,stream(15))
	g.pole(a-Y*0.013,a,radius(15),radius(15),Color("55b2a6"),19)

func _stone(p: Vector3, size: float) -> void:
	var color := Color("887d74").lightened(rng.randf_range(0,0.33))
	if p.x<-15 and p.distance_to(Commons.POND)<5.3 and absf(p.z-stream(p.x))<radius(p.x)-0.15:
		return
	g.ball(p,Vector3(1.17,0.67,0.843)*size,color,6,3,0.18)
	stamp(p,1.95*size,1.7*size,0.63)

func _bank() -> void:
	for side: int in [-1,1]:
		for i in range(24,129):
			var x := i*0.62*side
			var xx := x+0.62*side
			for s: int in [-1,1]:
				var a := Vector3(x,0.021,stream(x)+s*radius(x))
				var b := Vector3(xx,0.021,stream(xx)+s*radius(xx))
				var lip := Z*s*0.642
				g.quad(a,b,b+lip,a+lip,SAND)
				if absf(x-bridge_x(x))>2.96 and rng.randf()<0.441:
					_stone(a+lip*0.23,rng.randf_range(0.21,0.794))
	for i in 46:
		var d := X.rotated(Y,i*TAU/46.0)
		var q := Commons.POND+d*5.22
		var other := Commons.POND+X.rotated(Y,(i+1)*TAU/46.0)*5.22
		g.quad(q+Y*0.032,other+Y*0.032,other+d*0.45+Y*0.032,q+d*0.45+Y*0.032,SAND)
		if (d.x<0.3 or d.z>0.14) :
			_stone(q,rng.randf_range(0.323,0.835))
	# The little spring feeds the eastern reach beyond the central path.
	for j in 13:
		var d := -X.rotated(Y,(j-6)*PI/12)
		var p := Vector3(15.0,0,stream(15))+d*radius(15)
		g.ball(p,Vector3(0.833,0.65,0.77)*(0.69+0.267*cos(j*5.99+j)),Color("827a70"),6,3)
		stamp(p,1.21,1.65,0.82)
	for j in 23:
		var q := Commons.POND+X.rotated(Y,j*2.4)*rng.randf_range(2.24,4.53)
		g.pole(q+Y*0.061,q+Y*0.077,0.31,0.342,Color("79ae61"),8)
		if j%4==0:
			for k in 8:
				var d := X.rotated(Y,k*TAU/8+j)
				var p := q+Y*0.114
				g.quad(p,p+d*0.096+d.cross(Y)*0.078,p+d*0.213+Y*0.112,p+d*0.096-d.cross(Y)*0.078,Color("fff2da") if k%2 else Color("eda3a2"))
			g.ball(q+Y*0.177,Vector3(0.075,0.091,0.082),Color("ffb03c"),6,3)
		stamp(q,0.58,0.49,0.77)
		if j%3:
			var edge := X.rotated(Y,j*2.43)
			g.tri(q+Y*0.081,q+edge*0.322+Y*0.081,q+edge*0.21+edge.cross(Y)*0.055+Y*0.081,Color("cbe181"),Y)
	# Painted curls, with moving glints supplied by the water shader.
	for k in 226:
		var x := rng.randf_range(17.3,59.3)*(2*(k%2)-1)
		var p := Vector3(x,0.065,stream(x)+rng.randf_range(-1.47,1.47))
		var len := rng.randf_range(0.127,0.96)
		g.tri(p-X*len,p+X*len,p+Z*0.086,Color("a6dfce"),Y)

func _tree(kind: int, far := false) -> void:
	var leaf: Color = FOLIAGE[kind]
	g.pole(Vector3.ZERO,Y*5.31,0.419,0.161,ROOT,6)
	for j in (0 if far else 4):
		g.pole(Y*0.735,X.rotated(Y,j*1.571)*1.155,0.268,0.098,ROOT,4)
	g.mark(0)
	if kind in [1,3]:
		for k in 3:
			var p := Y*(1.336+1.928*k)
			var r := 2.616-k*0.467
			var end := p+Y*(4.93-0.469*k)
			g.pole(p,end,r*0.86,0,leaf.lightened(0.084*k),5 if far else 9)
			for j in 11:
				var d := X.rotated(Y,j*TAU/11+k*0.324)
				var b := p+d*r-Y*(0.42+0.36*sin(j*2.13))
				var side := d.cross(Y)*r*0.291
				g.tri(end,b-side,b+side,leaf.lightened(k*0.064+0.038*(j%3)),d)
	else:
		for j in 5:
			var p := Y*(4.76+sin(j*6.05))+X.rotated(Y,j*1.57)*1.36
			if j==4:
				p = Y*6.55
			g.ball(p,Vector3(1.98,1.78,2.05),leaf.lightened(0.057*j),5 if far else 6,3 if far else 4,0.182)
			var sprig := X.rotated(Y,j*1.69)*1.23+Y*1.06
			g.ball(p+sprig,Vector3(1.14,1.023,1.246),leaf.lightened(0.125+0.052*j),5 if far else 6,2 if far else 3,0.193)
	g.mark(1.0)

func _woods() -> void:
	for i in 1350:
		var p := Vector3(rng.randf_range(-75,75),0,rng.randf_range(-64,64))
		var size := rng.randf_range(0.597,1.191)
		if absf(p.x)<37 and absf(p.z)<31:
			size *= 0.764
		var reach := size*2.1
		if absf(p.x)>11 and absf(p.z-stream(p.x))<radius(p.x)+reach+1.3:
			continue
		if not layout.clear_for_tree(p,reach):
			continue
		# Front clearance keeps crowns off doorways and the south lane.
		if absf(p.x)<39 and p.z>26 and p.z<35:
			continue
		var clear := true
		for j in trees.size():
			if p.distance_squared_to(trees[j])<pow((sizes[j]+size)*2.68,2):
				clear = false
				break
		if not clear:
			continue
		trees.append(p)
		sizes.append(size)
		var k := rng.randi_range(0,4)
		stands[k].append(Transform3D(Basis(Y,rng.randf()*TAU).scaled(Vector3.ONE*size),p))
		stamp(p-Vector3(2.13,0,2.41)*size,6.8*size,6.44*size,1.21)
		stamp(p-Vector3(1.28,0,1.32)*size,4.64*size,4.58*size,0.967)
		stamp(p,2.63*size,2.64*size,0.917)
	for k in stands.size():
		_tree(k)
		var group: Array[Transform3D] = []
		group.assign(stands[k])
		var mm := g.repeat(self,"Copse",group).multimesh
		# Give each stand permanent bounds. Unused slots in a compacted
		# MultiMesh can retain positions from the preceding camera pass.
		var box := mm.mesh.get_aabb()
		var bounds := group[0]*box
		for xf in group:
			bounds = bounds.merge(xf*box)
		mm.custom_aabb = bounds.grow(0.32)
		batches.append(mm)
		summer.append(mm.mesh)
		_tree(k,true)
		distant.append(g.bake())

# The default MultiMesh bounds span the entire wood. Compact the five
# instance lists only on a view change. Leave extra room for wind and
# rotation of the most irregular branch, even at the edge of a frame.
func trim(camera: Camera3D, full := false) -> int:
	var size := camera.get_viewport().get_visible_rect().size
	var half := 0.5*camera.size*Vector2(size.x/maxf(size.y,1.0),1)
	if not full and previous==camera.global_transform and extent==half:
		return -1
	previous = camera.global_transform
	extent = Vector2.ZERO if full else half
	var to_view := previous.affine_inverse()
	var total := 0
	for k in batches.size():
		var mm := batches[k]
		mm.mesh = distant[k] if camera.size>=40 else summer[k]
		var n := 0
		for xf: Transform3D in stands[k]:
			var center := to_view*(xf*Vector3(0,4.5,0))
			var span := xf.basis.y.length()*6.3+0.31
			if full or (absf(center.x)<half.x+span and absf(center.y)<half.y+span):
				mm.set_instance_transform(n,xf)
				n += 1
		mm.visible_instance_count = n
		total += n
	# The wide camera sees the grassy pigment. Only nearby views submit
	# individual blades. Cache the result when playback is stationary.
	var count := 0
	if camera.size<40:
		for xf in clusters:
			var p := to_view*xf.origin
			if absf(p.x)<=half.x+1.7 and absf(p.y)<=half.y+1.7:
				grass.set_instance_transform(count,xf)
				count += 1
	grass.visible_instance_count = count
	return total

func _verge() -> void:
	for i in 3400:
		var p := Vector3(rng.randf_range(-56,56),0,rng.randf_range(-47,47))
		if layout.pick(p)!=-1 or absf(p.x)>12 and absf(p.z-stream(p.x))<radius(p.x)+0.86:
			continue
		if atlas.get_pixel(int((p.x+72)*PX),int((p.z+72)*PX)).g>0.148:
			continue
		var s := rng.randf_range(0.48,1.42)
		clusters.append(Transform3D(Basis(Y,rng.randf()*TAU).scaled(Vector3.ONE*s),p))
		stamp(p,0.72*s,0.632*s,0.268)
		if i%13==0:
			g.ball(p+Y*0.248,Vector3(0.647,0.606,0.636)*s,Color("528743").lightened(0.054*(i%4)),6,3,0.129)
			for j in 3:
				var d := X.rotated(Y,j*2.39+i)
				var bud := p+Y*(0.246+0.464*s)+d*0.277*s
				g.ball(bud,Vector3.ONE*0.121*s,[Color("ffdf76"),Color("e76237"),Color("fff9cc")][i%3],5,2)
			stamp(p,1.42,1.51,0.61)
	g.mark(0.268)
	g.seal(self,"Bramble")
	# Tufts follow the waterline, including the shallow edge of the pond.
	for j in 265:
		var d := X.rotated(Y,j*2.4)
		var p := Commons.POND+d*(5.57+0.091*(j%7))
		if j>66:
			var x := (-1 if j%2 else 1)*(16.3+0.38*(j-66)/2)
			if absf(x-bridge_x(x))<2.6 or x<0 and x>-22.5:
				continue
			p = Vector3(x,0,stream(x)+(1 if j%4<2 else -1)*(radius(x)+0.613+0.084*(j%5)))
		var scale_factor := 0.74+0.104*(j%6)
		clusters.append(Transform3D(Basis(Y,2.42*j).scaled(Vector3.ONE*scale_factor),p))
		stamp(p,0.71,0.66,0.442)
	for j in 9:
		var d := X.rotated(Y,j*2.407)*(0.15+0.046*(j%4))
		var side := d.cross(Y)*0.313
		var top := d*1.67+Y*(0.28+0.093*(j%5))
		var bend := d.lerp(top,0.62)-d*0.163
		var hue := Color("457934").lightened(0.039*(j%4))
		g.quad(d-side,d+side,bend+side*0.46,bend-side*0.46,hue,Y)
		g.mark(0.0)
		g.tri(bend-side*0.46,bend+side*0.46,top,Color("a5c64e").darkened(j%3*0.124),Y)
		# Weight by height so the tips wave without splitting the blades.
		g.mark(0)
		for k in range(g.vertices.size()-9,g.vertices.size()):
			g.flags[k].x = g.vertices[k].y*0.86
			g.normals[k] = g.normals[k].lerp(Y,0.72).normalized()
	grass = g.repeat(self,"Tufts",clusters).multimesh
	grass.custom_aabb = AABB(Vector3(-80,-1,-80),Vector3(160,4,160))
	for j in 168:
		var x := rng.randf_range(16,56)*(2*(j%2)-1)
		if absf(x-bridge_x(x))<3.4 or (x<0 and absf(x+16)<4.55):
			continue
		var p := Vector3(x,0.026,stream(x)+radius(x)*(-1 if j%3 else 1))
		for i in 3:
			var a := p+X*0.241*i
			var b := a+Y*(0.71+0.451*sin(j*1.141+i))
			g.pole(a,b,0.079,0.036,Color("648937"),4)
			if i==1:
				g.pole(b,b+Y*0.341,0.099,0.068,ROOT,5)
	g.mark(0.72)
	g.seal(self,"Reeds")
