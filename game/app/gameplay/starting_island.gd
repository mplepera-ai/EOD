extends RefCounted
## Small authored inspection scenario. Registration uses existing validated APIs only.
const Routine = preload("res://simulation/humans/settlement_routine.gd")
const Session = preload("res://app/bootstrap/world_session.gd")
const Store = preload("res://domain/humans/human_store.gd")
static func create(minor_injury := false, social := false, routine := false, drought := false, focus := false, village := false) -> RefCounted:
	return _build(Session.new(910003),minor_injury,social,routine,drought,focus,village)

# Publish only a complete island. Each registration owns the next ID in order.
static func _build(session: RefCounted, minor_injury: bool, social: bool, routine: bool, drought: bool, focus: bool, village := false) -> RefCounted:
	var settlement: int = session.register_settlement(1, "island.starting_village")
	if not settlement: return null
	if not session.register_island({"width_cm": 16000, "depth_cm": 16000, "cell_size_cm": 100, "origin": "center_xz"}): return null
	var ordinal: int = 0
	for anchor: Vector2i in [Vector2i(-2500, -2200), Vector2i(2500, -2200), Vector2i(-2500, 2200), Vector2i(2500, 2200)]:
		var site: int = session.register_site({"site_type": "commons", "center_x_cm": anchor.x, "center_z_cm": anchor.y, "radius_cm": 1800, "tags": []})
		if not site: return null
		var specs: Array = []
		for index: int in range(10): specs.append(Store.villager_spec(ordinal + index, -2000000))
		if village:
			for spec in specs:
				spec.traits.sociability=2000+(spec.name_seed*2371)%6001
				spec.traits.caution=2400+(spec.name_seed*1289)%5201
		if social:
			for spec in specs: spec.needs.social_bps = 1800
		if routine:
			for spec in specs:
				Routine.prepare(spec)
				if drought and not Routine.on_lane(spec.name_seed): spec.needs.hunger_bps = 1300
		if minor_injury and ordinal == 0:
			# Authored before registration, only in a fresh five-power scenario.
			specs[3].health = {"condition_bps":7400,"acute_urgency_bps":1800}
			specs[3].needs.health_bps = 1800
		var household: Dictionary = session.register_household(settlement, "home", specs)
		if household.is_empty(): return null
		for index: int in range(10):
			@warning_ignore("integer_division")
			var row: int = index / 5
			if not session.register_spatial_presence({"entity_id": household.member_ids[index], "x_cm": anchor.x + (index % 5 - 2) * 500,
				"z_cm": anchor.y + (row * 2 - 1) * 650, "site_id": site, "state": "stationary"}): return null
		ordinal += 10
	var services := []
	if routine: services.append_array(Routine.sites())
	if drought: services.append_array(Routine.Response.sites())
	if focus: services.append(Routine.Focus.site())
	for fields: Dictionary in services:
		if not session.register_site(fields): return null
	for x: int in [-900, 0, 900]:
		if not session.register_world_object({"object_type":"stone","x_cm":x,"z_cm":0,"state":"stationary","movable":true}):
			return null
	return session
