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
var camera: Camera3D # Only the moving G4 crowd needs per-frame compaction.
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
	# A contact oval at the soles. Vertex group 5 stays grounded.
	for j in 9:
		var a := X.rotated(UP,j*TAU/9)
		var b := X.rotated(UP,(j+1)*TAU/9)
		g.tri(UP*0.008,UP*0.007+a*0.622,UP*0.007+b*0.622,Color("655044"),UP)
	g.mark(5)
	# Stretch a second patch in world space. It must not rotate with the actor.
	for j in 8:
		var a := X.rotated(UP,j*TAU/8)
		var b := X.rotated(UP,(j+1)*TAU/8)
		g.tri(UP*0.003,UP*0.003+a*0.422,UP*0.003+b*0.422,Color("80664e"),UP)
	g.mark(5,1)
	for sign_x: int in [-1,1]:
		var base := X*0.211*sign_x
		g.pole(base+UP*0.091,base+UP*0.937,0.149,0.195,BOOT,n)
		g.box(base+UP*0.116+Z*0.064,Vector3(0.304,0.212,0.404),Color("73382a"))
		if detail:
			g.pole(base+UP*0.269,base+UP*0.362,0.186,0.192,Color("bb7443"),6)
		g.mark(2,sign_x)
		g.pole(X*sign_x*0.528+UP*1.012,X*sign_x*0.361+UP*1.56,0.126,0.218,LINEN,n)
		if detail:
			g.pole(X*sign_x*0.552+UP*1.025,X*sign_x*0.506+UP*1.177,0.154,0.17,Color("ba6639"),6)
		g.ball(Vector3(sign_x*0.533,0.976,0.026),Vector3.ONE*0.172,SKIN,n,3)
		g.mark(3,sign_x)
	g.pole(UP*0.752,UP*1.652,0.489,0.384,Color.WHITE,n)
	g.mark(1)
	if detail:
		g.pole(UP*0.756,UP*0.825,0.503,0.493,Color("fab24e"),n)
		for side: int in [-1,1]:
			g.beam(Vector3(side*0.35,1.567,0.263),Vector3(0,1.316,0.425),0.107,0.086,LINEN)
		g.ball(Vector3(0,1.329,0.47),Vector3.ONE*0.078,Color("ffb32f"),6,3)
		g.mark(0)
		g.box(Vector3(0,0.914,0.466),Vector3(0.535,0.367,0.06),LINEN)
		g.mark(10)
	g.pole(UP*1.044,UP*1.171,0.481,0.457,Color("7f402c"),n)
	g.pole(UP*1.504,UP*1.714,0.467,0.263,LINEN,n)
	g.ball(UP*1.949,Vector3(0.428,0.435,0.411),SKIN,n,4)
	g.mark(0)
	g.ball(UP*2.087-Z*0.117,Vector3(0.452,0.419,0.453),HAIR,n,4)
	g.mark(6)
	if detail:
		for side: int in [-1,1]:
			g.ball(Vector3(0.15*side,1.964,0.39),Vector3(0.052,0.079,0.042),Color("301627"),6,3)
			g.ball(Vector3(0.145*side-0.013,1.99,0.424),Vector3.ONE*0.017,Color.WHITE,4,2)
			g.ball(Vector3(0.412*side,1.891,0.033),Vector3(0.082,0.124,0.081),SKIN,5,3)
			g.beam(Vector3(0.086*side,2.057,0.404),Vector3(0.215*side,2.061,0.347),0.026,0.029,HAIR)
			g.beam(Vector3(0,1.782,0.393),Vector3(side*0.086,1.803,0.382),0.022,0.023,Color("923932"))
		g.ball(Vector3(0,1.87,0.407),Vector3(0.071,0.084,0.063),SKIN,6,3)
		g.box(Vector3(0,1.105,0.469),Vector3(0.136,0.121,0.056),LINEN)
	g.mark(0)
	if detail:
		for side: int in [-1,1]:
			g.pole(Vector3(side*0.377,1.649,0.06),Vector3(side*0.354,2.148,0),0.093,0.139,Color("af492c"),6)
		g.mark(8)
		g.ball(UP*1.719+Z*0.187,Vector3(0.379,0.248,0.262),Color("412323"),7,4)
		g.mark(9)
	g.ball(UP*2.439-Z*0.221,Vector3(0.246,0.252,0.236),HAIR,n,3)
	g.mark(6)
	# Turn a bun into a straw cap. Only the brim needs extra triangles.
	for j in n:
		var a := X.rotated(UP,TAU*j/n)
		var b := X.rotated(UP,TAU*(j+1)/n)
		g.quad(UP*2.312+a*0.418,UP*2.312+b*0.418,UP*2.23+b*0.748,UP*2.23+a*0.748,Color("ffcb6f"))
	g.mark(7)
	g.pole(UP*2.128-Z*0.042,UP*2.279-Z*0.072,0.497,0.476,Color.WHITE,n)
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
	var local := Transform3D.IDENTITY
	var half := Vector2.ZERO
	if near and camera:
		local = camera.global_transform.affine_inverse()
		var rect := camera.get_viewport().get_visible_rect().size
		half = 0.5*camera.size*Vector2(rect.x/maxf(rect.y,1),1)
	var slot := 0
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
		if near and camera:
			var q := local*(p+UP*1.35)
			if absf(q.x)>half.x+2.2 or absf(q.y)>half.y+2.2:
				continue
		var loaded: int = Trace.data.frames[tick][i][2]
		var shade := fposmod(i*0.378+0.07,1.0)
		multimesh.set_instance_transform(slot,Transform3D(Basis(UP,direction),p))
		multimesh.set_instance_custom_data(slot,Color(fposmod((distance[k]+along)*TAU/1.21,TAU),
			minf(1,length*1.41),loaded,shade))
		slot += 1
	multimesh.visible_instance_count = slot

func caption(i: int) -> String:
	var row: Array = Trace.data.frames[tick][i]
	return "Villager %d    ·    %s    ·    %s" % [Trace.data.ids[i],Trace.data.actions[row[0]].capitalize(),
		Trace.data.phases[row[1]].capitalize()]+("    ·    Loaded" if row[2] else "")
