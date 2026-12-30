extends RefCounted
## Local R4 study. All decoration stays outside the simulation.
const Crew = preload("res://prototypes/eod_build/temple_workers.gd")
const Site = Crew.Fixtures.Site
const Hall = preload("res://prototypes/eod_build/temple_hall.gd")
var scene: Node3D
var parts: Node3D
var hall := Hall.new()
var cairn: Node3D
var person: Dictionary
var pad: Node3D
var bundle := {}
var stand: Node3D

func build(clearing: Node3D) -> void:
	scene = clearing
	parts = scene.parts
	scene.add_child(parts)
	parts.set_process(false)
	_landscape()
	_stones()
	scene.add_child(hall)
	hall.build(parts)
	person = scene._worker(false)
	scene.people[6] = person
	scene.add_child(scene.cottage)
	scene.cottage.build(parts, scene.metres(Site.HOME), person.arms[1])
	pad = scene._group(scene, scene.metres(Site.HOME))
	parts.box(pad, Vector3(3.1, 0.05, 2.74), Vector3.UP * 0.04, "c79e63")
	for side in [-1, 1]:
		for z in [-1, 1]:
			parts.box(pad, Vector3(0.1, 0.45, 0.1), Vector3(side * 1.42, 0.22, z * 1.25), "915939")
	stand = scene._group(scene, Vector3(-25.4, 0, -2.23))
	for x: float in [-0.59, 0.59]:
		parts.box(stand, Vector3(0.18, 0.17, 1.70), Vector3(x, 0.12, 0), "69462d")
		for side in [-1, 1]:
			parts.box(stand, Vector3(0.13, 0.96, 0.14), Vector3(x, 0.5, side * 0.78), "744528")
	for i in 12:
		bundle["store-%02d" % (i + 1)] = scene._log(i % 6)

func _stones() -> void:
	# Same three slabs, base, tilt and flowers as the Village Life preview.
	cairn = scene._group(scene, scene.metres(Site.CAIRN))
	cairn.name = "Cairn104"
	parts.round_part(cairn, Vector3(0, 0.23, 0), 1.9, 1.75, 0.14, "b8975f", 11)
	for i in 3:
		var at := Vector3([0.0, -0.11, 0.09][i], 0.66 + 0.72 * i, 0)
		var slab: Node3D = parts.round_part(cairn, at, 1.48 - 0.36 * i, 1.25 - 0.35 * i, 0.76, ["645951", "b9a080", "f6d999"][i], 7)
		slab.scale.z = 0.74
		slab.rotation.y = 0.45 * i - 0.45
		slab.rotation.z = 0.06*(i - 1)
	for side in [-1, 1]:
		parts.round_part(cairn, Vector3(side * 1.21, 0.56, 0.72), 0.07, 0.03, 0.6, "627738")
		parts.round_part(cairn, Vector3(side * 1.21, 0.91, 0.72), 0.09, 0.23, 0.23, "ffb329", 6)

func _pine(p: Vector3, scale: float, index: int) -> void:
	var tree: Node3D = scene._group(scene, p)
	tree.scale = Vector3.ONE * scale
	parts.round_part(tree, Vector3.UP * 0.78, 0.25, 0.16, 1.64, "81563a", 7)
	for layer in 3:
		var colors := ["1c594c", "34745a", "519161"] if index % 3 else ["537141", "819747", "b1b74f"]
		var cone: Node3D = parts.round_part(tree, Vector3.UP*(1.55 + layer * 0.68), 1.20 - 0.21 * layer, 0.08, 1.91, colors[layer], 8)
		cone.rotation.y = 0.66*(index + layer)

func _path(a: Vector3, b: Vector3, width: float) -> void:
	var n := ceili(a.distance_to(b)/0.44)
	for i in n + 1:
		var p := a.lerp(b, float(i)/n) + Vector3.UP * 0.025
		parts.round_part(scene, p, width, width * 0.96, 0.024, "caba7a", 8)
		if i % 2 == 0:
			parts.round_part(scene, p + Vector3(0, 0.02, sin(i * 1.7)*width * 0.63), 0.16, 0.16, 0.01, "e0ca8e", 7)

func _landscape() -> void:
	parts.box(scene, Vector3(70, 0.22, 55), Vector3(-30, -0.11, 0), "8eaf60")
	# A shallow bend in the water beyond the gathering place.
	for i in range(-9, 24):
		var bank := Vector3(-38 + i, 0.009, -11.92 + sin(i * 0.46)*0.46)
		for j in 3:
			var radius := 2.6 - j * 0.32
			parts.round_part(scene, bank + Vector3.UP * j * 0.02, radius, radius, 0.02, ["dcc382", "69c7b1", "368f91"][j], 11)
		parts.box(scene, Vector3(0.72, 0.02, 0.05), bank + Vector3(0, 0.07, cos(i * 1.2)*1.42), "9edbcb")
	_path(Vector3(-49, 0, 1.6), Vector3(-27.44, 0, 1.6), 0.86)
	_path(Vector3(-39.1, 0, 1.6), Vector3(-39.1, 0, -6), 0.66)
	_path(Vector3(-39.1, 0, -6), Vector3(-18, 0, -6), 0.66)
	_path(Vector3(-27.44, 0, 1.6), Vector3(-26.7, 0, 4.65), 0.77)
	_path(Vector3(-26.7, 0, 4.65), Vector3(-15, 0, 4.65), 0.74)
	_path(Vector3(-23.6, 0, 2.25), Vector3(-23.6, 0, 4.65), 0.49)
	_path(Vector3(-28.9, 0, -0.7), Vector3(-23.6, 0, -0.7), 0.48)
	parts.round_part(scene, scene.metres(Site.CAIRN)+Vector3.UP * 0.05, 2.03, 2.03, 0.044, "cfad73", 14)
	for i in 16:
		var x := -41.6 + i * 1.76
		if x < -35.5 or x > -32.5:
			_pine(Vector3(x, 0, -8.25 + 0.38 * cos(i)), 0.7 + 0.32 * sin(i * 1.7), i)
		if x < -38 or x > -31.6:
			_pine(Vector3(x, 0, 8.5 + 0.47 * sin(i)), 0.76 + 0.29 * cos(i * 1.7), i)
	for i in 8:
		_pine(Vector3(-20.8 + 0.6 * cos(i), 0, -5.1 + i * 1.12), 0.65 + 0.3 * sin(i * 2), i)
		if i < 5: _pine(Vector3(-40.8, 0, -5.2 + i * 1.2), 0.9 + 0.3 * cos(i), i)
	# Verge beyond the south path. It never supplies construction timber.
	for i in 9:
		var at := Vector3(-30.12 + 1.14 * i, 0, 6.04 + 0.07 * cos(i))
		parts.box(scene, Vector3(0.12, 0.77, 0.12), at + Vector3.UP * 0.385, "734630")
		parts.box(scene, Vector3(0.135, 0.055, 0.135), at + Vector3.UP * 0.78, "dfae5d")
		if i < 8:
			for height in [0.24, 0.56]:
				parts.box(scene, Vector3(1.2, 0.09, 0.08), at + Vector3(0.57, height, 0), "af7146")
	for i in 34:
		var at := Vector3(-32.3 + 0.40 * i, 0.04, 6.61 + 0.8 * sin(i * 1.7))
		var base := 0.3 + 0.23 * cos(i)
		parts.round_part(scene, at, base, base * 0.64, 0.35 + 0.17 * sin(i), "5d8d49" if i % 2 else "7b9b46", 7)
		parts.round_part(scene, at + Vector3.UP * 0.28, 0.078, 0.11, 0.10, "f7cd56" if i % 3 else "fff6d9", 6)
	for i in 110:
		var p := Vector3(-41.1 + 21.5 * fmod(0.618 * i, 1.0), 0.014, -8.6 + 14.3 * fmod(0.413 * i, 1.0))
		if absf(p.z + 6)<0.76 or absf(p.z - 1.6)<1.05 or absf(p.z - 4.65)<0.86: continue
		if p.x > -38.5 and p.x < -21.5 and p.z > -3.05: continue
		if p.distance_to(scene.metres(Site.CAIRN)) < 2.9: continue
		parts.round_part(scene, p, 0.32, 0.40, 0.02, "779e56", 7)
		if i % 5 == 0:
			scene._rock(p, 0.18 + 0.1 * sin(i))
		else:
			for j in 3:
				var pos := p + Vector3(0.17 * cos(i + j), 0.085, 0.14 * sin(i + j))
				var leaf: Node3D = parts.round_part(scene, pos, 0.07, 0.01, 0.27, "517e45", 4)
				leaf.rotation.z = sin(i + j)*0.62
				if i % 2: parts.round_part(scene, pos + Vector3.UP * 0.13, 0.075, 0.04, 0.08, "ffdb74" if i % 3 else "fdf3ca", 6)

func _pose(s: Dictionary, cmd: Dictionary, progress: float) -> void:
	var active: int = s.job.get("site", s.shift)
	var base: Vector3 = scene.metres(s.pos)
	var moving: bool = cmd.get("kind") == "move"
	var next: Vector3 = scene.metres(Crew.Run.Tasks.next_action(s).position) if moving else base
	var focus: Vector3 = stand.position if s.pos == Site.RACK else scene.metres(Site.HOME if active == Crew.HOUSE else Site.BAY)
	var aim := next - base if moving else focus - base
	person.root.visible = s.decision > 0
	person.root.position = base.lerp(next, progress)
	person.root.rotation.y = atan2(aim.x, aim.z)
	var swing := sin((s.tick + progress)*PI) if moving else 0.0
	var bend := sin(progress * PI) if cmd.get("kind") in ["pickup", "deliver"] else 0.0
	person.body.rotation.x = bend * 0.45
	person.body.position.y = absf(swing)*0.062 - bend * 0.18
	for i in 2:
		var stride := swing * (0.52 if i else -0.52)
		person.legs[i].rotation.x = stride
		person.arms[i].rotation.x = -stride if s.cargo.is_empty() else -1.25
	var h: Dictionary = s.cards.get(Crew.HOUSE, {}).duplicate()
	if h: h.receipt = s.receipt
	scene.cottage.present(h, person, 1, progress, cmd.get("kind") == "work")

func _load(body: Node3D, id: String, s: Dictionary) -> void:
	var index: int = s.yard.find(id)
	body.visible = true
	if index >= 0:
		body.transform = Transform3D(Basis.IDENTITY, stand.position + Vector3(0, 0.39 + floori(index / 4.0)*0.38, (index % 4 - 1.5)*0.38))
		return
	index = s.cargo.find(id)
	if index >= 0:
		body.global_transform = scene._hand(6, index)
		body.scale = Vector3(0.74, 0.90, 0.9)
		return
	for p: Dictionary in s.projects.values():
		index = p.stock.find(id)
		if index < 0: continue
		var bay: Vector3 = scene.metres(Site.BAY if p.site == Crew.HALL else Vector2i(-2250, -70))
		body.transform = Transform3D(Basis.IDENTITY, bay + Vector3.UP*(0.21 + 0.39 * index))
		body.scale.x = 0.71
		return
	# Installation converts a loose mesh into the receipted assembly.
	body.visible = false

func present(s: Dictionary, cmd: Dictionary, progress: float, inspect: bool) -> void:
	var stage: int = s.projects.get(Crew.HALL, {}).get("index", -1)
	hall.present(stage, inspect)
	pad.visible = s.cards.get(Crew.HOUSE, {}).get("reserved", false)
	_pose(s, cmd, progress)
	for id: String in bundle: _load(bundle[id], id, s)
