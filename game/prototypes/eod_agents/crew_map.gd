extends Control
## The board reads two already committed frames. Only the dots between
## positions are interpolated. All work and goods use the earlier sample.
const FORESTER := "ffbf60"
const CARRIER := "7bcde8"
const INK := "153e39"
const ORIGIN := Vector2(70,109)
const SCALE := 0.47
var home: Dictionary
var fixed: Dictionary
var frame: Dictionary
var upcoming: Dictionary
var alpha := 0.0
var face: Font
var key: String

func point(p: Array) -> Vector2:
	return ORIGIN+Vector2(p[0],p[1])*SCALE

func box(rect: Rect2, color: String, radius := 5) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color)
	style.set_corner_radius_all(radius)
	draw_style_box(style,rect)

func dot(p: Vector2, r: float, tint: String) -> void:
	draw_circle(p,r,Color(tint),true,-1.0,true)

func line(a: Vector2, b: Vector2, tint: String, width: float) -> void:
	draw_line(a,b,Color(tint),width,true)

func pill(p: Vector2, text: String) -> void:
	var width := face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	box(Rect2(p-Vector2(8,17),Vector2(width+16,23)),"183e35ed",8)
	draw_string(face,p,text,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("fff9dc"))

func timber(p: Vector2, n: int) -> void:
	for i in n:
		var a := p+Vector2(-12,7*i)
		var b := a+Vector2(24,-3)
		line(a,b,"724029",8)
		line(a+Vector2(0,-1),b+Vector2(0,-1),"c48243",4)
		dot(b,4,"623526")
		dot(b,2.8,"ffcf7a")

func crown(p: Vector2, k: float, pine: bool) -> void:
	dot(p+Vector2(4,4)*k,24*k,"33554552")
	if pine:
		for i in 3:
			var a := p+Vector2(0,21-i*14)*k
			var w := (27-4*i)*k
			var points := PackedVector2Array([a+Vector2(-w,0),a+Vector2(0,-1.5*w),a+Vector2(w,0)])
			draw_colored_polygon(points,Color(["275547","327452","529657"][i]))
			draw_colored_polygon(PackedVector2Array([a+Vector2(-w,0),a+Vector2(0,-1.5*w),a]),Color("b4df7548"))
	else:
		for v in [Vector2(-13,1),Vector2(12,3),Vector2(0,-15)]:
			var c: Vector2 = p+v*k
			dot(c,18*k,"266248")
			dot(c-Vector2(2,4)*k,16*k,"548d46")
			dot(c-Vector2(6,8)*k,11*k,"89b850")
			dot(c-Vector2(10,12)*k,4*k,"b6d963")

func _site() -> void:
	var plot := point(home.home.pos)
	box(Rect2(plot-Vector2(35,31),Vector2(70,62)),"886a42",6)
	box(Rect2(plot-Vector2(32,28),Vector2(64,56)),"caa76d",5)
	for x in [-31,31]:
		for y in [-28,28]:
			dot(plot+Vector2(x,y),4,"78452a")
			dot(plot+Vector2(x-1,y-2),3,"f4c77c")
	timber(plot+Vector2(-2,-17),frame.delivered)
	pill(plot+Vector2(-30,48),"Plot 501")
	var meal := point(home.meal.pos)
	box(Rect2(meal-Vector2(25,14),Vector2(50,31)),"815332")
	box(Rect2(meal-Vector2(23,14),Vector2(46,25)),"ca8641")
	dot(meal,10,"f9e9b8")
	if frame.supply.portions:
		dot(meal,7,"bd552f")
		dot(meal-Vector2(2,3),3,"e3c44a")
	pill(meal+Vector2(-23,43),"Meal")
	if key=="rest":
		var mat := point(fixed.mat)
		box(Rect2(mat-Vector2(25,15),Vector2(50,30)),"297569")
		box(Rect2(mat-Vector2(22,11),Vector2(11,22)),"fce9c0")
		pill(mat+Vector2(-15,43),"Rest")
	if frame.closed:
		var gate := point(fixed.gate)
		var cross := Vector2(12,23)
		line(gate-cross,gate+cross,"8b3524",10)
		for i in range(-2,3):
			var mark: Vector2 = gate+cross*float(i)*0.4
			line(mark-Vector2(4,-2),mark+Vector2(4,-2),"ffe7bc",5)
		pill(gate+Vector2(-23,49),"Closed")

func _worker(w: Dictionary, other: Dictionary, i: int) -> void:
	var pos := point(w.pos)
	var next := point(other.pos)
	var center := pos.lerp(next,alpha)
	var tint := FORESTER if i==0 else CARRIER
	if w.stage=="walking":
		var via: Array = w.via+[w.goal]
		var start := center
		for waypoint in via:
			var end := point(waypoint)
			draw_dashed_line(start,end,Color(INK),3,8,true,true)
			start = end
		draw_arc(start,9,0,TAU,24,Color(INK),2,true)
		draw_arc(start,6,0,TAU,24,Color(tint),3,true)
	dot(center+Vector2(3,5),17,"112f304d")
	dot(center,18,INK)
	dot(center,15,tint)
	draw_string(face,center+Vector2(-12,5),str(w.id),HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color(INK))
	if w.loaded:
		timber(center+Vector2(0,-27),frame.supply["301"].cargo.size()+frame.supply["302"].cargo.size())
	if w.activity=="Cutting timber":
		var end := center+Vector2(25,-15).rotated(0.6*sin(alpha*TAU))
		line(center+Vector2(12,0),end,"6e4128",4)
		line(end-Vector2(0,5),end+Vector2(3,5),"f8f7d5",6)

func _draw() -> void:
	if frame.is_empty(): return
	box(Rect2(0,0,674,355),"aec478",15)
	for i in 90:
		var tuft := Vector2(18+(i*277)%633,18+(i*i*31+13*i)%320)
		line(tuft,tuft+Vector2(-3,-4),"74984f7f",1.6)
		line(tuft,tuft+Vector2(2,-6),"74984f7f",1.6)
	for i in 14:
		crown(Vector2(28+i*48,2+(i*17)%11),0.82+(i%4)*0.1,i%3!=1)
	for i in 5: crown(Vector2(18+i*11,302+i*14),0.8,i%2==0)
	for i in 6: crown(Vector2(434+i*40,337-(i*7)%22),0.84,i%2==0)
	for path in [[point([0,0]),point(fixed.offers.oak.position),point(fixed.offers.pine.position)],
		[point([0,0]),point(home.meal.pos),point(home.home.pos)],
		[point(home.home.pos),point(fixed.plot),point(fixed.offers.oak_pair.position),point(fixed.offers.oak.position)],
		[point(fixed.plot),point(fixed.offers.pine_pair.position),point(home.trees[1].pos)]]:
		draw_polyline(PackedVector2Array(path),Color("dfca89"),21,true)
		draw_polyline(PackedVector2Array(path),Color("f5db9660"),12,true)
	_site()
	for tree in home.trees:
		if tree.get("control",false): continue
		var state: Dictionary = frame.supply[str(tree.id)]
		var p := point(tree.pos)
		if state.strokes<4:
			line(p,p+Vector2(0,-23),"734429",11)
			crown(p+Vector2(0,-21),1.1,tree.id==302)
			if state.strokes:
				line(p+Vector2(-7,-6),p+Vector2(0,-6),"ffde89",4)
		else:
			dot(p,12,"7e5236")
			dot(p-Vector2(1,2),9,"f1c878")
			draw_arc(p-Vector2(1,2),5,0,TAU,24,Color("b47b3c"),1.4,true)
			timber(p+Vector2(20,-15),state.loose.size())
		var text := "Tree %d"%tree.id if state.strokes<4 else "%d loose"%state.loose.size()
		pill(p+Vector2(47,-26 if tree.id==301 else 39),text)
	for i in 2: _worker(frame.actors[i],upcoming.actors[i],i)
