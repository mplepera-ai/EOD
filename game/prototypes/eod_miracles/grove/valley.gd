extends Node2D
## Static painted backdrop only. All coordinates are in the grove's 1440-wide canvas.
## The live plants, spring and watercourse are drawn separately by the lab.

func _draw() -> void:
	_sky()
	_mountains()
	_woodland()
	_meadow()
	_cottage()
	_foreground()

# Fixed sample offsets keep the brushwork stable without consuming a random stream.
func _grain(i: int) -> float:
	return fposmod(sin(i * 47.117 + 4.7) * 1272.31, 1.0)

func _shape(xy: PackedFloat32Array, ink: String) -> void:
	var path := PackedVector2Array()
	for i in range(0, xy.size(), 2):
		path.append(Vector2(xy[i], xy[i + 1]))
	draw_colored_polygon(path, Color(ink))

func _stroke(xy: PackedFloat32Array, ink: String, width: float) -> void:
	var path := PackedVector2Array()
	for i in range(0, xy.size(), 2):
		path.append(Vector2(xy[i], xy[i + 1]))
	draw_polyline(path, Color(ink), width, true)

func _wash(y0: float, y1: float, a: Color, b: Color) -> void:
	draw_polygon([Vector2(0,y0),Vector2(1440,y0),Vector2(1440,y1),Vector2(0,y1)], [a,a,b,b])

func _dab(p: Vector2, w: float, h: float, color: Color) -> void:
	# A short, irregular horizontal brush stroke.
	draw_colored_polygon([p + Vector2(-w,0), p + Vector2(-w*0.43,-h),
		p + Vector2(w*0.62,-h*0.63), p + Vector2(w,0),
		p + Vector2(w*0.28,h), p + Vector2(-w*0.71,h*0.6)], color)

func _sky() -> void:
	_wash(80,175,Color("84c5cd"),Color("ffdaa6"))
	_wash(175,300,Color("ffdaa6"),Color("fee4ac"))
	var sun := Vector2(420,155)
	for j in range(14,0,-1):
		draw_set_transform(sun,0,Vector2(2.4,1))
		draw_circle(Vector2.ZERO, 32 + j * 3, Color("ffdf9515"))
	draw_set_transform(Vector2.ZERO)
	_shape([297,80,355,80,429,162,409,162], "fff4c126")
	_shape([465,80,504,80,429,162,422,162], "fff4c134")
	_shape([584,80,653,80,430,163,424,153], "fff4c120")
	draw_circle(sun,33,Color("fff7bf"),true,-1,true)
	draw_circle(sun,31,Color("fffde0"),true,-1,true)
	for i in 22:
		var x := 110 + _grain(i) * 1200
		var y := 96 + _grain(i+33) * 87
		var w := 34 + _grain(i+114) * 62
		_dab(Vector2(x,y), w, 1.3 + i%3, Color("fff2ce59"))
		_dab(Vector2(x-12,y+6), w*0.6, 1.3, Color("fff4d981"))
	_shape([188,153,257,149,293,150,322,144,357,146,365,150,400,153,297,155], "fff4d891")
	_shape([435,167,487,161,518,150,555,156,592,152,630,162,718,168,580,166], "fff4d885")
	for i in 5:
		var p := Vector2(704 + i * 24, 130 + absf(i-2.0) * 7 + 4 * sin(i*1.6))
		draw_set_transform(p,0.23*sin(i*4.0),Vector2.ONE * (0.64 + 0.36*_grain(i)))
		_shape([-12,-6,-5,-5,0,-1,5,-4,12,-4,6,-2,0,3,-6,-2], "3a5a62")
	draw_set_transform(Vector2.ZERO)

func _mountains() -> void:
	# Jagged high passes and the warm, sun-facing planes of the peaks.
	_shape([0,129,97,158,150,149,194,167,236,143,257,141,280,120,307,145,
		332,157,346,173,386,193,439,202,485,181,537,190,574,169,593,172,646,144,
		683,171,730,186,787,162,816,173,931,107,961,133,987,127,1040,160,
		1096,147,1156,175,1272,121,1440,143,1440,302,0,302], "98c2be")
	_shape([98,202,171,179,188,189,259,140,280,120,263,157,239,171,222,200], "6ea9b2")
	_shape([219,155,257,141,280,120,307,145,333,158,298,149,281,138,271,148,267,143,256,150,251,145], "fff2cd")
	_shape([280,138,300,149,333,158,347,175,385,193,329,178,315,163,296,160], "f7d1a5")
	_shape([531,201,649,144,683,171,743,191,681,173,659,168,632,180,610,178], "bcd1bf")
	_shape([814,173,908,122,931,107,911,143,889,157,869,186], "f8d9ac")
	_shape([928,114,961,133,987,127,1040,160,1094,147,1152,176,1018,183,971,159,943,157], "6a9eab")
	_shape([868,145,931,107,961,133,987,127,1019,148,989,138,978,146,960,140,952,144,934,126,923,133,918,126,902,140,896,137], "fff0ce")
	_shape([0,142,93,126,150,171,198,162,252,181,297,177,354,202,453,217,506,193,
		537,189,597,207,700,181,734,184,779,164,833,190,877,180,899,174,919,179,
		977,152,1021,168,1090,147,1126,132,1197,158,1343,114,1440,170,1440,308,0,308], "649ca2")
	_shape([613,210,699,181,734,184,779,164,792,172,750,191,734,190,689,211], "a4c7b5")
	_shape([816,221,977,152,956,177,950,176,935,192,903,192], "8db6a8")
	_shape([1003,183,1126,132,1104,153,1089,153,1083,167,1073,165,1027,188], "afd0b5")
	_wash(156,226,Color("ffedbd00"),Color("ffefc298"))
	for i in 14:
		_dab(Vector2(190 + i*81,195 + sin(i*4.13)*17),86 + i%5 * 16,2+i%4,Color("fff2cf40"))
	_shape([0,178,109,177,162,193,248,198,320,225,381,228,440,243,490,226,
		545,222,652,198,720,207,813,222,945,188,995,197,1125,173,1250,150,
		1440,192,1440,299,0,299], "508989")
	_wash(191,259,Color("ffedbd00"),Color("e6e9bd99"))

func _woodland() -> void:
	# Three depth planes. The distant tree line follows the folds of the valley.
	for tier in 3:
		var col: Color = [Color("669a8e"),Color("417873"),Color("2d625d")][tier]
		var step := 6 + 3*tier
		var ridgeline := PackedVector2Array()
		for x in range(0,1441,step):
			var y := 228.0 + 27*tier + 13*sin(x*0.009+tier*1.65) + 4*sin(x*0.039)
			y += 18 * sin(x*PI/1440)
			var h := 7 + (10 + 6*tier) * _grain(x+123*tier)
			if x>0 and x<1440:
				_shape([x-step,y+4,x,y-h,x+step,y+4],col.to_html())
				_shape([x-step*0.5,y-h*0.36,x,y-h-3,x+step*0.5,y-h*0.36],col.to_html())
			ridgeline.append(Vector2(x,y))
		ridgeline.append_array([Vector2(1440,336),Vector2(0,336)])
		draw_colored_polygon(ridgeline,col)
		_wash(219+25*tier,275+25*tier,Color("ebebbc00"),Color("e5ebbd91"))
	_shape([0,251,97,238,245,272,359,276,511,318,0,339], "42765d")
	_shape([652,311,801,280,949,271,1018,278,1161,247,1440,209,1440,335,656,329], "406c5c")
	for i in 27:
		var x := 54 + _grain(i) * 282 if i < 14 else 803 + _grain(i+12) * 574
		var y := 291 + _grain(i+31)*17
		_pine(Vector2(x,y), 55 + _grain(i+129)*51, Color("295950"), Color("57886a"))
	# Light falling behind the primary sapling.
	_shape([387,192,429,189,314,310,190,334], "ffdf8021")
	_shape([425,180,455,189,585,316,490,321], "ffe9ad22")
	for row in [[75,304,174],[153,288,119],[236,295,98],[959,292,89],[1111,296,132],
			[1377,304,148],[49,319,226],[109,310,147],[1394,315,215]]:
		_pine(Vector2(row[0],row[1]),row[2],Color("174b45"),Color("3b7756"))

func _pine(p: Vector2, h: float, dark: Color, light: Color) -> void:
	draw_set_transform(p,0,Vector2(-1 if p.x < 420 else 1, 1) * h/100.0)
	draw_line(Vector2(0,-82),Vector2.ZERO,Color("493f31"),3)
	for i in range(5,-1,-1):
		var y := -100 + i * 11
		var w := 6.0 + i*2.7 + sin(p.x+i)
		var size := 20.0 + i*2.8
		var hem := y + size
		draw_colored_polygon([Vector2(0,y),Vector2(-w*0.58,hem-11),Vector2(-w,hem-2),
			Vector2(-w*0.51,hem-4),Vector2(-w*0.72,hem),Vector2(0,hem-3),
			Vector2(w*0.45,hem-1),Vector2(w*0.33,hem-5),Vector2(w,hem-2),
			Vector2(w*0.6,hem-10)],dark)
		draw_colored_polygon([Vector2(0,y),Vector2(-w*0.58,hem-11),Vector2(-w,hem-2),
			Vector2(-w*0.36,hem-9),Vector2(-w*0.45,hem-6),Vector2(0,hem-15),
			Vector2(w*0.25,hem-12)],light)
	draw_set_transform(Vector2.ZERO)

func _meadow() -> void:
	# Lit crest in the distance, a cool hollow on the left, stubble on the right.
	var green := [Color("d5d979"),Color("b5c460"),Color("85ad61"),Color("8eb259"),Color("4c8959"),Color("2f6b51")]
	var straw := [Color("f9d680"),Color("e6b95d"),Color("d3a44f"),Color("d3a052"),Color("bf903e"),Color("956c38")]
	var previous := PackedVector2Array()
	var colors := PackedColorArray()
	for row in 6:
		var edge := PackedVector2Array()
		var tones := PackedColorArray()
		for j in 25:
			var x := float(j*60)
			var y := 300 + row*60 + 9*sin(j*0.74+row*2.5) + 4*sin(j*1.7)
			if row == 5: y = 600
			var warmth := smoothstep(624,991,x + 67*cos(row*1.88))
			edge.append(Vector2(x,y))
			tones.append(green[row].lerp(straw[row],warmth))
			if row and j:
				draw_polygon([previous[j-1],previous[j],edge[j],edge[j-1]],
					[colors[j-1],colors[j],tones[j],tones[j-1]])
		previous = edge
		colors = tones
	# Scumbled sweeps across the field, then small marks grading with distance.
	for i in 230:
		var p := Vector2(91+1258*_grain(4*i),317+264*_grain(4*i+1))
		var width := 9+80*_grain(4*i+2)
		var shade := Color("23543e13") if p.x < 845 else Color("8e482313")
		_dab(p,width,2+8*_grain(4*i+3),shade if i%2 else Color("fff7ad1e"))
	for i in 980:
		var p := Vector2(15+1410*_grain(i+141),312+278*_grain(i+366))
		var size := (0.3+_grain(i+47)) * (0.6 + (p.y - 310) / 284)
		var shadow := Color("25533255") if p.x < 843 else Color("92472160")
		if i%4:
			_dab(p,minf(12,5*size),size,Color("fff6a454") if i%2 else shadow)
		else:
			_grass(p,size,shadow,Color("fff5ad99"))
	for i in 8:
		var p := Vector2(289 + i*93,314 + 4*sin(i*7.23))
		for j in 6:
			_dab(p+Vector2(_grain(i*18+j)*58,3*sin(j*4.6)),2+j%2,1.3,Color("ffefaa"))
	for i in 7:
		_rock(Vector2(49+63*i,317+8*sin(i)), 0.35+0.45*_grain(i+5))
	for i in 13:
		var p := Vector2(70 + i*105,281 + 12*sin(i*1.9))
		if i<3 or i>9:
			_bush(p,0.7+_grain(i+8)*0.48,Color("2a5941"),Color("5c8542"),Color("b2ba4f"))

func _grass(p: Vector2, s: float, shade: Color, tip: Color) -> void:
	draw_colored_polygon([p+Vector2(-6,-5)*s,p+Vector2(-1,-1)*s,p+Vector2(0,-7)*s,
		p+Vector2(1,-2)*s,p+Vector2(5,-6)*s,p+Vector2(2,0)*s,p+Vector2(-2,0)*s],shade)
	draw_line(p+Vector2(1,-2)*s,p+Vector2(3,-8)*s,tip,maxf(0.7,s*0.7),true)

func _rock(p: Vector2, size: float) -> void:
	draw_set_transform(p,0,Vector2.ONE*size)
	_dab(Vector2(5,2),29,6,Color("34483666"))
	_shape([-20,1,-13,-14,-2,-19,12,-15,22,-3,18,2,-6,5], "46564c")
	_shape([-20,1,-13,-14,-2,-19,12,-15,7,-6,-4,-2], "8d9582")
	_shape([-13,-14,-2,-19,12,-15,3,-13,-9,-9], "d7c692")
	_shape([-8,2,6,-4,3,1], "73836a")
	draw_set_transform(Vector2.ZERO)

func _bush(p: Vector2, amount: float, deep: Color, mid: Color, bright: Color) -> void:
	for i in 12:
		var c := p + Vector2(8*i-44,-3-13*sin(i*0.28)-6*_grain(i+int(p.x)))*amount
		var radius := (6 + 7*_grain(i+int(p.y)))*amount
		draw_circle(c,radius,deep)
		draw_circle(c-Vector2(1,0.38*radius),radius*0.83,mid)
		_dab(c-Vector2(radius*0.2,radius*0.86),radius*0.6,radius*0.28,bright)

func _fence(a: Vector2, b: Vector2, n: int) -> void:
	for h in [9,20]:
		var d := Vector2(0,h)
		draw_line(a-d,b-d,Color("643c29"),6,true)
		draw_line(a-d-Vector2(0,2),b-d-Vector2(0,2),Color("d08c47"),2,true)
	for i in n+1:
		var p := a.lerp(b,float(i)/n)
		draw_set_transform(p,sin(i*4.7)*0.08)
		_shape([-4,0,-4,-27,0,-31,4,-29,4,0], "643a2a")
		_shape([-4,0,-4,-27,0,-31,0,0], "b06b39")
		_shape([-4,-27,0,-31,4,-29,0,-26], "ffcd76")
		draw_circle(Vector2(1,-21),1.2,Color("35261f"))
	draw_set_transform(Vector2.ZERO)

func _cottage() -> void:
	# A raised stone stoop, with the trail turning away from the log pile.
	_shape([1226,316,1266,313,1303,327,1392,331,1440,347,1440,408,1414,376,
		1360,357,1306,347,1262,332], "a06839")
	_shape([1229,316,1264,316,1300,330,1390,334,1440,348,1440,401,1414,372,
		1360,355,1307,345,1260,329], "e5b365")
	_shape([1242,316,1260,316,1288,330,1384,337,1434,352,1363,343,1286,335], "f7cc7d")
	for i in 18:
		var p := Vector2(1314+112*_grain(i+11),338+sin(i)*4+(i%3)*3)
		_dab(p,3+i%5,1,Color("9f603860"))
	_fence(Vector2(1067,311),Vector2(1179,303),4)
	_fence(Vector2(1350,305),Vector2(1434,322),3)
	_dab(Vector2(1273,309),144,21,Color("74442d61"))
	_dab(Vector2(1267,311),116,15,Color("63341f88"))
	# Lime plaster under a timber frame.
	_shape([1164,241,1215,175,1271,235,1271,320,1164,312], "5d3627")
	_shape([1169,242,1215,185,1265,241,1265,314,1169,307], "ffda91")
	_shape([1271,235,1366,225,1366,309,1271,320], "492e27")
	_shape([1272,244,1361,232,1361,302,1272,313], "be7143")
	_shape([1271,243,1364,230,1364,252,1272,273], "6b392d")
	_shape([1169,243,1214,181,1267,244,1267,262,1215,202,1170,255], "d79455")
	_shape([1168,302,1266,309,1365,298,1365,308,1266,320,1168,311], "695646")
	for i in 8:
		_dab(Vector2(1169+i*12,306+i),5,3,Color("b69d74"))
	for i in 7:
		_dab(Vector2(1276+i*13,313-i*1.4),5,3,Color("907757"))
	_stroke([1167,245,1267,249,1361,238], "633223", 7)
	_stroke([1167,243,1267,247], "b96833", 2)
	_stroke([1168,250,1188,222,1188,245], "71341e", 4)
	_stroke([1243,246,1243,222,1265,251], "71341e", 4)
	_stroke([1215,187,1215,245], "74351f", 6)
	_stroke([1213,290,1213,307], "703923", 6)
	_stroke([1167,276,1196,306,1213,284,1213,249], "894425", 5)
	_stroke([1272,298,1291,273,1291,249], "592c23", 5)
	_stroke([1343,304,1343,249,1363,270], "592c23", 5)
	_window(Vector2(1215,226),0.78)
	_window(Vector2(1191,273),1)
	_window(Vector2(1317,277),1.1)
	# Arched door with iron latches and a stone step.
	_shape([1225,314,1225,270,1232,261,1245,259,1257,267,1259,273,1259,317], "48281f")
	_shape([1230,313,1230,271,1236,265,1244,264,1253,271,1254,315], "764328")
	for x in [1234,1241,1248]:
		draw_line(Vector2(x,270),Vector2(x,313),Color("ab5730"),4,true)
	_stroke([1231,277,1240,278], "42271b", 3)
	_stroke([1231,304,1240,305], "42271b", 3)
	draw_circle(Vector2(1249,292),3,Color("ffcc6b"),true,-1,true)
	_shape([1225,312,1260,315,1266,321,1220,318], "d3b686")
	_shape([1220,318,1266,321,1266,325,1220,322], "816148")
	_roof()
	_bush(Vector2(1156,317),0.77,Color("3e5636"),Color("748a39"),Color("c9bd56"))
	_bush(Vector2(1353,316),0.72,Color("35462b"),Color("60732d"),Color("c9a935"))
	for i in 34:
		var p := Vector2((1135 if i%2 else 1329)+48*_grain(i),304-9*sin(i))
		draw_circle(p,1.5+i%2,Color("f76b40") if i%3 else Color("ffc254"),true,-1,true)

func _window(p: Vector2, amount: float) -> void:
	draw_set_transform(p,0,Vector2.ONE*amount)
	draw_rect(Rect2(-14,-16,28,34),Color("592c23"))
	draw_rect(Rect2(-10,-11,20,25),Color("f99536"))
	draw_rect(Rect2(-9,-10,18,14),Color("ffe87f"))
	draw_line(Vector2(0,-13),Vector2(0,14),Color("7a3720"),3)
	draw_line(Vector2(-12,-1),Vector2(12,-1),Color("7a3720"),3)
	draw_rect(Rect2(-17,15,34,4),Color("773419"))
	draw_rect(Rect2(-17,14,34,2),Color("eea452"))
	draw_set_transform(Vector2.ZERO)

func _roof() -> void:
	# Overhanging red tiles. Interrupted strokes keep the roof from reading as a grid.
	_shape([1147,250,1213,169,1316,161,1384,239,1273,258,1214,191,1158,255], "482c26")
	_shape([1213,169,1316,161,1384,235,1274,249], "92372d")
	_shape([1213,169,1316,161,1370,218,1332,224,1294,233,1270,243], "c44d2d")
	for i in 9:
		var a := Vector2(1221+i*6.1,175+i*8)
		var b := Vector2(1316+i*6.8,166+i*7.7)
		draw_line(a,b,Color("702d2699"),2,true)
		for j in 7:
			var p := a.lerp(b,j/7.0)
			var col := Color("f37a38") if (i+j)%3 else Color("e15f2c")
			draw_line(p-Vector2(1,3),p+Vector2(7+_grain(i+j)*5,-4),col,3,true)
	_stroke([1149,247,1214,169,1317,161,1382,232], "773427", 8)
	_stroke([1149,244,1213,167,1316,159], "ffd47c", 4)
	_stroke([1213,169,1275,249,1383,235], "5a2d23", 9)
	_stroke([1211,166,1276,244,1382,232], "e87d39", 4)
	_stroke([1156,251,1214,183,1272,253], "a44e29", 4)
	_shape([1300,181,1300,139,1313,137,1326,140,1326,188,1311,192], "783427")
	_shape([1300,181,1300,139,1313,137,1313,190], "d26938")
	_stroke([1296,141,1313,139,1329,142], "4b3127", 8)
	_stroke([1296,137,1313,135,1329,138], "faad61", 3)
	for i in 3:
		draw_line(Vector2(1302,151+i*12),Vector2(1311,149+i*12),Color("ff9c51"),3,true)
	for i in 12:
		var p := Vector2(1311 - pow(i,1.56) - 5*sin(i),130-i*3.3)
		draw_circle(p,5+i*0.63,Color("fff8de27"),true,-1,true)

func _foreground() -> void:
	# Silhouettes and wildflowers framing the open play area.
	_shape([0,377,24,396,53,438,74,481,154,511,214,561,390,600,0,600], "2b6049")
	_shape([1440,415,1410,427,1384,478,1303,520,1250,558,1117,600,1440,600], "66592e")
	_shape([0,435,25,457,48,505,128,551,236,575,313,600,0,600], "143f39")
	_shape([1440,470,1398,511,1365,519,1312,563,1192,600,1440,600], "273e30")
	for side in 2:
		var dir := 1-2*side
		var start := 1440*side
		var shadow := Color("164337") if side == 0 else Color("3d4e2d")
		var middle := Color("43864b") if side == 0 else Color("8b883c")
		var light := Color("a2c54d") if side == 0 else Color("e6bc51")
		for i in 6:
			var p := Vector2(start+dir*(58+i*40),470+side*25+47*log(i+1.0)+i*2.3)
			_bush(p,0.89+0.11*sin(i),shadow,middle,light)
		for i in 17:
			var d := 48+_grain(i)*221
			var p := Vector2(start+dir*d,minf(585,473+side*20+d*0.39+21*sin(i)))
			if i%4 == 1: _rock(p,0.85+_grain(i))
			for j in 5:
				_grass(p+Vector2(7*j-14,4*sin(j)),2+_grain(i*j)*2,shadow,light)
		for i in 5:
			var p := Vector2(start+dir*(25+i*33),507+19*i)
			_herbs(p,dir,Color("fff5cd") if i%2 else Color("ffbd54"))
		for i in 24:
			var p := Vector2(start+dir*(32+8*i), minf(599,514+i*5+10*cos(i)))
			var angle := 0.87*sin(i*7.4)*dir
			draw_set_transform(p,angle,Vector2.ONE*(0.65+_grain(i)*0.6))
			_shape([0,0,-8,-21,-6,-43,0,-54,8,-32,6,-14], "194438")
			_shape([0,0,-8,-21,-6,-43,0,-54,-2,-22], "36704a" if i%2 else "527d3f")
			_stroke([0,-9,-2,-26,0,-52], "95a541", 1.4)
			draw_set_transform(Vector2.ZERO)

func _herbs(p: Vector2, dir: int, tint: Color) -> void:
	for i in 5:
		var petal := p+Vector2((i-1)*7*dir,-38-36*_grain(i+int(p.x)))
		draw_line(p,petal,Color("7cac4e"),2,true)
		for j in 5:
			var a := (j*TAU)/5
			draw_circle(petal+Vector2(cos(a)*3.8,sin(a)*3),2.65,tint,true,-1,true)
		draw_circle(petal,2.6,Color("d76324"),true,-1,true)
