extends Node3D
## Cosmetic assembly, placed from the committed stage. The six B1/B2 meshes
## remain identifiable in the lower timber courses on either side of the door.
const WOOD := "825135"
const TRIM := "593d32"
const CUT := "d99054"
const PLASTER := "f4d69b"
const DARK := "2c4846"
const SAGE := "36746a"
var frame := Node3D.new()
var walls := Node3D.new()
var roof := Node3D.new()
var occupied := Node3D.new()
var door := Node3D.new()
var obstruction := Node3D.new()
var hammer := Node3D.new()
var _parts: Node3D

func _box(parent: Node3D, size: Vector3, at: Vector3, color: String) -> MeshInstance3D:
	return _parts.box(parent, size, at, color)

func build(parts: Node3D, plot: Vector3, arm: Node3D) -> void:
	_parts = parts
	position = plot
	for group: Node3D in [frame, walls, roof, occupied, obstruction]: add_child(group)
	# Four corner posts, cross beams, two lintels and a ridge.
	for side: int in [-1, 1]:
		for z: int in [-1, 1]:
			_box(frame, Vector3(0.145, 2.10, 0.145), Vector3(1.045 * side, 1.09, z * 0.74), WOOD)
			_box(frame, Vector3(0.19, 0.27, 0.18), Vector3(1.045 * side, 0.2, z * 0.74), TRIM)
			_box(frame, Vector3(0.105, 0.74, 0.10), Vector3(0.81 * side, 1.74, 0.74 * z), CUT).rotation.z = 0.83 * side
		_box(frame, Vector3(2.32, 0.16, 0.16), Vector3(0, 2.05, 0.74 * side), TRIM)
		_box(frame, Vector3(0.15, 0.16, 1.7), Vector3(side * 1.04, 2.04, 0), TRIM)
		_box(frame, Vector3(0.12, 0.88, 0.11), Vector3(0, 2.53, 0.74 * side), WOOD)
		_box(frame, Vector3(0.13, 0.13, 1.62), Vector3(1.04 * side, 0.12, 0), WOOD)
		_box(frame, Vector3(0.11, 1.84, 0.12), Vector3(0.35 * side, 0.96, 0.74), TRIM)
	_box(frame, Vector3(0.16, 0.16, 1.96), Vector3(0, 2.93, 0), TRIM)
	_box(frame, Vector3(0.81, 0.15, 0.16), Vector3(0, 1.83, 0.74), TRIM)
	# Infill and shutters. Dark windows only light up on the occupancy receipt.
	_box(walls, Vector3(2.04, 1.92, 0.09), Vector3(0, 1.02, -0.735), PLASTER)
	for side: int in [-1, 1]:
		_box(walls, Vector3(0.09, 1.94, 1.45), Vector3(side * 1.04, 1.02, 0), PLASTER)
		_box(walls, Vector3(0.59, 1.90, 0.10), Vector3(0.69 * side, 1.02, 0.68), PLASTER)
		_window(Vector3(0.69 * side, 1.24, 0.746), 0, false)
		_window(Vector3(1.094 * side, 1.24, 0.02), side * PI / 2, true)
		_box(walls, Vector3(0.10, 0.115, 1.49), Vector3(1.07 * side, 0.38, 0), WOOD)
	_box(walls, Vector3(0.63, 1.72, 0.05), Vector3(0, 0.9, 0.58), DARK)
	walls.add_child(door)
	door.position = Vector3(-0.30, 0.08, 0.72)
	for i: int in 5:
		_box(door, Vector3(0.117, 1.68, 0.078), Vector3(0.06 + 0.12 * i, 0.84, 0), SAGE if i % 2 else "42877b")
	for h: float in [0.22, 1.40]:
		_box(door, Vector3(0.61, 0.09, 0.04), Vector3(0.3, h, 0.052), DARK)
	_box(door, Vector3(0.09, 0.09, 0.08), Vector3(0.48, 0.77, 0.085), "ffd577")
	_box(walls, Vector3(0.86, 0.10, 0.33), Vector3(0, 0.10, 0.92), WOOD)
	# The gable planks taper to the ridge. Overlap forms a visible drip edge.
	for z: int in [-1, 1]:
		for i: int in 8:
			_box(roof, Vector3(1.88 - i * 0.224, 0.10, 0.092), Vector3(0, 2.16 + i * 0.104, z * 0.70), CUT)
		for side: int in [-1, 1]:
			_box(roof, Vector3(1.72, 0.15, 0.12), Vector3(side * 0.65, 2.44, z * 1.05), TRIM).rotation.z = -0.686 * side
	for side: int in [-1, 1]:
		for i: int in 7:
			var color: String = ["9a432b", "b45330", "c36135", "cf703c"][i % 4]
			var x := 1.2 - 0.182 * i
			_box(roof, Vector3(0.29, 0.11, 2.14), Vector3(x * side, 3.09 - 0.86 * x, 0), color).rotation.z = -0.63 * side
		_box(roof, Vector3(0.145, 0.16, 2.22), Vector3(1.28 * side, 1.94, 0), WOOD)
	_box(roof, Vector3(0.20, 0.16, 2.27), Vector3(0, 3.075, 0), "ea9052")
	_box(roof, Vector3(0.28, 0.28, 0.06), Vector3(0, 2.44, 0.80), SAGE).rotation.z = PI / 4
	_box(occupied, Vector3(0.15, 0.15, 0.06), Vector3(0, 2.44, 0.84), "ffdf7a").rotation.z = PI / 4
	_box(occupied, Vector3(0.59, 1.61, 0.03), Vector3(0, 0.91, 0.625), "ffb74f")
	# A marker for the blocked entrance control, with no material effect.
	for side: int in [-1, 1]:
		_box(obstruction, Vector3(0.13, 0.87, 0.09), Vector3(0, 0.5, 1.49), "c3422e").rotation.z = side * 0.8
	arm.add_child(hammer)
	hammer.position = Vector3(0, -0.48, 0)
	_box(hammer, Vector3(0.07, 0.07, 0.48), Vector3(0, 0, 0.17), CUT)
	_box(hammer, Vector3(0.13, 0.26, 0.15), Vector3(0, 0, 0.36), DARK)

func _window(at: Vector3, angle: float, wide: bool) -> void:
	var width := 0.56 if wide else 0.34
	var pane := Node3D.new()
	walls.add_child(pane)
	pane.position = at
	pane.rotation.y = angle
	_box(pane, Vector3(width + 0.1, 0.61, 0.035), Vector3.ZERO, TRIM)
	_box(pane, Vector3(width, 0.49, 0.03), Vector3(0, 0, 0.024), DARK)
	var light := _box(occupied, Vector3(width, 0.49, 0.025), at + pane.basis.z * 0.039, "ffdc77")
	light.rotation.y = angle
	_box(pane, Vector3(0.044, 0.53, 0.035), Vector3(0, 0, 0.058), WOOD)
	_box(pane, Vector3(width, 0.046, 0.035), Vector3(0, 0.03, 0.058), WOOD)
	_box(pane, Vector3(width + 0.17, 0.075, 0.14), Vector3(0, -0.32, 0.034), WOOD)
	if wide:
		for side: int in [-1, 1]:
			_box(pane, Vector3(0.23, 0.61, 0.05), Vector3(0.47 * side, 0, 0.01), SAGE)

func present(h: Dictionary, builder: Dictionary, fraction: float, labor_fraction: float, working: bool) -> void:
	visible = not h.is_empty() and h.labor > 0
	hammer.visible = working
	if working:
		var strike := sin(labor_fraction * 6.0 * PI)
		builder.arms[1].rotation.x = -1.67 + strike * 0.82
		builder.arms[0].rotation.x = -0.97
		builder.body.rotation.x = 0.13 + strike * 0.08
	if not visible: return
	obstruction.visible = h.reason == "entrance_blocked"
	var level := 0
	for group: Node3D in [frame, walls, roof, occupied]:
		level += 1
		group.visible = h.labor >= level
		var growing: bool = level < 4 and level == h.labor and h.receipt.facts.labor_delta > 0
		group.scale.y = lerpf(0.08, 1.0, smoothstep(0, 0.95, fraction)) if growing else 1.0
	door.rotation.y = -0.68 * smoothstep(0, 1, fraction) if occupied.visible else 0.0
