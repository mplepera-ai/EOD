extends Node2D
## Water and plants read the latest completed tick. All phase and sway here are cosmetic.
const Grove = preload("res://prototypes/eod_miracles/grove/grove_fixture.gd")
const WELL := Vector2(185,338)
const ROOT := Vector2(600,394)
const DRY := Vector2(1020,394)
const STORE := Vector2(1260,320)
const CHANNEL := [Vector2(185,346),Vector2(275,375),Vector2(375,367),Vector2(496,395),
	Vector2(582,408),Vector2(713,411),Vector2(784,448),Vector2(807,518),Vector2(972,613)]
const WATER := [Color("296971"),Color("308e8b"),Color("4cb4ab"),Color("99ded1")]
var model: RefCounted
var clock := 0.0
var stream_phase := 0.0
var height_scale := 0.0
var bloom := 1.0
var arc := PackedVector2Array()

func _ready() -> void:
	var path := Curve2D.new()
	for i in CHANNEL.size():
		var tangent: Vector2 = (CHANNEL[mini(i+1,8)] - CHANNEL[maxi(0,i-1)]) * 0.2
		path.add_point(CHANNEL[i],-tangent,tangent)
	for i in 81: arc.append(path.samplef(i/10.0))

func paint(delta: float, speed: int) -> void:
	clock = fmod(clock + delta,TAU * 100)
	stream_phase += delta * sqrt(speed)
	height_scale = move_toward(height_scale,float(model.growth[0]),delta * 6.0 * maxf(1,speed))
	bloom = minf(1.0,bloom + delta * 1.6)
	queue_redraw()

func _oval(p: Vector2, rx: float, ry: float, color: Color) -> void:
	draw_set_transform(p,0,Vector2(rx/ry,1))
	draw_circle(Vector2.ZERO,ry,color,true,-1,true)
	draw_set_transform(Vector2.ZERO)

func _poly(p: Vector2, shape: Array, color: Color) -> void:
	var vertices := PackedVector2Array()
	for v: Vector2 in shape: vertices.append(p + v)
	draw_colored_polygon(vertices,color)

func _rock(p: Vector2, r: float, moss := false) -> void:
	_oval(p+Vector2(r*0.12,1),r*1.12,r*0.29,Color("3d453a55"))
	draw_set_transform(p,0,Vector2.ONE*r)
	draw_colored_polygon([Vector2(-0.99,-0.17),Vector2(-0.74,-0.74),Vector2(-0.21,-1),
		Vector2(0.46,-0.9),Vector2(0.92,-0.51),Vector2(1,-0.06),Vector2(0.46,0.08),
		Vector2(-0.6,0.08)],Color("42575a"))
	draw_colored_polygon([Vector2(-0.99,-0.17),Vector2(-0.74,-0.74),Vector2(-0.21,-1),
		Vector2(0.46,-0.9),Vector2(0.63,-0.58),Vector2(0.28,-0.39),Vector2(-0.06,-0.04)],Color("728584"))
	draw_colored_polygon([Vector2(-0.95,-0.32),Vector2(-0.74,-0.77),Vector2(-0.24,-1.01),
		Vector2(0.49,-0.91),Vector2(0.28,-0.66),Vector2(-0.38,-0.6)],Color("a3bc62") if moss else Color("c8c9a4"))
	draw_set_transform(Vector2.ZERO)

func _ribbon(first: int, last: int, width: float, c: Color) -> void:
	draw_polyline(arc.slice(first,last+1),c,width * 2.0,true)

func _stream() -> void:
	# Three connected reaches. The last band crosses the plot edge only on spill ticks.
	_ribbon(0,80,19,Color("977740"))
	_ribbon(0,80,16,Color("d5ac68"))
	_ribbon(0,80,11,Color("b18654"))
	for i in 68:
		var p := arc[i+4] + Vector2(0, (15 + sin(i*13.1)*4) * (-1 if i%2 else 1))
		_rock(p,2.5 + absf(6 * cos(i*2.4)),i%4==1)
	var boundaries := [0,35,63,80]
	var crossings := [model.transit[0],model.transit[1],model.overflow]
	for i in 3:
		var a: int = boundaries[i]
		var b: int = boundaries[i+1]
		if crossings[i] > 0:
			var width: float = 9.0 + minf(5,crossings[i]*1.5)
			_ribbon(a,b,width+1,WATER[0])
			_ribbon(a,b,width-2,WATER[1])
			_ribbon(a,b,width-6,WATER[2])
			for j in 12:
				var t := fposmod(j * 0.411 + stream_phase * 0.54,1.0)
				var k := lerpf(a,b,t)
				var p := arc[int(k)].lerp(arc[int(k)+1],fmod(k,1))
				var line := (arc[int(k)+1]-arc[int(k)]).normalized()*5
				p.y += 7*sin(j*1.3)
				draw_line(p-line,p+line,Color("cdffdfb7"),1.8,true)
		if model.surface[i] > 0:
			var basin := arc[a] + Vector2(0,4)
			var radius: float = model.surface[i] * 5.0 + 20.0
			_oval(basin,radius,13,WATER[1])
			_oval(basin,radius*0.8,10,WATER[2])
			_oval(basin+Vector2(4,3),radius*0.42,1,WATER[3])
	for j in 6:
		var stone: Vector2 = arc[[10,15,20,60,69,73][j]]
		_rock(stone+Vector2(0,21),9+j%3*5,j%2==0)

func _spring() -> void:
	var wet: bool = model.released > 0
	_oval(WELL+Vector2(0,5),92,25,Color("25363769"))
	_rock(WELL + Vector2(40,-4),39,true)
	_rock(WELL + Vector2(-23,-11),59,true)
	_rock(WELL + Vector2(-66,3),29)
	_rock(WELL + Vector2(12,-8),35)
	_oval(WELL+Vector2(-6,10),47,15,WATER[0] if wet else Color("534d3c"))
	_oval(WELL+Vector2(-6,12),43,11,WATER[2] if wet else Color("8e744d"))
	if wet:
		for i in 3:
			var x := 4 * i
			_poly(WELL,[Vector2(-15+x,-34),Vector2(-4+x,-32),Vector2(-1+x,-21),Vector2(3+x,10),
				Vector2(-10+x,11),Vector2(-9+x,-23)],WATER[i+1])
		for i in 15:
			var t := fposmod(stream_phase*1.9+i*0.29,1.0)
			var splash := Vector2(sin(9.3*i)*t*32,11-sin(t*PI)*(5+i%6*2))
			draw_circle(WELL+splash,1.8+cos(i),Color("e2fff2"),true,-1,true)
		for i in 4:
			var t := fposmod(stream_phase*1.35+i*0.347,1.0)
			draw_line(WELL+Vector2(i*3-8,t*32-28),WELL+Vector2(i*3-7,t*32-20),Color("fffbe0cb"),2,true)
	_rock(WELL+Vector2(-44,20),24,true)
	_rock(WELL+Vector2(29,22),15)
	_rock(WELL+Vector2(-14,27),13)

func _leaf(p: Vector2, d: Vector2, width: float, c: Color) -> void:
	var side := d.orthogonal().normalized() * width
	draw_colored_polygon([p,p+d*0.23+side*0.81,p+d*0.52+side,p+d,
		p+d*0.61-side*0.65,p+d*0.29-side*0.75],c)
	draw_colored_polygon([p,p+d*0.23+side*0.81,p+d*0.52+side,p+d],c.lightened(0.2))

func _grass(p: Vector2, n: int, wet: bool) -> void:
	for i in n:
		var stem := p+Vector2(85*sin(i*2.9),12*cos(i*4.31))
		var tint := Color("48824b") if wet else Color("987039")
		_leaf(stem,Vector2(6*cos(i*0.7),-7-i%10),2.5,tint.lightened(i%4*0.06))
		if i%6 == 0: draw_circle(stem+Vector2(5*cos(i*0.7),-9-i%10),2.5,Color("fff2b3"))

func _sapling(p: Vector2, leafing: bool, wet: bool) -> void:
	var k := 1.0 if p == DRY else 1.0 + minf(6,height_scale)*0.114
	var tip := p + Vector2(8+sin(clock*1.4)*2,-53)*k
	var mid := p + Vector2(-2,-29)*k
	draw_polyline([p+Vector2(0,4),mid,tip],Color("624027"),6*k,true)
	draw_polyline([p-Vector2(1,0),mid-Vector2(2,0),tip],Color("d29a53"),2*k,true)
	var accent := Color("60933d") if wet else Color("84913c")
	for i in (7 if leafing else 4):
		var v := (i+1.0)/(7.0 if leafing else 4.0)
		var start := p.lerp(tip,v)
		var side := -1 if i%2 == 0 else 1
		var d := Vector2(side*(25-7*v),-11-6*v+1.8*sin(clock*1.4+i))*k
		_leaf(start,d,9*k,accent.lightened(0.14*v))
		draw_line(start,start+d*0.87,Color("406435"),1.3,true)
	_leaf(tip,Vector2(-10,-22)*k,7*k,Color("9ab840"))

func _canopy(center: Vector2, r: float, index: int) -> void:
	var shade := Color("235648")
	var leaf := Color("508e44").lerp(Color("8fba46"),index%4*0.19)
	_oval(center+Vector2(5,5),r,r*0.85,shade)
	for i in 13:
		var a := i*TAU/13
		var p := center + Vector2(cos(a),sin(a)*0.79)*r*0.76
		var s := r * (0.28+0.075*cos(i*2.2))
		_oval(p+Vector2(2,4),s,s*1.12,shade)
		_oval(p-Vector2(0,2),s*0.97,s,leaf.darkened(0.1+0.14*sin(a)))
	_oval(center-Vector2(4,r*0.12),r*0.8,r*0.65,leaf)
	for i in 30:
		var p := center+Vector2(sin(i*1.8+index)*r*0.74,cos(i*2.67)*r*0.47-r*0.33)
		var color := leaf.lightened(0.18) if i%4 else Color("c1d861")
		_leaf(p,Vector2(-4+i%9,-6-i%5),4,color if i%3 else leaf.darkened(0.12))
	# Short pendulous sprays pick up light on the willow's outer branches.
	for i in 6:
		var start := center + Vector2((i*0.39-1)*r,r*0.17)
		for j in 7:
			var p := start + Vector2(3*sin(clock+index+i+j*0.28), j*r*0.125)
			_leaf(p,Vector2(4 if j%2 else -4,12),3.5,leaf.lightened(i%3*0.1))

func _tree(p: Vector2) -> void:
	var k := lerpf(0.52,1.0,clampf((height_scale-6.0)/6.0,0.0,1.0))
	_oval(p+Vector2(26,2),120*k,21*k,Color("33432e65"))
	var dark := Color("55362a")
	for side in [-1,1]:
		var limb := PackedVector2Array([p+Vector2(side*45,3)*k,p+Vector2(side*8,-9)*k,
			p+Vector2(-4,-75)*k,p+Vector2(side*49,-103)*k,p+Vector2(side*78,-141)*k])
		draw_polyline(limb,dark,12*k,true)
		draw_polyline(limb,Color("96623b"),7*k,true)
	_poly(p,[Vector2(-42,3)*k,Vector2(-16,-19)*k,Vector2(-12,-63)*k,Vector2(-24,-113)*k,
		Vector2(7,-154)*k,Vector2(-4,-106)*k,Vector2(13,-56)*k,Vector2(13,-17)*k,
		Vector2(36,3)*k,Vector2(0,0),Vector2(-9,7)*k],dark)
	_poly(p,[Vector2(-30,2)*k,Vector2(-9,-22)*k,Vector2(-10,-69)*k,Vector2(-22,-109)*k,
		Vector2(-8,-110)*k,Vector2(3,-61)*k,Vector2(5,-9)*k],Color("af743e"))
	draw_polyline([p+Vector2(-16,0)*k,p+Vector2(-6,-39)*k,p+Vector2(-7,-73)*k],
		Color("deb15b"),3*k,true)
	var offsets := [Vector2(-64,-140),Vector2(65,-143),Vector2(9,-179),
		Vector2(-42,-173),Vector2(45,-168),Vector2(-21,-129),Vector2(32,-124)]
	for i in offsets.size():
		var drift := Vector2(1.7*sin(clock*1.3+i),cos(clock+i))
		_canopy(p+(offsets[i]+drift)*k,(47+8*sin(i))*k,i)

func _logs(p: Vector2, count: int) -> void:
	_oval(p+Vector2(5,0),54,13,Color("372f285b"))
	for i in count:
		var q := p+Vector2((i%2)*47-24 if i < 2 else 0,-5-17*int(i/2))
		draw_line(q-Vector2(14,4),q+Vector2(16,2),Color("513527"),24,true)
		draw_line(q-Vector2(16,8),q+Vector2(15,-2),Color("ad6030"),10,true)
		draw_line(q-Vector2(16,-3),q+Vector2(15,8),Color("c6803b"),2,true)
		for ring in [[12,"59321f"],[9,"ffd893"],[6,"c9783a"],[4,"f2aa56"]]:
			draw_circle(q+Vector2(16,2),ring[0],Color(ring[1]),true,-1,true)

func _draw() -> void:
	var wet: bool = model.soil[1] > 0
	for at: Vector2 in [ROOT,DRY]:
		var irrigated := at == ROOT and wet
		_oval(at,114,28,Color("618845") if irrigated else Color("c3924c"))
		_oval(at,93,20,Color("79542f") if irrigated else Color("ab6c3f"))
		_grass(at,35,irrigated)
	_stream()
	_spring()
	_logs(STORE+Vector2(-12,35),model.owned.size())
	_sapling(DRY,false,false)
	match model.stage():
		"Sapling": _sapling(ROOT,false,wet)
		"Leafing": _sapling(ROOT,true,wet)
		"Young","Mature": _tree(ROOT)
		"Stump":
			draw_line(ROOT,ROOT-Vector2(0,20),Color("67422b"),31)
			_oval(ROOT-Vector2(0,19),16,7,Color("ffc586"))
			_oval(ROOT-Vector2(0,19),10,4,Color("b37236"))
			_logs(ROOT+Vector2(90,0),model.loose.size())
	if model.boost > 0 or bloom < 1:
		var height: float = 74 + model.growth[0]*11
		for i in 22:
			var t := fposmod(clock*0.52+i*0.31,1.0)
			var p := ROOT+Vector2((54+height*0.32)*sin(2*i+clock),-t*height-7)
			var size := (2+i%4)*sin(PI*t)
			draw_line(p-Vector2(size,0),p+Vector2(size,0),Color("fff08f"),2,true)
			draw_line(p-Vector2(0,size*1.6),p+Vector2(0,size*1.6),Color("fff9bc"),2,true)
