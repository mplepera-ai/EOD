extends RefCounted
## Rigid mesh pieces. Local limb +Y runs from the proximal joint to the distal one.
const Forms = preload("../forms.gd")
const Timber = preload("../timber.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const O := Vector3.ZERO
const BOOT := Color("65372d")
const SKIN := Color("d7814c")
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

func dress(rig: Node3D, material: Material, straw: bool) -> void:
	g = Forms.new(material, false)
	fabric = Color("195ba1") if straw else Color("d62c23")
	trim = Color("4cd8c3") if straw else GOLD
	# Flared hem, woven sash, diagonal strap and buckle. Pivot at the hips.
	g.pole(-Y*0.16,Y*0.63,0.455,0.388,fabric,12)
	g.pole(-Y*0.17,-Y*0.09,0.46,0.45,trim,12)
	g.ball(Y*0.59,Vector3(0.466,0.304,0.36),fabric,12,6)
	g.pole(Y*0.104,Y*0.26,0.465,0.451,BOOT,12)
	g.box(Vector3(0,0.18,0.452),Vector3(0.185,0.119,0.06),GOLD)
	g.beam(Vector3(-0.32,0.74,0.236),Vector3(0.18,0.215,0.399),0.081,0.061,BOOT)
	g.ball(Vector3(0.446,0.118,-0.07),Vector3(0.114,0.142,0.185),WOOD)
	g.pole(Y*0.696,Y*0.88,0.475,0.281,LINEN,12)
	g.pole(Y*0.675,Y*0.73,0.48,0.462,trim,12)
	g.pole(Y*0.785,Y*0.991,0.19,0.192,SKIN)
	rig.torso = g.finish(rig,"Tunic")
	_head(straw)
	rig.head = g.finish(rig,"Head")
	for i in 2:
		g.pole(O,Y*0.495,0.187,0.151,TROUSERS)
		g.ball(Y*0.49,Vector3.ONE*0.155,TROUSERS)
		rig.thighs.append(g.finish(rig,"Thigh"))
		g.pole(O,Y*0.505,0.147,0.131,BOOT)
		g.pole(Y*0.086,Y*0.155,0.17,0.17,WOOD)
		rig.shins.append(g.finish(rig,"Shin"))
		g.ball(Vector3(0,0.147,0.074),Vector3(0.177,0.146,0.284),BOOT,10,5)
		g.pole(Vector3(0,0,0.08),Vector3(0,0.057,0.08),0.17,0.17,HAIR,10)
		rig.boots.append(g.finish(rig,"Sole"))
		g.ball(O,Vector3.ONE*0.19,fabric)
		g.pole(O,Y*0.516,0.19,0.146,fabric)
		g.pole(Y*0.39,Y*0.497,0.17,0.16,trim)
		g.ball(Y*0.54,Vector3.ONE*0.144,SKIN)
		rig.sleeves.append(g.finish(rig,"Sleeve"))
		g.pole(O,Y*0.57,0.14,0.105,SKIN)
		g.pole(Y*0.305,Y*0.427,0.14,0.135,BOOT)
		rig.forearms.append(g.finish(rig,"Forearm"))
		g.ball(O,Vector3(0.154,0.159,0.169),SKIN)
		g.ball(Vector3((1-2*i)*0.122,0.058,0.052),Vector3.ONE*0.075,SKIN.lightened(0.1))
		rig.hands.append(g.finish(rig,"Hand"))
	_tools(rig)

func _head(straw: bool) -> void:
	g.ball(O,Vector3(0.48,0.485,0.48),SKIN,14,9)
	g.ball(Y*0.117-Z*0.11,Vector3(0.516,0.46,0.48),HAIR,12,8)
	for i: int in [-1,1]:
		g.ball(Vector3(i*0.47,-0.012,0.025),Vector3(0.101,0.14,0.095),SKIN)
		g.ball(Vector3(i*0.174,0.023,0.448),Vector3(0.05,0.085,0.033),HAIR)
		g.ball(Vector3(i*0.174,0.053,0.48),Vector3.ONE*0.017,Color.WHITE)
		g.ball(Vector3(i*0.28,-0.082,0.383),Vector3(0.076,0.039,0.036),Color("bc5e40"))
		g.ball(Vector3(i*0.402,0.147,0.228),Vector3(0.085,0.184,0.109),HAIR)
	g.ball(Z*0.48-Y*0.059,Vector3(0.084,0.09,0.096),SKIN.lightened(0.14))
	g.pole(Vector3(-0.082,-0.186,0.431),Vector3(0.082,-0.186,0.431),0.02,0.02,BOOT)
	if straw:
		g.frame = Transform3D(Basis(X,-0.23),Y*0.282-Z*0.114)
		g.pole(O,Y*0.078,0.872,0.93,Color("bd6f23"),16)
		g.pole(Y*0.078,Y*0.49,0.93,0.19,GOLD,16)
		g.pole(Y*0.24,Y*0.35,0.676,0.486,fabric,16)
		g.pole(Y*0.49,Y*0.56,0.191,0.15,LINEN,10)
		g.frame = Transform3D.IDENTITY
	else:
		g.pole(Y*0.153-Z*0.046,Y*0.361-Z*0.074,0.539,0.493,fabric,14)
		g.ball(Y*0.565-Z*0.325,Vector3(0.334,0.354,0.31),HAIR,12,7)
		g.pole(Y*0.428-Z*0.298,Y*0.498-Z*0.298,0.317,0.343,trim,12)
		g.ball(Vector3(-0.434,0.19,-0.32),Vector3.ONE*0.146,fabric)
		g.beam(Vector3(-0.434,0.19,-0.32),Vector3(-0.56,-0.22,-0.512),0.162,0.059,fabric)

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
