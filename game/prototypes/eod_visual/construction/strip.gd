extends Control
## A single optional canvas pass. Numbers follow the physical cut ends.
const Sequence = preload("sequence.gd")
const GOLD := Color("ffbf62")
const IVORY := Color("fff5e0")
const MINT := Color("8ee0bf")
const INK := Color("142b2a")
var scene: Node3D
var font := ThemeDB.fallback_font

func bind(target: Node3D) -> void:
	scene = target
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _label(p: Vector2, message: String, pts: int, color: Color, middle := false) -> void:
	var width := font.get_string_size(message,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
	draw_string(font,p-Vector2(width*0.5 if middle else 0,0),message,HORIZONTAL_ALIGNMENT_LEFT,-1,pts,color)

func _marks(scale_factor: float) -> void:
	for i in 3:
		var pair: MeshInstance3D = scene.yard.bundles[i]
		if not pair.visible or scene.state.shot not in ["pile","site"]:
			continue
		for j in 2:
			var world := pair.global_transform*Vector3(-1.35,0.12,(2*j-1)*0.21)
			var p: Vector2 = scene.camera.unproject_position(world)
			var q := p+Vector2((2*j-1)*10,22+32*j)*scale_factor
			draw_line(p,q,IVORY,1.48*scale_factor,true)
			draw_circle(q,14.5*scale_factor,IVORY,true,-1,true)
			draw_circle(q,12.81*scale_factor,INK,true,-1,true)
			_label(q+Vector2(0,5.45)*scale_factor,str(2*i+j+1),roundi(16*scale_factor),GOLD,true)

func _draw() -> void:
	if not scene or scene.state.is_empty():
		return
	var k := size.x/960.0
	if scene.overhead:
		_plan(k)
		return
	_marks(k)
	var y := size.y-51*k
	draw_rect(Rect2(0,y,size.x,51*k),INK)
	var s: Dictionary = scene.state
	var phase := int(scene.home.stage)
	for i in 5:
		var p := Vector2(28+i*19,0)*k+Vector2(0,y+26*k)
		draw_circle(p,5.86*k,GOLD if i<=phase else Color("49605a"),true,-1,true)
	_label(Vector2(132*k,y+33*k),s.title,roundi(21*k),IVORY)
	_label(Vector2(596*k,y+32*k),"Timber installed   %d / 6" % s.installed,roundi(16*k),MINT)
	_label(Vector2(813*k,y+32*k),"Work   %d / 4" % s.work,roundi(16*k),GOLD)

func _plan(k: float) -> void:
	var rects := [
		[Rect2(-4.25,-3.3,8.5,6.6),Color("fff1ce"),"1"],
		[Rect2(-1.15,3.36,2.3,2.99),GOLD,"2"],
		[Rect2(-6.15,3.05,1.78,3.61),MINT,"3"],
		[Rect2(-9.7,6.71,17.4,1.64),Color("ffbb7c"),"4"],
		[Rect2(1.91,3.35,1.47,2.05),Color("9ecafa"),"5"],
		[Rect2(-17.91,3.05,11.76,3.61),Color("79cedb"),"6"]]
	for row: Array in rects:
		var r: Rect2 = row[0]
		var a: Vector2 = scene.camera.unproject_position(Vector3(r.position.x,0,r.position.y))
		var b: Vector2 = scene.camera.unproject_position(Vector3(r.end.x,0,r.end.y))
		var color: Color = row[1]
		draw_rect(Rect2(a,b-a),Color(color,0.12))
		draw_rect(Rect2(a,b-a),color,false,2.6*k)
		var q := (a+b)*0.5
		draw_circle(q,13*k,color,true,-1,true)
		_label(q+Vector2(0,5.51*k),row[2],roundi(16*k),INK,true)
	var legend := ["01   Sill and stone    8.5 × 6.6","02   Door    2.3 × 3.0","03   Stock    1.8 × 3.6",
		"04   Path    1.6 wide","05   Ladder    1.5 × 2.1","06   Haul    3.6 wide"]
	draw_rect(Rect2(16*k,15*k,242*k,243*k),INK)
	_label(Vector2(34,48)*k,"Plot access    /    metres",roundi(17*k),IVORY)
	for i in 6:
		_label(Vector2(34,82+i*29)*k,legend[i],roundi(15*k),rects[i][1])
