extends Node3D
## Modular timber cottage. All parts share the plot pivot. Each construction
## course is one surface and is either present or absent at a given snapshot.
const Forms = preload("../forms.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const O := Vector3.ZERO
const SIDES := [-1,1]
const WOOD := Color("a3512d")
const DARK := Color("65342a")
const OAK := Color("ce7839")
const CUT := Color("fbb65b")
const PLASTER := Color("ffe6b2")
const TEAL := Color("197471")
const MINT := Color("72c9ae")
const TILE := Color("cd4828")
const SHADE := Color("3f343b")
const HONEY := Color("ffbd49")
const STONE := Color("86777a")
const HEIGHT := 7.04
const RUN := Vector3(4.91,-3.47,0)
const EAVE := 3.96
const RIDGE := Y*HEIGHT
var g: Forms
var courses: Array[MeshInstance3D] = []
var survey: MeshInstance3D
var props: MeshInstance3D
var details: MeshInstance3D
var stage := 0

func build(material: Material) -> void:
	g = Forms.new(material,false)
	_stakes()
	survey = g.finish(self,"PeggedOutline")
	_footing()
	courses.append(g.finish(self,"StoneAndSill"))
	_frame()
	courses.append(g.finish(self,"Rafters"))
	_infill()
	courses.append(g.finish(self,"WattleAndDaub"))
	_windows()
	courses.append(g.finish(self,"WindowsAndSunburst"))
	_roof()
	courses.append(g.finish(self,"RidgeAndFascia"))
	_porch()
	courses.append(g.finish(self,"PorchAndChimney"))
	_door()
	courses.append(g.finish(self,"FittedDoorAndLights"))
	_garden()
	details = g.finish(self,"Household")
	_joiners()
	props = g.finish(self,"BuildersTools")

func show_stage(index: int, decorate: bool, course := 3) -> void:
	stage = index
	survey.visible = stage==0
	var complete := 0 if stage==0 else mini((stage-1)*3+course,courses.size())
	for i in courses.size():
		courses[i].visible = i<complete
	details.visible = decorate and stage==4 and course>=2
	props.visible = decorate and stage in [1,2,3] and complete>=2

func _stakes() -> void:
	g.box(Y*0.014,Vector3(8.16,0.018,6.2),Color("b28b54"))
	for i in 12:
		g.box(Vector3(0,0.029,-2.75+0.5*i),Vector3(7.78,0.021,0.467),Color("d0a46d").darkened(0.056*(i%3)))
	for side: int in SIDES:
		for i in 3:
			for p: Vector3 in [Vector3(4*side,0,(i-1)*3),Vector3((i-1)*1.35,0,3*side)]:
				g.pole(p,p+Y*0.76,0.094,0.086,WOOD,6)
				g.pole(p+Y*0.54,p+Y*0.74,0.11,0.11,TEAL)
				g.pole(p+Y*0.74,p+Y*0.8,0.11,0.11,CUT)
		g.beam(Vector3(4*side,0.49,-3),Vector3(4*side,0.49,3),0.068,0.068,PLASTER)
		g.beam(Vector3(-4,0.49,3*side),Vector3(4,0.49,3*side),0.068,0.068,PLASTER)
		g.box(Vector3(4*side,0.024,0),Vector3(0.22,0.089,6),CUT)
		g.box(Vector3(0,0.024,3*side),Vector3(8,0.089,0.22),CUT)
	for s: int in SIDES:
		g.pole(Vector3(s*4,0.76,3),Vector3(s*4,1.6,3),0.05,0.05,WOOD)
		g.tri(Vector3(s*4,1.6,3),Vector3(s*4,1.04,3),Vector3(s*4+0.8,1.27,3.16),TEAL,Z)

func _footing() -> void:
	g.box(Y*0.21,Vector3(8.16,0.42,6.18),DARK)
	for s: int in SIDES:
		for j in 9:
			var p := Vector3((j-4)*0.955,0.254,3.01*s)
			g.ball(p,Vector3(0.66,0.41,0.54),STONE.lightened(0.062*(j%4)),6,3,0.09)
		for j in 6:
			var p := Vector3(4.0*s,0.24,(j-2.5)*0.96)
			g.ball(p,Vector3(0.47,0.385,0.68),STONE.lightened(0.053*(j%3)),6,3,0.14)
		g.box(Vector3(4*s,0.6,0),Vector3(0.41,0.34,6.54),WOOD)
		g.box(Vector3(0,0.6,3*s),Vector3(8.54,0.34,0.4),WOOD)
	for j in 14:
		g.box(Vector3((j-6.5)*0.54,0.49,0),Vector3(0.519,0.152,5.81),CUT.darkened(0.06*(j%3)))
	for j in 3:
		g.box(Vector3(0,0.12+j*0.195,4.12-j*0.42),Vector3(2.72-j*0.15,0.23,0.49),OAK.darkened(0.11*j))

func _frame() -> void:
	for s: int in SIDES:
		g.box(Vector3(0,EAVE,3*s),Vector3(8.74,0.35,0.42),WOOD)
		g.box(Vector3(4*s,EAVE,0),Vector3(0.446,0.39,7.72),DARK)
		for j in [-3,0,3]:
			var p := Vector3(s*4,0,j)
			g.box(p+Y*2.3,Vector3(0.374,3.62,0.374),WOOD)
			for h: float in [0.83,3.66]:
				g.box(p+Y*h,Vector3(0.422,0.124,0.422),OAK)
			g.beam(p+Y*2.49,p+Y*3.91-X*s*1.36,0.258,0.292,OAK)
		var p := Z*3*s
		g.beam(p+Y*4,p+RIDGE,0.277,0.29,WOOD)
		for k: int in SIDES:
			g.beam(p+Y*4+X*k*2.8,p+Y*5.82+X*k*0.28,0.208,0.231,WOOD)
			g.box(Vector3(1.09*k,2.235,3*s),Vector3(0.246,3.4,0.305),DARK)
	courses.append(g.finish(self,"UprightsAndBents"))
	for s: int in SIDES:
		for j in range(-2,3):
			var a := RIDGE + Z*(j*1.69)
			g.beam(a,a+Vector3(s*RUN.x,RUN.y,0),0.245,0.28,WOOD)
	g.beam(RIDGE-Z*4.25,RIDGE+Z*4.25,0.318,0.332,DARK)

func _infill() -> void:
	for s: int in SIDES:
		for k: int in SIDES:
			g.box(Vector3(k*2.49,2.27,2.971*s),Vector3(2.78,3.04,0.144),PLASTER)
			g.box(Vector3(3.96*s,2.26,1.5*k),Vector3(0.161,3.05,2.85),PLASTER.darkened(0.048))
			for j in 4:
				var tint := OAK.lightened(0.084*(j%3))
				g.box(Vector3(2.52*k,0.93+j*0.231,3.065*s),Vector3(2.677,0.215,0.102),tint)
				g.box(Vector3(4.051*s,0.93+j*0.231,1.5*k),Vector3(0.11,0.215,2.67),tint)
	courses.append(g.finish(self,"LowerPanels"))
	for s: int in SIDES:
		var mid := Z*3.031*s
		g.tri(mid+Vector3(-4.13,4.001,0),mid+RIDGE,mid+Vector3(4.13,4.001,0),PLASTER,Z*s)
		g.tri(mid+Vector3(-4.13,4.001,0),mid+RIDGE,mid+Vector3(4.13,4.001,0),PLASTER.darkened(0.22),-Z*s)
		g.box(Vector3(0,3.36,3*s),Vector3(1.965,0.938,0.102),PLASTER)
	g.box(Vector3(0,1.848,-3),Vector3(1.993,2.398,0.155),WOOD)
	g.box(Vector3(0,1.82,3),Vector3(1.942,2.318,0.13),SHADE)

func _pane(lit: bool) -> void:
	if lit:
		g.box(Z*0.105,Vector3(1.115,1.12,0.052),Color(HONEY,0.5))
		return
	g.box(O,Vector3(1.32,1.23,0.18),SHADE)
	g.box(Y*0.644,Vector3(1.45,0.145,0.36),DARK)
	g.box(-Y*0.645,Vector3(1.55,0.16,0.45),OAK)
	g.box(Z*0.153,Vector3(1.155,0.075,0.092),WOOD)
	g.box(Z*0.153,Vector3(0.078,1.185,0.092),WOOD)
	for side: int in SIDES:
		g.box(X*side*0.897,Vector3(0.456,1.12,0.16),TEAL)
		for h: float in [-0.36,0.36]:
			g.box(Vector3(0.897*side,h,0.089),Vector3(0.498,0.08,0.045),MINT)

func _windows(lit := false) -> void:
	for side: int in SIDES:
		g.frame = Transform3D(Basis.IDENTITY, Vector3(side*2.51,2.58,3.133))
		_pane(lit)
		g.frame = Transform3D(Basis(Y,PI*0.5),Vector3(4.132,2.58,side*1.5))
		_pane(lit)
	g.frame = Transform3D.IDENTITY
	if not lit:
		g.box(Vector3(0,2.97,3.165),Vector3(2.41,0.26,0.37),WOOD)
		g.pole(Vector3(0,5.19,3.01),Vector3(0,5.19,3.24),0.594,0.594,DARK,12)
		g.pole(Vector3(0,5.19,3.24),Vector3(0,5.19,3.29),0.445,0.445,TEAL,12)
		for a in 8:
			var dir := X.rotated(Z,a*PI/4)
			g.beam(Vector3(0,5.19,3.315)+dir*0.093,Vector3(0,5.19,3.315)+dir*0.351,0.076,0.071,CUT)

func _roof() -> void:
	for side: int in SIDES:
		var run := Vector3(side*RUN.x,RUN.y,0)
		for row in 9:
			var lo := row/9.0
			var hi := (row+1.089)/9.0
			for j in 11:
				var p := RIDGE+Y*0.236+Z*(j-5)*0.702
				var shade := (row*57+j*13+row*j*7)%19
				var tint := TILE.lightened(shade*0.011).darkened(row*0.009)
				g.beam(p+run*lo-Y*0.036,p+run*hi+Y*0.048,0.704,0.276,tint)
				g.beam(p+run*hi+Y*0.129-Z*0.342,p+run*hi+Y*0.129+Z*0.342,0.103,0.078,tint.darkened(0.166))
	courses.append(g.finish(self,"ClayTiles"))
	for side: int in SIDES:
		var run := Vector3(side*RUN.x,RUN.y,0)
		for k: int in SIDES:
			var p := RIDGE+Z*k*3.895
			g.beam(p,p+run*1.055,0.244,0.387,DARK)
			g.beam(p+Y*0.101+Z*k*0.123,p+run*1.06+Y*0.101+Z*k*0.123,0.072,0.099,CUT)
			g.box(p+run*1.028,Vector3(0.28,0.48,0.344),OAK)
		g.box(RIDGE+run,Vector3(0.266,0.366,8.23),WOOD)
	for j in range(-5,6):
		var p := RIDGE+Z*j*0.759+Y*0.331
		g.pole(p-Z*0.388,p+Z*0.392,0.26,0.291,TILE.lightened(0.098*(j%2)),8)

func _porch() -> void:
	var p := Vector3(2.63,5.1,-1.37)
	g.box(p+Y*0.95,Vector3(0.944,2.69,1.033),STONE)
	for i in 6:
		for j in 2:
			g.box(p+Vector3((j-0.5)*0.494,0.397+i*0.331,0.49),Vector3(0.463,0.289,0.135),STONE.lightened((i+j)%3*0.116))
			g.box(p+Vector3(0.462,0.397+i*0.331,(j-0.5)*0.51),Vector3(0.107,0.292,0.494),STONE.lightened((i+j)%2*0.16))
	g.box(p+Y*2.405,Vector3(1.246,0.331,1.295),DARK)
	g.box(p+Y*2.621,Vector3(1.274,0.131,1.312),OAK)
	g.box(p+Y*2.697,Vector3(0.81,0.064,0.886),SHADE)
	for side: int in SIDES:
		g.box(Vector3(side*1.283,1.79,4.269),Vector3(0.153,3.45,0.159),WOOD)
		g.beam(Vector3(side*1.283,2.41,4.269),Vector3(side*1.283,3.52,3.09),0.145,0.143,OAK)
	for i in range(-3,4):
		var a := Vector3(0.461*i,3.78,3.115)
		g.beam(a,a+Vector3(0,-0.472,1.526),0.456,0.166,TEAL.lightened(0.052*(i%3)))
	g.box(Vector3(0,3.215,4.631),Vector3(3.313,0.171,0.17),DARK)

func _door() -> void:
	_windows(true)
	for j in range(-2,3):
		g.box(Vector3(j*0.375,1.753,3.133),Vector3(0.365,2.165,0.147),TEAL.lightened((j%3)*0.047))
	for h: float in [0.97,2.53]:
		g.box(Vector3(0,h,3.23),Vector3(1.854,0.132,0.084),MINT)
	g.box(Vector3(0.592,1.63,3.25),Vector3(0.207,0.38,0.086),DARK)
	g.ball(Vector3(0.592,1.674,3.36),Vector3.ONE*0.105,HONEY)
	g.pole(Vector3(0,2.036,3.22),Vector3(0,2.036,3.28),0.295,0.295,CUT,8)
	g.pole(Vector3(0,2.036,3.28),Vector3(0,2.036,3.3),0.2,0.2,PLASTER,8)

func _garden() -> void:
	for side: int in SIDES:
		var p := Vector3(side*2.608,0,3.866)
		g.box(p+Y*0.31,Vector3(1.98,0.622,0.864),WOOD)
		g.box(p+Y*0.587,Vector3(2.1,0.187,0.939),OAK)
		for i in 8:
			var q := p+Vector3((i-3.5)*0.241,0.816+0.08*sin(i*5),0.15*cos(i*4))
			g.ball(q,Vector3(0.298,0.331,0.315),Color("448150").lightened(i%3*0.08),6,3,0.17)
			g.ball(q+Vector3(0,0.241,0.114),Vector3.ONE*0.166,[HONEY,PLASTER,Color("ef5435")][i%3],6,3)
		p = Vector3(1.28*side,2.785,4.56)
		g.pole(p,p+Y*0.437,0.042,0.042,DARK)
		g.pole(p-Y*0.281,p+Y*0.127,0.182,0.212,HONEY,6)
		g.pole(p+Y*0.119,p+Y*0.255,0.292,0.063,DARK,6)
		g.pole(p-Y*0.339,p-Y*0.248,0.213,0.197,DARK,6)
	# Threshold mat, rain barrel and three folded bolts of cloth.
	g.box(Vector3(0,0.262,4.12),Vector3(1.46,0.053,0.399),TEAL)
	var barrel := Vector3(4.91,0,2.93)
	g.pole(barrel,barrel+Y*1.32,0.582,0.61,WOOD,12)
	for h: float in [0.16,1.07]:
		g.pole(barrel+Y*h,barrel+Y*(h+0.134),0.638,0.641,SHADE,12)
	g.pole(barrel+Y*1.32,barrel+Y*1.33,0.492,0.496,Color("458591"),12)
	for i in 3:
		g.box(Vector3(-4.52,0.18+i*0.255,3.39),Vector3(1.047,0.25,0.734),[TEAL,CUT,PLASTER][i])
	for side: int in SIDES:
		g.box(Vector3(-4.52+side*0.274,0.418,3.395),Vector3(0.087,0.806,0.765),DARK)
	# The first pennant returns over the door when the household arrives.
	for j in range(-2,3):
		var a := Vector3(0.456*j,3.138,4.659)
		g.tri(a-X*0.175,a+X*0.175,a-Y*0.349+Z*0.064,CUT if j%2==0 else MINT,Z)

func _joiners() -> void:
	for side: int in SIDES:
		g.beam(Vector3(2.62+side*0.538,0,5.01),Vector3(2.62+side*0.538,4.444,3.07),0.154,0.163,DARK)
	for i in 9:
		g.box(Vector3(2.62,0.368+i*0.476,4.849-i*0.208),Vector3(1.224,0.136,0.186),CUT)
	for i in 3:
		g.box(Vector3(5.348,0.097+0.194*i,1.02),Vector3(0.773,0.177,4.43),OAK.lightened(0.06*i))
