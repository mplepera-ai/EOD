extends Node3D
## Standalone playback. The same worker adapter and tick boundary drive headless
## runs. Only the pose between integer positions uses frame time.
const Run = preload("res://prototypes/eod_build/supply_run.gd")
const Workers = preload("res://prototypes/eod_build/supply_workers.gd")
const SECONDS_PER_TICK := 0.5

var _run: Run
var _view: Dictionary
var _order: Dictionary
var _elapsed := 0.0
var _paused := false
var _chapter := OS.get_cmdline_user_args()
@onready var camera: Camera3D = $Camera3D

func _ready() -> void:
	_reset()
	$Clearing.build(_view)
	var target := Vector3(5.1, 0, 1.45)
	camera.position = target + Vector3(-7, 15, 20)
	camera.look_at(target)
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var viewport := get_viewport().get_visible_rect().size
	if viewport.x <= 0: return
	camera.size = maxf(11.1, 17.3 * viewport.y / viewport.x)
	_present()

func _reset() -> void:
	_run = Run.new()
	_refresh()
	# Optional review start. Play the first chapter through the same tick
	# boundary, keeping its transactions, clocks and actors intact.
	if "--b2" in _chapter:
		while not _view.has("task") and not _order.is_empty():
			if not _advance(): return
	_elapsed = 0
	_paused = false

func _refresh() -> void:
	_view = _run.view()
	_order = {} if _view.phase == "done" and "--b1" in _chapter else Workers.order(_view)

func _advance() -> bool:
	var result := _run.step(_order)
	if not result.ok:
		push_error("Timber stopped at tick %d: %s" % [_view.tick, result.reason])
		_paused = true
		return false
	_refresh()
	return true

# Give short-lived receipts reading time. These are presentation holds only.
func _duration() -> float:
	if _view.phase == "done": return 2.5
	if _view.has("task") and _view.receipt.tick == _view.tick:
		if _view.receipt.facts.cause in ["missing_timber", "earliest_arrival", "deadline",
				"uncollected_load", "cargo_at_plot", "blocked_path", "cut_complete"]:
			return 2.0
	return SECONDS_PER_TICK

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo(): return
	match event.keycode:
		KEY_R: _reset()
		KEY_SPACE: _paused = not _paused
		_: return
	get_viewport().set_input_as_handled()
	_present()

func _process(delta: float) -> void:
	if _paused or (_order.is_empty() and _elapsed >= _duration()): return
	_elapsed += delta
	for i: int in 8:
		var seconds := _duration()
		if _elapsed < seconds or _order.is_empty(): break
		_elapsed -= seconds
		if not _advance(): break
	_present()

func _present() -> void:
	var fraction := minf(1.0, _elapsed / SECONDS_PER_TICK)
	$Clearing.present(_view, _order, fraction)
	$HUD/Strip.present(_view, $Clearing, camera, _paused, _order.is_empty())
