extends RefCounted
## Rigid mesh pieces. Local limb +Y runs from the proximal joint to the distal one.
const Forms = preload("../forms.gd")
const Timber = preload("../timber.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const O := Vector3.ZERO
const BOOT := Color("65372d")
const Faces = preload("../atelier/faces.gd")
var skin: Color
const HAIR := Color("432431")
const GOLD := Color("ffbf4e")
const LINEN := Color("ffe6b0")
const STEEL := Color("516575")
const EDGE := Color("cee4df")
const WOOD := Color("934929")
const TROUSERS := Color("40334b")

var g: Forms
var fabric: Color
var trim: Color

func dress(rig: Node3D, material: Material, style: int) -> void:
	g = Forms.new(material, false)
	var portrait := Faces.new(g,style)
	skin = portrait.skin
	fabric = portrait.coat
	trim = portrait.trim
	# Flared hem, woven sash, diagonal strap and buckle. Pivot at the hips.
	g.pole(-Y*0.16,Y*0.63,0.455,0.388,fabric,12)
	g.pole(-Y*0.17,-Y*0.09,0.46,0.45,trim,12)
	g.ball(Y*0.59,Vector3(0.466,0.304,0.36),fabric,12,6)
	g.pole(Y*0.104,Y*0.26,0.465,0.451,BOOT,12)
	g.box(Vector3(0,0.18,0.452),Vector3(0.185,0.119,0.06),GOLD)
	if style==0:
		g.beam(Vector3(-0.35,0.74,0.266),Vector3(-0.126,0.424,0.446),0.094,0.04,BOOT)
		g.beam(Vector3(-0.126,0.424,0.446),Vector3(0.043,0.238,0.463),0.094,0.04,BOOT)
	g.ball(Vector3(0.446,0.118,-0.07),Vector3(0.114,0.142,0.185),WOOD)
	g.pole(Y*0.696,Y*0.88,0.475,0.281,LINEN,12)
	g.pole(Y*0.675,Y*0.73,0.48,0.462,trim,12)
	g.pole(Y*0.785,Y*0.991,0.19,0.192,skin)
	# Folded kerchief, stitching and a brass brooch. All part of one tunic.
	var kerchief := trim if style!=1 else Color("af4329")
	if style==1:
		g.tri(Vector3(-0.27,0.671,0.405),Vector3(0,0.283,0.471),Vector3(0.27,0.671,0.405),kerchief,Z)
	for side: int in [-1,1]:
		g.beam(Vector3(side*0.32,0.796,0.253),Vector3(0,0.546,0.42),0.118,0.074,kerchief)
		for j in (3 if style==3 else 0):
			g.ball(Vector3(side*0.051,0.535-j*0.095,0.433),Vector3(0.025,0.022,0.022),GOLD,6,3)
		g.box(Vector3(side*0.108,0.18,0.451),Vector3(0.032,0.141,0.069),GOLD)
	g.box(Vector3(0,0.18,0.491),Vector3(0.136,0.063,0.009),BOOT)
	for i in 16:
		var a := -PI/2+i*PI/16
		var p := Z.rotated(Y,a)*0.459-Y*0.047
		g.pole(p-X.rotated(Y,a)*0.026,p+X.rotated(Y,a)*0.026,0.009,0.009,LINEN,4)
	g.pole(Vector3(0,0.597,0.406),Vector3(0,0.597,0.494),0.091,0.071,GOLD,10)
	g.pole(Vector3(0,0.597,0.493),Vector3(0,0.597,0.501),0.052,0.05,Color("166966"),10)
	if style==2:
		for side: int in [-1,1]:
			g.beam(Vector3(side*0.289,0.669,0.321),Vector3(side*0.184,0.236,0.447),0.084,0.037,LINEN)
	if style>=2:
		for j in range(-3,3):
			var a := Z.rotated(Y,j*0.21)
			var b := Z.rotated(Y,(j+1)*0.21)
			g.quad(a*0.506-Y*0.245,b*0.506-Y*0.245,b*0.465+Y*0.119,a*0.465+Y*0.119,LINEN.darkened(0.075*(j&1)),a+b)
	rig.torso = g.finish(rig,"Tunic")
	portrait.head()
	rig.head = g.finish(rig,"Head")
	portrait.eyes()
	rig.eyes = g.finish(rig.head,"Eyes")
	rig.eyes.position.y = 0.021
	for i in 2:
		g.pole(O,Y*0.495,0.187,0.151,TROUSERS)
		g.ball(Y*0.49,Vector3.ONE*0.155,TROUSERS)
		rig.thighs.append(g.finish(rig,"Thigh"))
		g.pole(O,Y*0.505,0.147,0.131,BOOT)
		g.pole(Y*0.086,Y*0.155,0.17,0.17,WOOD)
		rig.shins.append(g.finish(rig,"Shin"))
		g.ball(Vector3(0,0.147,0.074),Vector3(0.177,0.146,0.284),BOOT,10,5)
		g.pole(Vector3(0,0,0.08),Vector3(0,0.057,0.08),0.17,0.17,HAIR,10)
		for j in 2:
			g.beam(Vector3(-0.099,0.256,0.105+j*0.072),Vector3(0.099,0.256,0.105+j*0.072),0.026,0.027,Color("dfa85c"))
		rig.boots.append(g.finish(rig,"Sole"))
		g.painted = true
		g.ball(O,Vector3.ONE*0.19,fabric)
		g.pole(O,Y*0.516,0.19,0.146,fabric)
		g.pole(Y*0.39,Y*0.497,0.17,0.16,trim)
		g.ball(Y*0.54,Vector3.ONE*0.144,skin)
		rig.sleeves.append(g.finish(rig,"Sleeve"))
		g.pole(O,Y*0.57,0.14,0.105,skin)
		g.pole(Y*0.305,Y*0.427,0.14,0.135,BOOT)
		rig.forearms.append(g.finish(rig,"Forearm"))
		g.ball(O,Vector3(0.152,0.145,0.151),skin)
		for j in 3:
			g.ball(Vector3((2*i-1)*0.039,-0.078+j*0.075,0.104),Vector3(0.119,0.047,0.071),skin.lightened(j*0.025),7,4)
		g.ball(Vector3((1-2*i)*0.122,0.058,0.052),Vector3.ONE*0.075,skin.lightened(0.1))
		rig.hands.append(g.finish(rig,"Hand"))
		g.painted = false
	_tools(rig)

func _tools(rig: Node3D) -> void:
	for i in 2:
		var end := 1.0 if i==0 else 0.72
		var drop := 0.44 if i==0 else 0.315
		g.pole(-Z*0.396,Z*end,0.068,0.074,WOOD,9)
		for j in 3:
			g.pole(Z*(-0.38+j*0.058),Z*(-0.343+j*0.058),0.076,0.076,GOLD)
		g.box(Z*end,Vector3(0.222,0.412,0.28),STEEL)
		if i==0:
			g.beam(Z*end-Y*0.172,Z*end-Y*0.364,0.124,0.415,STEEL)
			g.box(Z*end-Y*0.397,Vector3(0.079,0.086,0.51),EDGE)
		else:
			g.pole(Z*end-Y*0.18,Z*end-Y*drop,0.125,0.147,EDGE)
		rig.tools.append(g.finish(rig,"Axe" if i==0 else "Hammer"))
	# Two poles bound side by side. The bands touch the ground at local y = -0.24.
	for i: int in [-1,1]:
		var z := Z*i*0.21
		Timber.log_piece(g,z-X*(1.5+0.13*i),z+X*(1.46+0.12*i),0.215)
		for x: float in [-0.91,0.91]:
			g.pole(z+X*(x-0.058),z+X*(x+0.058),0.24,0.24,Color("d89444"),12)
	for x: float in [-0.91,0.91]:
		for y: float in [-0.214,0.214]:
			g.box(Vector3(x,y,0),Vector3(0.116,0.052,0.42),Color("d89444"))
	rig.bundle = g.finish(rig,"TwoTimbers")
	g.pole(-Y*0.119,Y*0.097,0.16,0.258,Color("21646b"),12)
	g.pole(Y*0.081,Y*0.13,0.27,0.27,LINEN,12)
	g.ball(Y*0.13,Vector3(0.221,0.075,0.221),GOLD)
	rig.bowl = g.finish(rig,"Porridge")
