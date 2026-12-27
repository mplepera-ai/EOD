extends RefCounted
const Spatial = preload("res://domain/spatial/spatial_schema.gd")
const Queries = preload("res://simulation/spatial/spatial_queries.gd")
const RANGE_CM := 1400
const HEAL := 2000
const SIGN_TICKS := 4
const CLEARANCE := 260

static func find(rows: Array, id: int, key := "entity_id") -> Dictionary:
	for row: Dictionary in rows:
		if row[key] == id: return row
	return {}

static func position(p: Dictionary) -> Dictionary:
	return {"x_cm":p.x_cm,"z_cm":p.z_cm}

static func land(spatial: Dictionary, x: Variant, z: Variant) -> bool:
	# Inscribed disk of the island's sixteen-sided shore.
	if not Spatial.point(spatial.island,x,z): return false
	var radius: int = (mini(spatial.island.width_cm,spatial.island.depth_cm) >> 1)*97/100
	return x*x + z*z <= radius*radius

const PROTECTED := {"eat":"Keep the table clear","rest":"Keep the rest mat clear",
	"water":"Keep the water point clear","field":"Keep fields clear","clearing":"Keep the clearing clear"}

static func service_conflict(spatial: Dictionary, x: int, z: int) -> String:
	# A commons can contain a smaller service. Examine every containing site
	# in stable ID order and use the same inclusive radius as occupancy.
	for id: int in Queries.containing_sites(spatial,x,z):
		var site := find(spatial.sites,id,"site_id")
		if PROTECTED.has(site.site_type): return PROTECTED[site.site_type]
	return ""

static func blocked(w: Dictionary, cells: Array, t: Variant, legacy_move := false) -> String:
	if not Spatial.exact(t,["entity_id","x_cm","z_cm"]) or not t.entity_id is int: return "Select a stone"
	var spatial: Dictionary = w.spatial
	var stone := find(spatial.objects,t.entity_id)
	if stone.is_empty() or stone.object_type != "stone" or not stone.movable: return "Stone is fixed"
	var x: Variant = t.x_cm
	var z: Variant = t.z_cm
	if not land(spatial,x,z): return "Choose dry land"
	var distance := Spatial.distance_squared(stone.x_cm,stone.z_cm,x,z)
	if distance == 0: return "Choose a new position"
	if distance > RANGE_CM*RANGE_CM: return "Stone out of reach"
	# Stay on the open meadow, clear of trees, houses, mill, pond and crops.
	if not legacy_move:
		var conflict := service_conflict(spatial,x,z)
		if conflict: return conflict
	if x*x+z*z > 3500*3500: return "Beyond the meadow"
	if Spatial.distance_squared(x,z,-1600,900) < 700*700 or Spatial.distance_squared(x,z,0,-1200) < 480*480: return "Landmark in the way"
	for side in [-1,1]:
		for center in [Vector2i(2500*side,-100),Vector2i(3400*side,100)]:
			if absi(x-center.x)<500 and absi(absi(z-center.y)-2200)<450: return "House in the way"
	for bed: Dictionary in cells:
		if absi(x-bed.x_cm)<415 and absi(z-bed.z_cm)<415: return "Keep fields clear"
	for id in Queries.within_radius(spatial,x,z,CLEARANCE):
		if id != stone.entity_id: return "Space occupied"
	return ""

static func details(w: Dictionary, cells: Array, power: String, t: Variant, legacy_move := false) -> Dictionary:
	var spatial: Dictionary = w.spatial
	if power == "heal":
		if not t is int: return {"error":"Select a villager"}
		var v := find(w.villagers,t,"id")
		var p := find(spatial.presences,t)
		if v.is_empty() or p.is_empty() or not v.alive: return {"error":"Choose a living villager"}
		if v.health.acute_urgency_bps <= 0 or v.health.acute_urgency_bps > HEAL or v.health.condition_bps < 7000:
			return {"error":"No minor injury"}
		return {"location":position(p),"before":v.health.duplicate(true)}
	if power == "move":
		var reason := blocked(w,cells,t,legacy_move)
		if reason != "": return {"error":reason}
		var sites := Queries.containing_sites(spatial,t.x_cm,t.z_cm)
		return {"location":position(t),"before":position(find(spatial.objects,t.entity_id)),
			"site":0 if sites.is_empty() else sites[0]}
	if not Spatial.exact(t,["x_cm","z_cm"]) or not land(spatial,t.x_cm,t.z_cm):
		return {"error":"Choose an island location"}
	return {"location":position(t)}

static func apply(work: RefCounted, w: Dictionary, cmd: Dictionary) -> void:
	var d: Dictionary = work.state.divine
	var delta := {"reserve":d.reserve}
	var targets := []
	var facts := {"command":cmd}
	match cmd.power:
		"heal":
			var v := find(w.villagers,cmd.target,"id")
			delta.before = cmd.before
			v.health.condition_bps = mini(10000,v.health.condition_bps+HEAL)
			v.health.acute_urgency_bps = maxi(0,v.health.acute_urgency_bps-HEAL)
			v.needs.health_bps = v.health.acute_urgency_bps
			delta.after = v.health.duplicate(true)
			targets.append(v.id)
		"move":
			var id: int = cmd.target.entity_id
			var object := find(w.spatial.objects,id)
			var p := find(w.spatial.presences,id)
			delta.before = cmd.before
			for row in [object,p]:
				row.x_cm = cmd.location.x_cm
				row.z_cm = cmd.location.z_cm
			p.site_id = cmd.site
			delta.after = cmd.location
			targets.append(id)
		"sign":
			facts.expires = work.now + SIGN_TICKS
	work.emit(cmd.power,cmd.location,facts,delta,[],[d.god],targets)
