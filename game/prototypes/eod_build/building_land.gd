extends RefCounted
## Half-metre cells in one shared parcel. Footprints include roof overhangs.
## Reserve a clear approach all the way from each door to the public lane.
const CELL := 50
const LANE := 13
const BOUNDS := Rect2i(-2, 2, 24, 13)
const RACK := Vector2i(500, 400)

static func parcel() -> Dictionary:
	var service := []
	for x: int in range(BOUNDS.position.x, BOUNDS.end.x):
		service.append(Vector2i(x, LANE))
	# Keep the loading bay, both work stands and the crosswalk clear.
	for x: int in range(8, 14):
		for z: int in range(5, 10): service.append(Vector2i(x, z))
	return {"service": service, "occupied": [Vector2i(20, 4)], "plots": {}, "paths": {}}

static func shape(plan: Dictionary) -> Dictionary:
	if plan.has("area"): return plan.area
	var center: Vector2i = plan.center / CELL
	var r: Vector2i = plan.radius
	var cells := []
	var path := []
	for x: int in range(-r.x, r.x + 1):
		for z: int in range(-r.y, r.y + 1):
			cells.append(center + Vector2i(x, z))
	for z: int in range(center.y + r.y + 1, LANE):
		path.append(Vector2i(center.x, z))
	return {"plots": cells, "paths": path}

static func survey(land: Dictionary, plan: Dictionary, owner := 0) -> String:
	var area := shape(plan)
	if area.paths.is_empty() or (not plan.has("area") and plan.center % CELL != Vector2i.ZERO):
		return "inaccessible"
	var entrances: Array = plan.get("entrances", [Vector2i(area.paths.front().x, LANE)])
	if entrances.is_empty(): return "inaccessible"
	for entrance: Vector2i in entrances:
		if entrance not in land.service or entrance in land.occupied: return "lane_blocked"
	var bounds: Rect2i = land.get("bounds", BOUNDS)
	for key: String in ["plots", "paths"]:
		for cell: Vector2i in area[key]:
			if not bounds.has_point(cell): return "out_of_bounds"
			if cell in land.service: return "service_route"
			if cell in land.occupied: return "occupied_cell" if key == "plots" else "door_blocked"
			if owner:
				if land[key].get(cell) != owner: return "lost_reservation"
			elif land.plots.has(cell) or land.paths.has(cell): return "site_overlap"
	return ""

static func reserve(land: Dictionary, plan: Dictionary, site: int) -> String:
	var reason := survey(land, plan)
	if not reason.is_empty(): return reason
	var area := shape(plan)
	for key: String in area:
		for cell: Vector2i in area[key]: land[key][cell] = site
	return ""

static func release(land: Dictionary, site: int) -> void:
	for key: String in ["plots", "paths"]:
		for cell: Vector2i in land[key].keys():
			if land[key][cell] == site: land[key].erase(cell)
