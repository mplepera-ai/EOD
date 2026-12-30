extends Node3D
## Eight assemblies correspond to eight paid work receipts. Two open
## gables leave the through aisle clear. The cloth is a place marker.
const Site = preload("res://prototypes/eod_build/temple_site.gd")
const BEAM := "924e30"
const CUT := "e6a05b"
const EDGE := "61392b"
const COPPER := "b96532"
var stages := []
var closed := Node3D.new()
var parts: Node3D

func _box(i: int, size: Vector3, at: Vector3, color: String) -> MeshInstance3D:
	return parts.box(stages[i], size, at, color)

func build(meshes: Node3D) -> void:
	parts = meshes
	position = Vector3(Site.CENTER.x, 0, Site.CENTER.y) / 100
	for i in 9:
		var group := Node3D.new()
		add_child(group)
		stages.append(group)
	add_child(closed)
	for side in [-1, 1]:
		var z: float = 2.0 * side
		for j in 12:
			_box(0, Vector3(0.39, 0.02, 0.055), Vector3(-3.3 + 0.6 * j, 0.035, z), "ffe0a1")
		for x_cm: int in Site.POSTS:
			var x := (x_cm - Site.CENTER.x) / 100.0
			var level := 2 if absf(x) > 2 else 3
			_box(0, Vector3(0.13, 0.47, 0.13), Vector3(x, 0.23, z), "ac7347")
			_box(0, Vector3(0.16, 0.055, 0.16), Vector3(x, 0.45, z), "ffe1a1")
			_box(1, Vector3(0.52, 0.25, 0.52), Vector3(x, 0.14, z), EDGE)
			_box(level, Vector3(0.28, 3.22, 0.28), Vector3(x, 1.82, z), BEAM)
			for h: float in [0.33, 2.89, 3.15]:
				_box(level, Vector3(0.35, 0.09, 0.35), Vector3(x, h, z), CUT)
			_box(4, Vector3(0.18, 0.20, 2.1), Vector3(x, 3.38, side * 1.05), CUT)
			_box(4, Vector3(0.18, 0.18, 0.94), Vector3(x, 3.04, side * 1.68), BEAM).rotation.x = 0.78 * side
			_box(5, Vector3(0.20, 0.21, 2.58), Vector3(x, 4.02, side * 1.17), EDGE).rotation.x = 0.42 * side
			if level == 2:
				if side == 1: _box(5, Vector3(0.18, 1.16, 0.18), Vector3(x, 3.99, 0), CUT)
				_box(7, Vector3(0.245, 0.25, 2.56), Vector3(x * 1.07, 4.12, side * 1.17), CUT).rotation.x = 0.42 * side
		_box(1, Vector3(7.1, 0.15, 0.28), Vector3(0, 0.18, z), BEAM)
		_box(3, Vector3(7.33, 0.27, 0.32), Vector3(0, 3.35, z), CUT)
		_box(4, Vector3(7.4, 0.15, 0.42), Vector3(0, 3.55, z), EDGE)
		# Individual courses follow the pitch with enough clearance over the aisle.
		for i in 8:
			var dist := 0.147 + 0.294 * i
			var at := Vector3(0, 4.70 - dist * 0.45, dist * side)
			var tint: String = ["ab502c", "c46839", "cd7441", "bd5e36"][i % 4]
			_box(6, Vector3(7.56, 0.12, 0.34), at, tint).rotation.x = 0.42 * side
		_box(7, Vector3(7.60, 0.20, 0.17), Vector3(0, 3.63, 2.31 * side), EDGE)
		for x: float in [-2.2, 0, 2.2]:
			_box(7, Vector3(0.095, 0.07, 2.60), Vector3(x, 4.26, side * 1.17), COPPER).rotation.x = 0.42 * side
		for x_cm: int in Site.SEATS:
			var x := (x_cm - Site.CENTER.x)/100.0
			_box(8, Vector3(0.77, 0.035, 0.78), Vector3(x, 0.09, 1.35 * side), "287c71")
			for d in [-1, 1]:
				_box(8, Vector3(0.06, 0.04, 0.78), Vector3(x + d * 0.29, 0.10, 1.35 * side), "eac879")
		var marker := Vector3(side * 3.4, 2.33, 2.21)
		parts.box(closed, Vector3(0.42, 0.6, 0.05), marker, "ca4b2a")
		parts.box(closed, Vector3(0.3, 0.09, 0.07), marker, "ffe6af")
		_box(8, Vector3(0.54, 0.91, 0.07), marker, "185c5d")
		_box(8, Vector3(0.27, 0.27, 0.09), marker, "ffcd66").rotation.z = PI / 4
	_box(5, Vector3(7.5, 0.18, 0.25), Vector3(0, 4.52, 0), EDGE)
	_box(7, Vector3(7.60, 0.17, 0.27), Vector3(0, 4.85, 0), CUT)

func present(level: int, cutaway: bool) -> void:
	for i in stages.size():
		stages[i].visible = level >= i and not (cutaway and i in [5, 6, 7]) and (i != 0 or level == 0)
	closed.visible = level in [6, 7]
