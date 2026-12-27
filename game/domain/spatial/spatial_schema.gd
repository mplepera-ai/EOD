extends RefCounted
## Schema-3 record contracts. Centered, closed X/Z bounds; centimeters only.
const MAX_CM: int = 1000000 # Squared query distances remain well within signed int64.
const FIELDS: Array = ["island", "sites", "presences", "objects"]
const ISLAND: Array = ["island_id", "width_cm", "depth_cm", "cell_size_cm", "origin"]
const SITE: Array = ["site_id", "site_type", "center_x_cm", "center_z_cm", "radius_cm", "tags"]
const PRESENCE: Array = ["entity_id", "x_cm", "z_cm", "site_id", "state"]
const OBJECT: Array = ["entity_id", "object_type", "x_cm", "z_cm", "state", "movable"]

static func empty() -> Dictionary:
	return {"island": null, "sites": [], "presences": [], "objects": []}

static func exact(value: Variant, keys: Array) -> bool:
	if not value is Dictionary or value.size() != keys.size(): return false
	for key: String in keys:
		if not value.has(key): return false
	return true

static func integer(value: Variant, low: int, high: int) -> bool:
	return value is int and value >= low and value <= high

static func key(value: Variant) -> bool:
	if not value is String or value.is_empty() or value.length() > 64: return false
	for character: String in value:
		if not character in "abcdefghijklmnopqrstuvwxyz0123456789_": return false
	return true

static func point(island: Dictionary, x: Variant, z: Variant) -> bool:
	return integer(x, -(island.width_cm >> 1), island.width_cm >> 1) and integer(z, -(island.depth_cm >> 1), island.depth_cm >> 1)

static func distance_squared(x1: int, z1: int, x2: int, z2: int) -> int:
	var dx: int = x1 - x2
	var dz: int = z1 - z2
	return dx * dx + dz * dz

static func valid_island(value: Variant) -> bool:
	if not exact(value, ISLAND): return false
	if not integer(value.island_id, 1, 9223372036854775806): return false
	for field: String in ["width_cm", "depth_cm", "cell_size_cm"]:
		if not integer(value[field], 1, MAX_CM): return false
	return value.origin == "center_xz" and value.width_cm % 2 == 0 and value.depth_cm % 2 == 0 and value.width_cm % value.cell_size_cm == 0 and value.depth_cm % value.cell_size_cm == 0

static func validate(spatial: Variant, world: Dictionary) -> bool:
	if not exact(spatial, FIELDS): return false
	for name: String in ["sites", "presences", "objects"]:
		if not spatial[name] is Array: return false
	if spatial.island == null:
		return spatial.sites.is_empty() and spatial.presences.is_empty() and spatial.objects.is_empty()
	if not valid_island(spatial.island): return false
	var island: Dictionary = spatial.island
	var identities: Dictionary = {}
	for id: int in world.identities: identities[id] = true
	var typed: Dictionary = {}
	var villagers: Dictionary = {}
	for name: String in ["settlements", "households", "villagers", "memories"]:
		for record: Dictionary in world[name]: typed[record.id] = true
	for record: Dictionary in world.villagers:
		villagers[record.id] = true
		for belief: Dictionary in record.beliefs: typed[belief.subject_id] = true
	if not identities.has(island.island_id) or typed.has(island.island_id): return false
	typed[island.island_id] = true
	var sites: Dictionary = {}
	var objects: Dictionary = {}
	for name: String in ["sites", "objects"]:
		var last: int = 0
		var fields: Array = SITE if name == "sites" else OBJECT
		var id_key: String = "site_id" if name == "sites" else "entity_id"
		for record: Variant in spatial[name]:
			if not exact(record, fields) or not record[id_key] is int: return false
			var id: int = record[id_key]
			if id <= last or not identities.has(id) or typed.has(id): return false
			last = id
			typed[id] = true
			if name == "sites":
				if not key(record.site_type) or not point(island, record.center_x_cm, record.center_z_cm) or not integer(record.radius_cm, 0, MAX_CM): return false
				if not point(island, record.center_x_cm - record.radius_cm, record.center_z_cm - record.radius_cm) or not point(island, record.center_x_cm + record.radius_cm, record.center_z_cm + record.radius_cm): return false
				if not record.tags is Array: return false
				var previous: String = ""
				for tag: Variant in record.tags:
					if not key(tag) or tag <= previous: return false
					previous = tag
				sites[id] = record
			else:
				if not key(record.object_type) or not key(record.state) or not point(island, record.x_cm, record.z_cm) or not record.movable is bool: return false
				objects[id] = record
	var last: int = 0
	var present: Dictionary = {}
	for record: Variant in spatial.presences:
		if not exact(record, PRESENCE) or not record.entity_id is int or not record.site_id is int: return false
		if record.entity_id <= last or not (villagers.has(record.entity_id) or objects.has(record.entity_id)): return false
		last = record.entity_id
		if not point(island, record.x_cm, record.z_cm) or not key(record.state): return false
		if record.site_id != 0:
			if not sites.has(record.site_id): return false
			var site: Dictionary = sites[record.site_id]
			if distance_squared(record.x_cm, record.z_cm, site.center_x_cm, site.center_z_cm) > site.radius_cm * site.radius_cm: return false
		if objects.has(record.entity_id):
			var object: Dictionary = objects[record.entity_id]
			if object.x_cm != record.x_cm or object.z_cm != record.z_cm or object.state != record.state: return false
		present[record.entity_id] = true
	for id: int in objects:
		if not present.has(id): return false
	return true
