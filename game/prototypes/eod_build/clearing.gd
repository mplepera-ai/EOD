extends Node3D
## Worksite graybox assembled with the existing Valley primitive helpers.
## All transforms are cosmetic. Only the detached view decides who has a log.
const Valley = preload("res://preview/valley.gd")
const Cottage = preload("res://prototypes/eod_build/cottage.gd")
var cottage := Cottage.new()
var pegs: Node3D
var parts := Valley.new()
var crown: Node3D
var stump: Node3D
var trees := {}
var people := {}
var logs := {}
var source: Vector3
var plot: Vector3

static func metres(cm: Vector2i) -> Vector3:
	return Vector3(cm.x, 0, cm.y) / 100.0

func _group(parent: Node3D, pos: Vector3) -> Node3D:
	var group := Node3D.new()
	parent.add_child(group)
	group.position = pos
	return group

func build(s: Dictionary) -> void:
	add_child(parts)
	parts.set_process(false)
	source = metres(s.trees[301].pos)
	plot = metres(s.plot)
	_meadow()
	_footprint()
	for id: int in [301, 302, 303]:
		_tree(metres(s.trees[id].pos), id)
	crown = trees[301].crown
	stump = trees[301].stump
	for id: int in [201, 202]:
		people[id] = _worker(id == 201)
	add_child(cottage)
	cottage.build(parts, plot, people[202].arms[1])
	for id: int in [301, 302]:
		for i: int in s.trees[id].yield:
			logs["%d-%d" % [id, i + 1]] = _log(logs.size())

func _meadow() -> void:
	parts.box(self, Vector3(94, 0.2, 80), Vector3(4, -0.1, 1), "87b16a")
	# A stream borders the far side of the clearing. No scenery is stock.
	for i: int in range(-8, 20):
		var bank := Vector3(i, 0.002, -5.9 + 0.52 * cos(i * 0.8))
		parts.round_part(self, bank, 2.75, 2.75, 0.018, "d8c585", 10)
		parts.round_part(self, bank + Vector3.UP * 0.014, 2.46, 2.46, 0.016, "62b8ac", 10)
		parts.round_part(self, bank + Vector3.UP * 0.030, 2.02, 2.02, 0.016, "388ea0", 10)
		parts.box(self, Vector3(0.38 + 0.19 * cos(i), 0.012, 0.045), bank + Vector3(0, 0.05, sin(i * 2.1) * 1.7), "97d8c3")
	# The strip follows the access lane. Two colors keep the edges irregular.
	for i: int in 24:
		var p := Vector3(1.6, 0.014, 4.2).lerp(Vector3(8.8, 0.014, 1), i / 23.0)
		p.z += sin(i * 0.55) * 0.10
		var width := 0.64 + 0.07 * sin(i * 1.94)
		parts.round_part(self, p, width, width, 0.016, "b8ae70", 8)
		parts.round_part(self, p + Vector3.UP * 0.009, width * 0.76, width * 0.76, 0.016, "d7b980", 8)
		if i % 2 == 1:
			parts.round_part(self, p + Vector3(0, 0.024, cos(i * 2.7) * 0.33), 0.088, 0.08, 0.02, "bda571", 5)
	for i: int in 98:
		var p := Vector3(5.0 + 10.0 * sin(5.23 * i), 0, 2.8 + 6.3 * cos(1.64 * i))
		if p.z < -2.85 or (p.x > -0.6 and p.x < 10.5 and p.z > -1.4 and p.z < 1.45): continue
		if absf(p.z - 4.9 + 0.45 * p.x) < 1.12 or p.distance_to(plot) < 2.05: continue
		var radius := 0.44 + 0.26 * cos(i)
		parts.round_part(self, p, radius, radius, 0.009, "77a462" if i % 2 else "96b967", 7)
		for j: int in 3:
			var blade := p + Vector3(0.12 * j, 0.13, sin(j * 34 + i) * 0.1)
			parts.round_part(self, blade, 0.075, 0.0, 0.26 + j * 0.055, "668f4c", 4).rotation.z = (1 - j) * 0.6
		if i % 4 == 0:
			parts.round_part(self, p + Vector3.UP * 0.32, 0.09, 0.065, 0.12, "ffda74", 6)
	for i: int in 22:
		var p := Vector3(-3 + i * 0.76, 0, -3.25 + sin(i * 2.39) * 0.43)
		_rock(p, 0.18 + (i % 5) * 0.11)
	for p: Vector3 in [Vector3(-2, 0, 1.4), Vector3(4, 0, 7.2), Vector3(8.4, 0, 6), Vector3(12, 0, 0)]:
		_rock(p, 0.87)
		_rock(p + Vector3(0.74, 0, -0.6), 0.47)
		_rock(p + Vector3(-0.7, 0, 0.39), 0.31)

func _rock(p: Vector3, radius: float) -> void:
	var rock := parts.round_part(self, p, radius, radius * 0.68, radius * 1.36, "778684", 6)
	rock.rotation = Vector3(0.19, p.x, 0.3 * sin(p.x))
	rock.scale.z = 0.82

func _footprint() -> void:
	var base := _group(self, plot)
	pegs = base
	parts.box(base, Vector3(2.76, 0.05, 2.35), Vector3.UP * 0.02, "ba996b")
	for side: int in [-1, 1]:
		parts.box(base, Vector3(2.7, 0.018, 0.054), Vector3(0, 0.055, side * 1.1), "fff0bf")
		parts.box(base, Vector3(0.05, 0.018, 2.24), Vector3(1.3 * side, 0.055, 0), "fff0bf")
		for z: int in [-1, 1]:
			var peg := Vector3(side * 1.3, 0.2, z * 1.1)
			parts.box(base, Vector3(0.12, 0.4, 0.12), peg, "815539")
			parts.box(base, Vector3(0.13, 0.12, 0.13), peg + Vector3.UP * 0.14, "ffde87")

func _tree(p: Vector3, id: int) -> void:
	var root := _group(self, p)
	var top := _group(root, Vector3.UP * 0.42)
	parts.round_part(root, Vector3.UP * 0.21, 0.44, 0.31, 0.42, "795036")
	parts.round_part(top, Vector3.UP * 0.95, 0.31, 0.20, 1.9, "825133")
	for i: int in 3:
		var tint: String = ["22584c", "33755b", "52905a"][i]
		var radius := 1.01 - 0.18 * i
		var layer := parts.round_part(top, Vector3.UP * (1.92 + 0.45 * i), radius, 0.04, 1.26, tint, 8)
		layer.rotation.y = 0.44 * i
	if id != 303:
		parts.round_part(top, Vector3.UP * 0.27, 0.31, 0.30, 0.11, "ffd576")
		var cut := _group(root, Vector3.UP * 0.42)
		trees[id] = {"crown": top, "stump": cut}
		parts.round_part(cut, Vector3.ZERO, 0.28, 0.28, 0.025, "ffd28a")
		parts.round_part(cut, Vector3.UP * 0.015, 0.15, 0.15, 0.02, "d79855")

func _log(i: int) -> Node3D:
	var body := _group(self, Vector3.ZERO)
	parts.round_part(body, Vector3.ZERO, 0.18, 0.18, 1.5, "8b4b2c", 9).rotation.z = PI / 2
	for side: int in [-1, 1]:
		var cap := Vector3.RIGHT * 0.76 * side
		parts.round_part(body, cap, 0.15, 0.15, 0.024, "ffdb92", 9).rotation.z = PI / 2
		parts.round_part(body, cap * 1.02, 0.07, 0.07, 0.018, "cf803e", 9).rotation.z = PI / 2
		var band: String = ["ffcd57", "fff0c8", "65c9bc", "df7256", "9cd17f", "9bbff8"][i]
		parts.round_part(body, cap * 0.64, 0.187, 0.187, 0.075, band, 9).rotation.z = PI / 2
	return body

func _worker(forester: bool) -> Dictionary:
	var root := _group(self, Vector3.ZERO)
	var body := _group(root, Vector3.ZERO)
	var cloth := "bf5028" if forester else "176d80"
	var trim := "ffad46" if forester else "66d6cd"
	var skin := "c98253" if forester else "a86a45"
	parts.round_part(body, Vector3.UP * 0.84, 0.32, 0.26, 0.62, cloth)
	parts.round_part(body, Vector3.UP * 0.68, 0.32, 0.32, 0.095, "513932")
	parts.round_part(body, Vector3.UP * 1.15, 0.29, 0.31, 0.13, trim)
	parts.round_part(body, Vector3.UP * 1.43, 0.30, 0.34, 0.47, skin)
	parts.round_part(body, Vector3.UP * 1.66, 0.35, 0.26, 0.24, "493731")
	parts.round_part(body, Vector3.UP * 1.79, 0.36, 0.23, 0.24, cloth)
	var brim := 0.49 if forester else 0.38
	parts.round_part(body, Vector3.UP * 1.71, brim, brim, 0.085, trim, 10)
	var legs := []
	var arms := []
	for side: int in [-1, 1]:
		parts.box(body, Vector3(0.045, 0.056, 0.05), Vector3(side * 0.12, 1.46, 0.29), "322a2a")
		var leg := _group(body, Vector3(side * 0.15, 0.58, 0))
		parts.round_part(leg, Vector3.DOWN * 0.22, 0.11, 0.14, 0.45, "394854")
		parts.box(leg, Vector3(0.22, 0.18, 0.34), Vector3(0, -0.46, 0.04), "573c34")
		legs.append(leg)
		var arm := _group(body, Vector3(side * 0.32, 1.05, 0))
		parts.round_part(arm, Vector3.DOWN * 0.19, 0.10, 0.13, 0.40, cloth)
		parts.round_part(arm, Vector3.DOWN * 0.46, 0.093, 0.10, 0.19, skin)
		arms.append(arm)
	var tool: Node3D
	if forester:
		tool = _group(arms[0], Vector3.DOWN * 0.47)
		tool.rotation.x = 0.68
		parts.box(tool, Vector3(0.07, 0.075, 0.97), Vector3(0, 0, 0.29), "855229")
		parts.box(tool, Vector3(0.12, 0.33, 0.22), Vector3(0, -0.06, 0.69), "63777e")
		parts.box(tool, Vector3(0.13, 0.07, 0.27), Vector3(0, -0.22, 0.69), "e4eddd")
	return {"root": root, "body": body, "legs": legs, "arms": arms, "tool": tool}

func _pose(r: Dictionary, s: Dictionary, id: int, cmd: Dictionary, fraction: float) -> void:
	var root: Node3D = r.root
	var start := metres(s.workers[id].pos)
	var moving: bool = cmd.get("kind") == "move" and cmd.worker == id
	var goal := metres(cmd.pos) if moving else start
	if s.has("next_positions") and s.next_positions.has(id):
		goal = metres(s.next_positions[id])
		moving = goal != start
	var carrying: bool = s.carrier == id
	var cutting: bool = id == 201 and s.phase == "cut"
	root.position = start.lerp(goal, fraction)
	var task: Dictionary = s.get("task", {})
	var stand := metres(s.trees[task.get("source", 301)].pos)
	var felling: bool = id == 201 and task.get("kind", "fell") == "fell"
	var focus := stand if felling else stand + Vector3(0.54, 0, 1.45)
	if s.phase == "open" and id == 201: focus = start + Vector3.BACK
	if id == 201: r.tool.visible = felling
	var transfer: bool = not s.receipt.is_empty() and _current(s) and id in s.receipt.actors
	var unloading: bool = carrying and s.phase == "unload"
	var delivered: bool = transfer and s.receipt.event_type == "timber.deliver"
	if (carrying and not moving) or delivered or s.phase in ["done", "supplied"] or (s.has("home") and not s.home.supplying and id == 202): focus = plot
	var heading := goal - start if moving else focus - start
	root.rotation.y = atan2(heading.x, heading.z)
	if carrying and s.receipt.event_type == "timber.pickup" and s.tick == s.receipt.tick:
		var facing := focus - start
		root.rotation.y = lerp_angle(atan2(facing.x, facing.z), root.rotation.y, smoothstep(0, 0.92, fraction))
	var stride := sin((s.tick + fraction) * PI) if moving else 0.0
	var bend := 0.0
	if unloading or (s.phase == "load" and s.claim.worker == id):
		bend = smoothstep(0.1, 1.0, fraction)
	elif transfer and (delivered or s.receipt.event_type == "timber.pickup"):
		bend = 1.0 - smoothstep(0.0, 0.75, fraction)
	r.body.rotation.x = 0.38 * bend
	r.body.position.y = absf(stride) * 0.072 - 0.09 * bend
	for i: int in 2:
		var swing := stride * (0.58 if i == 0 else -0.58)
		r.legs[i].rotation.x = swing
		r.arms[i].rotation = Vector3(-1.2 if carrying else -swing * 0.7 - 1.2 * bend, 0, 0)
	if cutting:
		var arc := sin(minf(1.0, fraction / 0.91) * PI)
		r.arms[0].rotation = Vector3(-0.58 - 1.65 * arc, -0.22, 0)
		r.arms[1].rotation.x = -0.58 - 0.75 * arc
	elif felling:
		r.arms[0].rotation = Vector3(-0.47 - stride * 0.16, 0, 0)
		if not s.trees[task.get("source", 301)].standing:
			r.arms[0].rotation = Vector3(0, -1.35, 0)

func _hand(worker: int, offset: int) -> Transform3D:
	return people[worker].body.global_transform.translated_local(Vector3(0, 1.04 + 0.37 * offset, 0.53))

static func _current(s: Dictionary) -> bool:
	return not s.receipt.is_empty() and s.receipt.tick == s.get("home", {}).get("tick", s.tick)

func present(s: Dictionary, cmd: Dictionary, fraction: float, labor_fraction: float) -> void:
	var current := _current(s)
	var h: Dictionary = s.get("home", {})
	pegs.visible = h.is_empty() or h.stage not in ["idle", "proposed"]
	var felled: int = s.receipt.facts.source if current and s.receipt.event_type == "timber.harvest" else 0
	for id: int in trees:
		var top: Node3D = trees[id].crown
		var just_cut := id == felled
		top.visible = s.trees[id].standing or just_cut
		trees[id].stump.visible = not s.trees[id].standing
		# The committed harvest starts a short fall away from both workers.
		var strokes := clampi(s.work - (3 if id == 302 else 0), 0, 3)
		top.rotation.z = -0.025 * strokes - (1.68 * fraction * fraction if just_cut else 0.0)
		top.scale = Vector3.ONE * (1.0 - smoothstep(0.75, 1, fraction) if just_cut else 1.0)
	for id: int in [201, 202]:
		_pose(people[id], s, id, cmd, fraction)
	cottage.present(h, people[202], fraction, labor_fraction, cmd.get("kind") == "build")
	for piece: String in logs:
		var body: Node3D = logs[piece]
		var id := int(piece.left(3))
		body.visible = not s.trees[id].standing
		body.scale = Vector3.ONE
		if not h.is_empty() and piece in h.used:
			# Reuse these exact banded meshes in the cottage's front sill.
			var index: int = h.used.find(piece)
			var x := 0.67 if index % 2 else -0.67
			body.transform = Transform3D(Basis.IDENTITY, plot + Vector3(x, 0.13 + floori(index / 2.0) * 0.135, 0.76))
			body.scale = Vector3(0.41, 0.37, 0.46)
		elif not h.is_empty() and h.labor > 0 and piece in h.stock:
			var slot: int = h.stock.find(piece)
			body.transform = Transform3D(Basis(Vector3.UP, PI / 2),
				plot + Vector3(-1.53 - (slot % 2) * 0.39, 0.22 + floori(slot / 2.0) * 0.37, 0))
		elif piece in s.cargo:
			body.global_transform = _hand(s.carrier, s.cargo.find(piece))
		elif piece in s.delivered:
			var slot: int = s.delivered.find(piece)
			var layer := floori(slot / 2.0)
			var stack := plot + Vector3(0, 0.24 + 0.37 * layer, -0.22 + (slot % 2) * 0.44)
			body.global_transform = Transform3D(Basis.IDENTITY, stack)
			if current and s.receipt.event_type == "timber.deliver" and piece in s.receipt.facts.logs:
				var hand := _hand(s.receipt.actors[0], s.receipt.facts.logs.find(piece))
				body.global_transform = hand.interpolate_with(body.global_transform, smoothstep(0, 0.6, fraction))
		elif piece in s.loose:
			var slot := int(piece.right(1)) - 1
			body.rotation = Vector3.ZERO
			body.position = metres(s.trees[id].pos) + Vector3(0.54, 0.23, 1.66 - 0.41 * slot)
			if id == felled:
				body.position.y += 0.15 * absf(sin(2 * PI * fraction)) * (1 - fraction)
