extends Node2D
## Static scenery. All coordinates are a presentation of the detached cm grid.
const Hand = preload("res://prototypes/eod_miracles/hand_fixture.gd")
const STEP := Vector2(65, 72)
const ORIGIN := Vector2(126, 236)
const MAP := Rect2(0, 90, 1032, 640)
var fixture: RefCounted

static func screen(p: Vector2i) -> Vector2:
	return ORIGIN + Vector2(p) * STEP / Hand.GRID

static func cell(p: Vector2) -> Vector2i:
	return Vector2i(((p - ORIGIN) / STEP).round()) * Hand.GRID

func oval(p: Vector2, w: float, h: float, c: Color) -> void:
	draw_set_transform(p, 0, Vector2(w/h, 1))
	draw_circle(Vector2.ZERO, h, c, true, -1, h > 4)
	draw_set_transform(Vector2.ZERO)

func stroke(points: PackedVector2Array, c: Color, width: float) -> void:
	draw_polyline(points, c, width, true)

func _draw() -> void:
	draw_rect(MAP, Color("97b663"))
	# Broad sunlit clearings and the old hauling track.
	for i in 95:
		var p := Vector2(512 + 493 * sin(i * 6.1), 410 + 310 * sin(i * 2.01))
		oval(p, 50 + 34 * cos(i), 24 + 13 * sin(i), Color("d3d47320") if i % 3 else Color("4578541c"))
	var trail := PackedVector2Array([Vector2(-50,209), Vector2(190,253), Vector2(343,249),
		Vector2(471,307), Vector2(624,379), Vector2(733,373), Vector2(1040,254)])
	var spur := PackedVector2Array([Vector2(465,305), Vector2(410,370), Vector2(399,439),
		Vector2(433,508), Vector2(385,562), Vector2(321,579), Vector2(57,683)])
	for path in [trail, spur]: stroke(path, Color("89974c"), 67)
	for path in [trail, spur]: stroke(path, Color("bfaf65"), 60)
	for path in [trail, spur]: stroke(path, Color("dbc077"), 46)
	for i in 1560:
		var p := Vector2(1032 * fposmod(i * 0.754877666, 1), 90 + 640 * fposmod(i * 0.569840296, 1))
		p += Vector2(23 * cos(i * 7.3), 29 * sin(i * 9.1))
		if i % 4 == 0 and (Geometry2D.get_closest_point_to_segment(p,trail[1],trail[2]).distance_to(p) < 32
				or Geometry2D.get_closest_point_to_segment(p,trail[2],trail[4]).distance_to(p) < 32):
			continue
		if i % 4:
			oval(p, 1.5 + i % 5, 1.6, Color("faf6ad44") if i % 2 else Color("445f3535"))
		else:
			stroke([p - Vector2(4,4), p, p + Vector2(2,-7)], Color("4c783e6c"), 1.7)
			if i % 12 == 0:
				draw_circle(p - Vector2(2,5), 2.7, Color("fff1bb") if i % 24 else Color("fadc59"))
				draw_circle(p + Vector2(6,-1), 2, Color("fcf6d4"))
	_stream()
	# Distant foliage only frames the play area. Marked trunks use input positions.
	for i in 24:
		_crown(Vector2(i * 49, 78 + 19 * sin(i)), 55 + 11 * sin(i * 3), i % 3)
	for i in 15:
		_crown(Vector2(-15 + 8 * sin(i), 112 + i * 45), 46, i % 3)
		if i < 9: _crown(Vector2(1045, 93 + i * 55), 55, i % 3)
	for i in 9:
		_crown(Vector2(i * 48, 741 + 11 * sin(i)), 49, i % 3)
	_plot(screen(fixture.home))
	_rack(screen(Hand.DOCK))
	_picnic(screen(fixture.meal))
	for i in 2:
		_tree(screen(fixture.trees[i]), i)

func _stream() -> void:
	var bank := PackedVector2Array([Vector2(326,754),Vector2(346,679),Vector2(369,643),
		Vector2(420,629),Vector2(502,637),Vector2(535,621),Vector2(552,578),Vector2(583,564),
		Vector2(661,562),Vector2(738,556),Vector2(808,567),Vector2(937,554),Vector2(1060,565)])
	var river := bank.duplicate()
	river.append(Vector2(1060,754))
	draw_colored_polygon(river, Color("388c96"))
	stroke(bank, Color("7a863e"), 27)
	stroke(bank, Color("e2bd74"), 17)
	for i in bank.size(): bank[i] += Vector2(7,10)
	stroke(bank, Color("7dd3bd"), 12)
	stroke(bank, Color("b9e4c5"), 3)
	for i in 90:
		var p := Vector2(460 + 550 * fposmod(i * 0.618,1), 594 + 135 * fposmod(i * 0.376,1))
		if p.x < 580 and p.y < 670: continue
		var wide := float(i % 29 + 5)
		oval(p, wide, 1 + i % 3, Color("91e7d566") if i % 3 else Color("14546b50"))
	for p: Vector2 in [Vector2(935,576), Vector2(882,618), Vector2(529,641),Vector2(624,573)]:
		oval(p,23,12,Color("c7eace"))
		oval(p - Vector2(0,5),19,14,Color("506059"))
		oval(p - Vector2(3,11),15,9,Color("9da887"))
		for i in 3:
			draw_line(p + Vector2(i*6,1), p + Vector2(i*8,-28 - i * 4), Color("456e3b"),3,true)

func _crown(p: Vector2, r: float, shade: int) -> void:
	var dark := [Color("225947"), Color("306449"), Color("416b3a")]
	var mid := [Color("35815a"), Color("558947"), Color("709d41")]
	var light := [Color("6aa849"), Color("8db543"), Color("a8c64b")]
	oval(p + Vector2(5,9), r, r * 0.9, dark[shade])
	for i in 9:
		var a := TAU * i / 9
		var c := p + Vector2(cos(a),sin(a)) * r * 0.69
		var size := r * (0.39 + 0.05 * sin(i * 7))
		draw_circle(c, size, dark[shade],true,-1,true)
		draw_circle(c - Vector2(2,4),size * 0.87,mid[shade],true,-1,true)
		if i > 3: oval(c - Vector2(4,size * 0.45), size * 0.68, size * 0.45,light[shade])
	oval(p - Vector2(2,7), r * 0.78, r * 0.63, mid[shade])
	for i in 8:
		var offset := Vector2(sin(i * 4) * 0.55, cos(i) * 0.3)
		oval(p + (offset - Vector2(0.08,0.3)) * r, r * 0.16, r * 0.1, light[shade])

func _tree(p: Vector2, n: int) -> void:
	oval(p + Vector2(29,2), 74, 25, Color("284a3959"))
	oval(p, 29,12,Color("4c7538"))
	for i in [-1,1]:
		stroke([p+Vector2(16*i,1),p-Vector2(1,10),p+Vector2(i*3,-47),p+Vector2(i*24,-72)],Color("533c28"),11)
	draw_line(p-Vector2(4,4),p-Vector2(4,45),Color("b48644"),6)
	draw_line(p-Vector2(10,21),p+Vector2(9,-21),Color("efc274"),6)
	_crown(p - Vector2(0,90), 55, n + 1)
	_crown(p - Vector2(38,73), 31, n)
	_crown(p + Vector2(36,-75), 30, n + 1)

func _plot(p: Vector2) -> void:
	var box := Rect2(p - Vector2(90,90), Vector2(180,181))
	draw_rect(box.grow(4),Color("626335"))
	draw_rect(box,Color("aa8050"))
	for i in 60:
		oval(box.position + Vector2(9+i*71%164,9+i*43%164), 7,3,Color("70492e55"))
	for i in 4:
		var a := p + Vector2(-77,-75).rotated(i * PI/2)
		var b := p + Vector2(77,-75).rotated(i * PI/2)
		draw_dashed_line(a,b,Color("ffedb4"),3,10,true,true)
		for t in [0.0,0.5]:
			var post := a.lerp(b,t)
			oval(post+Vector2(9,2),18,7,Color("5138208c"))
			draw_line(post,post-Vector2(0,24),Color("684125"),13)
			draw_line(post-Vector2(3,1),post-Vector2(3,25),Color("bc7843"),6)
			oval(post-Vector2(0,24),7,4,Color("fce2a2"))
	# White chalk floor plan, doorway on the east wall.
	stroke([p+Vector2(58,-23),p+Vector2(58,-55),p+Vector2(-58,-55),
		p+Vector2(-58,55),p+Vector2(58,55),p+Vector2(58,23)],Color("ebca8b"),5)

func _rack(p: Vector2) -> void:
	oval(p+Vector2(6,6),40,24,Color("39522b73"))
	for x in [-21,21]:
		draw_line(p+Vector2(x,-22),p+Vector2(x,22),Color("68452b"),10)
		draw_line(p+Vector2(x-2,-22),p+Vector2(x-2,22),Color("d9984d"),4)
		for z in [-20,20]: oval(p+Vector2(x,z),5,3,Color("f9cd84"))

func _picnic(p: Vector2) -> void:
	oval(p+Vector2(6,4),33,16,Color("3e543780"))
	draw_rect(Rect2(p-Vector2(25,16),Vector2(50,32)),Color("855633"))
	draw_rect(Rect2(p-Vector2(24,21),Vector2(48,29)),Color("d8a459"))
	for i in 3:
		oval(p+Vector2(12*i-13,-10+i*3),8,6,Color("904330"))
		oval(p+Vector2(12*i-14,-12+i*3),6,4,Color("ffbe61"))
