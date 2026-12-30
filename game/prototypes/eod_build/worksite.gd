extends Node3D
## Standalone playback. The same worker adapter and tick boundary drive headless
## runs. Only the pose between integer positions uses frame time.
const Run = preload("res://prototypes/eod_build/supply_run.gd")
const Workers = preload("res://prototypes/eod_build/supply_workers.gd")
const Cottage = preload("res://prototypes/eod_build/cottage_run.gd")
const SECONDS_PER_TICK := 0.5

var _run: Run
var _home: Cottage
var _inspect := false
var _building_time := 0.0
var _view: Dictionary
var _order: Dictionary
var _elapsed := 0.0
var _paused := false
var _chapter := OS.get_cmdline_user_args()
@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	for arg: String in _chapter:
		if arg == "--b5" or arg.begins_with("--b5-"):
			var study := preload("res://prototypes/eod_build/temple_playback.gd").new()
			study.profile = "hall" if arg == "--b5" else arg.trim_prefix("--b5-")
			if study.profile not in study.Crew.Fixtures.EXAMPLES:
				push_error("Unknown B5 scenario")
				study.profile = "hall"
			set_process(false)
			set_process_unhandled_input(false)
			set_process_unhandled_key_input(false)
			study.name = "Temple"
			add_child(study)
			return
		if arg == "--b4" or arg.begins_with("--b4-"):
			var demo := preload("res://prototypes/eod_build/yard_playback.gd").new()
			demo.profile = "six" if arg == "--b4" else arg.trim_prefix("--b4-")
			if demo.profile not in demo.Crew.SCENARIOS:
				push_error("Unknown B4 scenario")
				demo.profile = "six"
			set_process(false)
			set_process_unhandled_input(false)
			set_process_unhandled_key_input(false)
			demo.name = "Yard"
			add_child(demo)
			return
	_reset()
	$Clearing.build(_view)
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var viewport := get_viewport().get_visible_rect().size
	if viewport.x <= 0: return
	_present()

func _camera() -> void:
	var viewport := get_viewport().get_visible_rect().size
	if viewport.x <= 0: return
	var blend := smoothstep(0.0, 2.0, _building_time)
	var target := Vector3(5.1, 0, 1.45).lerp(Vector3(2.55, 0.78, 4.0), blend)
	camera.position = target + Vector3(-7, 15, 20).lerp(Vector3(11, 12, 20), blend)
	camera.look_at(target)
	camera.size = maxf(lerpf(11.1, 6.9, blend), lerpf(17.3, 11.0, blend) * viewport.y / viewport.x)

func _reset() -> void:
	_home = null
	_inspect = false
	_building_time = 0.0
	if "--b1" in _chapter or "--b2" in _chapter:
		_run = Run.new()
	else:
		var profile := "normal"
		for option: String in ["no_timber", "five", "zero_need", "paused", "blocked", "no_access",
				"occupied_cell", "reserved_cell", "service_route", "closed_door"]:
			if "--" + option.replace("_", "-") in _chapter: profile = option
		_home = Cottage.new(profile)
		_run = _home.timber
	_refresh()
	if _home and not _view.home.supplying: _building_time = 2.0
	# Optional review start. Play the first chapter through the same tick
	# boundary, keeping its transactions, clocks and actors intact.
	if "--b2" in _chapter:
		while not _view.has("task") and not _order.is_empty():
			if not _advance(): return
	_elapsed = 0
	_paused = false

func _refresh() -> void:
	if _home:
		_view = _home.view()
		_order = Cottage.Crew.order(_view)
	else:
		_view = _run.view()
		_order = {} if _view.phase == "done" and "--b1" in _chapter else Workers.order(_view)

func _advance() -> bool:
	var result := _home.step(_order) if _home else _run.step(_order)
	if not result.ok:
		push_error("Worksite stopped at tick %d: %s" % [_view.tick, result.reason])
		_paused = true
		return false
	_refresh()
	return true

# Give short-lived receipts reading time. These are presentation holds only.
func _duration() -> float:
	if _home and not _view.home.supplying:
		return SECONDS_PER_TICK if _view.home.reason == "approach" else 3.0
	if _view.phase == "done": return 2.5
	if _view.has("task") and _view.receipt.tick == _view.tick:
		if _view.receipt.facts.cause in ["missing_timber", "earliest_arrival", "deadline",
				"uncollected_load", "cargo_at_plot", "blocked_path", "cut_complete"]:
			return 2.0
	return SECONDS_PER_TICK

func _unhandled_input(event: InputEvent) -> void:
	if not _home: return
	if (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT) or event is InputEventScreenTouch:
		if event.pressed and $HUD/Strip.inspect_area.has_point(event.position):
			_inspect = not _inspect
			get_viewport().set_input_as_handled()
			_present()

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo(): return
	match event.keycode:
		KEY_R: _reset()
		KEY_I:
			if not _home: return
			_inspect = not _inspect
		KEY_SPACE: _paused = not _paused
		_: return
	get_viewport().set_input_as_handled()
	_present()

func _process(delta: float) -> void:
	if _paused or (_order.is_empty() and _elapsed >= _duration()): return
	if _home and not _view.home.supplying: _building_time += delta
	_elapsed += delta
	for i: int in 8:
		var seconds := _duration()
		if _elapsed < seconds or _order.is_empty(): break
		_elapsed -= seconds
		if not _advance(): break
	_present()

func _present() -> void:
	_camera()
	var fraction := minf(1.0, _elapsed / SECONDS_PER_TICK)
	$Clearing.present(_view, _order, fraction, minf(1.0, _elapsed / _duration()))
	$HUD/Strip.present(_view, $Clearing, camera, _paused, _order.is_empty(), _inspect)
