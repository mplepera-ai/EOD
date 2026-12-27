extends RefCounted
const Schema = preload("res://domain/spatial/spatial_schema.gd")
## Read-only deterministic queries over validated detached stores. No RNG or movement.
static func within_radius(spatial: Dictionary, x: Variant, z: Variant, radius: Variant) -> Array:
	if spatial.island == null or not Schema.point(spatial.island, x, z) or not Schema.integer(radius, 0, Schema.MAX_CM): return []
	var result: Array = []
	for presence: Dictionary in spatial.presences:
		if Schema.distance_squared(x, z, presence.x_cm, presence.z_cm) <= radius * radius: result.append(presence.entity_id)
	result.sort()
	return result

static func at_site(spatial: Dictionary, site_id: Variant) -> Array:
	if not site_id is int or site_id <= 0: return []
	var result: Array = []
	for presence: Dictionary in spatial.presences:
		if presence.site_id == site_id: result.append(presence.entity_id)
	result.sort()
	return result

static func containing_sites(spatial: Dictionary, x: Variant, z: Variant) -> Array:
	if spatial.island == null or not Schema.point(spatial.island, x, z): return []
	var result: Array = []
	for site: Dictionary in spatial.sites:
		if Schema.distance_squared(x, z, site.center_x_cm, site.center_z_cm) <= site.radius_cm * site.radius_cm: result.append(site.site_id)
	result.sort()
	return result

static func distance_squared(spatial: Dictionary, first: Variant, second: Variant) -> Dictionary:
	if not first is int or not second is int: return {"ok": false}
	var a: Dictionary = {}
	var b: Dictionary = {}
	for presence: Dictionary in spatial.presences:
		if presence.entity_id == first: a = presence
		if presence.entity_id == second: b = presence
	if a.is_empty() or b.is_empty(): return {"ok": false}
	return {"ok": true, "distance_squared_cm2": Schema.distance_squared(a.x_cm, a.z_cm, b.x_cm, b.z_cm)}
