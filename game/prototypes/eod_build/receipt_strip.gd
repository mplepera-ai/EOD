extends Control
## Only detached, committed facts are described here. The moving pin follows
## the cosmetic worker mesh and cannot signal arrival or transfer materials.
const Run = preload("res://prototypes/eod_build/timber_run.gd")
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

func _ready() -> void:
	regular = ThemeDB.fallback_font
	bold.base_font = regular
	bold.variation_embolden = 0.65

func present(s: Dictionary, clearing: Node3D, camera: Camera3D, stopped: bool) -> void:
	state = s
	paused = stopped
	pins.tree = camera.unproject_position(clearing.source + Vector3.UP * (4.02 if s.trees[301].standing else 2.30))
	pins.plot = camera.unproject_position(clearing.plot + Vector3(-1.38, 0, 0.5))
	var worker: int = s.claim.get("worker", 0)
	if worker:
		pins.worker = camera.unproject_position(clearing.people[worker].root.position + Vector3.UP * (2.27 if worker == 201 else -0.25))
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
	_text(99, 58, "First timber", 26, CREAM, true)
	_text(99, 82, "B1   /   Scripted workers", 15, SOFT)
	var done: bool = state.phase == "done"
	var keys := "R   Replay" if done else ("SPACE   Resume      R   Replay" if paused else "SPACE   Pause      R   Replay")
	var width := regular.get_string_size(keys, HORIZONTAL_ALIGNMENT_LEFT, -1, 16).x + 34
	_box(Rect2(w - width - 24, 24, width, 44), INK, 11)
	_text(w - width - 7, 52, keys, 16)
	var tree_text := "Tree 301" if state.trees[301].standing else "Stump 301   ·   %d loose" % state.loose.size()
	var tree: Vector2 = pins.tree / scale_factor
	tree.y = maxf(52, tree.y)
	_pin(tree, tree_text, GOLD)
	var left: Vector2 = pins.plot / scale_factor
	_box(Rect2(left - Vector2(217, 17), Vector2(204, 34)), INK, 9)
	draw_colored_polygon(PackedVector2Array([left - Vector2(14, 7), left - Vector2(14, -7), left - Vector2(5, 0)]), INK)
	_text(left.x - 115, left.y + 6, "Plot 501   ·   %d needed" % (state.needed - state.delivered.size()), 17, CREAM, true, true)
	if not state.claim.is_empty():
		var id: int = state.claim.worker
		_pin(pins.worker / scale_factor, str(id), GOLD if id == 201 else CYAN, id == 201)
	_box(Rect2(24, y, w - 48, 122), INK, 16)
	var info := _message()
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
