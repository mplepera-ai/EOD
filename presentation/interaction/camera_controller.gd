extends RefCounted
var sensitivity: float = 1.0
var rotation_lock: bool = false
var tap_threshold: float = 10.0
var _camera: Camera3D
var _focus: Vector3 = Vector3.ZERO
var _half: Vector2 = Vector2.ONE
var _yaw: float = 0.58
var _zoom: float = 100.0
var _minimum: float = 10.0
var _maximum: float = 200.0
var _extent: float = 160.0
var _points: Dictionary = {}
var _origin: Vector2 = Vector2.ZERO
var _dragged: bool = false
var _multi: bool = false
var _mouse_rotate: bool = false
var _dimensions: Vector2 = Vector2.ZERO

func _init(camera: Camera3D) -> void:
	_camera = camera

func configure(island: Variant) -> void:
	if island == null: return
	var dimensions := Vector2(island.width_cm, island.depth_cm) / 100.0
	if dimensions != _dimensions:
		_dimensions = dimensions
		_half = dimensions * 0.45
		_extent = maxf(dimensions.x, dimensions.y)
		_minimum = _extent * 0.12
		_maximum = _extent * 1.30
		_zoom = _extent * 1.15
		_focus = Vector3.ZERO
		cancel_gesture()
	sync_camera()

func sync_camera() -> void:
	_focus.x = clampf(_focus.x, -_half.x, _half.x)
	_focus.z = clampf(_focus.z, -_half.y, _half.y)
	# Keep focus inside the island ellipse, including at minimum zoom near corners.
	var relative := Vector2(_focus.x / _half.x, _focus.z / _half.y)
	if relative.length_squared() > 1.0:
		relative = relative.normalized()
		_focus.x = relative.x * _half.x
		_focus.z = relative.y * _half.y
	_zoom = clampf(_zoom, _minimum, _maximum)
	_camera.size = _zoom
	_camera.position = _focus + Vector3(sin(_yaw), 1.25, cos(_yaw)) * _extent * 1.5
	_camera.look_at(_focus)

func state() -> Dictionary:
	return {"focus": _focus, "yaw": _yaw, "zoom": _zoom, "min_zoom": _minimum, "max_zoom": _maximum, "pan_half": _half}

func pan(delta: Vector2) -> void:
	if not delta.is_finite(): return
	var pixels: float = maxf(_camera.get_viewport().get_visible_rect().size.y, 1.0)
	var right := Vector3(cos(_yaw), 0, -sin(_yaw))
	var down := Vector3(sin(_yaw), 0, cos(_yaw))
	_focus -= (right * delta.x + down * delta.y * 1.28) * _zoom / pixels * clampf(sensitivity, 0.1, 4.0)
	sync_camera()

func zoom_by(factor: float) -> void:
	if not is_finite(factor) or factor <= 0.0: return
	_zoom *= clampf(factor, 0.01, 100.0)
	sync_camera()

func rotate_by(radians: float) -> void:
	if rotation_lock or not is_finite(radians): return
	_yaw = wrapf(_yaw + radians * clampf(sensitivity, 0.1, 4.0), -PI, PI)
	sync_camera()

func cancel_gesture() -> void:
	_points.clear()
	_dragged = false
	_multi = false
	_mouse_rotate = false

func _press(id: int, point: Vector2) -> void:
	if _points.is_empty():
		_origin = point
		_dragged = false
		_multi = false
	_points[id] = point
	if _points.size() > 1: _multi = true

func _release(id: int, point: Vector2) -> Variant:
	if not _points.has(id): return null
	var tap: bool = _points.size() == 1 and not _multi and not _dragged and point.distance_to(_origin) <= tap_threshold
	_points.erase(id)
	if _points.is_empty(): cancel_gesture()
	return point if tap else null

func _move(id: int, point: Vector2) -> void:
	if not _points.has(id): return
	var before: Vector2 = _points[id]
	if _points.size() == 2:
		var ids: Array = _points.keys()
		ids.sort()
		var old_vector: Vector2 = _points[ids[1]] - _points[ids[0]]
		_points[id] = point
		var new_vector: Vector2 = _points[ids[1]] - _points[ids[0]]
		if old_vector.length() > 1.0 and new_vector.length() > 1.0:
			zoom_by(old_vector.length() / new_vector.length())
			rotate_by(old_vector.angle_to(new_vector))
	elif _points.size() == 1:
		_points[id] = point
		if point.distance_to(_origin) > tap_threshold: _dragged = true
		if _dragged: pan(point - before)
	else:
		_points[id] = point

## Routed only after GUI consumption. Emulated mouse/touch events are ignored.
func handle(event: InputEvent) -> Variant:
	if event is InputEventScreenTouch:
		if _points.has(-1) or _mouse_rotate: cancel_gesture()
		if event.canceled:
			cancel_gesture()
		elif event.pressed:
			_press(event.index, event.position)
		else:
			return _release(event.index, event.position)
	elif event is InputEventScreenDrag:
		_move(event.index, event.position)
	elif event is InputEventMouseButton and event.device != -1:
		if not _points.is_empty() and not _points.has(-1): return null
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN] and event.pressed:
			if _points.has(-1): _dragged = true
			zoom_by(0.85 if event.button_index == MOUSE_BUTTON_WHEEL_UP else 1.0 / 0.85)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_mouse_rotate = event.pressed
			if _points.has(-1): _dragged = true
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press(-1, event.position)
				if _mouse_rotate: _dragged = true
			else: return _release(-1, event.position)
	elif event is InputEventMouseMotion and event.device != -1:
		if _mouse_rotate: rotate_by(-event.relative.x * 0.008)
		elif _points.has(-1): _move(-1, event.position)
	return null
