extends Node3D
## F6 directly. A matched view, with no gameplay host or checkpoint slot.
const Playback = preload("playback.gd")
const Valley = preload("res://preview/valley.gd")
const Proxy = preload("res://presentation/entities/villager_proxy.tscn")
const Book = preload("res://presentation/read_models/village_book.gd")
const Hud = preload("panel.gd")
const TRIM := ["ffd080", "c65136", "def4df", "ed9b4e", "72d5bd"]
const COATS := ["26636b", "964132", "29614c", "9b5724", "35597a"]
@onready var camera: Camera3D = $WorldRoot/Camera3D
var play: RefCounted
var mode := "walking"
var rain := false
var selected := 6
var follow := false
var valley := Valley.new()
var fields: RefCounted
var actors := {}
var ring: MeshInstance3D
var hud := Hud.new()
var review := {}
var strides := {"walking":{}, "original":{}}
var last_tick := -1
var headings := {"walking":{}, "original":{}}

func _ready() -> void:
	reset(false)
	$WorldRoot/FirstMiracleIslandShell.show()
	get_viewport().msaa_3d = Viewport.MSAA_2X
	add_child(valley)
	valley.set_process(false)
	fields = Valley.Fields.new(play.source.session)
	valley.build(fields)
	for s: Dictionary in play.source.initial.spatial.sites:
		if s.site_type in ["eat", "rest"]:
			_station(s)
	for o in play.source.obstacles:
		if o.has("stone"):
			valley.round_part(valley, ground(o.stone) + Vector3.UP * 0.7, 1.05, 0.65, 1.4, "76756b", 7)
	for id in play.source.names:
		actors[id] = _person(id)
	var hoop := TorusMesh.new()
	hoop.inner_radius = 1.16
	hoop.outer_radius = 1.49
	ring = valley.place(valley, hoop, Vector3.ZERO, "ffe48a")
	ring.material_override.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	add_child(hud)
	hud.mount(self)
	show_frame()

func _station(s: Dictionary) -> void:
	var hub := Node3D.new()
	valley.add_child(hub)
	hub.position = ground(Vector2(s.center_x_cm, s.center_z_cm))
	valley.round_part(hub, Vector3.UP*0.05, 2.45, 2.45, 0.08, "ccac70", 12)
	if s.site_type == "rest":
		for side in [-1,1]:
			valley.box(hub, Vector3(1.65,0.21,2.95), Vector3(side*0.95,0.2,0), "28686d")
			valley.box(hub, Vector3(1.15,0.22,0.65), Vector3(side*0.95,0.42,-0.97), "ffedc1")
	else:
		for side in [-1,1]:
			valley.box(hub, Vector3(0.94,1.0,0.28), Vector3(0,0.58,side*1.25), "643e2d")
		valley.box(hub, Vector3(1.35,0.19,3.75), Vector3.UP*1.1, "955737")
		for end in [-1,1]:
			valley.round_part(hub, Vector3(0,1.32,end*1.33), 0.28,0.51,0.26,"fff5ce")

func _person(id: int) -> Dictionary:
	var body := Proxy.instantiate() as Node3D
	valley.add_child(body)
	body.get_node("Body").material_override = valley.paint(COATS[id % COATS.size()])
	var head := body.get_node("Head") as Node3D
	var trim: String = TRIM[id % TRIM.size()]
	valley.round_part(head, Vector3.UP*0.20, 0.42,0.31,0.30,"5b392d",7)
	valley.round_part(head, Vector3.UP*0.11, 0.47,0.47,0.10,trim)
	if id % 3 == 0:
		valley.round_part(head, Vector3(0,0.34,-0.12),0.21,0.15,0.26,"633a2a")
	valley.box(head, Vector3.ONE*0.15, Vector3(0,-0.03,0.33),"d4915d")
	var arms := []
	for side in [-1,1]:
		var arm := Node3D.new()
		body.add_child(arm)
		arm.position = Vector3(0.46*side,1.53,0)
		valley.round_part(arm, Vector3.DOWN*0.26,0.15,0.20,0.53,trim,6)
		valley.round_part(arm, Vector3.DOWN*0.62,0.14,0.14,0.32,"c08356",6)
		arms.append(arm)
	var pail := Node3D.new()
	body.add_child(pail)
	pail.position = Vector3(0,1.1,0.73)
	valley.round_part(pail, Vector3.ZERO,0.27,0.39,0.53,"70402e")
	valley.round_part(pail, Vector3.UP*0.28,0.34,0.34,0.04,"70deff")
	return {"body":body, "arms":arms, "pail":pail,
		"legs":[body.get_node("LeftLeg"),body.get_node("RightLeg")]}

func reset(with_rain: bool) -> void:
	rain = with_rain
	headings = {"walking":{}, "original":{}}
	strides = {"walking":{}, "original":{}}
	play = Playback.new(rain, _commit)
	last_tick = -1
	if fields:
		fields.session = play.source.session
		for shower in valley.showers:
			shower.root.queue_free()
		valley.showers.clear()

func _commit(frame: Dictionary) -> void:
	if frame.has("review"): review = frame.review
	for view in strides:
		for id in frame[view]:
			var path: Array = frame[view][id].path
			if path.size() > 1:
				var facing: Vector2i = path.back() - path[-2]
				headings[view][id] = atan2(facing.x, facing.y)
			strides[view][id] = strides[view].get(id, 0.0) + Playback.distance(path)

static func ground(p: Vector2) -> Vector3:
	return Vector3(p.x,0,p.y) * 0.01

func _pose(id: int, alpha: float) -> void:
	var parts: Dictionary = actors[id]
	var body: Node3D = parts.body
	var s: Dictionary = play.upcoming[mode][id]
	var p: Vector2 = play.position(mode, id)
	var d := Playback.at(s.path, minf(1,alpha+0.01)) - p if play.current.tick < Playback.Journeys.WINDOW else Vector2.ZERO
	var length := Playback.distance(s.path)
	body.rotation.y = headings[mode].get(id, 0.0)
	var stride := 0.0
	body.position = ground(p)
	if d.length_squared() > 0:
		body.rotation.y = atan2(d.x, d.y)
		# Phase follows covered distance. No running in place while waiting.
		stride = sin((strides[mode][id] + length*alpha) * TAU / 143.0 + id)
		body.position.y = absf(stride) * 0.065
	elif s.action in ["eat","set_table"] and s.phase in ["at destination","arrived"]:
		body.rotation.y = -signf(p.x)*PI*0.5
	parts.pail.visible = s.loaded
	for i in 2:
		var swing := stride * (1 if i == 0 else -1)
		parts.legs[i].rotation.x = swing * 0.62
		parts.arms[i].rotation.x = -1.12 if s.loaded else -0.48*swing

func show_frame() -> void:
	var t: int = play.current.tick
	if last_tick != t:
		fields.cells = play.current.cells
		valley.refresh(fields)
		if rain and last_tick < 20 and t >= 20 and t < 24:
			valley.shower(0)
		last_tick = t
	if not valley.showers.is_empty():
		valley.showers[0].age = play.seconds() - 20.0
		valley._process(0.0)
	valley.rotors.rotation.z = -0.38 * play.seconds()
	for id in actors:
		_pose(id, play.time_us / 1000000.0)
	ring.position = actors[selected].body.position + Vector3.UP * 0.3
	var aim := Vector3(0,0,-0.5)
	var aspect := get_viewport().get_visible_rect().size.aspect()
	if follow:
		aim = ring.position
		aim.y = 0
	camera.size = maxf(23,32/aspect) if follow else maxf(69,97/aspect)
	camera.position = aim + (Vector3(17,80,43) if follow else Vector3(4,85,76))
	camera.look_at(aim)
	hud.refresh()

func _process(delta: float) -> void:
	if hud.choices.visible or hud.crew.visible or hud.days.visible or hud.trials.visible: return
	play.spend(roundi(delta * 1000000.0))
	show_frame()

func _unhandled_input(event: InputEvent) -> void:
	if hud.choices.visible or hud.crew.visible or hud.days.visible or hud.trials.visible: return
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var best := 38.0
		for id in actors:
			var point := camera.unproject_position(actors[id].body.position + Vector3.UP)
			var distance := point.distance_to(event.position)
			if distance < best:
				selected = id
				best = distance
		if event.double_click and best < 38.0:
			follow = true
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_S: hud.open_trials()
			KEY_D: hud.open_days()
			KEY_K: hud.open_crew()
			KEY_C: hud.open_choices()
			KEY_SPACE: hud.toggle_pause()
			KEY_TAB: hud.swap_view()
			KEY_F: follow = not follow
			KEY_ESCAPE: follow = false
			KEY_R: reset(rain)
			KEY_RIGHT: hud.next_person(1)
			KEY_LEFT: hud.next_person(-1)
