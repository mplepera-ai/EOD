extends Control
const Exhibit = preload("exhibit.gd")
const DARK := Color("102729f5")
const PAPER := Color("fff6df")
const GOLD := Color("ffce80")
const MINT := Color("89e8cf")
const KEYS := [KEY_C,KEY_X,KEY_I,KEY_P,KEY_K]
var scene: Node3D
var font := ThemeDB.fallback_font
var strokes := {}

func bind(target: Node3D) -> void:
	scene = target
	mouse_filter = MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)

func unit() -> float:
	return clampf(size.x/928,0.71,1.39)

func label(x: float, y: float, caption: String, pts: float, ink: Color, center := false) -> void:
	var pt := roundi(pts*unit())
	if center:
		x -= font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pt).x*0.5
	draw_string(font,Vector2(x,y+pt*0.347),caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pt,ink)

func button(i: int) -> Rect2:
	var k := unit()
	return Rect2(size.x-(5-i)*84*k-14*k,14*k,82*k,39*k)

func marker(i: int) -> Rect2:
	var w := (size.x-36*unit())/Exhibit.STAGES.size()
	return Rect2(18*unit()+i*w,size.y-32*unit(),w,27*unit())

func activate(q: Vector2) -> bool:
	for i in KEYS.size():
		if button(i).has_point(q):
			scene.command(KEYS[i])
			return true
	for i in Exhibit.STAGES.size():
		if marker(i).has_point(q):
			scene.present(i)
			return true
	if q.y>size.y-85*unit():
		if q.x<65*unit():
			scene.command(KEY_LEFT)
		elif q.x>size.x-65*unit():
			scene.command(KEY_RIGHT)
		return true
	return false

func pixel(p: Vector3) -> Vector2:
	return scene.camera.unproject_position(p+Vector3.UP*0.139)

func ring(p: Vector3, r: float, color: Color) -> void:
	var a := PackedVector2Array()
	for j in 49:
		a.append(pixel(p+Vector3.RIGHT.rotated(Vector3.UP,j*TAU/48)*r))
	lines(a,color)

func bounds(rect: Array, color: Color) -> void:
	var a := PackedVector2Array()
	for pair in [rect,[rect[2],rect[1]],rect.slice(2),[rect[0],rect[3]],rect]:
		a.append(pixel(Exhibit.pos(pair)))
	lines(a,color)

func lines(points: PackedVector2Array, tint: Color) -> void:
	if not strokes.has(tint):
		strokes[tint] = PackedVector2Array()
	var path: PackedVector2Array = strokes[tint]
	for i in range(1,points.size()):
		path.append(points[i-1])
		path.append(points[i])

func flush_lines() -> void:
	for color: Color in strokes:
		draw_multiline(strokes[color],DARK,3.94)
		draw_multiline(strokes[color],color,2.02)
	strokes.clear()

func plan() -> void:
	var d: Dictionary = Exhibit.DATA.data
	var hall: bool = scene.stage>=4
	var kit: Dictionary = d.hall if hall else d.shrine
	ring(scene.site.stone,d.origin.keep_clear*0.01,GOLD)
	if hall:
		ring(scene.site.stone,d.origin.radius*0.01,PAPER)
		bounds(kit.delivery,GOLD)
		bounds(kit.aisle,MINT)
		ring(Exhibit.pos(kit.turn),kit.turn_radius*0.01,MINT)
	for pair in kit.places:
		ring(Exhibit.pos(pair),kit.test_radius*0.01,GOLD)
	if scene.stage>0:
		bounds(kit.roof,PAPER)
		for pair in kit.posts:
			ring(Exhibit.pos(pair),kit.post_radius*0.01,PAPER)

func _draw() -> void:
	if not scene:
		return
	var k := unit()
	if scene.lens==3:
		plan()
		flush_lines()
	var index: int = scene.stage
	var item: Array = Exhibit.STAGES[index]
	var tag := "CAIRN" if index==0 else "SHRINE" if index<4 else "TEMPLE"
	draw_rect(Rect2(14*k,14*k,251*k,39*k),DARK)
	label(30*k,33*k,"STONE CLEARING    /    "+tag,14,GOLD)
	var actions := ["View","Cut roof","Stones","Plan",["Dusk","Night","Day"][scene.hour]]
	var active := [scene.lens!=0,scene.cut,scene.history,scene.lens==3,scene.evening]
	for i in 5:
		var rect := button(i)
		draw_rect(rect,MINT if active[i] else DARK)
		label(rect.get_center().x,rect.get_center().y,actions[i],15,DARK if active[i] else PAPER,true)
	if scene.history:
		ring(scene.site.stone,2.01,GOLD)
		flush_lines()
		draw_rect(Rect2(14*k,60*k,351*k,133*k),DARK)
		label(31*k,82*k,"Cairn 104   ·   Set by Alder, Fern and Iris",15,GOLD)
		label(31*k,106*k,"Clearing 65   /   Built at tick 56",14,PAPER)
		label(31*k,128*k,"Agreement 491  ·  Arrival 504  ·  Build 511",13,MINT)
		var request := "Fern and Alder asked for a roof." if index<4 else "Six residents support a gathering hall."
		label(31*k,153*k,"Study   /   "+request,13,PAPER)
		label(31*k,173*k,"Briar would keep the gathering outdoors.",13,PAPER)
	var bottom := size.y-85*k
	draw_rect(Rect2(0,bottom,size.x,85*k),DARK)
	label(31*k,bottom+27*k,"‹",38,GOLD,true)
	label(size.x-31*k,bottom+27*k,"›",38,GOLD,true)
	label(66*k,bottom+26*k,item[0],20,PAPER)
	var detail: String = item[1]
	if scene.lens==3:
		detail = "White frame    /    Gold places    /    Mint aisle" if index>=4 else "Gold   stones and access       White   canopy"
	label(size.x*0.484,bottom+26*k,detail,14,MINT,true)
	var note := "ORIGIN   /   104" if not index else "%d timber   ·   %d work"%[item[2],item[3]]
	label(size.x-143*k,bottom+26*k,note,15,GOLD,true)
	for i in Exhibit.STAGES.size():
		var bar := marker(i)
		draw_rect(Rect2(bar.position+Vector2(2,7)*k,Vector2(bar.size.x-4*k,7*k)),GOLD if i==index else Color("56746b"))
