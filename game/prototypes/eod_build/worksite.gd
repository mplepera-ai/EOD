extends Node3D
## Standalone playback. The same worker adapter and tick boundary drive headless
## runs. Only the pose between integer positions uses frame time.
const Run = preload("res://prototypes/eod_build/timber_run.gd")
const Workers = preload("res://prototypes/eod_build/scripted_workers.gd")
const SECONDS_PER_TICK := 0.5

var _run: Run
var _view: Dictionary
var _order: Dictionary
var _elapsed := 0.0
var _paused := false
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
	_view = _run.view()
	_order = Workers.order(_view)
	_elapsed = 0
	_paused = false

func _unhandled_key_input(event: InputEvent) -> void:
	if not event.is_pressed() or event.is_echo(): return
	match event.keycode:
		KEY_R: _reset()
		KEY_SPACE: _paused = not _paused
		_: return
	get_viewport().set_input_as_handled()
	_present()

func _process(delta: float) -> void:
	if _paused or (_order.is_empty() and _elapsed >= SECONDS_PER_TICK): return
	_elapsed += delta
	for i: int in 8:
		if _elapsed < SECONDS_PER_TICK or _order.is_empty(): break
		var result := _run.step(_order)
		if not result.ok:
			push_error("B1 stopped at tick %d: %s" % [_view.tick, result.reason])
			_paused = true
			break
		_elapsed -= SECONDS_PER_TICK
		_view = _run.view()
		_order = Workers.order(_view)
	_present()

func _present() -> void:
	var fraction := minf(1.0, _elapsed / SECONDS_PER_TICK)
	$Clearing.present(_view, _order, fraction)
	$HUD/Strip.present(_view, $Clearing, camera, _paused)
