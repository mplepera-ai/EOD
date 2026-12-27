extends RefCounted
const Scenario = preload("res://tests/fixtures/meaning_scenario.gd")
## Deterministic authored data for presentation evidence, using accepted APIs only.
static func create() -> RefCounted:
	var s: RefCounted = Scenario.create(40, 12).session
	assert(s.register_island({"width_cm": 16000, "depth_cm": 16000, "cell_size_cm": 100, "origin": "center_xz"}) > 0)
	var anchors: Array = [[-2500, -2200], [2500, -2200], [-2500, 2200], [2500, 2200]]
	var ids: Array = []
	for anchor: Array in anchors:
		ids.append(s.register_site({"site_type": "commons", "center_x_cm": anchor[0], "center_z_cm": anchor[1], "radius_cm": 1800, "tags": ["display_fixture"]}))
	var villagers: Array = s.snapshot().world.villagers
	for index: int in range(villagers.size()):
		@warning_ignore("integer_division")
		var cluster: int = index / 10
		@warning_ignore("integer_division")
		var row: int = (index % 10) / 5
		assert(s.register_spatial_presence({"entity_id": villagers[index].id, "x_cm": anchors[cluster][0] + (index % 5 - 2) * 500,
			"z_cm": anchors[cluster][1] + (row * 2 - 1) * 650, "site_id": ids[cluster], "state": "stationary"}))
	for x: int in [-900, 0, 900]:
		assert(s.register_world_object({"object_type": "stone", "x_cm": x, "z_cm": 0, "state": "stationary", "movable": true}) > 0)
	return s
