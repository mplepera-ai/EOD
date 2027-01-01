extends Node2D
## Presentation clock in seconds. Never draw from simulation streams.
const Patch = preload("res://prototypes/eod_miracles/storm/fire_patch.gd")
const Art = preload("res://prototypes/eod_miracles/storm/patch_art.gd")
var g: Patch
var time := 0.0
var age := 2.0
var cast := {}

func flash(quote: Dictionary) -> void:
	cast = quote.duplicate(true)
	age = 0.0
	queue_redraw()

func animate(delta: float) -> void:
	time = fmod(time + delta,3600)
	if age < 1.1 or g.gust_left or g.fire.count(0) < Patch.COUNT: queue_redraw()
	age += delta

func _draw() -> void:
	var d := Vector2(Patch.DIRECTIONS[g.wind])
	if g.gust_left: _wind(d)
	for i in Patch.COUNT:
		if g.fire[i]:
			_flame(Art.center(i)+Vector2(0,23),i,d)
	if cast and age < 1.1:
		var p := Art.center(cast.cell)
		match cast.action:
			"lightning": _bolt(p)
			"spark":
				for j in 19:
					var offset := Vector2.RIGHT.rotated(j*TAU/19)*(12+53*age)
					draw_line(p+offset,p+offset*1.14,Color(Color("fff49d"),1-age/1.1),2,true)
			"rain","extinguish":
				for i: int in cast.area: _shower(Art.center(i),cast.action == "rain")

func _tongue(p: Vector2, height: float, width: float, phase: float, lean: float, c: Color) -> void:
	var shape := PackedVector2Array()
	for side in [-1,1]:
		for step in 10:
			var f := (step if side < 0 else 9-step)/10.0
			var sway := lean*f*f + sin(phase+f*7.0)*width*f*0.45
			var half := width*(1.0-f)*(0.61+0.7*sin(f*PI))
			shape.append(p+Vector2(sway+side*half,-height*f))
	draw_colored_polygon(shape,c)

func _flame(p: Vector2, i: int, d: Vector2) -> void:
	var phase := time*8+i*5.4
	var size := 0.69+g.fuel[i]*0.13
	for n in 8:
		var t := fposmod(time*0.66 + i + n*0.125,1)
		var pos := p+Vector2(sin(t*8+i)*10,-44-66*t)+d*56*t
		draw_circle(pos,10+15*t,Color(0.15,0.10,0.16,0.38*(1-t)))
	for j in 7:
		draw_circle(p-Vector2(0,23),size*(62-j*6),Color("ff592917"))
	for layer in 3:
		var q := p + Vector2((layer-1)*17,cos(layer)*3)
		var h := (55+14*sin(phase+layer*2)+25*int(layer == 1))*size
		var bend := 17*d.x+8*sin(phase*0.54+layer)
		_tongue(q,h,19*size,phase,bend,Color("f94320"))
		_tongue(q,h*0.81,14*size,phase,bend*0.65,Color("ff9d1f"))
		_tongue(q,h*0.58,10*size,phase,bend*0.38,Color("fff577"))
		_tongue(q,h*0.34,7*size,phase,3,Color("ffffdc"))
	for n in 15:
		var t := fposmod(time*1.17+n*0.17,1)
		var a := p+Vector2(sin(n*4+i)*36,-18-t*85)+d*30*t
		draw_line(a,a+Vector2(1,-4),Color(1,0.91,0.38,1-t),2,true)

func _bolt(p: Vector2) -> void:
	var a := clampf(1.0-age*1.25,0,1)
	var start := Vector2(clampf(p.x+135,120,935),83)
	var arc := PackedVector2Array([start])
	for j in range(1,13):
		var point := start.lerp(p,j/13.0) + Vector2(sin(29*j+(0 if age < 0.18 else 2))*24,0)
		arc.append(point)
		if j in [3,7,9]:
			var b := Vector2(46 if j%3 else -42,38)
			draw_polyline([point,point+b,point+b*0.8+Vector2(0,16),point+b*1.8],
				Color(0.91,0.78,1,a),2,true)
	arc.append(p)
	draw_rect(Rect2(0,80,1020,610),Color(0.72,0.72,1,a*0.18))
	for width in [26,12,7,3]:
		draw_polyline(arc,Color(Color("c6a5ff") if width > 3 else Color.WHITE,a*minf(1,4.0/width)),width,true)
	draw_circle(p,34*a,Color(1,1,0.95,a))

func _shower(p: Vector2, rain: bool) -> void:
	var a := (1.1-age)/1.1
	for j in 18:
		var t := fposmod(age*1.8+j*0.63,1)
		var end := p+Vector2(36*sin(j*13+p.x),38)
		if rain:
			var q := end+Vector2(9,-80)*(1.0-t)
			draw_line(q,q+Vector2(-2,13),Color(0.80,0.95,1,a),2,true)
		else:
			draw_circle(end+Vector2(5*sin(j*3),-t*65),6+t*10,Color(0.73,0.96,1,a*(1-t)*0.44))

func _wind(d: Vector2) -> void:
	for j in 18:
		var path := PackedVector2Array()
		var speed := fposmod(time*0.6+j*0.27,1.0)
		var p := Vector2(510+320*sin(j*3),415+152*sin(j*2.3)) + d*(speed-0.5)*150
		for k in 14:
			path.append(p+d*(k-7)*7+d.orthogonal()*sin(k*0.48+j)*7)
		draw_polyline(path,Color(0.83,0.99,1,0.8*sin(PI*speed)),2.1,true)
