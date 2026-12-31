extends Node3D
## G1 pose fixture, driven by the showcase clock. No task, stock or path decisions.
const Forms = preload("forms.gd")
const Timber = preload("timber.gd")
const UP := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const HIDE := Color("653129")
const LINEN := Color("fff0ba")
const SKIN := Color("d48a52")
const HAIR := Color("482727")

var laden: bool
var body: MeshInstance3D
var legs: Array[MeshInstance3D] = []
var arms: Array[MeshInstance3D] = []

func build(material: Material, painted: bool, carrying: bool) -> void:
	laden = carrying
	var g := Forms.new(material, painted)
	var fabric := Color("e63726") if laden else Color("1762a4")
	var trim := Color("ffbd28") if laden else Color("53e3d3")
	g.pole(UP*0.74, UP*1.62, 0.61,0.47, fabric,10)
	g.pole(UP*0.74, UP*0.86, 0.63,0.61, trim,10)
	g.pole(UP*1.05, UP*1.22, 0.6,0.58, HIDE,10)
	g.box(Vector3(0,1.14,0.579), Vector3(0.22,0.17,0.08), Color("f8c54c"))
	g.ball(UP*1.58, Vector3(0.55,0.41,0.44), fabric)
	g.pole(UP*1.71,UP*1.94,0.55,0.34,LINEN,10)
	var Faces = preload("atelier/faces.gd")
	g.frame = Transform3D(Basis.IDENTITY,UP*2.232)
	var face = Faces.new(g,0 if laden else 1)
	face.head()
	g.frame.origin.y += 0.021
	face.origin = g.frame
	face.eyes()
	g.frame = Transform3D.IDENTITY
	if laden:
		# Two bound timbers along the left shoulder, with cut faces at both ends.
		for i in 2:
			var p := Vector3(-0.73-0.24*i,2.055+0.48*i,0)
			Timber.log_piece(g,p-Z*(2.25-i*0.35),p+Z*(1.89-i*0.24),0.296)
		for sign_z in [-1,1]:
			var p := Vector3(-0.85,2.295,1.31*sign_z)
			g.pole(p-Z*0.08,p+Z*0.08,0.553,0.553, Color("dfad60"),12)
	body = g.finish(self, "Porter" if laden else "Forester")
	for side in [-1,1]:
		g.pole(Vector3.ZERO, -UP*0.54,0.195,0.155, Color("584150"),7)
		g.pole(-UP*0.43,-UP*0.69,0.18,0.155, HIDE)
		g.ball(-UP*0.69+Z*0.085,Vector3(0.195,0.16,0.29),HIDE)
		legs.append(g.finish(self,"Boot"))
		var hand := Vector3(side*0.16,-0.67,0.29)
		var elbow := Vector3(side*0.086,-0.43,-0.06)
		if laden and side==-1:
			hand = Vector3(-0.45,0.22,0.6)
			elbow = Vector3(-0.47,-0.20,0.22)
		g.pole(Vector3.ZERO,elbow,0.23,0.19,fabric)
		g.pole(elbow.lerp(Vector3.ZERO,0.28),elbow,0.217,0.2,trim)
		g.pole(elbow,hand,0.156,0.13,SKIN)
		g.ball(hand,Vector3.ONE*0.174,SKIN)
		if not laden and side==1:
			g.pole(hand-Z*0.51-UP*0.16,hand+Z*0.77+UP*0.24,0.069,0.076,HIDE)
			g.box(hand+Z*0.71+UP*0.16,Vector3(0.22,0.56,0.42),Color("485260"))
			g.box(hand+Z*0.71-UP*0.14,Vector3(0.24,0.15,0.51),Color("cfdfdf"))
		arms.append(g.finish(body,"Sleeve"))

func pose(seconds: float) -> void:
	# Two opposite points of a closed trail. Approximate arc travel for the G1 stride.
	var phase := seconds*TAU/17.0 + (PI-0.55 if laden else -0.45)
	var x := 5.18*sin(phase) - 0.5
	var z := 2.77+1.25*cos(phase)+0.16*x
	position = Vector3(x,0.045,z)
	rotation.y = atan2(5.18*cos(phase),-1.25*sin(phase)+0.829*cos(phase))
	var stride := phase*15.0 + 1.95*sin(2.0*phase)
	var bounce := 0.054*absf(sin(stride))
	body.position.y = bounce
	body.rotation.z = 0.045*sin(stride) - (-0.05 if laden else 0.0)
	for i in 2:
		var side := 2*i-1
		var swing := side*sin(stride)
		var lift := maxf(0,side*cos(stride))
		legs[i].position = Vector3(side*0.243,0.85+0.15*lift-0.06*swing*swing,0.08*swing)
		legs[i].rotation.x = -0.39*swing
		arms[i].position = Vector3(side*0.5,1.61,0)
		arms[i].rotation.x = 0.0 if laden and i==0 else 0.55*swing
