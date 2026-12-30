extends Node3D
## An eastern clearing at Willow Bend. Whole banks and tree stands share
## surfaces. All expensive plant placement and shading work happens once.
const Forms = preload("../forms.gd")
const Woods = preload("../woods.gd")
const Y := Vector3.UP
const X := Vector3.RIGHT
const Z := Vector3.BACK
const BARK := Color("80422b")
const GRASS := Color("8eaf66")
const CUT := Color("ffce80")
const TREES := [Vector3(-15.7,0,0.1),Vector3(-11.3,0,-2.4),Vector3(-22,0,-7)]
const BLOOMS := [Color("f9c736"),Color("fff0d6"),Color("f76a3c")]
var rng := RandomNumberGenerator.new()
var g: Forms
var shade := Image.create_empty(512,512,false,Image.FORMAT_R8)
var trunks: Array[MeshInstance3D] = []
var brush: ImageTexture

func pool(p: Vector3, span: Vector2, opacity: float) -> void:
	var center := Vector2(p.x*8+302.08,p.z*8+256)
	var half := span*8
	for y in range(maxi(0,floori(center.y-half.y)),mini(512,ceili(center.y+half.y))):
		for x in range(maxi(0,floori(center.x-half.x)),mini(512,ceili(center.x+half.x))):
			var f := maxf(0,1-((Vector2(x,y)-center)/half).length_squared())
			var v := maxf(shade.get_pixel(x,y).r,opacity*f*f)
			shade.set_pixel(x,y,Color(v,0,0))

func _palette() -> ImageTexture:
	var noise := FastNoiseLite.new()
	noise.seed = 267
	noise.frequency = 0.088
	noise.fractal_octaves = 3
	var broad := noise.get_seamless_image(512,512)
	noise.frequency = 0.42
	var fine := noise.get_seamless_image(512,512)
	var paper := Image.create_empty(512,512,false,Image.FORMAT_RGB8)
	for j in 512:
		for i in 512:
			paper.set_pixel(i,j,Color(broad.get_pixel(i,j).r,fine.get_pixel(i,j).r,shade.get_pixel(i,j).r))
	paper.generate_mipmaps()
	return ImageTexture.create_from_image(paper)

func build(terrain: ShaderMaterial, canopy: ShaderMaterial, wood: ShaderMaterial) -> void:
	rng.seed = 551
	g = Forms.new(terrain,true)
	_land()
	_ground_batch("ClayAndStream")
	_road()
	_ground_batch("CartPath")
	g = Forms.new(canopy,true)
	_stands()
	_flora()
	g.finish(self,"GrassAndWildflowers").cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_trees()
	g = Forms.new(wood,false)
	_fence(Vector3(-5.5,0,-6.4),X,6)
	_fence(Vector3(6.77,0,-6.2),Z,4)
	_fence(Vector3(-10.1,0,9.1),X,3)
	_fence(Vector3(3.6,0,9.3),X,4)
	g.finish(self,"Rails")
	brush = _palette()
	for mat in [terrain,canopy,wood]:
		mat.set_shader_parameter("paint",brush)

func _ground_batch(label: String) -> void:
	g.finish(self,label).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

static func bank(z: float) -> float:
	return 11.23+sin(z*0.289)*1.52+sin(z*0.57)*0.49

func _land() -> void:
	var clay := Color("c6b277")
	var teal := Color("36828c")
	for i in range(-40,40):
		var z := float(i)
		var a := Vector3(bank(z),0,z)
		var b := Vector3(bank(z+1),0,z+1)
		var lip := X*0.64-Y*0.31
		var water := X*0.37-Y*0.159
		g.quad(a,b,Vector3(-52,0,z+1),Vector3(-52,0,z),GRASS)
		g.quad(a,a+lip,b+lip,b,clay)
		g.quad(a+water,b+water,b+water+X*1.33,a+water+X*1.33,Color("51b9ac"))
		g.quad(a+water+X*1.33,b+water+X*1.33,b+water+X*6,a+water+X*6,teal)
		g.quad(a+X*6,b+X*6,b+X*48,a+X*48,GRASS.darkened(0.1))
		g.quad(a+X*6,b+X*6,b+X*6-Y*0.22,a+X*6-Y*0.22,clay)
		for j in 5:
			var p := a+Vector3(rng.randf_range(0.64,5.88),-0.143,rng.randf())
			var len := rng.randf_range(0.09,0.61)
			g.tri(p,p+Z*len,p+Z*len*0.5+X*0.121,teal.lightened(rng.randf_range(0.2,0.68)),Y)

func _road() -> void:
	var sand := Color("d9ae77")
	var edge := Color("b9b877")
	var prev: Vector3
	for i in range(-68,21):
		var x := i*0.5
		var p := Vector3(x,0.009,6.6+0.42*sin(0.32*x))
		if i>-68:
			var w := Z*1.814
			g.quad(prev-w,p-w,p+w,prev+w,sand)
			for sign_z: int in [-1,1]:
				var a := w*sign_z
				g.quad(prev+a,p+a,p+a*1.12,prev+a*1.12,edge)
		prev = p
	var last := Vector3.ZERO
	for i in range(39):
		var x := -19.9+0.432*i
		var blend := 1.0-smoothstep(0,7,i)+smoothstep(34,39,i)
		var lip := Vector3(x,0.017,2.9+0.239*sin(i*0.53)+0.15*sin(i*2.41)+2.61*blend)
		if i>0:
			g.quad(last,lip,Vector3(x,0.016,6.31),Vector3(last.x,0.016,6.31),sand)
			g.quad(last-Z*0.23,lip-Z*0.26,lip,last,edge)
		last = lip
	g.quad(Vector3(-1.41,0.017,3.1),Vector3(1.41,0.017,3.1),Vector3(1.79,0.017,8.34),Vector3(-1.69,0.017,8.34),sand)
	for i in 276:
		# Broken, feathered path edges and small patches of packed clay.
		var x := rng.randf_range(-21.0,9.3)
		var z := 6.6+0.42*sin(0.32*x)+1.89*(2*(i%2)-1)
		if (x<-4.1 or absf(x)<1.66) and i%2==0:
			continue
		var p := Vector3(x,0.014,z)
		g.ball(p,Vector3(rng.randf_range(0.31,0.78),0.016,0.42),edge.lerp(sand,0.38),6,2,0.14)
	for i in 272:
		var p := Vector3(rng.randf_range(-25,9),0.015,rng.randf_range(5.31,7.79))
		g.ball(p,Vector3(rng.randf_range(0.057,0.196),0.019,0.083),sand.lightened(rng.randf()*0.25),5,2)
	for i in 10:
		var p := Vector3((i%2-0.5)*1.08,0.029,4.61+floori(i/2)*0.42)
		g.ball(p,Vector3(0.63,0.061,0.305),Color("c28f67").lightened(i%3*0.103),7,3,0.1)
	for s: int in [-1,1]:
		for i in 5:
			pool(Vector3(s*3.67,0,i*1.38-3),Vector2(2.05,2.63),0.42)

func _fence(origin: Vector3, axis: Vector3, n: int) -> void:
	for i in n+1:
		var p := origin+axis*i*1.854
		g.pole(p,p+Y*1.452,0.153,0.121,BARK,6)
		g.pole(p+Y*1.445,p+Y*1.52,0.132,0.128,CUT,6)
		if i:
			for h: float in [0.39,1.067]:
				g.beam(p+Y*h,p+Y*h-axis*1.854,0.12,0.192,Color("b2693c"))
		pool(p,Vector2(1.294,0.991),0.59)

func _stands() -> void:
	# Only the near shore and the tree line framing this plot are modelled.
	for k in 2:
		for i in 11:
			var p := Vector3(-31+3.94*i+rng.randf(),0,-10.4-k*4.3+rng.randf()*1.71)
			_tree(p,rng.randf_range(0.74,1.25),i+k)
		g.finish(self,"FarStand")
	for p: Vector3 in [Vector3(-7.86,0,-3.99),Vector3(7.57,0,-5.87),Vector3(8.91,0,-0.81),
			Vector3(-12.03,0,18.8),Vector3(13.61,0,13.02),Vector3(-27.1,0,13.25),Vector3(-29,0,-4.8)]:
		_tree(p,0.864 if p.z<0 else 0.76,rng.randi_range(0,4))
	g.finish(self,"NearStand")

func _tree(p: Vector3, scale: float, kind: int) -> void:
	var c: Color = [Color("6d9748"),Color("347464"),Color("9eb557"),Color("578d49"),Color("34806a")][kind%5]
	g.pole(p,p+Y*6.41*scale,0.43*scale,0.187,BARK,7)
	for i in 5:
		g.pole(p+Y*0.798,p+X.rotated(Y,i*1.256)*1.2,0.284,0.078,BARK,5)
	if kind%3==1:
		for i in 3:
			var a := p+Y*(1.43+i*1.64)*scale
			var r := (2.9-i*0.56)*scale
			var top := a+Y*4.83*scale
			g.pole(a,top,r*0.832,0,c.lightened(i*0.067),10)
			for j in 13:
				var d := X.rotated(Y,j*TAU/13+0.34*i)
				var tip := a+d*r-Y*(0.4+sin(j*2.32)*0.38)
				var wing := d.cross(Y)*r*0.28
				g.tri(top,tip-wing,tip+wing,c.lightened(i*0.045+0.126*(j%3)/3.0),d)
	else:
		for j in 5:
			var a := p+(Y*(5.94+0.46*sin(3.1*j))+X.rotated(Y,j*1.57)*1.5)*scale
			if j==4:
				a = p+Y*7.45*scale
			g.ball(a,Vector3(2.09,2.06,2.19)*scale,c.lightened(j*0.038),7,4,0.176)
			for m in (2 if p.z<-8.6 else 4):
				var q := a+Vector3(1.56*cos(m*1.94+j),0.87+0.44*sin(m*4.62),1.55*sin(m*1.94+j))*scale
				g.ball(q,Vector3(0.94,0.892,0.96)*scale,c.lightened(j*0.038+m*0.021),5,3,0.194)
	pool(p-Vector3(1.28,0,1.4),Vector2(6.27,5.44)*scale,0.96)
	pool(p,Vector2(2.78,2.78),0.85)
	for j in 5:
		var q := p+X.rotated(Y,j*1.256)*1.7-Vector3(1.67,0,1.58)
		pool(q,Vector2(3.09,2.783)*scale,0.78)

func _flora() -> void:
	var woods := Woods.new(g,true)
	woods.detail.seed = 816
	for i in 85:
		var z := rng.randf_range(-16,16)
		var p := Vector3(bank(z)+rng.randf_range(-0.7,0.49),0,z)
		woods.shore(p,i)
		pool(p,Vector2(1.381,1.142),0.52)
	for i in 1060:
		var p := Vector3(rng.randf_range(-25,11.5),0,rng.randf_range(-10,14))
		if p.x>bank(p.z)-0.46 or (absf(p.x)<5.97 and absf(p.z)<4.72):
			continue
		if p.z>4.32 and p.z<8.76 or (p.z>2.27 and p.x<-4.26 and p.z<6):
			continue
		woods.tuft(p,i)
		if i%13==0:
			pool(p,Vector2(1.1,0.815),0.53)
	for i in 82:
		var p := Vector3(rng.randf_range(-7.1,6.54),0,rng.randf_range(-8.59,-6.31))
		if i%2:
			p = Vector3(rng.randf_range(-4.7,9.36),0,rng.randf_range(9.31,10.76))
		g.ball(p+Y*0.34,Vector3(0.647,0.717,0.79),Color("45834f").lightened(i%4*0.053),6,3,0.16)
		if i%3:
			g.ball(p+Y*0.994,Vector3.ONE*0.169,BLOOMS[i%3],6,3)
		pool(p,Vector2(1.17,1.21),0.63)

func _trees() -> void:
	for i in TREES.size():
		var p: Vector3 = TREES[i]
		g.pole(p,p+Y*0.802,0.648,0.515,BARK,9)
		g.pole(p+Y*0.802,p+Y*0.82,0.477,0.457,CUT,9)
		for j in 7:
			g.pole(p+Y*0.48,p+X.rotated(Y,j*0.899)*1.41,0.308,0.08,BARK,6)
		g.finish(self,"Root")
		pool(p,Vector2(2.8,2.383),0.78)
		g.pole(Vector3.ZERO,Y*6.1,0.534,0.301,BARK,9)
		for j in 7:
			var d := X.rotated(Y,j*1.92)
			var q := Y*(5.26+0.38*(j%3))+d*1.45
			if j==6:
				q = Y*7.25
			g.pole(Y*(2.47+j*0.35),q,0.238,0.12,BARK,6)
			g.ball(q,Vector3(2.299,2.078,2.11),Color("69a051").lightened(j*0.043),8,4,0.16)
		for h in [1.19,1.462]:
			g.pole(Y*h,Y*(h+0.151),0.524,0.524,Color("eeac42") if i<2 else Color("33847f"))
		var tree := g.finish(self,"Canopy")
		tree.position = p+Y*0.82
		trunks.append(tree)
