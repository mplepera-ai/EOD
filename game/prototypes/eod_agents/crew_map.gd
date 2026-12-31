extends "map_brush.gd"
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
var key: String

func point(p: Array) -> Vector2:
	return ORIGIN+Vector2(p[0],p[1])*SCALE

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
