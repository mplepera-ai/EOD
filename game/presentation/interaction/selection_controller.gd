extends RefCounted
var hit_radius: float = 28.0
var _selected: int = 0
var _eligible: Dictionary = {}

func selected_id() -> int:
	return _selected

func apply_view(view: RefCounted) -> void:
	_eligible.clear()
	for entity: Dictionary in view.entities(): _eligible[entity.entity_id] = true
	if not _eligible.has(_selected): _selected = 0

func clear() -> void:
	_selected = 0

func resolve(point: Vector2, candidates: Array) -> int:
	var best: int = 0
	var distance: float = maxf(hit_radius, 0.0) * maxf(hit_radius, 0.0)
	for candidate: Dictionary in candidates:
		var id: int = candidate.entity_id
		if not _eligible.has(id) or not candidate.get("visible", false): continue
		var squared: float = point.distance_squared_to(candidate.screen)
		if squared < distance or (squared == distance and (best == 0 or id < best)):
			best = id
			distance = squared
	_selected = best
	return best

func projected_candidates(pool: Node3D, camera: Camera3D) -> Array:
	var candidates: Array = []
	var mapping: Dictionary = pool.mapping()
	for id: int in mapping:
		var proxy: Node3D = instance_from_id(mapping[id]) as Node3D
		if proxy == null or not proxy.is_visible_in_tree(): continue
		var anchor: Vector3 = proxy.global_position + Vector3(0, 1.5, 0)
		if camera.is_position_behind(anchor): continue
		var screen: Vector2 = camera.unproject_position(anchor)
		if not camera.get_viewport().get_visible_rect().has_point(screen): continue
		candidates.append({"entity_id": id, "screen": screen, "visible": true})
	return candidates

func select_at(point: Vector2, pool: Node3D, camera: Camera3D) -> int:
	return resolve(point, projected_candidates(pool, camera))
