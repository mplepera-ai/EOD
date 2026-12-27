extends RefCounted
const View = preload("res://presentation/read_models/world_view_state.gd")
## Input is one completed accepted snapshot. No live session or scene access.
static func build(snapshot: Dictionary) -> RefCounted:
	var world: Dictionary = snapshot.world
	var spatial: Dictionary = world.spatial
	var data: Dictionary = {"world_id": world.world_id, "tick": world.tick, "island": null, "sites": [], "entities": []}
	if spatial.island != null:
		var island: Dictionary = spatial.island
		data.island = {"island_id": island.island_id, "width_cm": island.width_cm, "depth_cm": island.depth_cm, "origin": island.origin}
	for site: Dictionary in spatial.sites:
		data.sites.append({"site_id": site.site_id, "site_type": site.site_type, "center_x_cm": site.center_x_cm,
			"center_z_cm": site.center_z_cm, "radius_cm": site.radius_cm, "tags": site.tags.duplicate(true)})
	data.sites.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.site_id < b.site_id)
	var villagers: Dictionary = {}
	var objects: Dictionary = {}
	for record: Dictionary in world.villagers: villagers[record.id] = record
	for record: Dictionary in spatial.objects: objects[record.entity_id] = record
	for presence: Dictionary in spatial.presences:
		var id: int = presence.entity_id
		var visual: Dictionary = {"entity_id": id, "x_cm": presence.x_cm, "z_cm": presence.z_cm, "site_id": presence.site_id, "state": presence.state}
		if villagers.has(id):
			visual.kind = "villager"
			visual.display = {"alive": villagers[id].alive}
		else:
			visual.kind = "world_object"
			visual.display = {"object_type": objects[id].object_type}
		data.entities.append(visual)
	data.entities.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a.entity_id < b.entity_id)
	return View.new(data)
