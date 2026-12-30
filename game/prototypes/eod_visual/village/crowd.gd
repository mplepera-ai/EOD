extends MultiMeshInstance3D
## Read-only V2 walk trace. Each line stores all 40 interval polylines.
## Never infer a goal from an upcoming event. Seek by absolute tick.
const Batch = preload("batch.gd")
const Trace = preload("quiet.json")
const COUNT := 40
const LAST := 156
const UP := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const HAIR := Color("502934")
const LINEN := Color("ffdd9c")
const SKIN := Color("da8556")
const BOOT := Color("563340")
var positions := PackedVector3Array()
var distance := PackedFloat32Array()
var yaw := PackedFloat32Array()
var wide: ArrayMesh
var close: ArrayMesh
var tick := 0
var precise := false

static func point(row: Array, j: int) -> Vector3:
	return Vector3(row[j]*0.01,0.032,row[j+1]*0.01)

func build(material: ShaderMaterial) -> void:
	wide = _figure(material,false)
	close = _figure(material,true)
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data = true
	multimesh.mesh = wide
	multimesh.instance_count = COUNT
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	positions.resize(COUNT)
	for t in LAST+1:
		for i in COUNT:
			var row: Array = Trace.data.frames[t][i]
			var d := distance[-COUNT] if t>0 else 0.0
			var angle := yaw[-COUNT] if t>0 else (i%5-2)*0.52
			for j in range(5,row.size(),2):
				var step := point(row,j)-point(row,j-2)
				d += step.length()
				if step.length_squared()>0.0:
					angle = atan2(step.x,step.z)
			distance.append(d)
			yaw.append(angle)

func _figure(material: ShaderMaterial, detail: bool) -> ArrayMesh:
	var g := Batch.new(material,false)
	var n := 8 if detail else 5
	# A flat contact oval at the soles. Vertex group 5 stays grounded.
	g.pole(UP*0.001,UP*0.009,0.536,0.526,Color("736044"),8)
	g.mark(5)
	for sign_x: int in [-1,1]:
		var base := X*0.211*sign_x
		g.pole(base+UP*0.091,base+UP*0.937,0.149,0.195,BOOT,n)
		g.box(base+UP*0.116+Z*0.064,Vector3(0.304,0.212,0.404),Color("73382a"))
		g.mark(2,sign_x)
		g.pole(X*sign_x*0.528+UP*1.012,X*sign_x*0.361+UP*1.56,0.126,0.218,LINEN,n)
		g.ball(Vector3(sign_x*0.533,0.976,0.026),Vector3.ONE*0.172,SKIN,n,3)
		g.mark(3,sign_x)
	g.pole(UP*0.752,UP*1.652,0.489,0.384,Color.WHITE,n)
	g.mark(1)
	g.pole(UP*1.044,UP*1.171,0.481,0.457,Color("7f402c"),n)
	g.pole(UP*1.504,UP*1.714,0.467,0.263,LINEN,n)
	g.ball(UP*1.949,Vector3(0.428,0.435,0.411),SKIN,n,4)
	g.mark(0)
	g.ball(UP*2.087-Z*0.117,Vector3(0.452,0.419,0.453),HAIR,n,4)
	g.mark(6)
	if detail:
		for side: int in [-1,1]:
			g.ball(Vector3(0.16*side,1.964,0.371),Vector3(0.041,0.07,0.036),HAIR,6,3)
		g.ball(Vector3(0,1.87,0.407),Vector3(0.071,0.084,0.063),SKIN,6,3)
		g.box(Vector3(0,1.105,0.469),Vector3(0.136,0.121,0.056),LINEN)
	g.mark(0)
	g.ball(UP*2.439-Z*0.221,Vector3(0.246,0.252,0.236),HAIR,n,3)
	g.mark(6)
	# Turn a bun into a straw cap. Only the brim needs extra triangles.
	for j in n:
		var a := X.rotated(UP,TAU*j/n)
		var b := X.rotated(UP,TAU*(j+1)/n)
		g.quad(UP*2.312+a*0.418,UP*2.312+b*0.418,UP*2.23+b*0.748,UP*2.23+a*0.748,Color("ffcb6f"))
	g.mark(7)
	g.pole(UP*2.092-Z*0.042,UP*2.279-Z*0.072,0.481,0.443,Color.WHITE,n)
	g.mark(1)
	var grip := Vector3(0.556,0.94,0.286)
	var rim := grip+Vector3(0.163,-0.227,0.057)
	g.pole(rim-UP*0.523,rim,0.271,0.369,Color("9b542e"),7)
	g.pole(rim-UP*0.042,rim+UP*0.026,0.38,0.383,LINEN,7)
	g.pole(rim+UP*0.025,rim+UP*0.057,0.329,0.329,Color("34d1f4"),7)
	for side: int in [-1,1]:
		g.beam(grip,rim+Z*side*0.35,0.043,0.04,BOOT)
	g.mark(4)
	return g.bake()

func sample(seconds: float, near: bool) -> void:
	var time := clampf(seconds,0,LAST)
	tick = floori(time)
	if precise!=near:
		precise = near
		multimesh.mesh = close if near else wide
	var next := mini(tick+1,LAST)
	for i in COUNT:
		var row: Array = Trace.data.frames[next][i]
		var k := tick*COUNT+i
		var length := distance[next*COUNT+i]-distance[k]
		var along := (time-tick)*length
		var remaining := along
		var p := point(row,3)
		var direction := yaw[k]
		if tick==LAST:
			p = point(row,row.size()-2)
		else:
			for j in range(5,row.size(),2):
				var end := point(row,j)
				var vector := end-p
				var size := vector.length()
				if size>0:
					direction = atan2(vector.x,vector.z)
				if remaining<=size:
					p = p.move_toward(end,remaining)
					break
				p = end
				remaining -= size
		positions[i] = p
		var loaded: int = Trace.data.frames[tick][i][2]
		var shade := fposmod(i*0.378+0.07,1.0)
		multimesh.set_instance_transform(i,Transform3D(Basis(UP,direction),p))
		multimesh.set_instance_custom_data(i,Color(fposmod((distance[k]+along)*TAU/1.21,TAU),
			minf(1,length*1.41),loaded,shade))

func caption(i: int) -> String:
	var row: Array = Trace.data.frames[tick][i]
	return "Villager %d    ·    %s    ·    %s" % [Trace.data.ids[i],Trace.data.actions[row[0]].capitalize(),
		Trace.data.phases[row[1]].capitalize()]+("    ·    Loaded" if row[2] else "")
