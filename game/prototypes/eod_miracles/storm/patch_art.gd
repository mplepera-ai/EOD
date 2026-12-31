extends "res://prototypes/eod_miracles/storm/heath.gd"
## Terrain is cached between simulation changes. No animated effect can change a tile.
const Patch = preload("res://prototypes/eod_miracles/storm/fire_patch.gd")
const BOUNDS := Rect2(60,190,900,450)
const TILE := Vector2(100,90)
var g: Patch

static func center(i: int) -> Vector2:
	return BOUNDS.position + TILE * (Vector2(Patch.xy(i)) + Vector2(0.5,0.5))

static func target(p: Vector2) -> int:
	if not BOUNDS.has_point(p): return -1
	return Patch.cell(Vector2i((p-BOUNDS.position)/TILE))

func oval(p: Vector2, rx: float, ry: float, color: Color) -> void:
	draw_set_transform(p,0,Vector2(rx,ry))
	draw_circle(Vector2.ZERO,1,color)
	draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	super()
	for i in Patch.COUNT:
		if i == Patch.HOUSE: continue
		var p := center(i)
		var m := g.moisture[i]
		var rock := i in [Patch.ROCK,5,44]
		var ash := not g.fuel[i] and not rock
		if m > 20 or ash:
			var color := Color("35313a") if ash else Color("276378") if m >= 70 else Color("457056")
			draw_rect(Rect2(p-TILE/2,TILE),Color(color,0.48 if m < 70 else 0.73))
			for j in 7:
				var q := p+Vector2(30*sin(i+j*2.3),29*cos(j*3.6+i))
				oval(q,18,11,Color(color,0.46))
		if rock:
			_boulders(p)
		elif ash:
			oval(p,41,29,Color("302631be"))
			for j in 14:
				var q := p+Vector2(sin(i*j+1)*33,cos(j*2.1)*21)
				draw_line(q,q+Vector2(5,-3),Color("988376"),2,true)
		else:
			_grass(i,p,m)
	for row in 6:
		var a := BOUNDS.position + Vector2(0,row*TILE.y)
		draw_line(a,a+Vector2(900,0),Color("ffedb445"),1)
	for col in 10:
		var a := BOUNDS.position + Vector2(col*TILE.x,0)
		draw_line(a,a+Vector2(0,450),Color("ffedb445"),1)
		for row in 6:
			draw_circle(a+Vector2(0,row*TILE.y),1.7,Color("ffe7a6a1"))
	draw_rect(BOUNDS,Color("ffdc97b2"),false,1.5)
	# The roof extends into the next row. Restore its silhouette over the grid.
	draw_cottage(center(Patch.HOUSE),g.heat > 0)

func _grass(i: int, p: Vector2, m: int) -> void:
	var wet := m >= 70
	var base := Color("28434a") if wet else Color("41482c") if m > 20 else Color("783820")
	var tip := Color("91debd") if wet else Color("c0db7c") if m > 20 else Color("ffe192")
	if wet:
		for j in 4:
			var at := p+Vector2(16*cos(i+j*3),-29+j*17)
			oval(at,25,6,Color("3e909dbd"))
			draw_line(at-Vector2(9,0),at+Vector2(12,0),Color("a0e5edcf"),1.6,true)
	for clump in 4:
		var h := i*7+clump
		var q := p + Vector2((clump%2)*48-25+sin(h)*10,34-floorf(clump*0.5)*37+cos(h)*6)
		var size := 0.7+0.26*sin(2.1*h)
		oval(q,17*size,4*size,Color("42232c55"))
		for blade in 6:
			var b := q+Vector2((blade-2)*3*size,0)
			var a := b+Vector2(blade*4-6,-15-10*absf(cos(h+blade)))*size
			draw_colored_polygon([b-Vector2(3,0),b+Vector2(3,0),a],base)
			draw_line(b.lerp(a,0.36),a,tip,1.7,true)
			if not wet and blade%2:
				draw_line(a,a+Vector2(2,-4)*size,tip,2.6,true)

func _boulders(p: Vector2) -> void:
	oval(p+Vector2(2,16),39,12,Color("48283778"))
	for j in 3:
		draw_set_transform(p+[Vector2(-8,4),Vector2(20,15),Vector2(-27,20)][j],0,Vector2.ONE*[1.0,0.6,0.4][j])
		draw_colored_polygon([Vector2(-24,7),Vector2(-15,-14),Vector2(0,-23),Vector2(20,-10),
			Vector2(26,6),Vector2(9,13),Vector2(-12,14)],Color("3a3644"))
		draw_colored_polygon([Vector2(-24,7),Vector2(-15,-14),Vector2(0,-23),Vector2(20,-10),
			Vector2(-1,-3)],Color("d3aa87"))
		draw_colored_polygon([Vector2(-23,7),Vector2(-1,-3),Vector2(1,10),Vector2(-11,12)],Color("836773"))
		draw_set_transform(Vector2.ZERO)
