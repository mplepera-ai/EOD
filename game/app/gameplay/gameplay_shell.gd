extends RefCounted
## Application coordinator; frame/input adaptation lives in the production scene host.
const Builder = preload("res://presentation/read_models/world_view_builder.gd")
const Inspection = preload("res://presentation/read_models/inspection_view_builder.gd")
const Runner = preload("res://app/gameplay/simulation_runner.gd")
var _session: RefCounted
var _world: Node3D
var _selection: RefCounted
var _camera: RefCounted
var _completed: Dictionary = {}
var runner: RefCounted
var last_error: String = ""

func _init(session: RefCounted, world: Node3D, selection: RefCounted, camera: RefCounted) -> void:
	_session = session
	_world = world
	_selection = selection
	_camera = camera
	runner = Runner.new(_session.advance_time)
	refresh()

func refresh() -> bool:
	var snapshot: Dictionary = _session.display_state()
	var view: RefCounted = Builder.build(snapshot)
	var result: Dictionary = _world.apply_view(view)
	if not result.ok:
		last_error = str(result.get("error", "Presentation refresh failed"))
		return false
	_completed = snapshot
	_selection.apply_view(view)
	_camera.configure(view.snapshot().island)
	last_error = ""
	return true

func step(elapsed: float) -> int:
	var count: int = runner.step(elapsed)
	if count > 0 and not refresh(): runner.set_speed("Pause")
	return count

func inspection() -> RefCounted:
	if _completed.is_empty(): return preload("res://presentation/read_models/inspection_view_state.gd").new()
	return Inspection.build(_completed, _selection.selected_id())

func tick() -> int:
	return int(_completed.get("world", {}).get("tick", 0))

func completed_snapshot() -> Dictionary:
	return _completed.duplicate(true)

func display() -> Dictionary:
	return _completed if _completed.is_read_only() else completed_snapshot()

func replace_session(restored: RefCounted) -> void:
	_session = restored
	runner = Runner.new(_session.advance_time)
