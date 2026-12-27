extends Node3D
## Thin scene adapter: input/cosmetic work here; fixed-tick scheduling in application.
const Coordinator = preload("res://app/gameplay/gameplay_shell.gd")
const StartingIsland = preload("res://app/gameplay/starting_island.gd")
const CameraController = preload("res://presentation/interaction/camera_controller.gd")
const SelectionController = preload("res://presentation/interaction/selection_controller.gd")
const InspectionPanel = preload("res://presentation/ui/inspection_panel.gd")
const TimeControls = preload("res://presentation/ui/time_controls.gd")
var session: RefCounted
var automatic: bool = true
var coordinator: RefCounted
var camera_controller: RefCounted
var selection: RefCounted
var panel: PanelContainer
var time_controls: VBoxContainer
var _hud: Control
var _title: Label
var _hint: Label
var _ring: MeshInstance3D
@onready var world: Node3D = $WorldRoot
@onready var camera: Camera3D = $WorldRoot/Camera3D

func startup_failed() -> void:
	session = null
	process_mode = Node.PROCESS_MODE_DISABLED
	push_error("Could not initialize the starting island")

func _ready() -> void:
	if session == null: session = StartingIsland.create()
	if session == null:
		startup_failed()
		return
	camera_controller = CameraController.new(camera)
	selection = SelectionController.new()
	coordinator = Coordinator.new(session, world, selection, camera_controller)
	_create_hud()
	_create_ring()
	get_viewport().size_changed.connect(_layout)
	_layout()
	refresh_ui()

func _create_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	_hud = Control.new()
	_hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(_hud)
	var theme := Theme.new()
	theme.default_font_size = 17
	var background := StyleBoxFlat.new()
	background.bg_color = Color("172d35")
	background.set_corner_radius_all(12)
	background.content_margin_left = 12
	background.content_margin_right = 12
	background.content_margin_top = 8
	background.content_margin_bottom = 8
	theme.set_stylebox("panel", "PanelContainer", background)
	theme.set_stylebox("normal", "Button", background)
	var active: StyleBoxFlat = background.duplicate()
	active.bg_color = Color("526b66")
	active.border_color = Color("e6c987")
	active.set_border_width_all(2)
	for state_name: String in ["pressed", "hover", "focus"]: theme.set_stylebox(state_name, "Button", active)
	_hud.theme = theme
	_title = Label.new()
	_title.text = "ECHOES OF DIVINITY"
	_title.add_theme_font_size_override("font_size", 23)
	_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_title)
	_hint = Label.new()
	_hint.text = "Drag to explore · Pinch to zoom\nTwo fingers to rotate · Tap to inspect"
	_hint.add_theme_font_size_override("font_size", 14)
	_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(_hint)
	panel = InspectionPanel.new()
	_hud.add_child(panel)
	panel.clear_requested.connect(clear_selection)
	panel.minimum_size_changed.connect(_layout)
	time_controls = TimeControls.new()
	_hud.add_child(time_controls)
	time_controls.speed_requested.connect(set_speed)

func _create_ring() -> void:
	_ring = MeshInstance3D.new()
	var mesh := TorusMesh.new()
	mesh.inner_radius = 1.7
	mesh.outer_radius = 2.2
	mesh.rings = 24
	mesh.ring_segments = 8
	var material := StandardMaterial3D.new()
	material.albedo_color = Color("ffe3a4")
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = material
	_ring.mesh = mesh
	_ring.scale.y = 0.12
	_ring.name = "SelectionRing"
	add_child(_ring)

func _layout() -> void:
	var viewport: Vector2 = get_viewport().get_visible_rect().size
	if time_controls == null: return
	_title.position = Vector2(20, 16)
	_hint.position = Vector2(20, 52)
	_hint.text = "Drag to explore · Pinch to zoom\nTwo fingers to rotate · Tap to inspect" if viewport.x < 600 else "Left-drag to pan · Wheel to zoom\nRight-drag to rotate · Click to inspect"
	var width: float = minf(360.0, viewport.x - 32.0)
	time_controls.position = Vector2(viewport.x - width - 16.0, viewport.y - 100.0)
	time_controls.size = Vector2(width, 84)
	var card_height: float = maxf(panel.get_combined_minimum_size().y, 120.0)
	panel.size = Vector2(width, card_height)
	panel.position = Vector2(viewport.x - width - 16.0, maxf(102.0, time_controls.position.y - 16.0 - card_height))

func refresh_ui() -> void:
	panel.apply_card(coordinator.inspection())
	time_controls.apply_status(coordinator.runner.status(), coordinator.tick(), coordinator.last_error)
	var id: int = selection.selected_id()
	_ring.visible = id != 0 and world.pool().mapping().has(id)
	if _ring.visible: _ring.position = world.pool().visual_position(id) + Vector3(0, 0.13, 0)
	_layout()

func set_speed(speed: String) -> void:
	coordinator.runner.set_speed(speed)
	refresh_ui()

func clear_selection() -> void:
	selection.clear()
	refresh_ui()

func step(elapsed: float) -> int:
	var count: int = coordinator.step(elapsed)
	refresh_ui()
	return count

func refresh() -> bool:
	var ok: bool = coordinator.refresh()
	refresh_ui()
	return ok

func _process(delta: float) -> void:
	if automatic: step(delta)

func blocks_world(point: Vector2) -> bool:
	return time_controls.get_global_rect().has_point(point) or (panel.visible and panel.get_global_rect().has_point(point))

func _input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag:
		if blocks_world(event.position): camera_controller.cancel_gesture()

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and camera_controller != null: camera_controller.cancel_gesture()

func _unhandled_input(event: InputEvent) -> void:
	handle_world_input(event)

## Same path used by deterministic QA; GUI exclusion is retained here too.
func handle_world_input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag:
		if blocks_world(event.position):
			camera_controller.cancel_gesture()
			return
	var tap: Variant = camera_controller.handle(event)
	if tap != null:
		selection.select_at(tap, world.pool(), camera)
		refresh_ui()
