extends RefCounted
## Local gable, cairn and cut timber recipes. No construction state.
const Forms = preload("forms.gd")
const UP := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const BARK := Color("834127")
const CUT := Color("ffcf82")

static func cottage(g: Forms, unfinished: bool) -> void:
	var wood := Color("945739") if g.painted else Color("ae5428")
	var dark := Color("614139") if g.painted else Color("74351e")
	var plaster := Color("edd9ae") if g.painted else Color("ffebbc")
	var trim := Color("217573") if g.painted else Color("137475")
	var roof := Color("ca924b") if g.painted else Color("d95329")
	var stone := Color("938888")
	var peak := 6.6
	g.box(UP*0.16, Vector3(8.35,0.38,6.45), dark)
	for j in 12:
		g.box(Vector3((j-5.5)*0.66,0.38,0), Vector3(0.63,0.14,6.08), CUT.darkened(0.07*(j%3)))
	for side: int in [-1,1]:
		var x: float = side * 3.86
		var z: float = side * 3.0
		for j in 9:
			g.ball(Vector3(j-4,0.22,z), Vector3(0.61,0.38,0.47), stone.lightened((j%4)*0.07), 6, 3, 0.17)
		for j in 6:
			g.ball(Vector3(x,0.22,j-2.5), Vector3(0.53,0.39,0.67), stone.darkened((j%3)*0.09), 6, 3, 0.17)
		for h in [0.54, 3.65]:
			g.box(Vector3(x,h,0), Vector3(0.42,0.34,6.95), dark)
			g.box(Vector3(0,h,z), Vector3(8.55,0.34,0.39), wood)
		for j in [-3.0,0.0,3.0]:
			var p := Vector3(x,0,j)
			g.beam(p, p+UP*3.98, 0.41, 0.41, wood)
			for h in [0.78,3.31,3.49]:
				g.box(p+UP*h, Vector3(0.45,0.115,0.45), CUT)
			if j != 0:
				g.beam(p+UP*2.17, p+UP*3.65-X*side*1.55, 0.28, 0.26, wood)
		for j in [-1.0,1.0]:
			g.box(Vector3(j*1.03,2.0,z), Vector3(0.27,3.4,0.32), dark)
		g.beam(Vector3(0,3.64,z), Vector3(0,peak,z), 0.33,0.31,wood)
		if not unfinished:
			g.tri(Vector3(-3.9,3.57,z), Vector3(0,peak,z), Vector3(3.9,3.57,z), plaster, Z*side)
			g.box(Vector3(0,2,z), Vector3(7.68,3.25,0.19), plaster)
			g.box(Vector3(x,2,0), Vector3(0.19,3.25,6.0), plaster)
		else:
			# Rough-sawn lower courses leave the openings and joints visible.
			for j in (5 if side < 0 else 2):
				g.box(Vector3(x,0.93+j*0.38,0), Vector3(0.21,0.34,6.0), wood.lightened(0.24+0.07*(j%3)))
				g.box(Vector3(side*2.37,0.93+j*0.38,3), Vector3(2.63,0.34,0.22), wood.lightened(0.34+0.08*(j%2)))
			g.box(Vector3(side*1.94,2,-3), Vector3(3.72,3.15,0.23), plaster)
		var run := Vector3(side*4.66,-3.51,0)
		for i in 5:
			var p := Vector3(0,peak,-3.24+1.62*i)
			g.beam(p, p+run, 0.34,0.36,wood)
			g.beam(p+run*0.96, p+run*1.02, 0.385,0.39,CUT)
		var covered := 2 if unfinished else 5
		for row in 6:
			for i in covered:
				var p := Vector3(0,peak+0.16,-3.44+1.68*i)
				var tint := roof.lightened(((i*5+row*3)%7)*0.026)
				g.beam(p+run*(row/6.0), p+run*((row+1.18)/6.0), 1.66,0.29,tint)
				if g.painted:
					for straw in 7:
						var q := p+Z*(straw-3)*0.23 + UP*0.17
						g.pole(q+run*(row/6.0), q+run*((row+1.28+0.1*sin(i+straw))/6.0), 0.14,0.095,tint.lightened(0.06*(straw%4)), 5)
		if not unfinished:
			var window := Vector3(2.39*side,2.2,3.17)
			g.box(window, Vector3(1.26,1.38,0.21), Color("49343a80"))
			for j in [-1,1]:
				g.box(window+X*j*0.83,Vector3(0.46,1.34,0.18),trim)
			g.box(window+UP*0.1, Vector3(1.29,0.12,0.27), CUT)
			g.box(window, Vector3(0.1,1.39,0.27), CUT)
	g.pole(Vector3(0,peak,-4.5),Vector3(0,peak,4.47),0.27,0.26,dark,8)
	g.box(Vector3(0,0.18,3.72),Vector3(2.45,0.35,0.88),wood)
	# Brass-capped work light under the right rafter.
	var bracket := Vector3(1.279,3.428,3.218)
	g.beam(bracket,bracket+Z*0.734,0.109,0.117,dark)
	var lamp := bracket+Z*0.612
	g.pole(lamp-UP*0.209,lamp,0.282,0.057,trim,6)
	g.pole(lamp-UP*0.643,lamp-UP*0.207,0.214,0.227,Color("ffb64d80"),6)
	g.pole(lamp-UP*0.714,lamp-UP*0.643,0.133,0.279,CUT,6)
	if unfinished:
		for side: int in [-1,1]:
			g.beam(Vector3(-2.55+side*0.55,0,4.94), Vector3(-2.55+side*0.55,4.4,3.1), 0.14,0.16,dark)
		for j in 9:
			g.box(Vector3(-2.55,0.37+j*0.46,4.76-0.19*j),Vector3(1.26,0.13,0.19),CUT)
		# Dyed cloth tied to the ridge pin.
		g.pole(Vector3(0,6.3,3.7), Vector3(0,8.1,3.7), 0.076,0.06,wood)
		g.tri(Vector3(0,8,3.7),Vector3(0,6.99,3.7),Vector3(2.04,7.32,3.85),trim, Z)
		g.tri(Vector3(0,8,3.7),Vector3(0,6.99,3.7),Vector3(2.04,7.32,3.85),trim,-Z)
	else:
		g.box(Vector3(0,1.86,3.12),Vector3(1.82,2.91,0.24),trim)
		g.box(Vector3(2.46,4.9,-1.7),Vector3(1.1,3.95,1.18),stone)
		g.box(Vector3(2.46,6.85,-1.7),Vector3(1.37,0.43,1.38),dark)

static func cairn(g: Forms, p: Vector3) -> void:
	var colors := [Color("776671"), Color("998083"), Color("c59874"), Color("e4c097"), Color("fff0cc")]
	for i in 5:
		var w := 1.67 - 0.27*i
		var shade: Color = colors[i]
		if g.painted:
			shade = shade.lerp(Color("637883"), 0.51)
		g.ball(p+Vector3(0.14*sin(i*3.6),0.41+i*0.71,0),Vector3(w,0.52,w*0.74),shade,8,4,0.17)
	for i in 8:
		var a := i * TAU / 8
		g.ball(p+Vector3(cos(a)*1.8,0.14,sin(a)*1.48),Vector3(0.36,0.3,0.37), Color("b3a592"),6,3,0.18)

static func log_piece(g: Forms, a: Vector3, b: Vector3, r: float) -> void:
	g.pole(a,b,r,r*0.94,BARK,10)
	# Split bark into alternating ridges so the catches of light survive motion.
	var along := (b-a).normalized()
	var radial := along.cross(X if absf(along.y)>0.98 else UP).normalized()
	for j in 7:
		var d := radial.rotated(along,TAU*j/7)
		var start := a.lerp(b,0.05+0.05*(j%3))+d*r*0.96
		var finish := a.lerp(b,0.98-0.055*(j%4))+d*r*0.94
		g.pole(start,finish,r*0.082,r*0.038,BARK.lightened(0.048*(1+j%3)),4)
	var axis := (b-a).normalized()
	for side: int in [-1,1]:
		var p := a if side < 0 else b
		for i in 4:
			var end := p+axis*side*0.012
			g.pole(p,end,r*(0.83-0.19*i),r*(0.83-0.19*i),CUT.darkened(0.16*(i%2)),10)
			p = end

static func logs(g: Forms) -> void:
	var stump := Vector3(-11.12,0,4.8)
	log_piece(g,stump,stump+UP*1.03,0.94)
	for i in 6:
		var dir := X.rotated(UP, i*TAU/6)
		g.pole(stump+UP*0.39+dir*0.44,stump+dir*1.66,0.46,0.14,BARK,6)
	log_piece(g, Vector3(-9.5,0.68,5.07),Vector3(-4.32,0.66,7.52),0.72)
	log_piece(g, Vector3(-7.12,0.85,6.2),Vector3(-7.32,1.7,6.62),0.26)
	for i in 3:
		var p := Vector3(1.74,0.42+0.71*floori(i/2.0),-6.1+(i%2)*0.85+(0.43 if i==2 else 0.0))
		log_piece(g,p,p+X*3.4,0.43)
