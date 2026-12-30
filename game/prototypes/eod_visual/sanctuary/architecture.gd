extends Node3D
## Prefabricated single-surface components, built once in absolute metres.
const Batch = preload("../village/batch.gd")
const Plan = preload("exhibit.gd")
const Shade = preload("shade.gdshader")
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const O := Vector3.ZERO
const BOTH := [-1,1]
const BARK := Color("593128")
const CHESTNUT := Color("99472a")
const HONEY := Color("d88744")
const CUT := Color("ffd184")
const TIE := Color("166063")
const SAND := Color("e4bd83")
const WOOD := Color("b66332")
const SLATE := Color("284951")
const CLAY := Color("c54124")
const ROOF := Color("22777a")
const OLD := Color("656560")
const A := 3.80
const B := 2.40
const EAVE := 4.28
const TOP := 5.86
var g: Batch
var sections := {}
var originals := {}
var distant := {}
var reduced := false
var sketch := false
var shadows := {}
var stone: Vector3 = Plan.pos(Plan.DATA.data.origin.center)
var hall: Vector3 = Plan.pos(Plan.DATA.data.hall.turn)
var retreat: Dictionary = Plan.DATA.data.shrine
var site: Dictionary = Plan.DATA.data.hall
var visitors := MultiMeshInstance3D.new()

func build(paints: Array[ShaderMaterial], body: ArrayMesh) -> void:
	g = Batch.new(paints[1],false)
	g.frame.origin = stone
	_cairn()
	_shrine()
	g.frame.origin = hall
	_base()
	_frame()
	_roof(false)
	_roof(true)
	_finish()
	_access()
	# Same support axes and outer silhouette, fewer joints at village scale.
	sketch = true
	_frame()
	_roof(false)
	_roof(true)
	_finish()
	sketch = false
	var wash := ShaderMaterial.new()
	wash.shader = Shade
	g = Batch.new(wash,false)
	_paint()
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.use_custom_data = true
	mm.mesh = body
	mm.instance_count = 6
	visitors.multimesh = mm
	visitors.name = "PlaceStudy"
	visitors.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visitors)
	g = null

func seal(label: String) -> void:
	if sketch:
		originals[label] = sections[label].mesh
		distant[label] = g.bake()
	else:
		sections[label] = g.seal(self,label)

func detail(far: bool, body: ArrayMesh) -> void:
	if reduced==far:
		return
	reduced = far
	for label in distant:
		sections[label].mesh = distant[label] if far else originals[label]
	visitors.multimesh.mesh = body

func display(index: int, cut: bool) -> void:
	var active := Plan.layers(index)
	for label in sections:
		sections[label].visible = label in active and not (cut and label in ["Canopy","Trusses","Boards","OldBoards","Pins","Joinery"])
	for label in shadows:
		shadows[label].visible = sections[label].visible
	var count: int = Plan.STAGES[index][5]
	visitors.visible = count>0
	visitors.multimesh.visible_instance_count = count
	for i in count:
		var single := count==1
		var p := Plan.pos(retreat.places[retreat.visit_example.slot] if single else site.places[i])
		var delta := (stone if single else hall)-p
		var yaw := atan2(delta.x,delta.z)
		var axes := Basis(Y,yaw).scaled(Vector3.ONE*0.61)
		visitors.multimesh.set_instance_transform(i,Transform3D(axes,p+Y*0.044))
		visitors.multimesh.set_instance_custom_data(i,Color(0,0,0,fposmod(0.47*i+0.05,1)))

func _cairn() -> void:
	# Same base, offsets, slab radii, yaw, tilt and two permanent flowers
	# as preview/sacred_focus.gd. The buried skirt closes its ground gap.
	g.pole(O,Y*0.18,1.94,1.9,Color("86613c"),11)
	g.pole(Y*0.16,Y*0.30,1.9,1.75,Color("b8975f"),11)
	for i in 3:
		var p := Vector3([0.0,-0.11,0.09][i],0.66+0.72*i,0)
		var axes := Basis.from_euler(Vector3(0,0.45*i-0.45,0.06*(i-1)))
		g.frame = Transform3D(axes.scaled_local(Vector3(1,1,0.74)),stone+p)
		g.pole(-Y*0.38,Y*0.38,1.48-0.36*i,1.25-0.35*i,[Color("645951"),Color("b9a080"),Color("f6d999")][i],7)
	g.frame = Transform3D(Basis.IDENTITY,stone)
	for s: int in BOTH:
		var p := Vector3(1.21*s,0.26,0.72)
		g.pole(p,p+Y*0.60,0.07,0.03,Color("627738"))
		g.pole(p+Y*0.535,p+Y*0.765,0.09,0.23,Color("ffb329"),6)
	seal("Cairn")

func _post(p: Vector3, h: float) -> void:
	if sketch:
		g.pole(p,p+Y*h,0.15,0.146,WOOD,5)
		g.box(p+Y*h,Vector3(0.66,0.206,0.526),CUT)
		return
	g.pole(p,p+Y*h,0.15,0.146,WOOD,8)
	for y: float in [0.12,0.39,h-0.42,h-0.19]:
		g.pole(p+Y*(y-0.09),p+Y*(y+0.09),0.15,0.15,BARK if y<0.3 else TIE,8)
		g.pole(p+Y*(y+0.084),p+Y*(y+0.135),0.15,0.15,CUT,8)
	for s: int in BOTH:
		for axis: Vector3 in [Z*s,X*s]:
			var facet := axis.rotated(Y,PI/8)
			_diamond(p+facet*0.139+Y*0.752,0.218,-facet,0.232,CUT)
			_diamond(p+facet*0.141+Y*0.752,0.121,-facet,0.261,TIE)
	# Light along one arris of each shaft.
	g.box(p+Vector3(0.032,h*0.493,-0.131),Vector3(0.034,h-1.12,0.017),HONEY)
	g.box(p+Y*(h-0.11),Vector3(0.47,0.18,0.42),CHESTNUT)
	g.box(p+Y*h,Vector3(0.66,0.126,0.526),CUT)

func _shrine() -> void:
	for pair in retreat.posts:
		var p := Plan.pos(pair)-stone
		_post(p,3.67)
		g.beam(p+Y*3.16,p+Vector3(-signf(p.x)*0.84,3.69,0),0.194,0.196,HONEY)
		g.beam(p+Y*3.16,p+Vector3(0,3.886,-1.243),0.18,0.202,WOOD)
		g.beam(p+Vector3(0,3.764,0.19),p+Vector3(0,4.28,-2.93),0.177,0.234,BARK)
	g.box(Vector3(0,3.785,1.648),Vector3(5.913,0.229,0.282),CHESTNUT)
	seal("Shelter")
	for k in 18:
		var x := -3.15+(k+0.5)*0.35
		g.beam(Vector3(x,4.505,-1.414),Vector3(x,3.959,1.916),0.348,0.156,ROOF.lightened((k*7%5)*0.043))
	for s: int in BOTH:
		g.beam(Vector3(s*3.076,4.573,-1.414),Vector3(s*3.076,4.021,1.916),0.145,0.161,HONEY)
	for j in range(-4,5):
		g.beam(Vector3(j*0.702,4.591,-1.404),Vector3(j*0.702,4.047,1.903),0.064,0.074,HONEY)
	for row in 3:
		g.box(Vector3(0,4.235+row*0.118,-1.34),Vector3(6.29,0.118,0.207),[BARK,HONEY,CUT][row])
	g.box(Vector3(0,3.913,1.85),Vector3(6.29,0.2,0.168),WOOD)
	for j in range(-5,6):
		_diamond(Vector3(j*0.52,4.301,-1.447),0.118,Z,0.303,TIE)
	seal("Canopy")

func _base() -> void:
	for pair in site.posts:
		var p := Plan.pos(pair)-hall
		g.pole(p,p+Y*0.613,0.057,0.049,WOOD,6)
		g.pole(p+Y*0.521,p+Y*0.656,0.068,0.063,CUT,6)
	seal("Stakes")
	for pair in site.posts:
		var p := Plan.pos(pair)-hall
		g.pole(p,p+Y*0.224,0.15,0.148,SLATE,8)
		g.pole(p+Y*0.214,p+Y*0.282,0.15,0.15,CUT,8)
	for s: int in BOTH:
		g.box(Z*s*2-Y*0.022,Vector3(7.189,0.059,0.218),WOOD)
	seal("Sills")
	for i in 2:
		var q := Plan.pos(site.bundle_centers[i])-hall
		for s: int in BOTH:
			var p := q+Vector3(0,0.109,s*0.109)
			g.pole(p-X*0.518,p+X*0.518,0.105,0.101,WOOD,7)
			g.pole(p-X*0.527,p-X*0.517,0.092,0.092,CUT,7)
		for s: int in BOTH:
			g.box(q+X*s*0.303+Y*0.115,Vector3(0.063,0.224,0.445),TIE)
		seal(["LoadWest","LoadEast"][i])

func _frame() -> void:
	for pair in site.posts:
		var p := Plan.pos(pair)-hall
		_post(p,3.867)
		for s: int in BOTH:
			if absf(p.x+s*0.839)<3.56:
				g.beam(p+Y*3.129,p+Vector3(s*0.839,3.912,0),0.199,0.196,WOOD)
		g.beam(p+Y*3.168,p+Vector3(0,3.964,-signf(p.z)*0.913),0.22,0.193,HONEY)
	for s: int in BOTH:
		g.box(Z*2*s+Y*4.023,Vector3(7.489,0.224,0.289),BARK)
		g.box(Z*2*s+Y*4.118,Vector3(7.519,0.053,0.311),CUT)
	seal("Posts")
	for pair in site.posts.slice(0,4):
		var p := X*(Plan.pos(pair).x-hall.x)
		g.box(p+Y*4.03,Vector3(0.203,0.256,4.428),CHESTNUT)
		if sketch:
			continue
		g.box(p+Y*4.776,Vector3(0.188,1.417,0.156),HONEY)
		for s: int in BOTH:
			g.beam(p+Y*(TOP-0.139),p+Z*s*2.327+Y*(EAVE-0.083),0.22,0.25,WOOD)
			g.beam(p+Y*4.156,p+Y*4.997+Z*s*0.944,0.148,0.144,CHESTNUT)
	g.box(Y*(TOP-0.17),Vector3(7.52,0.25,0.29),CHESTNUT)
	seal("Trusses")

# Inset wooden lozenge, with a thin contrasting bevel.
func _diamond(p: Vector3, r: float, normal: Vector3, ratio: float, color: Color) -> void:
	var d := normal.cross(Y)*r*ratio
	g.quad(p+Y*r,p+d,p-Y*r,p-d,color,-normal)

func _roof(worn: bool) -> void:
	# Shallow folded boards at three pitches. The thin lip catches the
	# light without a texture or a row of individual shingles.
	for s: int in BOTH:
		var side := Z*s
		for i in 4:
			var t := i/4.0
			var u := (i+1)/4.0
			var a := side*B*t+Y*(TOP-1.58*t-0.47*t*(1-t))
			var b := side*B*u+Y*(TOP-1.58*u-0.47*u*(1-u))
			# Beam depth projects beyond its endpoints. Inset the end cuts
			# so even the projecting trim stays within the paper footprint.
			var lip := a.lerp(b,0.89) if i==3 else b
			if sketch:
				var edge := X*A
				var color := OLD if worn else ROOF
				g.quad(a-edge,b-edge,b+edge,a+edge,color.darkened(i*0.043),Y)
				g.quad(a+edge-Y*0.09,b+edge-Y*0.09,b-edge-Y*0.09,a-edge-Y*0.09,BARK,-Y)
				for end: int in BOTH:
					g.beam(a+X*end*3.695,lip+X*end*3.695,0.201,0.214,SAND)
				continue
			for j in 19:
				var l := X*(j*0.4-A)
				var r := l+X*0.4
				var v := (j*7+i*11)%9
				var tone := (OLD if worn else ROOF).lightened(v*0.016)
				if worn and v==1:
					tone = Color("777948")
				g.quad(a+l,b+l,b+r,a+r,tone,Y)
				g.quad(a+l-Y*0.11,a+r-Y*0.11,b+r-Y*0.11,b+l-Y*0.11,WOOD,-Y)
				g.quad(b+l-Y*0.108,b+r-Y*0.108,b+r+Y*0.008,b+l+Y*0.008,BARK,side)
			g.box(b-side*0.041,Vector3(7.597,0.069,0.074),OLD if worn else TIE)
			for j in range(-3,4):
				var p := X*j*1.115+Y*0.046
				g.beam(p+a,p+lip-side*0.017,0.063,0.062,SLATE if worn else BARK)
				if not worn:
					g.beam(p+a+Y*0.051,p+lip-side*0.017+Y*0.051,0.034,0.034,HONEY)
			for end: int in BOTH:
				var p := X*end*3.69
				g.beam(p+a,p+lip,0.196,0.233,BARK)
				g.beam(p+a+Y*0.107,p+lip+Y*0.107,0.154,0.085,SAND if worn else CUT)

		g.box(side*2.30+Y*4.156,Vector3(7.59,0.241,0.198),CHESTNUT)
		g.box(side*2.322+Y*4.25,Vector3(7.60,0.058,0.152),CUT)
	g.pole(-X*3.793+Y*TOP,X*3.793+Y*TOP,0.173,0.173,BARK,8)
	seal("OldBoards" if worn else "Boards")

func _finish() -> void:
	for s: int in BOTH:
		if sketch:
			continue
		for j in range(-8,9):
			var p := X*j*0.4+Z*s*2.372+Y*4.134
			g.pole(p-Z*s*0.04,p+Z*s*0.028,0.059,0.047,CUT,5)
		for j: float in [-3.44,-1.14,1.14,3.44]:
			var p := X*j+Z*s*2.344+Y*4.22
			g.box(p,Vector3(0.191,0.392,0.107),BARK)
			_diamond(p+Z*s*0.055,0.122,-Z*s,0.57,CUT)
	g.box(Y*6.018,Vector3(7.6,0.131,0.25),HONEY)
	seal("Pins")
	# Openwork ridge and layered forked ends echo the three stones.
	# These are ordinary joinery, with no alignment or belief state.
	for s: int in BOTH:
		for h in (1 if sketch else 3):
			var p := X*s*(3.59-0.27*h)+Y*(7.168-0.41*h)
			var q := X*s*(2.091-0.36*h)+Y*5.997
			g.beam(q,p,0.295,0.223,[HONEY,CHESTNUT,WOOD][h])
			g.box(p,Vector3(0.227,0.226,0.318),CUT)
		# Two paired kingposts carry a smaller open ridge above the main tie.
		g.box(X*s*1.41+Y*6.289,Vector3(0.162,0.609,0.218),WOOD)
		g.beam(Y*7.02,X*s*1.72+Y*6.41,0.314,0.167,CHESTNUT)
		g.beam(Y*7.12,X*s*1.72+Y*6.51,0.329,0.063,CUT)
		g.beam(Y*6.107+X*s*0.244,Y*6.761+X*s*0.742,0.134,0.11,HONEY)
		_diamond(Y*6.526+Z*s*0.068,0.46,-Z*s,0.904,TIE)
		_diamond(Y*6.526+Z*s*0.079,0.292,-Z*s,0.901,CUT)
		_diamond(Y*6.526+Z*s*0.088,0.173,-Z*s,0.89,BARK)
		if s==1:
			g.box(Y*6.607,Vector3(0.156,1.206,0.125),BARK)
		# Two amber lanterns hang from each long eave. All hardware
		# stays above the three-metre clearance and inside the roof.
		for end: int in BOTH:
			var hook := X*end*2.283+Z*s*1.978+Y*3.055
			g.pole(hook+Y*0.531,hook+Y*1.171,0.034,0.038,BARK,5)
			g.pole(hook,hook+Y*0.115,0.128,0.241,HONEY,6)
			g.pole(hook+Y*0.592,hook+Y*0.703,0.287,0.055,TIE,6)
			g.mark(0)
			g.pole(hook+Y*0.106,hook+Y*0.594,0.19,0.211,Color("ffbb3a"),6)
			g.mark(1)
			if not sketch:
				for k in 4:
					var d := X.rotated(Y,k*PI/2)*0.202
					g.pole(hook+d+Y*0.086,hook+d+Y*0.627,0.021,0.028,BARK,4)
		var base := X*s*3.677+Y*4.136
		for k in BOTH:
			var d: Vector3 = Z*k
			g.beam(base,base+d*1.044+Y*0.782,0.125,0.122,HONEY)
			g.beam(base+d*1.048+Y*0.782,base+Y*1.462,0.125,0.142,HONEY)
		_diamond(base+Y*0.746,0.587,-X*s,0.89,TIE)
		_diamond(base+Y*0.746+X*s*0.019,0.369,-X*s,0.872,CUT)
		if sketch:
			continue
		# Carved timber valance. Repeat the stone lozenge between bays.
		g.box(Z*s*2.259+Y*3.942,Vector3(7.33,0.18,0.149),CHESTNUT)
		for j in range(-3,4):
			var p := Z*s*2.348+Y*3.984+X*j*1.024
			g.beam(p-X*0.394,p-Y*0.306,0.077,0.097,HONEY)
			g.beam(p+X*0.394,p-Y*0.306,0.077,0.097,HONEY)
			_diamond(p-Y*0.105,0.151,-Z*s,0.81,CUT)
			_diamond(p-Y*0.105+Z*s*0.005,0.089,-Z*s,0.77,TIE)
		for end: int in BOTH:
			var p := X*end*3.613+Z*s*2.263+Y*4.419
			g.beam(p-X*end*0.739-Y*0.311,p+Y*0.358,0.181,0.164,WOOD)
			g.box(p+Y*0.337,Vector3(0.198,0.161,0.207),CUT)
	seal("Joinery")

func _access() -> void:
	for s: int in BOTH:
		var p := X*s*4.047
		for end: int in BOTH:
			var a := p+Z*end*0.757
			g.pole(a,a+Y*1.344,0.074,0.064,BARK,6)
			g.pole(a+Y*1.214,a+Y*1.365,0.077,0.077,CUT,6)
			g.beam(a+Y*0.36,p-Z*end*0.764+Y*1.12,0.136,0.129,CLAY)
		g.box(p+Y*0.846,Vector3(0.132,0.284,1.812),SAND)
		for k in range(-2,3):
			g.box(p+Y*0.846+Z*k*0.313,Vector3(0.15,0.284,0.146),CLAY)
	seal("Barriers")
	var q := Vector3(3.893,0,-1.772)
	g.box(q+Y*0.93,Vector3(0.121,1.86,0.148),BARK)
	g.box(q+Y*1.639,Vector3(0.831,0.691,0.15),WOOD)
	_diamond(q+Y*1.633-Z*0.077,0.304,Z,0.879,CUT)
	seal("Notice")

func _wash(p: Vector3, w: float, d: float, weight: float, roundness: float) -> void:
	var previous := O
	for i in 13:
		var a := i*TAU/12
		var ray := Vector3(cos(a),0,sin(a))
		ray = ray.lerp(ray/maxf(absf(ray.x),absf(ray.z)),roundness)*Vector3(w,0,d)
		if i>0:
			g.tri(p,p+previous*0.64,p+ray*0.64,Color.WHITE,Y)
			g.mark(weight)
			g.quad(p+previous*0.64,p+ray*0.64,p+ray,p+previous,Color.WHITE,Y)
			for j in range(g.flags.size(),g.vertices.size()):
				var v := g.vertices[j]
				var inner := v.is_equal_approx(p+previous*0.64) or v.is_equal_approx(p+ray*0.64)
				g.flags.append(Vector2(weight if inner else 0.0,0))
		previous = ray

func _paint() -> void:
	for name_key: String in ["Shelter","Posts","Canopy","Boards","OldBoards"]:
		var small := name_key in ["Shelter","Canopy"]
		if name_key in ["Shelter","Posts"]:
			for p in (retreat.posts if small else site.posts):
				_wash(Plan.pos(p)+Vector3(-0.133,0.035,-0.156),0.51,0.48,0.54,0)
		else:
			var bounds: Array = retreat.roof if small else site.roof
			var p := Plan.middle(bounds)+Vector3(-0.54,0.032,-0.63)
			_wash(p,3.96 if small else 4.67,2.24 if small else 3.02,0.48,0.92)
		shadows[name_key] = g.seal(self,name_key+"Shadow")
