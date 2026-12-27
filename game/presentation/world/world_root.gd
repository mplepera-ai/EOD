extends Node3D
var _applied: Dictionary = {}
@onready var _pool: Node3D = $EntityVisualPool
@onready var _shell: Node3D = $FirstMiracleIslandShell
@onready var _camera: Camera3D = $Camera3D

func _ready() -> void:
	_shell.visible = false
	_camera.look_at(Vector3.ZERO)

func apply_view(view: RefCounted) -> Dictionary:
	var data: Dictionary = view.snapshot()
	if not data.get("world_id") is int or not data.get("tick") is int or not data.get("sites") is Array or not data.get("entities") is Array: return {"ok": false, "error": "invalid_view"}
	var island: Variant = data.get("island")
	if island != null:
		if not island is Dictionary or not island.get("width_cm") is int or not island.get("depth_cm") is int: return {"ok": false, "error": "invalid_island_view"}
		if island.width_cm <= 0 or island.depth_cm <= 0 or island.get("origin") != "center_xz": return {"ok": false, "error": "invalid_island_view"}
	elif not data.sites.is_empty() or not data.entities.is_empty():
		return {"ok": false, "error": "missing_island_view"}
	for site: Variant in data.sites:
		if not site is Dictionary: return {"ok": false, "error": "invalid_site_view"}
		for field: String in ["site_id", "center_x_cm", "center_z_cm", "radius_cm"]:
			if not site.get(field) is int: return {"ok": false, "error": "invalid_site_view"}
	var result: Dictionary = _pool.apply_entities(data.entities)
	if not result.ok: return result
	_shell.visible = island != null
	for marker: Node in _shell.get_node("Sites").get_children(): marker.free()
	if island != null:
		var width: float = island.width_cm / 100.0
		var depth: float = island.depth_cm / 100.0
		_shell.get_node("Land").scale = Vector3(width / 2.0, 3.0, depth / 2.0)
		_shell.get_node("Shore").scale = Vector3(width / 2.0, 4.0, depth / 2.0)
		_shell.get_node("Water").scale = Vector3(width * 1.5, 1.0, depth * 1.5)
		_camera.size = maxf(width, depth) * 1.15
		for site: Dictionary in data.sites:
			var marker := MeshInstance3D.new()
			var mesh := CylinderMesh.new()
			mesh.top_radius = site.radius_cm / 100.0
			mesh.bottom_radius = mesh.top_radius
			mesh.height = 0.035
			mesh.radial_segments = 48
			var material := StandardMaterial3D.new()
			material.albedo_color = Color("b0b876")
			material.roughness = 1.0
			mesh.material = material
			marker.mesh = mesh
			marker.name = "Site_" + str(site.site_id)
			marker.position = Vector3(site.center_x_cm / 100.0, 0.02, site.center_z_cm / 100.0)
			_shell.get_node("Sites").add_child(marker)
	_applied = data.duplicate(true)
	return result

func applied_view() -> Dictionary:
	return _applied.duplicate(true)

func pool() -> Node3D:
	return _pool
