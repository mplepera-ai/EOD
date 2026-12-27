extends Node3D
const Villager = preload("res://presentation/entities/villager_proxy.tscn")
const WorldObject = preload("res://presentation/entities/world_object_proxy.tscn")
const VILLAGER_CAPACITY: int = 50
const OBJECT_CAPACITY: int = 8
var _slots: Dictionary = {"villager": [], "world_object": []}
var _active: Dictionary = {}
var _kinds: Dictionary = {}
var _palette: Array = []
var _muted: StandardMaterial3D
var _stone: StandardMaterial3D

func _ready() -> void:
	for color: Color in [Color("477482"), Color("ab624d"), Color("d4af64"), Color("697b50"), Color("9a7890")]:
		var material := StandardMaterial3D.new()
		material.albedo_color = color
		material.roughness = 1.0
		_palette.append(material)
	_muted = StandardMaterial3D.new()
	_muted.albedo_color = Color("93978d")
	_stone = StandardMaterial3D.new()
	_stone.albedo_color = Color("777e73")
	for kind: String in ["villager", "world_object"]:
		var scene: PackedScene = Villager if kind == "villager" else WorldObject
		for index: int in range(VILLAGER_CAPACITY if kind == "villager" else OBJECT_CAPACITY):
			var proxy: Node3D = scene.instantiate()
			proxy.name = kind + "_" + str(index)
			proxy.visible = false
			add_child(proxy)
			_slots[kind].append(proxy)

func apply_entities(entities: Array) -> Dictionary:
	var requested: Dictionary = {}
	var counts: Dictionary = {"villager": 0, "world_object": 0}
	for value: Variant in entities:
		if not value is Dictionary: return {"ok": false, "error": "invalid_visual_record"}
		if not value.get("entity_id") is int or value.entity_id <= 0 or requested.has(value.entity_id): return {"ok": false, "error": "invalid_or_duplicate_visual_id"}
		if not value.get("kind") in counts or not value.get("x_cm") is int or not value.get("z_cm") is int: return {"ok": false, "error": "invalid_visual_fields"}
		if not value.get("display") is Dictionary: return {"ok": false, "error": "invalid_display_fields"}
		if value.kind == "villager" and not value.display.get("alive") is bool: return {"ok": false, "error": "invalid_alive_display"}
		if value.kind == "world_object" and not value.display.get("object_type") is String: return {"ok": false, "error": "invalid_object_display"}
		requested[value.entity_id] = value
		counts[value.kind] += 1
	# Preflight both capacities before releasing or changing any existing proxy.
	if counts.villager > _slots.villager.size() or counts.world_object > _slots.world_object.size():
		return {"ok": false, "error": "pool_exhausted", "required": counts, "capacity": {"villager": VILLAGER_CAPACITY, "world_object": OBJECT_CAPACITY}}
	var old_ids: Array = _active.keys()
	old_ids.sort()
	for id: int in old_ids:
		if not requested.has(id) or requested[id].kind != _kinds[id]:
			_active[id].visible = false
			_active.erase(id)
			_kinds.erase(id)
	var ids: Array = requested.keys()
	ids.sort()
	for id: int in ids:
		var record: Dictionary = requested[id]
		if not _active.has(id):
			for available: Node3D in _slots[record.kind]:
				if not _active.values().has(available):
					_active[id] = available
					_kinds[id] = record.kind
					available.visible = true
					break
		var proxy: Node3D = _active[id]
		proxy.visible = true
		proxy.position = Vector3(record.x_cm / 100.0, 0.0, record.z_cm / 100.0)
		if record.kind == "villager":
			proxy.get_node("Body").material_override = _palette[id % _palette.size()] if record.display.alive else _muted
		else:
			proxy.get_node("Stone").material_override = _stone if record.display.object_type == "stone" else _muted
	return {"ok": true, "visible": counts}

func mapping() -> Dictionary:
	var result: Dictionary = {}
	var ids: Array = _active.keys()
	ids.sort()
	for id: int in ids: result[id] = _active[id].get_instance_id()
	return result

func visual_position(id: int) -> Vector3:
	return _active[id].position

func capacity() -> Dictionary:
	return {"villager": _slots.villager.size(), "world_object": _slots.world_object.size(), "active": _active.size()}
