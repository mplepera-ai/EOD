extends Control
## Deliberately draw the selected villager and interaction footprints above
## the depth buffer. This keeps taps inspectable through roofs and foliage.
const INK := Color("112b2bec")
const GOLD := Color("ffd17d")
const MINT := Color("81efca")
const LINEN := Color("fff7de")
const KEYS := [KEY_SPACE,KEY_C,KEY_K,KEY_R,KEY_P]
var scene: Node3D
var font := ThemeDB.fallback_font

func bind(target: Node3D) -> void:
	scene = target
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func scale_factor() -> float:
	return clampf(size.x/1040.0,0.83,1.27)

func button(i: int) -> Rect2:
	var k := scale_factor()
	return Rect2(size.x-(5-i)*84*k-13*k,14*k,83*k,37*k)

func button_at(pixel: Vector2) -> Key:
	for i in KEYS.size():
		if button(i).has_point(pixel):
			return KEYS[i]
	return KEY_NONE

func label(p: Vector2, text: String, color: Color, pts: int) -> void:
	var w := font.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
	draw_string(font,p+Vector2(-w*0.5,pts*0.343),text,HORIZONTAL_ALIGNMENT_LEFT,-1,pts,color)

func _point(v: Vector2) -> Vector2:
	return scene.camera.unproject_position(Vector3(v.x,0.19,v.y))

func outline(i: int) -> PackedVector2Array:
	var d: Dictionary = scene.layout.sites[i]
	var q := Vector2(d.p.x,d.p.z)
	var h: Vector2 = d.size*0.5
	var line := PackedVector2Array()
	if d.round or i==4:
		for j in 33:
			line.append(_point(q+Vector2.from_angle(j*TAU/32)*h))
	else:
		for offset: Vector2 in [Vector2(-1,-1),Vector2(1,-1),Vector2(1,1),Vector2(-1,1),Vector2(-1,-1)]:
			line.append(_point(q+h*offset))
	return line

func boundary(i: int) -> void:
	var line := outline(i)
	draw_polyline(line,INK,4.3,true)
	draw_polyline(line,GOLD,2.8,true)

func segments(lines: PackedVector2Array, path: PackedVector2Array) -> void:
	for i in range(1,path.size()):
		lines.append(path[i-1])
		lines.append(path[i])

func _draw() -> void:
	if not scene:
		return
	var k := scale_factor()
	if scene.inspect:
		var routes := PackedVector2Array()
		var sites := PackedVector2Array()
		for path in scene.layout.routes:
			var points := PackedVector2Array()
			for p in path:
				points.append(_point(p))
			segments(routes,points)
		for i in scene.layout.sites.size():
			segments(sites,outline(i))
		draw_multiline(routes,Color("fff2b9c9"),1.74*k)
		draw_multiline(sites,INK,3.2)
		draw_multiline(sites,MINT,1.5)
	if scene.wet or scene.place>=0:
		if scene.wet:
			boundary(scene.field)
		if scene.place>=0 and (not scene.wet or scene.field!=scene.place):
			boundary(scene.place)
	var title := ""
	if scene.selected>=0:
		var point: Vector2 = scene.actor_pixel(scene.selected)
		var r := maxf(12*k,size.y/scene.camera.size*1.38)
		var c := point.clamp(Vector2.ONE*18, size-Vector2.ONE*18)
		draw_arc(c,r,0,TAU,40,INK,5*k,true)
		draw_arc(c,r,0,TAU,40,GOLD,2.7*k,true)
		var b := c-Vector2(0,r+6*k)
		draw_colored_polygon(PackedVector2Array([b,b+Vector2(-6,-8)*k,b+Vector2(6,-8)*k]),GOLD)
		var id := int(scene.people.Trace.data.ids[scene.selected])
		var badge := b-Vector2(0,16)*k
		if badge.y>16*k:
			draw_circle(badge,12*k,INK,true,-1,true)
			label(badge,str(id),GOLD,roundi(13*k))
		title = scene.people.caption(scene.selected)
		var count: int = scene.candidates(point).size()
		if count>1:
			title += "    ·    %d nearby"%count
		if not Rect2(Vector2.ZERO,size).has_point(point):
			title += "    ·    Off screen"
	elif scene.place>=0:
		title = scene.layout.sites[scene.place].title
	elif scene.inspect:
		title = "Paths and interaction boundaries"
	if not title.is_empty():
		var pts := roundi(15*k)
		var w := font.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x+36*k
		draw_rect(Rect2((size.x-w)/2,size.y-54*k,w,39*k),INK)
		label(Vector2(size.x/2,size.y-35*k),title,LINEN,pts)
	var strings := ["Play" if scene.frozen else "Pause","Wide" if scene.camera.size<40 else "Close",["Dusk","Night","Day"][scene.hour],"Rain","Paths"]
	var toggles := [scene.frozen,false,scene.evening,scene.wet,scene.inspect]
	for i in 5:
		var rect := button(i)
		draw_rect(rect,MINT if toggles[i] else INK)
		label(rect.get_center(),strings[i],INK if toggles[i] else LINEN,roundi(14*k))
	var status := "Willow Bend   /   %03d"%scene.people.tick
	draw_rect(Rect2(14*k,14*k,182*k,37*k),INK)
	label(Vector2(105,32)*k,status,GOLD,roundi(15*k))
