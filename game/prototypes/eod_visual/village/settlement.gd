extends Node3D
## Compact kit following G3's palette, smaller to retain the original home plots.
const Batch = preload("batch.gd")
const Commons = preload("commons.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const O := Vector3.ZERO
const SIDES := [-1,1]
const DARK := Color("65342a")
const WOOD := Color("a3512d")
const OAK := Color("c77b40")
const CUT := Color("ffbf6c")
const TEAL := Color("207575")
const PLASTER := Color("ffe7b9")
const BRICK := Color("c74629")
const STONE := Color("8e7b77")
const LINEN := Color("ffefcb")
var g: Batch
var wheel: MeshInstance3D
var drops: MeshInstance3D
var hearths: Array[Vector3] = []

func build(plan: Commons, mats: Array[ShaderMaterial]) -> void:
	g = Batch.new(mats[1],false)
	for i in plan.homes.size():
		var p := plan.homes[i]
		g.frame = Transform3D(Basis.IDENTITY,p)
		_house([BRICK,Color("924b30"),Color("bd552c"),TEAL,TEAL,BRICK,BRICK,Color("ac5f2c")][i],i)
		hearths.append(p+Vector3(1.53,5.75,-0.946))
		if i%2==1:
			g.seal(self,"Cottages")
	g.frame = Transform3D.IDENTITY
	_mill()
	for site in plan.sites:
		if site.round:
			g.frame = Transform3D(Basis.IDENTITY,site.p)
			_service(site.title=="Shared table")
	g.frame = Transform3D.IDENTITY
	g.seal(self,"Commons")
	for side: int in SIDES:
		_bridge(side*34)
	g.seal(self,"Footbridges")
	for i in plan.plots.size():
		g.frame = Transform3D(Basis.IDENTITY,plan.plots[i])
		_plot(i)
		g.seal(self,"Plot")
	_crops(plan,mats[2])
	_weather(mats[5])

func _house(tile: Color, index: int) -> void:
	var plaster := PLASTER.darkened(index%3*0.043)
	g.box(Y*1.65,Vector3(4.97,3.202,4.371),plaster)
	g.box(Y*0.21,Vector3(5.11,0.438,4.48),STONE)
	for s: int in SIDES:
		for t: int in SIDES:
			g.box(Vector3(s*2.403,1.723,t*2.121),Vector3(0.21,3.027,0.229),WOOD)
		g.box(Vector3(0,3.164,s*2.186),Vector3(5.236,0.239,0.234),WOOD)
		g.box(Vector3(0,0.523,s*2.193),Vector3(5.132,0.19,0.197),WOOD)
		g.box(Vector3(s*2.474,1.742,0),Vector3(0.187,3.0,0.214),WOOD)
		g.tri(Vector3(-2.54,3.174,s*2.178),Vector3(0,5.184,s*2.178),Vector3(2.54,3.174,s*2.178),plaster,Z*s)
		g.box(Vector3(s*1.552,1.88,2.241),Vector3(1.121,1.141,0.212),DARK)
		g.mark(0)
		g.box(Vector3(s*1.552,1.88,2.361),Vector3(0.899,0.944,0.046),Color("705246"))
		g.mark(1)
		g.box(Vector3(s*1.552,1.88,2.41),Vector3(0.067,1.03,0.068),WOOD)
		g.box(Vector3(s*1.552,1.88,2.41),Vector3(0.98,0.068,0.068),WOOD)
		for h: int in SIDES:
			g.box(Vector3(s*1.552+h*0.69,1.88,2.239),Vector3(0.27,1.125,0.108),TEAL)
		g.box(Vector3(s*1.552,1.292,2.358),Vector3(1.33,0.16,0.416),OAK)
		if (s+index)%3!=0:
			for j in 4:
				var q := Vector3(s*1.552+j*0.258-0.398,1.44,2.482)
				g.ball(q,Vector3(0.197,0.175,0.18),Color("60853b"),5,2)
				g.ball(q+Y*0.173,Vector3.ONE*0.108,LINEN if index%2 else BRICK,5,2)
		var ridge := Y*5.221
		var slope := Vector3(s*3.054,-2.214,0)
		for i in 6:
			var p := ridge+slope*(i/6.0)
			var q := ridge+slope*((i+1.16)/6.0)+Y*0.052
			g.mark(0)
			g.beam(p,q,5.58,0.247,tile.lightened((i+index)%3*0.048))
			g.mark(2,i%2)
			g.beam(q-Z*2.783,q+Z*2.783,0.09,0.086,tile.darkened(0.21))
		for end: int in SIDES:
			var p := ridge+Z*end*2.822
			g.beam(p,p+slope*1.055,0.145,0.276,DARK)
			g.beam(p+Z*end*0.082,p+slope*1.045+Z*end*0.082,0.048,0.079,CUT)
		g.box(ridge+slope,Vector3(0.18,0.243,5.78),WOOD)
	g.pole(Vector3(0,5.315,-2.987),Vector3(0,5.315,3.016),0.202,0.208,tile.darkened(0.28),7)
	var stack := Vector3(1.53,5.54,-0.946)
	g.box(stack-Y*0.82,Vector3(0.722,1.882,0.767),STONE)
	g.box(stack,Vector3(0.884,0.302,0.938),DARK)
	g.box(stack+Y*0.163,Vector3(0.98,0.144,0.96),OAK)
	g.box(Vector3(0,1.292,2.23),Vector3(1.295,2.147,0.205),DARK)
	g.box(Vector3(0,1.29,2.346),Vector3(1.05,1.926,0.074),TEAL)
	for j in range(-2,3):
		g.box(Vector3(0.207*j,1.29,2.394),Vector3(0.191,1.901,0.033),TEAL.lightened(0.054*(j%3)))
	for h: float in [0.584,1.981]:
		g.box(Vector3(-0.282,h,2.432),Vector3(0.488,0.091,0.061),DARK)
		g.box(Vector3(-0.194,h,2.467),Vector3(0.054,0.054,0.016),CUT)
	g.pole(Vector3(0.311,1.202,2.399),Vector3(0.311,1.202,2.55),0.074,0.082,CUT,7)
	for s: int in SIDES:
		g.beam(Vector3(s*0.619,1.902,2.288),Vector3(s*0.619,2.432,2.951),0.123,0.142,DARK)
		g.beam(Vector3(s*1.84,3.243,2.224),Vector3(s*0.547,4.432,2.224),0.116,0.119,WOOD)
		g.box(Vector3(s*0.988,3.643,2.236),Vector3(0.105,0.928,0.136),WOOD)
	for row in 4:
		g.box(Vector3(1.53,4.685+0.219*row,-0.541),Vector3(0.716,0.034,0.055),DARK)
	g.box(Vector3(0,0.138,2.53),Vector3(1.78,0.276,0.84),OAK)
	g.box(Vector3(0,2.445,2.56),Vector3(1.797,0.169,0.991),WOOD)
	g.pole(Vector3(0,3.982,2.146),Vector3(0,3.982,2.302),0.443,0.443,TEAL,10)
	for j in 6:
		var p := Vector3(0,3.982,2.318)
		g.beam(p,p+X.rotated(Z,j*TAU/6)*0.321,0.064,0.069,CUT)
	g.mark(0)
	g.ball(Vector3(0.717,2.089,2.611),Vector3(0.145,0.229,0.152),CUT,6,3)
	g.mark(1)

func _mill() -> void:
	var p := Commons.MILL
	g.pole(p,p+Y*8.15,3.22,2.184,PLASTER,16)
	for i in 4:
		var h := 0.3+i*2.54
		var r := 3.331-h*0.126
		g.pole(p+Y*h,p+Y*(h+0.226),r,r-0.02,DARK,16)
	g.pole(p+Y*8.01,p+Y*11.77,3.06,0.116,BRICK,16)
	g.pole(p+Y*7.894,p+Y*8.07,3.12,3.12,WOOD,16)
	for j in 6:
		var dir := Z.rotated(Y,j*TAU/6)
		g.beam(p+dir*3.01+Y*8.141,p+Y*11.741,0.125,0.154,WOOD)
		var q := p+dir*2.847+Y*3.84
		g.box(q,Vector3(0.735,0.948,0.716),WOOD)
		g.mark(0)
		g.box(q+dir*0.11,Vector3(0.655,0.734,0.638),Color("774538"))
		g.mark(1)
	g.box(p+Y*1.32+Z*3.067,Vector3(1.63,2.59,0.226),TEAL)
	g.box(p+Z*3.36+Y*0.154,Vector3(2.32,0.349,1.08),OAK)
	g.pole(p+Y*11.63,p+Y*12.97,0.111,0.073,WOOD)
	g.tri(p+Y*12.91,p+Y*12.01,p+Y*12.428+X*2.17,TEAL,Z)
	g.seal(self,"Windmill")
	for k in 4:
		var a := X.rotated(Z,k*PI/2)
		var b := Y.rotated(Z,k*PI/2)
		g.beam(O,a*6.711,0.201,0.235,DARK)
		for j in 7:
			var q := a*(1.46+0.756*j)
			g.beam(q,q+b*1.347,0.124,0.126,OAK)
			if j<6:
				g.quad(q+Z*0.071,q+Z*0.071+a*0.728,q+Z*0.071+a*0.728+b*1.29,q+Z*0.071+b*1.29,
					LINEN if j<5 else TEAL,Z)
				g.quad(q-Z*0.071,q-Z*0.071+a*0.728,q-Z*0.071+a*0.728+b*1.29,q-Z*0.071+b*1.29,LINEN,-Z)
	g.pole(-Z*0.87,Z*0.391,0.685,0.538,WOOD,10)
	g.pole(Z*0.392,Z*0.535,0.364,0.364,CUT,10)
	wheel = g.seal(self,"Sails")
	wheel.position = p+Y*7.425+Z*3.59

func _service(table: bool) -> void:
	if table:
		g.box(Y*1.094,Vector3(1.35,0.191,3.75),OAK)
		g.box(Y*1.21,Vector3(1.38,0.056,1.2),BRICK)
		for s: int in SIDES:
			g.box(Vector3(0,0.573,s*1.26),Vector3(1.13,1.126,0.185),DARK)
		for j in 3:
			g.pole(Vector3(0,1.22,(j-1)*1.29),Vector3(0,1.45,(j-1)*1.29),0.228,0.441,LINEN)
			g.pole(Vector3(0,1.45,(j-1)*1.29),Vector3(0,1.48,(j-1)*1.29),0.362,0.362,CUT)
	else:
		for s: int in SIDES:
			g.box(X*s*0.95+Y*0.177,Vector3(1.621,0.193,2.86),TEAL)
			g.box(Vector3(s*0.95,0.338,-1.02),Vector3(1.42,0.191,0.512),LINEN)

static func lantern(batch: Batch, p: Vector3) -> void:
	batch.pole(p,p+Y*0.093,0.288,0.243,DARK,6)
	batch.mark(0)
	batch.pole(p+Y*0.093,p+Y*0.567,0.213,0.238,Color("ffb43c"),6)
	batch.mark(1)
	for i in 3:
		var d := X.rotated(Y,i*TAU/3)
		batch.beam(p+d*0.223+Y*0.072,p+d*0.24+Y*0.58,0.044,0.052,DARK)
	batch.pole(p+Y*0.562,p+Y*0.745,0.361,0.066,TEAL,6)
	batch.pole(p+Y*0.722,p+Y*0.824,0.084,0.046,CUT,5)
	batch.mark(0)

func _bridge(x: float) -> void:
	for i in 22:
		var t := (i+0.5)/22.0
		var p := Vector3(x,0.061+0.49*sin(t*PI),2.85+t*9.754)
		g.box(p,Vector3(4.18,0.152,0.425),OAK.darkened(0.051*(i%4)))
	for side: int in SIDES:
		var prev := O
		for j in 7:
			var t := j/6.0
			var p := Vector3(x+1.877*side,0.06+0.49*sin(t*PI),2.85+t*9.754)
			g.pole(p-Y,p+Y*1.296,0.156,0.156,DARK)
			g.pole(p+Y*1.174,p+Y*1.341,0.189,0.197,CUT)
			if j in [0,6]:
				lantern(g,p+Y*1.337)
			if j>0:
				g.beam(prev+Y*1.04,p+Y*1.04,0.173,0.161,WOOD)
				g.beam(prev,p,0.228,0.327,DARK)
			prev = p

func _plot(i: int) -> void:
	# Match all four corners and keep the two recorded walking strips open.
	for j in 13:
		var x := (j-6)*1.125
		if i!=1 and absf(absf(x)-4.94)<0.701:
			continue
		g.box(Vector3(x,0.043,0),Vector3(0.998,0.102,14.1),Color("9f6236").lightened(j%3*0.048))
	for sign_x: int in SIDES:
		for j in 7:
			var p := Vector3(7.52*sign_x,0,(j-3)*2.5)
			g.pole(p,p+Y*1.181,0.125,0.106,WOOD,6)
			g.pole(p+Y*1.114,p+Y*1.253,0.141,0.143,LINEN,6)
			if j>0 and (i==1 or j>1):
				g.beam(p+Y*0.71,p+Y*0.71-Z*2.5,0.117,0.116,OAK)
	var signpost := Vector3(-7.61,0,7.51)
	g.pole(signpost,signpost+Y*3.09,0.127,0.111,DARK,7)
	for k in i+1:
		var a := signpost+Y*(2.96-k*0.468)
		g.box(a-X*0.758,Vector3(1.563,0.338,0.098),[LINEN,BRICK,TEAL][i])

func _crops(plan: Commons, mat: ShaderMaterial) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 21631
	for i in 3:
		g = Batch.new(mat,false)
		var transforms: Array[Transform3D] = []
		for j in 13:
			var x := (j-6)*1.125
			if i!=1 and absf(absf(x)-4.94)<0.701:
				continue
			for k in 22:
				var z := (k-10.5)*0.63
				if i!=1 and (absf(z+5.5)<0.756 or (absf(x)<1.27 and z>5.72)):
					continue
				var p := plan.plots[i]+Vector3(x+rng.randf_range(-0.104,0.104),0.092,z)
				transforms.append(Transform3D(Basis(Y,rng.randf_range(-0.15,0.15)).scaled(Vector3.ONE*rng.randf_range(0.827,1.191)),p))
		for s: int in SIDES:
			var a := X*0.158*s
			var tip := a+Vector3(0.097*s,0.859+0.091*s,0)
			# Open stalks and tapered grain. Weld the wind weights at
			# the ear, saving the invisible caps on every plant.
			for j in 4:
				var u := X.rotated(Y,PI*0.5*j)
				var v := X.rotated(Y,PI*0.5*(j+1))
				g.quad(a+u*0.13,a+v*0.13,tip+v*0.196,tip+u*0.196,Color("799436"),u+v)
				g.tri(tip+u*0.204,tip+v*0.204,tip+Y*0.489+X*0.083*s,
					[Color("efbc46"),Color("f3cc50"),Color("d99d33")][i],u+v)
				for vertex in range(g.flags.size(),g.vertices.size()):
					g.flags.append(Vector2(g.vertices[vertex].y*0.513,0))
		g.repeat(self,"Sheaves",transforms)

func _weather(mat: ShaderMaterial) -> void:
	g = Batch.new(mat,true)
	for i in 6:
		g.ball(O,Vector3(0.89,0.918,1.11),Color("e4d7c2"),6,3,0.169)
		g.mark(1,i/6.0)
	var vents: Array[Transform3D] = []
	for i in [0,3,4,7]:
		vents.append(Transform3D(Basis.IDENTITY,hearths[i]))
	var smoke := g.repeat(self,"HearthSmoke",vents)
	smoke.extra_cull_margin = 4.0
	var rng := RandomNumberGenerator.new()
	rng.seed = 731
	for j in 184:
		var p := Vector3(rng.randf_range(-7.69,6.34),0.45,rng.randf_range(-7.1,7.1))
		g.beam(p,p+Vector3(-0.208,1.46,0),0.066,0.055,Color.WHITE)
		g.mark(2,rng.randf())
		if j%4==0:
			g.ball(p+X,Vector3(0.119,0.11,0.127),Color.WHITE,5,2)
			g.mark(3,rng.randf())
	drops = g.seal(self,"LocalRain")
	drops.extra_cull_margin = 10.0
