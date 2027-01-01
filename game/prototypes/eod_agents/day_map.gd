extends "map_brush.gd"
## The schematic uses centimetres relative to a household's commons.
signal picked(id: int)
const Run = preload("day_run.gd")
const COLORS := ["ffbd69","ef9d98","bde579","8cdaf0","ddb3ff"]
const DARK := "143933"
var run: RefCounted
var chosen := 0
var time := 0.0

func at(p: Array) -> Vector2:
	return size*0.5+Vector2(p[0],p[1])*0.24

func _person(w: Dictionary) -> Vector2:
	var e := Run.event_at(w,int(time))
	return size*0.5+Run.position(Run.phase_at(e,int(time)),time)*0.24

func _gui_input(event: InputEvent) -> void:
	if not event is InputEventMouseButton or event.button_index!=MOUSE_BUTTON_LEFT or not event.pressed: return
	var best := 21.0
	var hit := 0
	for w: Dictionary in run.people.values():
		var dist := _person(w).distance_to(event.position)
		if dist<best:
			hit = w.id
			best = dist
	if hit:
		accept_event()
		picked.emit(hit)

func _yard() -> void:
	box(Rect2(Vector2.ZERO,size),"a9c47b",14)
	for k in 78:
		var p := Vector2(16+(k*223)%520,10+(k*k*5+k*37)%333)
		line(p,p+Vector2(2,-3),"799d5966",1.6)
		if k%4==0: dot(p,1.7,"ffeaa6")
	for route in [[[-1060,0],[1050,0]],[[0,-690],[0,645]],[[-820,-365],[-820,340]],
			[[-560,445],[200,445]],[[200,445],[900,0]],[[670,65],[670,-325]],
			[[-820,-300],[670,-300]],[[-560,445],[-560,0]]]:
		line(at(route[0]),at(route[1]),"b49a62",15)
		line(at(route[0]),at(route[1]),"e6cb90",12)
	for i in 2:
		var y := 17 if not i else int(size.y-14)
		for x in [15,77,262,338,535]:
			crown(Vector2(x,y),0.84+x%5*0.06,x%3==0)
	for i in 5: crown(Vector2(10,55+i*62),0.65,i%2==0)
	crown(at([765,550]),0.95,true)
	crown(at([630,580]),0.79,false)
	var table := at([-365,-435])
	box(Rect2(table-Vector2(59,14),Vector2(118,33)),"795239",6)
	box(Rect2(table-Vector2(56,13),Vector2(112,26)),"cb8843",5)
	for i in [-1,0,1]:
		var plate := table+Vector2(38*i,0)
		dot(plate,9,"ffedb9")
		dot(plate,6,"aa512c")
		dot(plate+Vector2(-2,-2),2,"ffd15d")
		var bed := at([350+i*160,-420])
		box(Rect2(bed-Vector2(15,19),Vector2(30,44)),"6a503b",4)
		box(Rect2(bed-Vector2(13,17),Vector2(26,39)),"297678",4)
		box(Rect2(bed-Vector2(10,15),Vector2(20,10)),"f9f3cc",3)
		line(bed+Vector2(-12,12),bed+Vector2(12,12),"6cbeba",4)
	var well := at([-560,445])
	for i in [[29,"8b9e64"],[25,"669e9d"],[21,"6cc6c9"],[17,"429ba8"]]: dot(well,i[0],i[1])
	line(well+Vector2(-9,-5),well+Vector2(4,-5),"b8f2dc",3)
	var bed := at([-190,363])
	box(Rect2(bed-Vector2(34,34),Vector2(68,70)),"a86e43",5)
	for i in 4:
		var corner := bed+Vector2(-30,-26+i*17)
		line(corner,corner+Vector2(60,0),"85502c",8)
		for j in 5:
			var p := corner+Vector2(6+12*j,0)
			line(p,p+Vector2(-4,-5),"61893f",4)
			line(p,p+Vector2(4,-6),"dae877",4)
	timber(at([-830,-400]),3)
	var wheel := at([-820,340])
	dot(wheel,21,"6e5136")
	dot(wheel,18,"daaa66")
	for i in 4: line(wheel,wheel+Vector2.from_angle(i*PI/2+time*0.36)*16,"906134",4)
	dot(wheel,5,"6e5136")

func _house() -> void:
	var plot := at(run.yard.home.home.pos)
	var stage := 0
	var logs := 0
	var cut := []
	for row: Array in run.yard.stages:
		if row[0]>time: break
		stage = row[3]
		logs = row[1]-row[2]
		if row[4]:
			var order: Dictionary = run.yard.offers[row[4]-1]
			if order.key=="fell": cut.append(order.point)
	for tree: Dictionary in run.yard.home.trees:
		if tree.get("control",false): continue
		var p := at(tree.pos)
		if tree.pos in cut:
			dot(p,10,"845032")
			dot(p-Vector2(0,3),8,"edbd7a")
		else: crown(p,1.04,tree.id==302)
	box(Rect2(plot-Vector2(36,26),Vector2(72,55)),"92633e",4)
	box(Rect2(plot-Vector2(32,23),Vector2(64,48)),"dfb579",4)
	for x in [-30,30]:
		for y in [-21,21]: dot(plot+Vector2(x,y),4,"745033")
	if stage>=1:
		for x in [-26,26]: line(plot+Vector2(x,-31),plot+Vector2(x,20),"85442a",6)
		line(plot-Vector2(26,22),plot+Vector2(26,-22),"85442a",6)
	if stage>=2:
		box(Rect2(plot-Vector2(25,20),Vector2(50,43)),"fae1ab",1)
		box(Rect2(plot+Vector2(-15,4),Vector2(13,19)),"714934",1)
		box(Rect2(plot+Vector2(6,5),Vector2(12,11)),"75533f",1)
	if stage>=3:
		for y in 5:
			line(plot+Vector2(-26-y*2,-27+y*6),plot+Vector2(26+y*2,-27+y*6),"9c5133",9)
			line(plot+Vector2(-26-y*2,-29+y*6),plot+Vector2(26+y*2,-29+y*6),"ce6c3f",5)
	if stage>=4:
		box(Rect2(plot+Vector2(8,6),Vector2(8,8)),"ffce64",1)
		dot(plot+Vector2(-6,15),2,"ffce64")
	if logs: timber(plot+Vector2(45,-12),logs)

func _draw() -> void:
	if not run: return
	_yard()
	_house()
	if run.yard.rain and time>=20 and time<980:
		draw_rect(Rect2(Vector2.ZERO,size),Color("43729026"))
		for i in 52:
			var p := Vector2(fposmod(93*i-time*11,size.x),fposmod(i*117+time*67,size.y))
			line(p,p+Vector2(-2,8),"ddfaff96",1.6)
	var me: Dictionary = run.people[chosen]
	var event := Run.event_at(me,int(time))
	var pos := _person(me)
	var leg := Run.phase_at(event,int(time))
	if leg[0] in ["walk","carry"]:
		draw_dashed_line(pos,at(leg[4]),Color(DARK),2.5,6)
		draw_arc(at(leg[4]),7,0,TAU,24,Color(DARK),2.5,true)
	if event.partner:
		line(pos,_person(run.people[event.partner]),"ffe8ad",5)
	var order: Array = run.people.keys()
	order.erase(chosen)
	order.append(chosen)
	for id in order:
		var w: Dictionary = run.people[id]
		var p := _person(w)
		var active: bool = id==chosen
		var phase: String = Run.phase_at(Run.event_at(w,int(time)),int(time))[0]
		var radius := 13 if active else 10
		dot(p+Vector2(1,3),radius+1,"13262965")
		if active or id==event.partner:
			dot(p,radius+4,"fff4be")
			draw_arc(p,radius+4,0,TAU,28,Color(DARK),1.6,true)
		dot(p,radius+1,DARK)
		dot(p,radius-1,COLORS[w.role])
		draw_string(face,p+Vector2(-6 if active else -5,5),w.name.left(1),HORIZONTAL_ALIGNMENT_LEFT,-1,15 if active else 13,Color(DARK))
		if phase=="carry": box(Rect2(p+Vector2(6,5),Vector2(10,8)),"825132",2)
		if phase=="sleep": draw_string(face,p+Vector2(7,-8),"z",HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color(DARK))
	var width := face.get_string_size(me.name,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
	pill(Vector2(clampf(pos.x-width*0.5,9,size.x-width-9),pos.y+38 if pos.y<45 else pos.y-25),me.name)
