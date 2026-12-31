extends RefCounted
## The same homes, field edges and service centres as the Village Life preview.
const Fields = preload("res://preview/fields.gd")
const Routine = preload("res://simulation/humans/settlement_routine.gd")
const POND := Vector3(-16,0,9)
const MILL := Vector3(0,0,-12)
const SIGNS := [-1,1]
var plots: Array[Vector3] = []
var homes: Array[Vector3] = []
var sites: Array[Dictionary] = []
var routes: Array[PackedVector2Array] = []

func _init() -> void:
	for i in Fields.CENTRES.size():
		var v: Vector2i = Fields.CENTRES[i]
		var center := Vector3(v.x*5,0,v.y*5)
		plots.append(center)
		add(Fields.NAMES[i],center,Vector2(15,15))
	add("Mill",MILL,Vector2(6.4,6.4))
	add("Irrigation pond",POND,Vector2(10.4,10.4))
	for side: int in SIGNS:
		for end: int in SIGNS:
			for p: Vector3 in [Vector3(25*side,0,22*end-1),Vector3(34*side,0,22*end+1)]:
				homes.append(p)
				add("Cottage %d"%homes.size(),p,Vector2(5,4.4))
			for row: float in [16.56,27.33]:
				route([Vector2(37*side,row*end),Vector2(29*side,(row+0.18)*end),
					Vector2(21*side,(row-0.16)*end),Vector2(12*side,row*end),Vector2(9*side,(row+22.5)*0.5*end)])
			route([Vector2(15*side,16.5*end),Vector2(15*side,27.4*end)])
			route([Vector2(10.7*side,18.1*end),Vector2(10.7*side,26.4*end)])
			route([Vector2(15*side,21*end),Vector2(8.1*side,21*end)])
		route([Vector2(side*15,-16.6),Vector2(side*15,-1.45)])
		route([Vector2(side*34,-16),Vector2(side*34,-4.5),Vector2(side*34,12.5),Vector2(side*34,17.7)])
		route([Vector2(side*10.7,-17),Vector2(side*10.7,-1.45),Vector2(side*10.7,16.5)])
	route([Vector2(-35,-1.45),Vector2(35,-1.45)])
	route([Vector2(-11,-1.45),Vector2(-12.6,4.8)])
	route([Vector2(0,-9.5),Vector2(0,1.93)])
	route([Vector2(-8.3,20),Vector2(0,19.9),Vector2(8.3,20)])
	route([Vector2(-8.2,-20.4),Vector2(0,-21.9),Vector2(8.2,-20.4)])
	for p in homes:
		route([Vector2(p.x,p.z+2.3),Vector2(p.x,16.6 if p.z<0 else 27.4)])
	for s: Dictionary in Routine.sites():
		var p := Vector3(s.center_x_cm,0,s.center_z_cm)*0.01
		add("Shared table" if s.site_type=="eat" else "Rest place",p,Vector2(4.6,4.6),true)

func add(title: String, center: Vector3, extent: Vector2, circle := false) -> void:
	sites.append({"title":title,"p":center,"size":extent,"round":circle})

func route(points: Array) -> void:
	routes.append(PackedVector2Array(points))

func pick(v: Vector3) -> int:
	for i in sites.size():
		var s: Dictionary = sites[i]
		var d := Vector2(v.x-s.p.x,v.z-s.p.z)
		var half: Vector2 = s.size*0.5
		if i==4 or s.round:
			if d.length()<=half.x:
				return i
		elif absf(d.x)<=half.x and absf(d.y)<=half.y:
			return i
	return -1

func clear_for_tree(p: Vector3, reach: float) -> bool:
	for site: Dictionary in sites:
		var delta := Vector2(p.x-site.p.x,p.z-site.p.z).abs()
		var ext: Vector2 = site.size*0.5
		if (delta-ext).max(Vector2.ZERO).length()<reach+0.6:
			return false
	var q := Vector2(p.x,p.z)
	for path in routes:
		for j in range(1,path.size()):
			if Geometry2D.get_closest_point_to_segment(q,path[j-1],path[j]).distance_to(q)<reach+1.87:
				return false
	return true
