extends RefCounted
## Shared character recipes. Measurements are in the G2 head frame, +Z forward.
const Forms = preload("../forms.gd")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const O := Vector3.ZERO
const HAND := [Color("bd7041"),Color("8e4a31"),Color("efac72"),Color("cd8756")]
const LOCK := [Color("372035"),Color("341e22"),Color("9e4021"),Color("d4c8b8")]
const COAT := [Color("b8322b"),Color("16476d"),Color("14736c"),Color("623c7e")]
const BAND := [Color("ffc155"),Color("64d3c4"),Color("fc9d44"),Color("f5ad56")]
const IRIS := [Color("6c3722"),Color("8e5126"),Color("2c7964"),Color("394f54")]
const FLAX := Color("ffe8b9")
const INK := Color("301b26")
const COPPER := Color("cc7a36")
var g: Forms
var style: int
var skin: Color
var soft: bool
var hair: Color
var coat: Color
var trim: Color
var origin: Transform3D

func _init(forms: Forms, who: int) -> void:
	g = forms
	style = who
	skin = HAND[who]
	hair = LOCK[who]
	coat = COAT[who]
	trim = BAND[who]
	origin = g.frame
	soft = g.painted

func _curl(p: Vector3, radii: Vector3, roll: float, tint: Color) -> void:
	g.frame = origin*Transform3D(Basis(Z,roll),p)
	g.ball(O,radii,tint,8,5,0.044)
	g.frame = origin

func _ear(side: int) -> void:
	var p := Vector3(side*0.457,-0.045,0.024)
	g.ball(p,Vector3(0.106,0.149,0.087),skin,8,5)
	g.ball(p+Z*0.065,Vector3(0.055,0.085,0.035),skin.lerp(Color("9b3630"),0.55),7,4)
	if style!=1:
		g.ball(p+Vector3(side*0.032,-0.118,0.058),Vector3.ONE*0.051,trim,8,4)
		g.ball(p+Vector3(side*0.032,-0.179,0.059),Vector3(0.028,0.052,0.028),FLAX,6,3)

func head() -> void:
	# Wide cheekbones, narrowing jaw and a shaded hairline.
	g.painted = true
	var start := g.vertices.size()
	g.ball(O,Vector3(0.468,0.49,0.468),skin,26,18)
	var local := origin.affine_inverse()
	for i in range(start,g.vertices.size()):
		var vertex := local*g.vertices[i]
		var d := Vector3(absf(vertex.x),vertex.y,vertex.z)-Vector3(0.264,-0.106,0.36)
		var tone := 1.0-smoothstep(0.028,0.148,d.length())
		g.colors[i] = g.colors[i].lerp(Color("cc4938"),tone*0.534)
	g.ball(Y*0.123-Z*0.138,Vector3(0.504,0.483,0.497),hair,16,9)
	var brow := hair if style!=3 else Color("705246")
	for s: int in [-1,1]:
		_ear(s)
		if style in [0,2]:
			for j in 3:
				var f := Vector3((0.207+j*0.039)*s,-0.076+0.019*(j%2),0.417-j*0.028)
				g.ball(f,Vector3.ONE*0.011,Color("8e462e"),5,3)
		var peak := [0.173,0.186,0.179,0.169][style] as float
		var middle := Vector3(0.181*s,peak+0.007*s,0.406)
		var thickness := 0.024 if style==1 else 0.016
		g.pole(Vector3(0.091*s,0.162,0.438),middle,thickness,thickness,brow,6)
		g.pole(middle,Vector3(0.275*s,0.141,0.353),thickness,0.006,brow,6)
		# Two smile strokes sit on the curved lower face.
		g.pole(Vector3(0,-0.202,0.426),Vector3(0.071*s,-0.188,0.428),0.014,0.015,Color("752f2b"),6)
		g.pole(Vector3(0.071*s,-0.188,0.428),Vector3((0.089+0.014*style)*s,-0.163,0.425),0.015,0.006,Color("752f2b"),6)
	g.ball(Z*0.448-Y*0.063,Vector3(0.068,0.077,0.079),skin.lightened(0.089),9,6)
	if style==1:
		_forester()
	elif style==0:
		_knot()
	elif style==2:
		_plaits()
	else:
		_keeper()
	g.frame = origin
	g.painted = soft

func eyes() -> void:
	# A single child on the eye line. Scale its local Y to blink.
	g.painted = true
	for s: int in [-1,1]:
		var p := Vector3(0.17*s,0,0.432)
		g.frame = origin*Transform3D(Basis(Y,s*0.35),p)
		g.ball(Y*0.006,Vector3(0.085,0.096,0.03),INK,10,6)
		g.ball(Z*0.011-Y*0.004,Vector3(0.078,0.085,0.031),Color("fff3d7"),10,6)
		var gaze := Z*0.036-X*s*0.009
		g.ball(gaze,Vector3(0.06,0.08,0.028),IRIS[style],10,6)
		g.ball(gaze+Z*0.019+Y*0.008,Vector3(0.045,0.064,0.02),INK,9,5)
		g.ball(gaze+Vector3(-0.018,0.041,0.039),Vector3.ONE*0.018,Color.WHITE,6,4)
		g.ball(gaze+Vector3(0.022,-0.017,0.037),Vector3.ONE*0.008,FLAX,5,3)
	g.frame = origin
	g.painted = soft

func _fringe() -> void:
	for s: int in [-1,1]:
		_curl(Vector3(0.405*s,0.159,0.211),Vector3(0.082,0.202,0.11),0.13*s,hair.lightened(0.04))
	for j in 5:
		var p := Vector3((j-2)*0.125,0.327+0.027*cos(1.7*j),0.396-absf(j-2)*0.051)
		_curl(p,Vector3(0.106,0.109,0.106),0.7-j*0.09,hair.lightened((j%3)*0.049))

func _knot() -> void:
	_fringe()
	g.pole(Y*0.242-Z*0.068,Y*0.39-Z*0.086,0.539,0.503,coat,18)
	g.pole(Y*0.361-Z*0.083,Y*0.393-Z*0.086,0.523,0.514,trim,18)
	for j in 7:
		var a := X.rotated(Y,j*TAU/7)
		_curl(Y*0.593-Z*0.229+a*0.138,Vector3(0.188,0.247,0.185),0.36*a.z,hair.lightened(0.033*(j%3)))
	g.pole(Y*0.456-Z*0.23,Y*0.505-Z*0.23,0.294,0.332,trim,14)
	var p := Vector3(-0.434,0.254,0.205)
	g.ball(p,Vector3.ONE*0.101,trim,8,5)
	g.beam(p-Z*0.142,p+Vector3(-0.162,-0.515,-0.518),0.149,0.059,coat)
	g.beam(p-Z*0.121,p+Vector3(-0.213,-0.338,-0.321),0.089,0.06,coat.lightened(0.13))

func _forester() -> void:
	for j in range(-4,5):
		var a := j*0.352
		var p := Vector3(0.39*sin(a),-0.286+0.136*absf(a),0.259*cos(a))
		_curl(p,Vector3(0.138,0.207,0.161),0.19*a,hair.lightened(0.019*(j+5)))
	for s: int in [-1,1]:
		_curl(Vector3(0.103*s,-0.14,0.446),Vector3(0.118,0.045,0.047),-s*0.204,Color("522d22"))
	g.frame = origin*Transform3D(Basis(X,-0.198),Y*0.305-Z*0.113)
	g.pole(O,Y*0.074,0.862,0.906,Color("c07b30"),20)
	g.pole(Y*0.074,Y*0.486,0.908,0.199,Color("f4b958"),20)
	for j in 6:
		var t := (j+0.5)/6
		g.pole(Y*(0.074+t*0.412),Y*(0.088+t*0.412),0.916-t*0.709,0.891-t*0.709,Color("d5943d"),20)
	g.pole(Y*0.213,Y*0.329,0.703,0.49,coat,20)
	g.pole(Y*0.309,Y*0.331,0.537,0.505,trim,20)
	g.pole(Y*0.485,Y*0.553,0.213,0.142,FLAX,10)

func _plaits() -> void:
	_fringe()
	for s: int in [-1,1]:
		for j in 5:
			var p := Vector3(s*(0.435+0.037*(j%2)),0.068-0.115*j,-0.165+j*0.046)
			_curl(p,Vector3(0.126,0.12,0.126),s*0.39,hair.lightened((j%3)*0.06))
		g.ball(Vector3(s*0.448,-0.502,0.068),Vector3(0.113,0.084,0.119),coat)
	g.pole(Y*0.297-Z*0.119,Y*0.385-Z*0.129,0.53,0.477,trim,16)
	var center := Vector3(0.394,0.316,0.272)
	for j in 6:
		g.ball(center+X.rotated(Z,j*TAU/6)*0.071,Vector3.ONE*0.054,FLAX,6,3)
	g.ball(center+Z*0.034,Vector3.ONE*0.063,trim)

func _keeper() -> void:
	for s: int in [-1,1]:
		for i in 5:
			_curl(Vector3(s*(0.09+0.092*i),0.339-0.073*i,0.282),Vector3(0.14,0.157,0.153),0.53*s,hair.darkened(0.046*(i%3)))
		g.pole(Vector3(s*0.247,-0.01,0.401),Vector3(s*0.34,-0.022,0.328),0.008,0.005,Color("914f3b"),5)
	g.ball(Y*0.316-Z*0.182,Vector3(0.62,0.446,0.568),coat,14,8)
	g.pole(Y*0.271-Z*0.158,Y*0.364-Z*0.169,0.642,0.627,trim,16)
	# A shell pin secures the folded edge of the head scarf.
	g.frame = origin*Transform3D(Basis(X,-0.28),Y*0.281+Z*0.471)
	g.pole(-Z*0.042,Z*0.021,0.114,0.101,trim,9)
	g.pole(Z*0.018,Z*0.043,0.072,0.064,Color("146368"),9)
	g.frame = origin
	g.ball(Vector3(-0.56,0.225,-0.062),Vector3(0.168,0.181,0.16),coat)
	g.pole(Vector3(-0.559,0.16,-0.118),Vector3(-0.60,-0.345,-0.258),0.072,0.141,coat,6)
