extends Control
## Only detached, committed facts are described here. The moving pin follows
## the cosmetic worker mesh and cannot signal arrival or transfer materials.
const Run = preload("res://prototypes/eod_build/supply_run.gd")
const INK := Color("15322ffc")
const CREAM := Color("fff4d9")
const GOLD := Color("ffd789")
const SOFT := Color("c3d8c7")
const CYAN := Color("94e3cf")
var regular: Font
var bold := FontVariation.new()
var state: Dictionary
var pins := {}
var paused := false
var finished := false
var inspect := false
var inspect_area := Rect2()

func _ready() -> void:
	regular = ThemeDB.fallback_font
	bold.base_font = regular
	bold.variation_embolden = 0.65

func present(s: Dictionary, clearing: Node3D, camera: Camera3D, stopped: bool, complete: bool, opened: bool) -> void:
	state = s
	paused = stopped
	finished = complete
	inspect = opened
	pins.tree = camera.unproject_position(clearing.source + Vector3.UP * (4.02 if s.trees[301].standing else 2.30))
	pins.plot = camera.unproject_position(clearing.plot + Vector3(-1.38, 0, 0.5))
	var worker: int = s.get("task", {}).get("owner", s.claim.get("worker", 0))
	if s.has("task"):
		pins.second = camera.unproject_position(clearing.metres(s.trees[302].pos) + Vector3(1.22, 0, 0.36))
	if s.phase == "blocked":
		var ahead: Vector3 = clearing.people[worker].root.position.lerp(clearing.plot, 0.33)
		pins.blocked = camera.unproject_position(ahead)
	if worker:
		pins.worker = camera.unproject_position(clearing.people[worker].root.position + Vector3.UP * (2.27 if worker == 201 and not s.has("task") else -0.25))
	queue_redraw()

func _box(rect: Rect2, color: Color, radius := 12) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.set_corner_radius_all(radius)
	draw_style_box(style, rect)

func _text(x: float, y: float, text: String, px: int, tint := CREAM, heavy := false, centered := false) -> void:
	var font: Font = bold if heavy else regular
	if centered: x -= font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, px).x / 2
	draw_string(font, Vector2(x, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, px, tint)

func _pin(pos: Vector2, caption: String, tint: Color, above := true) -> void:
	var w := bold.get_string_size(caption, HORIZONTAL_ALIGNMENT_LEFT, -1, 17).x + 28
	var center := pos + Vector2(0, -20 if above else 20)
	_box(Rect2(center - Vector2(w / 2, 17), Vector2(w, 34)), INK, 9)
	_text(center.x, center.y + 6, caption, 17, tint, true, true)
	draw_colored_polygon(PackedVector2Array([pos + Vector2(-7, -4 if above else 4),
		pos + Vector2(7, -4 if above else 4), pos + Vector2(0, 4 if above else -4)]), INK)

func _message() -> Array:
	if state.receipt.is_empty():
		if state.has("home"):
			return ["SHELTER PROPOSAL    /    HOUSEHOLD 101", "Plot 501 reserved", "A clear route reaches the door. The cottage needs six logs."]
		return ["FIRST OFFER", "Tree 301 is available", "The empty plot needs %d timber." % state.needed]
	var e: Dictionary = state.receipt
	var f: Dictionary = e.facts
	var actor: int = e.actors[0]
	var head := "RECEIPT %02d    /    TICK %02d" % [e.event_id, e.tick]
	var route := "Tree %d   →   Plot %d" % [f.source, f.site]
	match f.cause:
		"standing_tree":
			return [head, "Forester %d claimed tree %d" % [actor, f.source], route + "     ·     Walking to the trunk"]
		"to_tree", "at_tree":
			return [head, "Forester %d is cutting tree %d" % [actor, f.source], route + "     ·     %d of %d strokes" % [state.work, Run.CUT_WORK]]
		"cut_complete":
			return [head, "Forester %d felled tree %d" % [actor, f.source], route + "     ·     %d logs released" % f.logs.size()]
		"loose_timber":
			return [head, "Carrier %d reserved %d logs" % [actor, f.logs.size()], route + "     ·     Reserved logs remain at the stump"]
		"to_logs":
			return [head, "Carrier %d reached the logs" % actor, route + "     ·     Ready to lift the reserved load"]
		"reserved_at_source":
			return [head, "Carrier %d picked up %d logs" % [actor, f.cargo_delta], route + "     ·     Carrying " + " and ".join(f.logs)]
		"to_plot":
			return [head, "Carrier %d reached plot %d" % [actor, f.site], route + "     ·     Ready to unload"]
		"cargo_at_plot":
			return [head, "Carrier %d delivered %d logs" % [actor, -f.cargo_delta],
				route + "     ·     Arrival confirmed by receipt %02d" % e.parent_event_ids[0]]
	return [head, "No recorded explanation", route]

func _supply_message() -> Array:
	var e: Dictionary = state.receipt
	var f: Dictionary = e.facts
	var actor: int = e.actors[0] if not e.actors.is_empty() else 0
	var head := "RECEIPT %02d    /    TICK %02d" % [e.event_id, e.tick]
	var route := "Tree %d   →   Plot %d     ·     " % [f.source, f.site]
	match f.cause:
		"missing_timber":
			return [head, "The plot is short by %d logs" % f.shortfall, "One log remains at stump 301. Tree 302 can cover the gap."]
		"earliest_arrival":
			return [head, "%d won the claim for %s" % [actor, f.logs[0]], "Both workers bid. %d can arrive first. The other bid was refused." % actor]
		"missed_shift":
			return [head, "%d missed the shift" % actor, route + "The claim expires at tick %d." % f.claim.expiry]
		"deadline":
			return [head, "Claim %d expired" % f.claim.id, route + "The uncollected log is available again."]
		"uncollected_load":
			return [head, "%d took over from %d" % [actor, f.previous_claim.worker], route + "Waiting for a new claim."]
		"available_worker":
			if state.task.kind == "fell":
				return [head, "%d claimed tree %d" % [actor, f.source], route + "Walking to the trunk"]
			return [head, "%d reserved %s" % [actor, " and ".join(f.logs)], route + "Walking to the logs"]
		"at_source", "at_tree":
			if state.task.kind == "fell":
				return [head, "%d is cutting tree %d" % [actor, f.source], route + "%d of %d strokes" % [state.work - Run.CUT_WORK, Run.CUT_WORK]]
			return [head, "%d reached stump %d" % [actor, f.source], route + "Ready to lift the reserved load"]
		"cut_complete":
			return [head, "%d felled tree %d" % [actor, f.source], route + "Three new logs cover the shortage."]
		"collected_on_time", "route_reopened":
			return [head, "%d is carrying %s" % [actor, " and ".join(f.logs)], route + ("The route reopened." if f.cause == "route_reopened" else "Pickup confirmed")]
		"blocked_path":
			return [head, "Route blocked. %d keeps the load." % actor, route + "Still aboard     " + " and ".join(f.logs)]
		"at_plot":
			return [head, "%d reached plot %d" % [actor, f.site], route + "Ready to unload"]
		"cargo_at_plot":
			var title := "%d delivered %s" % [actor, " and ".join(f.logs)]
			if state.phase == "supplied":
				return [head, "Plot %d has all six logs" % f.site, title + " from tree %d. Tree 303 is still standing." % f.source]
			return [head, title, route + "Arrival confirmed by receipt %02d" % e.parent_event_ids[0]]
	return [head, "No recorded explanation", route]

func _task_card(y: float) -> void:
	var task: Dictionary = state.task
	var owner := "Unclaimed"
	if task.owner: owner = "Assigned to %d" % task.owner
	if state.carrier: owner = "Carrier %d" % state.carrier
	if state.phase == "reassign": owner = "Awaiting handoff"
	if state.phase == "supplied": owner = "Supply complete"
	var accent := GOLD if task.owner == 201 else CYAN
	var detail := "Task %d    /    Tick %d" % [task.task_id, state.tick]
	if state.phase == "missed":
		var left: int = state.claim.expiry - state.tick
		detail = "Claim expires in %d %s" % [left, "tick" if left == 1 else "ticks"]
	if state.phase == "blocked": detail = "Holding both logs"
	if state.phase == "supplied": detail = "No outstanding tasks"
	_box(Rect2(24, y, 263, 74), INK, 13)
	_text(44, y + 31, owner, 21, accent, true)
	_text(44, y + 56, detail, 16, SOFT)

func _draw() -> void:
	if state.is_empty(): return
	var scale_factor := minf(size.x / 1280.0, size.y / 720.0)
	if scale_factor <= 0: return
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * scale_factor)
	var w := size.x / scale_factor
	var y := size.y / scale_factor - 146
	_box(Rect2(24, 24, 263, 78), INK, 15)
	# End grain and bark, matching the carried logs.
	for pair: Array in [[21, GOLD], [16, INK], [14, GOLD], [9, INK], [7, GOLD]]:
		draw_circle(Vector2(62, 63), pair[0], pair[1], true, -1, true)
	draw_line(Vector2(62, 63), Vector2(79, 48), INK, 3, true)
	var supply := state.has("task")
	var home: Dictionary = state.get("home", {})
	var building: bool = not home.is_empty() and not home.supplying
	_text(99, 58, "First home" if building else ("Site supply" if supply else "First timber"), 26, CREAM, true)
	_text(99, 82, ("B3" if building else ("B2" if supply else "B1")) + "   /   Scripted workers", 15, SOFT)
	var keys := "R   Replay" if finished else ("SPACE   Resume      R   Replay" if paused else "SPACE   Pause      R   Replay")
	var width := regular.get_string_size(keys, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 34
	_box(Rect2(w - width - 24, 24, width, 44), INK, 11)
	_text(w - width - 7, 52, keys, 16)
	inspect_area = Rect2()
	if not home.is_empty():
		var left := w - width - 188 if building else 658.0
		var span := 152.0 if building else 128.0
		inspect_area = Rect2(Vector2(left, 24) * scale_factor, Vector2(span, 44) * scale_factor)
		_box(Rect2(left, 24, span, 44), INK, 11)
		_text(left + span / 2, 52, "I   Close card" if inspect else "I   Inspect", 16, CYAN, true, true)
		if building:
			_building(home, w, y)
			if inspect: _inspection(home, w)
			return
		_box(Rect2(303, 24, 343, 44), INK, 11)
		_text(474, 52, "Household %d needs one shelter place" % home.household, 16, GOLD, true, true)
	var first := Run.source_pieces(state, 301).size()
	var tree_text := "Tree 301" if state.trees[301].standing else "Stump 301   ·   %d loose" % first
	if supply:
		_task_card(112)
		var second: Vector2 = pins.second / scale_factor
		var name_tag := "Tree 302" if state.trees[302].standing else "302   ·   %d loose" % (state.loose.size() - first)
		_pin(second + Vector2(56, 0), name_tag, GOLD)
	if state.phase == "blocked":
		var barrier: Vector2 = pins.blocked / scale_factor
		draw_circle(barrier, 22, INK, true, -1, true)
		draw_circle(barrier, 18, Color("cd5439"), true, -1, true)
		draw_line(barrier - Vector2(11, 0), barrier + Vector2(11, 0), CREAM, 6, true)
	var tree: Vector2 = pins.tree / scale_factor
	tree.y = maxf(52, tree.y)
	_pin(tree, tree_text, GOLD)
	var left: Vector2 = pins.plot / scale_factor
	_box(Rect2(left - Vector2(217, 17), Vector2(204, 34)), INK, 9)
	draw_colored_polygon(PackedVector2Array([left - Vector2(14, 7), left - Vector2(14, -7), left - Vector2(5, 0)]), INK)
	_text(left.x - 115, left.y + 6, "Plot 501   ·   %d needed" % (state.needed - state.delivered.size()), 17, CREAM, true, true)
	var id: int = state.get("task", {}).get("owner", state.claim.get("worker", 0))
	if id:
		_pin(pins.worker / scale_factor, str(id), GOLD if id == 201 else CYAN, id == 201 and not supply)
	_box(Rect2(24, y, w - 48, 122), INK, 16)
	var info := _supply_message() if supply else _message()
	_text(51, y + 30, info[0], 15, GOLD, true)
	_text(50, y + 67, info[1], 27, CREAM, true)
	_text(51, y + 98, info[2], 17, SOFT)
	var split := w - 620
	draw_line(Vector2(split, y + 20), Vector2(split, y + 102), Color("49625a"), 1.5)
	var values := [str(state.loose.size()), str(state.reserved.size()), str(state.cargo.size()),
		"%d / %d" % [state.delivered.size(), state.needed]]
	for i: int in 4:
		var x := split + 76 + i * 146
		_text(x, y + 44, ["At source", "Reserved", "Carried", "Delivered"][i], 17, SOFT, false, true)
		_text(x, y + 86, values[i], 32, [CREAM, GOLD, CYAN, CREAM][i], true, true)
	if inspect: _inspection(home, w)

func _explanation(h: Dictionary) -> Array:
	match h.reason:
		"approach": return ["Clearing the footprint", "The delivery crew is making room for the frame."]
		"occupied": return ["Household %d is home" % h.household, "One shelter place granted. No shortage remains."]
		"no_shortfall": return ["No shelter needed", "The household has enough space. No plot was claimed."]
		"service_route": return ["Service route protected", "The footprint crosses the lane. No plot was claimed."]
		"reserved_cell": return ["Plot already reserved", "Another project owns part of this footprint."]
		"occupied_cell": return ["Site already occupied", "An occupied cell lies inside this footprint."]
		"no_access": return ["No route to the door", "The entrance is cut off from the service lane."]
		"entrance_blocked":
			return ["Entrance blocked", "The roof is finished. Clear the entrance before moving in." if h.labor else "The doorway must be free before the plot can be claimed."]
		"labor_paused": return ["Work paused", "Builder 202 is unavailable. The remaining logs stay on site."]
		"awaiting_timber":
			return ["Waiting for timber", "%s needs %d logs. %d on site, %d more to deliver." % [h.next.capitalize(), h.next_cost, h.on_site, h.missing]]
		"supplying": return ["Supplying the site", "Timber is still being gathered for the household."]
		"ready":
			if h.next == "occupied": return ["Roof complete", "Builder 202 is checking the entrance before move-in."]
			return ["Building the " + h.next, "Builder 202   ·   Next step uses %d logs and one work unit." % h.next_cost]
	return ["Work deferred", "Waiting for access and an available builder."]

func _building(h: Dictionary, w: float, y: float) -> void:
	var title := "Plot %d" % h.site
	_box(Rect2(24, 116, 263, 253), INK, 15)
	_text(46, 149, title + "   /   Cottage", 19, CREAM, true)
	var names := ["Footprint", "Frame", "Walls", "Roof", "Occupied"]
	for i: int in names.size():
		var done: bool = h.reserved_cells > 0 and h.stage not in ["idle", "proposed"] and i <= h.labor
		var next: bool = names[i].to_lower() == h.next
		var color := CYAN if done else (GOLD if next else SOFT)
		var p := Vector2(54, 185 + 37 * i)
		if i < names.size() - 1: draw_line(p, p + Vector2(0, 37), Color("527569"), 2)
		draw_circle(p, 7, color, true, -1, true)
		if not done: draw_circle(p, 4, INK, true, -1, true)
		_text(75, p.y + 6, names[i], 18, color, done or next)
		if done and i == h.labor: _text(208, p.y + 5, "NOW", 14, CYAN, true)
	_box(Rect2(24, y, w - 48, 122), INK, 16)
	var info := _explanation(h)
	var header := "HOUSEHOLD %d    /    TICK %d" % [h.household, h.tick]
	if not h.receipt.is_empty(): header += "    /    HOME RECEIPT %02d" % h.receipt.event_id
	_text(51, y + 30, header, 15, GOLD, true)
	_text(50, y + 67, info[0], 27, CREAM, true)
	_text(51, y + 98, info[1], 17, SOFT)
	var split := w - 620
	draw_line(Vector2(split, y + 20), Vector2(split, y + 102), Color("49625a"), 1.5)
	var values := [str(h.on_site), "%d / %d" % [h.installed, h.required],
		"%d / %d" % [h.labor, h.required_labor], str(h.shortfall)]
	for i: int in 4:
		var x := split + 76 + i * 146
		_text(x, y + 44, ["At plot", "Installed", "Work", "Shelter gap"][i], 17, SOFT, false, true)
		_text(x, y + 86, values[i], 32, [CREAM, GOLD, CREAM, CYAN][i], true, true)

func _inspection(h: Dictionary, w: float) -> void:
	var x := w - 328
	_box(Rect2(x, 84, 304, 364), INK, 15)
	_text(x + 21, 118, "Household %d" % h.household, 22, CREAM, true)
	_text(x + 21, 148, _explanation(h)[0], 17, GOLD, true)
	_text(x + 21, 177, "Shelter added     %d" % h.shelter, 17, SOFT)
	_text(x + 21, 203, "Still to deliver     %d" % h.missing, 17, SOFT)
	_text(x + 21, 229, "Work remaining     %d" % (h.required_labor - h.labor), 17, SOFT)
	for i: int in 2:
		var pieces: Array = h.stock if i == 0 else h.used
		var line := 264 + i * 88
		_text(x + 21, line, "Timber on site" if i == 0 else "Installed timber", 16, CYAN, true)
		_text(x + 21, line + 26, "None" if pieces.is_empty() else "   ·   ".join(pieces.slice(0, 3)), 17)
		if pieces.size() > 3: _text(x + 21, line + 50, "   ·   ".join(pieces.slice(3)), 17)
