extends Node2D
## Static landscape and cottage, beneath the separate live patch.

func _draw() -> void:
	_heath_sky()
	_heath_pass()
	_heath_grassland()
	_heath_edges()

# Stable brush offsets that never consult an RNG.
func _heath_scatter(i: int) -> float:
	return fposmod(sin(11.527*i+0.39)*1254.9,1.0)

func _heath_path(coords: PackedFloat32Array) -> PackedVector2Array:
	var line := PackedVector2Array()
	for i in range(0,coords.size(),2):
		line.append(Vector2(coords[i],coords[i+1]))
	return line

func _heath_shape(coords: PackedFloat32Array, ink: String) -> void:
	draw_colored_polygon(_heath_path(coords),Color(ink))

func _heath_line(coords: PackedFloat32Array, ink: String, w: float) -> void:
	draw_polyline(_heath_path(coords),Color(ink),w,true)

func _heath_wash(top: float, base: float, a: String, b: String) -> void:
	draw_polygon([Vector2(0,top),Vector2(1019,top),Vector2(1019,base),Vector2(0,base)],
		[Color(a),Color(a),Color(b),Color(b)])

func _heath_brush(p: Vector2, w: float, h: float, c: Color) -> void:
	draw_colored_polygon([p+Vector2(-w,0),p+Vector2(-w*0.35,-h),p+Vector2(w*0.71,-h*0.5),
		p+Vector2(w,0),p+Vector2(w*0.27,h),p+Vector2(-w*0.73,h*0.46)],c)

func _heath_cloud(y: float, depth: float, phase: float, high: String, low: String) -> void:
	# Billowing banks of cloud, lit from below by the last sunlight.
	var points := PackedVector2Array([Vector2(0,80)])
	var colors := PackedColorArray([Color(high)])
	for i in 205:
		var x := i * 1019.0 / 204
		var billow := sqrt(absf(sin(x*0.024+1.7*cos(x*0.01)+phase)))
		var billowlet := sqrt(absf(sin(x*0.062+phase*2)))
		var fold := 8*sin(0.006*x+phase)+4*sin(0.017*x+phase*2)+2*sin(0.041*x)
		var base := y + depth*(billow*0.8+billowlet*0.2) + fold
		base -= 17 * exp(-pow((x - 638)/155,2))
		points.append(Vector2(x,maxf(82,base)))
		colors.append(Color(low).lerp(Color(high),0.15+0.15*cos(phase+x*0.06)))
	points.append(Vector2(1019,80))
	colors.append(Color(high))
	draw_polygon(points,colors)

func _heath_sky() -> void:
	_heath_wash(80,151,"9e6790","ff956f")
	_heath_wash(151,191,"ff956f","ffd982")
	for i in range(10,0,-1):
		draw_set_transform(Vector2(636,155),0,Vector2(3.6,1))
		draw_circle(Vector2.ZERO,18+i*4,Color("ffe58c13"))
	draw_set_transform(Vector2.ZERO)
	draw_circle(Vector2(636,155),17,Color("fff1b5"),true,-1,true)
	_heath_cloud(126,13,0.52,"98507b","f78c72")
	_heath_cloud(124,13,0.52,"563d71","bb5677")
	_heath_cloud(110,19,0.04,"362855","785181")
	_heath_cloud(101,15,2.74,"262145","4d3a68")
	_heath_cloud(92,12,1.65,"1c1b37","322a50")
	# A veil of distant rain and narrow ribbons of evening light.
	_heath_shape([75,134,162,136,104,182,5,186],"70487952")
	_heath_shape([164,135,205,132,178,163,123,174],"6543745c")
	_heath_shape([840,126,1002,131,930,185,753,183],"70507752")
	for i in 25:
		var p := Vector2(90+834*_heath_scatter(i),138+16*_heath_scatter(i+53))
		_heath_brush(p,9+69*_heath_scatter(i+68),0.7+i%3*0.42,
			Color("ffddb778") if i%3 else Color("aa537456"))
	_heath_shape([501,143,548,139,567,134,597,140,607,139,628,144,565,142],"f17667")
	_heath_line([513,144,568,142,625,145],"ffcb88",1.5)
	_heath_shape([646,132,711,123,751,128,802,125,778,131,731,134],"ba5f75")
	_heath_line([665,134,732,134,792,130],"ffb37e",1.5)

func _heath_pass() -> void:
	_heath_shape([0,127,90,131,146,152,202,137,230,146,249,141,326,159,398,143,
		469,159,509,151,541,155,583,149,611,159,657,164,730,140,775,154,852,130,
		902,150,954,140,1019,124,1019,208,0,208],"a95764")
	_heath_shape([249,141,326,159,307,161,297,157,288,157],"ed8761")
	_heath_shape([398,143,469,159,425,154,429,157],"e27656")
	_heath_shape([657,164,730,140,706,155,693,156,684,161],"ed8761")
	_heath_shape([742,165,852,130,820,151,800,150,784,159],"cd6c61")
	_heath_wash(151,175,"ffba7700","ffc67da2")
	_heath_shape([0,146,95,141,133,150,165,149,248,161,282,158,330,166,373,156,
		426,169,504,159,531,165,552,163,603,172,668,162,733,167,828,149,879,157,
		951,142,1019,158,1019,212,0,212],"71435d")
	_heath_shape([386,159,428,168,504,159,455,172,429,171],"ac6262")
	_heath_shape([749,165,828,149,807,160,798,159,762,169],"b2605f")
	_heath_wash(163,179,"ed987200","e0956669")
	for layer in 2:
		var col := Color("533955") if layer == 0 else Color("302e45")
		var spacing := 5 + layer*3
		var ridge := PackedVector2Array()
		for x in range(0,1019,spacing):
			var y := 166 + layer*12 + sin(x*0.018+layer*2.1)*3 + sin(x*0.053)*2
			y += 8 * sin(x*PI/1019)
			if x >= spacing and x+spacing <= 1019:
				var h := 2 + (5+5*layer)*_heath_scatter(x+layer)
				draw_colored_polygon([Vector2(x-spacing*0.65,y+3),Vector2(x,y-h),Vector2(x+spacing*0.55,y+3)],col)
			ridge.append(Vector2(x,y))
		ridge.append_array([Vector2(1019,178),Vector2(1019,211),Vector2(0,211)])
		draw_colored_polygon(ridge,col)
	_heath_wash(178,196,"ffae6400","e6904b9b")
	for i in 38:
		var x := 22 + 975*_heath_scatter(i+128)
		var h := 18 + pow(absf(x-514)/500,2)*31 + _heath_scatter(i+83)*16
		_heath_pine(Vector2(x,188+sin(i)*2),h,Color("22293b"),Color("514256"))

func _heath_grassland() -> void:
	# A continuous meadow with long angled sweeps of late light across the turf.
	var high: Array[Color] = [Color("ffc567"),Color("d49048"),Color("c38346"),Color("cb8742"),
		Color("b7763d"),Color("c27a40"),Color("aa6339"),Color("844135"),Color("57303a")]
	var low: Array[Color] = [Color("ba8348"),Color("8c773d"),Color("9d6334"),Color("896738"),
		Color("9d6038"),Color("79703a"),Color("755333"),Color("68613c"),Color("313139")]
	var previous := PackedVector2Array()
	var inks := PackedColorArray()
	for row in 9:
		var edge := PackedVector2Array()
		var tones := PackedColorArray()
		for i in 18:
			var x := 1019.0*i/17
			var y := 187 + row*62 + 6*sin(i*0.7+row)+2*sin(i*1.65)
			if row == 8: y = 690
			var sun := 0.6+0.22*sin(row+i*0.38)+0.15*cos(i*0.82+row*1.67)
			sun -= 0.29*pow(absf(x-510)/510,3)
			var ink := low[row].lerp(high[row],clampf(sun,0,1))
			edge.append(Vector2(x,y))
			tones.append(ink)
			if row and i:
				draw_polygon([previous[i-1],previous[i],edge[i],edge[i-1]],
					[inks[i-1],inks[i],tones[i],tones[i-1]])
		previous = edge
		inks = tones
	# Broad translucent scumbling, then short brush strokes and wheat tufts.
	for i in 236:
		var p := Vector2(77+864*_heath_scatter(2*i+5),207+465*_heath_scatter(2*i))
		var shade := Color("56234211") if i%3 else Color("c9c95a16")
		_heath_brush(p,15+61*_heath_scatter(i+11),3+11*_heath_scatter(i+43),
			shade if i%2 else Color("ffbf5319"))
	for i in 1240:
		var p := Vector2(17+984*_heath_scatter(i+94),195+484*_heath_scatter(i+341))
		var scale_y := (0.48+_heath_scatter(i+12))*(0.63+p.y/1050)
		var dark := Color("592c3252") if i%5 else Color("4b4a365f")
		if i%4:
			_heath_brush(p, minf(16,scale_y*7.8),scale_y*1.4,dark if i%3 else Color("ffe09040"))
		else:
			_heath_tuft(p,scale_y,dark,Color("ffd47478"))
	# Fine gold along the crest.
	for i in 112:
		var p := Vector2(34+i*8.5,194+6*sin(i*0.1)+2*sin(i*0.23)+_heath_scatter(i)*6)
		_heath_brush(p,2+i%7,1.1,Color("ffe190a4"))

func _heath_tuft(p: Vector2, s: float, a: Color, b: Color) -> void:
	draw_colored_polygon([p+Vector2(-5,-7)*s,p+Vector2(-1,-1)*s,p+Vector2(1,-10)*s,
		p+Vector2(1,-2)*s,p+Vector2(6,-5)*s,p+Vector2(2,0)*s,p+Vector2(-2,0)*s],a)
	draw_line(p,p+Vector2(-3,-8)*s,b,0.86*s,true)
	draw_line(p+Vector2(1,-2)*s,p+Vector2(4,-7)*s,b,0.75*s,true)

func _heath_pine(p: Vector2, h: float, shadow: Color, lit: Color) -> void:
	# The lit edge turns toward the sunset on either side of the meadow.
	draw_set_transform(p,0,Vector2(1 if p.x < 636 else -1,1)*h/100.0)
	draw_line(Vector2(0,-87),Vector2.ZERO,Color("39242c"),3.8)
	for i in range(5,-1,-1):
		var tip := -100.0 + i*11
		var y := tip + 21 + i*2.6
		var w := 5.0 + i*2.9 + sin(i*2.1+p.x)
		draw_colored_polygon([Vector2(0,tip),Vector2(-w*0.44,y-12),Vector2(-w,y-2),
			Vector2(-w*0.54,y-5),Vector2(-w*0.73,y),Vector2(-1,y-3),
			Vector2(w*0.42,y),Vector2(w*0.36,y-4),Vector2(w,y-1),Vector2(w*0.63,y-9)],shadow)
		draw_colored_polygon([Vector2(0,tip),Vector2(w*0.63,y-9),Vector2(w,y-1),
			Vector2(w*0.25,y-9),Vector2(w*0.34,y-5),Vector2(-1,y-14)],lit)
		if h > 70:
			draw_line(Vector2(0,tip),Vector2(w*0.55,y-10),Color("f39d555e"),1.25,true)
	draw_set_transform(Vector2.ZERO)

func _heath_rock(p: Vector2, s: float) -> void:
	draw_set_transform(p,0,Vector2.ONE*s)
	_heath_brush(Vector2(1,1),23,6,Color("28172766"))
	_heath_shape([-20,-4,-14,-14,-4,-20,8,-18,19,-9,18,1,4,4,-14,3],"362a37")
	_heath_shape([-20,-4,-14,-14,-4,-20,1,-11,-7,-3,-14,3],"5e4650")
	_heath_shape([-4,-20,8,-18,19,-9,10,-6,1,-11],"967064")
	_heath_shape([-15,-12,-4,-20,8,-18,12,-14,5,-15,-5,-13],"e59e66")
	_heath_shape([-7,-3,1,-11,10,-6,3,1],"4a3946")
	draw_set_transform(Vector2.ZERO)

func _heath_edges() -> void:
	# Keep every tall silhouette outside the playable rectangle.
	for side in 2:
		var inset := 1019*side
		var dir := 1-2*side
		draw_set_transform(Vector2(inset,0),0,Vector2(dir,1))
		_heath_shape([0,157,49,179,30,231,44,310,27,359,23,469,49,561,40,614,
			107,655,243,680,444,690,0,690],"573538")
		_heath_shape([0,193,30,246,21,307,34,376,15,439,34,545,25,619,72,656,
			212,690,0,690],"2d2631")
		draw_set_transform(Vector2.ZERO)
		for i in 8:
			var p := Vector2(inset+dir*(21+18*_heath_scatter(19*side+i)),189+i*62+side*13)
			var h := (93.0 if i==0 else 75 + 22*_heath_scatter(i+123*side))
			_heath_pine(p,h,Color("172532"),Color("354845"))
		for i in 11:
			var y := 239+38*i+15*sin(i+side*3)
			var p := Vector2(inset+dir*(25+9*sin(i*3.8+side)),y)
			_heath_rock(p,0.53+0.33*_heath_scatter(11*side+i))
			for j in 5:
				_heath_tuft(p+Vector2(dir*(j*4-7),2+j%3),1.7,Color("3b3034"),Color("c58a43"))
		for i in 20:
			var p := Vector2(inset+dir*(31+19*i),665+4.5*sin(i)+0.86*i)
			_heath_rock(p,0.35+0.58*_heath_scatter(12*i+side))
			for j in 4:
				_heath_tuft(p+Vector2(j*3,4*sin(j)),1.45+_heath_scatter(i+j),
					Color("4b3f34") if i%3 else Color("273537"),Color("e6a24c"))
		_heath_sprays(inset,dir)

func _heath_sprays(inset: int, dir: int) -> void:
	for i in 38:
		var p := Vector2(inset+dir*(20+i*11),681+6*sin(i*3.2))
		var s := 0.49+0.19*cos(i*5.8)+0.24*sin(i*1.4)
		if i < 4: s += 0.25
		if i == 0: s = 0.65
		if i >= 3: s = minf(s,(p.y-642)/(68 if i%4==1 else 50))
		draw_set_transform(p,0,Vector2(dir*s,s))
		var ink := "b4542d" if i%3 else "d28e31"
		_heath_shape([-3,0,-16,-10,-23,-29,-13,-26,-3,-14,-9,-33,1,-50,7,-28,
			4,-11,15,-26,24,-29,18,-10,6,0],"243033")
		_heath_shape([-2,-4,-19,-24,-10,-17],"687239")
		_heath_shape([1,-9,1,-49,6,-29],ink)
		_heath_shape([5,-4,23,-27,15,-10],"a97330")
		if i%4==1:
			_heath_line([0,-2,6,-30,3,-47],"e5ab50",2)
			for j in 5:
				var tip := Vector2(3-1.3*j,-45-4*j)
				draw_line(tip,tip+Vector2(-6 if j%2 else 4,-5),Color("ffd888"),3.4,true)
		draw_set_transform(Vector2.ZERO)

func draw_cottage(p: Vector2, scorched: bool) -> void:
	draw_set_transform(p,0)
	# Burnt plaster, duller glass and broken tiles carry the scar after a storm.
	var sun := "84635a" if scorched else "ffdc95"
	var shade := "5c4850" if scorched else "ba6736"
	var timber := "35222a" if scorched else "69301e"
	var clay := "54383a" if scorched else "be4024"
	var rim := "ac7650" if scorched else "ffc272"
	var tile := Color("765051") if scorched else Color("f17c34")
	var glass := Color("eb9150") if scorched else Color("ffe775")
	_heath_brush(Vector2(0,19),60,11,Color("46202c79"))
	_heath_brush(Vector2(1,16),56,11,Color("301c26ac"))
	_heath_shape([-54,-23,21,-63,55,-15,55,16,-9,27,-54,14],"39202a")
	_heath_shape([-51,-17,-10,-7,-10,21,-51,10],shade)
	_heath_shape([-6,-11,23,-53,51,-14,51,12,-6,22],sun)
	_heath_shape([-6,-11,23,-53,51,-14,51,-6,23,-42,-6,-1],shade)
	_heath_line([-6,-9,51,-16],timber,4)
	_heath_line([-6,-7,50,-14],rim,1.2)
	_heath_line([23,-51,23,-13],timber,4)
	_heath_line([8,-11,8,-27],timber,2.5)
	_heath_line([38,-14,38,-27],timber,2.5)
	_heath_line([-51,7,-39,-9,-20,17,-10,5],timber,3)
	_heath_line([-6,20,10,3,21,16],timber,3)
	_heath_shape([-53,9,-9,21,53,11,53,16,-9,26,-53,14],"574147")
	for i in 6:
		_heath_brush(Vector2(-48+7*i,12+2*i),3,1.3,Color("99806c"))
	for i in 8:
		_heath_brush(Vector2(-5+7*i,23-1.25*i),3,1.4,Color("c7a16b"))
	# Recessed door, stone stoop, leaded windows and upper attic light.
	_heath_shape([24,19,24,-4,29,-9,38,-10,43,-5,43,16],"422223")
	_heath_shape([27,18,27,-4,31,-7,37,-7,40,-4,40,16],shade)
	_heath_line([31,-6,31,16],timber,1.3)
	_heath_line([36,-6,36,16],timber,1.3)
	draw_circle(Vector2(37,6),1.55,Color(rim),true,-1,true)
	_heath_shape([22,18,44,15,49,19,24,24],"cf9f6b")
	_heath_shape([24,24,49,19,49,22,24,27],"704435")
	for window: Vector2 in [Vector2(-31,0),Vector2(9,4),Vector2(23,-24)]:
		var s := 0.69 if window.y < -15 else 1.0
		var angle := 0.16 if window.x < 0 else -0.12
		draw_set_transform(p+window,angle,Vector2.ONE*s)
		draw_rect(Rect2(-9,-10,18,20),Color(timber))
		draw_rect(Rect2(-6,-7,12,14),glass)
		draw_rect(Rect2(-6,-7,12,5),Color("ffad42"))
		draw_line(Vector2(0,-8),Vector2(0,8),Color(timber),2)
		draw_line(Vector2(-7,-1),Vector2(7,-1),Color(timber),2)
		draw_rect(Rect2(-11,8,22,2),Color(rim))
	draw_set_transform(p,0)
	# Interlocking rows follow the perspective of the roof.
	_heath_shape([-60,-18,-28,-72,23,-65,60,-17,54,-11,23,-53,-8,-1,-59,-12],"391d26")
	_heath_shape([-60,-18,-28,-72,23,-65,-9,-6],clay)
	for i in 8:
		var a := Vector2(-28-4*i,-66+6.7*i)
		var b := Vector2(17-4*i,-59+7.4*i)
		draw_line(a,b,Color("512436ae"),1.8,true)
		for j in 5:
			var start := a.lerp(b,(j+0.1)/5.0)
			var c := tile if (i+j)%3 else tile.darkened(0.16)
			draw_line(start-Vector2(0,2),start+Vector2(7,-1),c,2.9,true)
	_heath_line([-59,-17,-28,-72,23,-65,59,-17],timber,4)
	_heath_line([-59,-19,-28,-73,23,-66,59,-18],rim,1.7)
	_heath_line([-59,-17,-9,-5,23,-64,58,-16],"522324",5)
	_heath_line([-58,-19,-10,-8,23,-66,58,-19],rim,2)
	_heath_shape([-34,-53,-34,-75,-28,-76,-18,-73,-18,-50,-25,-48],timber)
	_heath_shape([-25,-49,-25,-73,-18,-74,-18,-51],shade)
	_heath_line([-36,-76,-29,-78,-16,-76],"43222b",4)
	_heath_line([-35,-78,-29,-79,-16,-77],rim,1.5)
	if scorched:
		_heath_shape([-44,-34,-40,-49,-30,-47,-26,-53,-18,-43,-5,-45,
			-10,-32,-19,-26,-23,-18,-35,-27,-33,-36],"2c222cc7")
		_heath_line([-26,-48,-29,-38,-21,-34,-22,-24],"181b27",2)
		_heath_shape([1,-17,14,-38,13,-28,17,-24,14,-18,15,-6,10,-12,5,-8],"372128b5")
	draw_set_transform(Vector2.ZERO)
