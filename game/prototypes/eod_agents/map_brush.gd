extends Control
## Shared drawing primitives for the two read-only map inspectors.
var face: Font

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
