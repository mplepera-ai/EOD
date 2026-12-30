extends "../village/land.gd"
## Local scenic variant. Only this study bends the brook behind the hall.
const Exhibit = preload("exhibit.gd")

func bridge_x(x: float) -> float:
	return -43.9 if x<0 else 34.0

func stream(x: float) -> float:
	return super.stream(x)+4.32*(1.0-smoothstep(5.0,14.0,absf(x+34)))

func _trails() -> void:
	super._trails()
	# Ordinary path lights beyond the hall footprint and the turning path.
	for p: Vector3 in [Vector3(-39.15,0,0.06),Vector3(-29.30,0,3.29)]:
		g.pole(p,p+Y*0.42,0.358,0.269,Color("8e7b77"),8)
		g.pole(p+Y*0.35,p+Y*1.73,0.153,0.119,ROOT,8)
		g.pole(p+Y*1.63,p+Y*1.75,0.18,0.19,Color("c77b40"),8)
		Hamlet.lantern(g,p+Y*1.747)
		stamp(p,1.14,0.86,0.87)
		stamp(p,4.39,4.63,0,0,1)
	var center := Exhibit.pos(Exhibit.DATA.data.origin.center)
	stamp(center,5.5,5.4,0,1.13)
	stamp(center-X*0.42-Z*0.57,3.56,3.11,1.32)
	stamp(center,2.48,2.49,1.19)
	# Flatten a worn patch at the turning circle, with grass around it.
	var h := Exhibit.pos(Exhibit.DATA.data.hall.turn)
	stamp(h,6.4,3.7,0,1.06)
	# Low wildflowers outside the historical disk and access bands.
	for i in 124:
		var a := 2.4*i
		var q := center+Vector3(cos(a),0,sin(a))*(4.3+0.66*(i%5))
		if q.z>-2.46 or (q.z<-6 and absf(q.x+34)<1.86) or q.x>-28.1:
			continue
		if atlas.get_pixel(int((q.x+72)*PX),int((q.z+72)*PX)).g>0.19:
			continue
		for j in 5:
			var d := X.rotated(Y,2.37*j+a)
			g.tri(q-d.cross(Y)*0.131,q+d.cross(Y)*0.131,q+d*0.304+Y*(0.319+0.045*j),Color("659543"),Y)
		if i%3:
			g.ball(q+Y*0.372,Vector3(0.147,0.094,0.139),[Color("ffcf54"),Color("fff4ce"),Color("dc6742")][i%3],5,2)
		stamp(q,0.78,0.69,0.36)

class Hamlet extends "../village/settlement.gd":
	func _bridge(x: float) -> void:
		if x<0:
			g.frame = Transform3D(Basis.IDENTITY,Vector3(-9.9,0,3.38))
		super._bridge(x)
		g.frame = Transform3D.IDENTITY

static func clearing() -> Commons:
	var plan := Commons.new()
	for path in plan.routes.duplicate():
		if path[0]==Vector2(-34,-16):
			plan.routes.erase(path)
		if path[0]==Vector2(-35,-1.45):
			plan.routes.erase(path)
			plan.route([Vector2(-28.1,-1.45),path[1]])
	plan.route([Vector2(-34,-17),Vector2(-34,-10.4),Vector2(-34,-6)])
	plan.route([Vector2(-34,-12),Vector2(-40,-8),Vector2(-40.4,1.6),Vector2(-43.9,6.1),Vector2(-43.9,15.8),Vector2(-34,17.5)])
	plan.route([Vector2(-40.4,1.6),Vector2(-27.6,1.6),Vector2(-26.9,-1.45)])
	plan.route([Vector2(-34,-6),Vector2(-29.1,-4.2),Vector2(-28.1,-1.45)])
	# Vegetation exclusions only. No sites are added to the game.
	plan.add("Stone clearing",Vector3(-34,0,-6),Vector2(10,10))
	plan.add("Approach",Vector3(-44,0,-8.2),Vector2(10.7,15.8))
	plan.add("Through path",Vector3(-33.2,0,1.5),Vector2(11.9,6))
	return plan
