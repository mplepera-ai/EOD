extends Node3D
## Chopping block and pegging bench are props. Contact times never dispatch events.
const Forms = preload("../forms.gd")
const Timber = preload("../timber.gd")
const Y := Vector3.UP
var chips: Array[MeshInstance3D] = []

func build(material: Material, hammer: bool) -> void:
	var g := Forms.new(material,false)
	if hammer:
		var p := Vector3(0.33,0,1.46)
		for side: int in [-1,1]:
			g.box(p+Vector3(0.48*side,0.32,0),Vector3(0.28,0.64,0.49),Timber.BARK)
		g.box(p+Y*0.692,Vector3(1.7,0.22,0.64),Color("bc713a"))
		g.pole(p+Y*0.803,p+Y*0.945,0.081,0.081,Timber.CUT,8)
		g.finish(self,"Bench")
		return
	var p := Vector3(0,0,1.74)
	Timber.log_piece(g,p+Y*0.048,p+Y*0.772,0.61)
	for i in 12:
		var q := p+Vector3.RIGHT.rotated(Y,i*2.4)*(0.73+0.059*(i%6))
		g.ball(q+Y*0.046,Vector3(0.116,0.051,0.074),Timber.CUT,5,3,0.2)
	g.finish(self,"Block")
	for i in 5:
		g.ball(Vector3.ZERO,Vector3(0.053,0.047,0.123),Timber.CUT,5,3,0.2)
		chips.append(g.finish(self,"Chip"))

func strike(phase: float) -> void:
	for i in chips.size():
		var t := (phase-0.62)*1.6
		var v := Vector3((1-2*(i%2))*(1.2+0.24*i),2.0+0.26*i,0.74*cos(2.3*i))
		var p := Vector3(0,0.82,1.74)+t*v-Y*6.9*t*t
		chips[i].visible = t>0.0 and p.y>0.0
		chips[i].position = p
		chips[i].rotation = Vector3(t*16,t*12,i)
		chips[i].scale = Vector3.ONE*maxf(0.001,1.0-smoothstep(0.81,1,phase))
