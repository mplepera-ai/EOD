extends RefCounted
## Reuse the grove's workers, cottage and the six individual log meshes.
## Animations interpolate only the detached state and the upcoming movement.
const Shed = preload("res://prototypes/eod_build/stockpile.gd")
const Tasks = preload("res://prototypes/eod_build/building_tasks.gd")
const HOME = Tasks.Plans.HOME
const SHED = Tasks.Plans.SHED
var clearing: Node3D
var parts: Node3D
var shed := Shed.new()
var sites := {}

func build(scene: Node3D, s: Dictionary, ids: Array) -> void:
	clearing = scene
	parts = clearing.parts
	clearing.add_child(parts)
	parts.set_process(false)
	_meadow()
	for site: int in s.plans:
		var center: Vector3 = clearing.metres(s.plans[site].center)
		var pad: Node3D = clearing._group(clearing, center)
		var scale: float = 1.0 if site == HOME else 0.81
		pad.scale = Vector3(scale, 1, scale)
		parts.box(pad, Vector3(2.84, 0.055, 2.43), Vector3.UP * 0.022, "be9f6e")
		for side: int in [-1, 1]:
			parts.box(pad, Vector3(2.74, 0.022, 0.04), Vector3(0, 0.06, side * 1.13), "fff0c3")
			parts.box(pad, Vector3(0.04, 0.022, 2.26), Vector3(side * 1.36, 0.06, 0), "fff0c3")
			for z: int in [-1, 1]:
				var peg := Vector3(side * 1.36, 0.19, z * 1.13)
				parts.box(pad, Vector3(0.12, 0.38, 0.12), peg, "834f30")
				parts.box(pad, Vector3(0.13, 0.1, 0.13), peg + Vector3.UP * 0.15, "ffe5a7")
		sites[site] = pad
	clearing.people[201] = clearing._worker(true)
	clearing.people[202] = clearing._worker(false)
	clearing.add_child(clearing.cottage)
	clearing.cottage.build(parts, sites[HOME].position, clearing.people[202].arms[1])
	clearing.add_child(shed)
	shed.build(parts, sites[SHED].position)
	for i: int in ids.size(): clearing.logs[ids[i]] = clearing._log(i)

func _meadow() -> void:
	parts.box(clearing, Vector3(65, 0.2, 55), Vector3(5, -0.1, 4), "8bb36d")
	for i: int in range(-5, 18):
		var bank := Vector3(i, 0.006, -1.72 + 0.36 * cos(i * 0.84))
		for j: int in 3:
			var radius := 2.42 - j * 0.27
			parts.round_part(clearing, bank + Vector3.UP * 0.018 * j, radius, radius, 0.016,
				["e5c887", "62b7a6", "388f9e"][j], 10)
		parts.box(clearing, Vector3(0.5, 0.01, 0.042), bank + Vector3(0, 0.05, sin(i) * 1.56), "a3ded5")
	for i: int in 36:
		var x := -2.5 + i * 0.43
		var road := Vector3(x, 0.013, 6.51 + 0.063 * sin(i * 0.86))
		parts.round_part(clearing, road, 0.49, 0.51, 0.02, "b8aa69")
		parts.round_part(clearing, road + Vector3.UP * 0.016, 0.38, 0.39, 0.017, "dfbb80")
		if i % 2 == 1:
			parts.round_part(clearing, road + Vector3(0, 0.034, 0.23 * sin(i)), 0.095, 0.09, 0.02, "bd975d", 6)
	for x: int in [2, 5, 8]:
		for i: int in 5:
			var p := Vector3(x + 0.04 * cos(i * 3), 0.016, 4.55 + i * 0.38)
			parts.round_part(clearing, p, 0.39, 0.4, 0.012, "d8b57d")
	parts.box(clearing, Vector3(2.02, 0.035, 1.04), Vector3(5, 0.02, 2.86), "ac915c")
	for x: float in [4.51, 5.49]:
		parts.box(clearing, Vector3(0.12, 0.12, 1.05), Vector3(x, 0.092, 2.86), "67432e")
	for i: int in 4:
		var at := Vector3(3.2 + i * 1.18, 0, 1.28)
		parts.box(clearing, Vector3(0.135, 0.66, 0.135), at + Vector3.UP * 0.33, "855135")
		parts.box(clearing, Vector3(0.15, 0.06, 0.15), at + Vector3.UP * 0.67, "f0c27a")
		if i < 3:
			for h: float in [0.22, 0.48]:
				parts.box(clearing, Vector3(1.18, 0.105, 0.075), at + Vector3(0.59, h, 0), "af7549")
	for pos: Vector3 in [Vector3(-0.91, 0, 2.4), Vector3(0.38, 0, 1.39), Vector3(10.52, 0, 1.51), Vector3(11.06, 0, 4.66)]:
		# Decorative treeline outside the parcel. It never supplies stock.
		var tree: Node3D = clearing._group(clearing, pos)
		parts.round_part(tree, Vector3.UP * 0.68, 0.23, 0.16, 1.36, "714634", 7)
		for j: int in 3:
			parts.round_part(tree, Vector3.UP * (1.39 + j * 0.45), 0.91 - 0.17 * j, 0.07, 1.16,
				["22584c", "36785b", "549560"][j], 7).rotation.y = 0.65 * j
	for i: int in 65:
		var p := Vector3(5.0 + 6.38 * sin(i * 1.79), 0, 3.85 + 3.0 * cos(i * 0.93))
		if p.z > 5.92 or (p.z > 2.11 and p.x > 0.1 and p.x < 9.69): continue
		if p.distance_to(Vector3(5, 0, 1.2)) < 0.7: continue
		if i % 4 == 0:
			clearing._rock(p, 0.22 + 0.20 * sin(i * 0.51))
		else:
			parts.round_part(clearing, p, 0.36, 0.42, 0.018, "78a15c", 7)
			for j: int in 3:
				parts.round_part(clearing, p + Vector3(0.1 * j, 0.17, 0), 0.09, 0, 0.36 + j * 0.04, "598d4a", 4).rotation.z = (1 - j) * 0.55
			if i % 2: parts.round_part(clearing, p + Vector3.UP * 0.29, 0.078, 0.06, 0.1, "ffe194", 6)

func _pose(s: Dictionary, cmd: Dictionary, progress: float) -> void:
	var person: Dictionary = clearing.people[202]
	var base: Vector3 = clearing.metres(s.pos)
	var moving: bool = cmd.get("kind") == "move"
	var next: Vector3 = clearing.metres(Tasks.next_action(s).position) if moving else base
	var focus := Vector3(5, 0, 2.86)
	if s.pos != Tasks.Land.RACK: focus = sites[HOME if s.pos.x < 500 else SHED].position
	var direction := next - base if moving else focus - base
	person.root.position = base.lerp(next, progress)
	person.root.rotation.y = atan2(direction.x, direction.z)
	var stride := sin((s.tick + progress) * PI) if moving else 0.0
	var bend := sin(progress * PI) if cmd.get("kind") in ["pickup", "deliver"] else 0.0
	person.body.rotation.x = bend * 0.36
	person.body.position.y = absf(stride) * 0.065 - 0.12 * bend
	for j: int in 2:
		var swing := stride * (0.56 if j else -0.56)
		person.legs[j].rotation.x = swing
		person.arms[j].rotation.x = -swing if s.cargo.is_empty() else -1.25
	var carrier: Dictionary = clearing.people[201]
	carrier.tool.visible = false
	carrier.root.position = Vector3(4.23 if s.initial == 132 else 5.89, 0, 5.52)
	carrier.root.rotation.y = 2.30 if s.initial == 132 else -2.30
	for arm: Node3D in carrier.arms: arm.rotation.x = -1.23 if s.incoming else 0.04

func _place(body: Node3D, id: String, s: Dictionary) -> void:
	body.visible = id not in s.lost
	body.scale = Vector3.ONE
	if not body.visible: return
	if id in s.cargo or id in s.incoming:
		body.global_transform = clearing._hand(202, s.cargo.find(id)) if id in s.cargo else clearing._hand(201, 0)
		return
	var point := Vector3.ZERO
	var scale := Vector3.ONE
	var yaw := 0.0
	if id in s.yard:
		var index: int = s.yard.find(id)
		point = Vector3(5, 0.34 + 0.37 * floori(index / 2.0), 2.67 + 0.39 * (index % 2))
	elif id in s.stored:
		var slot: int = s.stored.find(id)
		point = sites[SHED].position + Vector3((slot - 1) * 0.53, 0.54, 0.085)
		yaw = PI / 2
		scale = Vector3(0.96, 1.26, 1.26)
	else:
		for site: int in s.projects:
			var p: Dictionary = s.projects[site]
			if id in p.stock:
				var slot: int = p.stock.find(id)
				# Stage just inside the side boundary, clear of the door and posts.
				var width := 1.0 if site == HOME else 0.56
				var edge := -1.55 if site == HOME else 1.125
				point = sites[site].position + Vector3(edge, (0.2 + 0.38 * slot) * width, 0)
				scale = Vector3(1, width, width)
				yaw = PI / 2
			elif id in p.used:
				var i: int = p.used.find(id)
				if site == HOME:
					point = sites[site].position + Vector3(0.67 if i % 2 else -0.67, 0.13 + floori(i / 2.0) * 0.135, 0.76)
					scale = Vector3(0.41, 0.37, 0.46)
				else:
					point = sites[site].position + Vector3(0, 0.15 if i == 0 else (1.59 if i == 1 else 2.34),
						0.76 if i < 2 else 0)
					scale = Vector3(1.08, 0.43, 0.49)
					if i == 2:
						yaw = PI / 2
						scale.x = 1.23
	body.transform = Transform3D(Basis(Vector3.UP, yaw), point)
	body.scale = scale

func present(s: Dictionary, cmd: Dictionary, progress: float, fade: float) -> void:
	for site: int in sites: sites[site].visible = s.cards.get(site, {}).get("reserved", false)
	_pose(s, cmd, progress)
	var facts: Dictionary = s.receipt.get("facts", {})
	var h: Dictionary = s.cards.get(HOME, {}).duplicate()
	if not h.is_empty():
		h.receipt = s.receipt
		if h.stage == "cancelled": h.labor = 0
		if h.damaged: h.labor = 3
		if facts.site != HOME or facts.cause not in ["install", "commission"]: h.receipt = {"facts": {"labor_delta": 0}}
	clearing.cottage.present(h, clearing.people[202], fade, progress, cmd.get("kind") in ["work", "cancel"])
	shed.present(s.cards.get(SHED, {}), fade, facts.get("site") == SHED and facts.cause == "install")
	for id: String in clearing.logs: _place(clearing.logs[id], id, s)
