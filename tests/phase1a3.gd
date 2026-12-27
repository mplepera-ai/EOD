extends RefCounted
const Shell = preload("res://app/gameplay/gameplay_shell.tscn")
const Fixture = preload("res://tests/fixtures/presentation_scenario.gd")
const Session = preload("res://app/bootstrap/world_session.gd")
const Runner = preload("res://app/gameplay/simulation_runner.gd")
const Builder = preload("res://presentation/read_models/world_view_builder.gd")
const View = preload("res://presentation/read_models/world_view_state.gd")
const Inspection = preload("res://presentation/read_models/inspection_view_builder.gd")
const Selection = preload("res://presentation/interaction/selection_controller.gd")
var t: SceneTree
func _init(tree: SceneTree) -> void: t = tree
func check(ok: bool, label: String) -> void: t.check(ok, label)
func shell() -> Node3D:
	var host: Node3D = Shell.instantiate()
	host.session = Fixture.create()
	host.automatic = false
	t.root.add_child(host)
	return host
static func touch(id: int, position: Vector2, pressed: bool) -> InputEventScreenTouch:
	var e := InputEventScreenTouch.new()
	e.index = id
	e.position = position
	e.pressed = pressed
	return e
static func drag(id: int, position: Vector2) -> InputEventScreenDrag:
	var e := InputEventScreenDrag.new()
	e.index = id
	e.position = position
	return e
static func mouse(position: Vector2, button: int, pressed: bool) -> InputEventMouseButton:
	var e := InputEventMouseButton.new()
	e.position = position
	e.button_index = button as MouseButton
	e.pressed = pressed
	return e

func test_camera() -> void:
	var host: Node3D = shell()
	var controller: RefCounted = host.camera_controller
	var before: Dictionary = host.session.snapshot()
	var start: Dictionary = controller.state()
	controller.handle(touch(0, Vector2(100, 100), true))
	check(controller.handle(touch(0, Vector2(104, 103), false)) == Vector2(104, 103), "touch slop remains a tap")
	controller.handle(touch(0, Vector2(100, 100), true))
	controller.handle(drag(0, Vector2(170, 150)))
	check(controller.handle(touch(0, Vector2(100, 100), false)) == null, "drag returning to origin cannot select")
	check(controller.state().focus != start.focus, "single finger pans")
	controller.handle(touch(0, Vector2(100, 100), true))
	controller.handle(touch(1, Vector2(200, 100), true))
	var two_before: Dictionary = controller.state()
	controller.handle(drag(1, Vector2(250, 150)))
	check(controller.state().zoom < two_before.zoom and controller.state().yaw != two_before.yaw, "two-finger pinch and rotate both operate")
	check(controller.handle(touch(1, Vector2(250, 150), false)) == null and controller.handle(touch(0, Vector2(100, 100), false)) == null, "two-to-one release never selects")
	controller.rotation_lock = true
	var locked: Dictionary = controller.state()
	controller.rotate_by(1.5)
	controller.zoom_by(0.9)
	controller.pan(Vector2(20, 20))
	check(controller.state().yaw == locked.yaw and controller.state().zoom != locked.zoom and controller.state().focus != locked.focus, "rotation lock retains pan and zoom")
	controller.rotation_lock = false
	for i: int in range(20):
		controller.pan(Vector2(100000 if i % 2 == 0 else -100000, -100000))
		controller.zoom_by(100 if i % 2 == 0 else 0.01)
		controller.rotate_by(1000)
		var state: Dictionary = controller.state()
		check(absf(state.focus.x) <= state.pan_half.x and absf(state.focus.z) <= state.pan_half.y and state.zoom >= state.min_zoom and state.zoom <= state.max_zoom and absf(state.yaw) <= PI, "extreme camera movement bounded " + str(i))
		check(Vector2(state.focus.x / state.pan_half.x, state.focus.z / state.pan_half.y).length_squared() <= 1.000001, "camera focus cannot escape island at diagonal corners")
	var saved: Dictionary = controller.state()
	controller.pan(Vector2(INF, 0)); controller.rotate_by(NAN); controller.zoom_by(-1)
	check(controller.state() == saved, "invalid cosmetic inputs cannot corrupt camera")
	controller.configure({"width_cm": 8000, "depth_cm": 4000})
	check(controller.state().pan_half == Vector2(36, 18) and controller.state().max_zoom == 104, "bounds derive from island dimensions")
	var initial: Dictionary = controller.state()
	controller.handle(mouse(Vector2(100, 100), MOUSE_BUTTON_WHEEL_UP, true))
	check(controller.state().zoom < initial.zoom, "desktop wheel zoom")
	controller.handle(mouse(Vector2(100, 100), MOUSE_BUTTON_RIGHT, true))
	var move := InputEventMouseMotion.new(); move.position = Vector2(140, 100); move.relative = Vector2(40, 0)
	controller.handle(move)
	controller.handle(mouse(Vector2(140, 100), MOUSE_BUTTON_RIGHT, false))
	check(controller.state().yaw != initial.yaw, "desktop right drag rotate")
	controller.handle(mouse(Vector2(100, 100), MOUSE_BUTTON_LEFT, true))
	controller.handle(move)
	check(controller.handle(mouse(Vector2(140, 100), MOUSE_BUTTON_LEFT, false)) == null, "desktop pan cannot select")
	controller.handle(touch(0, Vector2(100, 100), true))
	controller.cancel_gesture()
	check(controller.handle(touch(0, Vector2(100, 100), false)) == null, "cancel/focus loss cannot create tap")
	controller.handle(touch(0, Vector2(100, 100), true))
	var emulated: InputEventMouseButton = mouse(Vector2(100, 100), MOUSE_BUTTON_LEFT, true); emulated.device = -1
	controller.handle(emulated)
	check(controller.handle(touch(0, Vector2(100, 100), false)) != null, "synthetic mouse ignored during real touch")
	check(host.session.snapshot() == before, "every camera gesture leaves authoritative state identical")
	print("P1A3_CAMERA pan/pinch/rotate/wheel/right-drag bounds=PASS conflicts=PASS authority=UNCHANGED")
	host.free()

func test_selection() -> void:
	var host: Node3D = shell()
	var before: Dictionary = host.session.snapshot()
	var view: RefCounted = Builder.build(before)
	var ids: Array = [view.entities()[0].entity_id, view.entities()[1].entity_id]
	var select: RefCounted = host.selection
	var candidates: Array = [{"entity_id": ids[1], "screen": Vector2(20, 0), "visible": true}, {"entity_id": ids[0], "screen": Vector2(-20, 0), "visible": true}]
	check(select.resolve(Vector2.ZERO, candidates) == ids[0], "exact-distance tie lower EntityId independent of traversal")
	candidates.reverse()
	check(select.resolve(Vector2.ZERO, candidates) == ids[0], "shuffled tie unchanged")
	check(select.resolve(Vector2(5, 0), candidates) == ids[1], "nearest eligible wins")
	candidates[0].visible = false
	check(select.resolve(Vector2(-20, 0), candidates) == 0, "invisible targets excluded and distant target not selected")
	candidates[0].visible = true
	check(select.resolve(Vector2(-48, 0), candidates) == ids[0], "inclusive enlarged 28-pixel radius")
	candidates.append({"entity_id": 999999, "screen": Vector2.ZERO, "visible": true})
	check(select.resolve(Vector2.ZERO, candidates) == ids[0], "uninspectable ID cannot win")
	var old_mapping: Dictionary = host.world.pool().mapping()
	var empty: RefCounted = Builder.build(Session.new().snapshot())
	host.world.apply_view(empty)
	var reversed: Dictionary = view.snapshot(); reversed.entities.reverse()
	host.world.apply_view(View.new(reversed)); select.apply_view(view)
	check(select.selected_id() == ids[0], "identity survives released/reallocated proxy slots")
	check(host.world.pool().mapping() == old_mapping, "deterministic pool reapplication retains known mapping")
	var one: Dictionary = view.snapshot(); one.entities = [view.entities()[1]]
	host.world.apply_view(empty); host.world.apply_view(View.new(one)); host.world.apply_view(view)
	select.apply_view(view)
	check(host.world.pool().mapping()[ids[0]] != old_mapping[ids[0]] and select.selected_id() == ids[0], "selected EntityId survives a genuinely different proxy slot")
	var trimmed: Dictionary = view.snapshot(); trimmed.entities.remove_at(0)
	select.apply_view(View.new(trimmed))
	check(select.selected_id() == 0, "latest completed view removal clears selection")
	select.apply_view(view)
	var projected: Array = select.projected_candidates(host.world.pool(), host.camera)
	check(not projected.is_empty(), "actual visible pool proxies project to screen")
	if not projected.is_empty():
		var candidate: Dictionary = projected[0]
		check(select.select_at(candidate.screen, host.world.pool(), host.camera) == candidate.entity_id, "production projection resolves actual proxy")
		var node: Node3D = instance_from_id(host.world.pool().mapping()[candidate.entity_id]) as Node3D
		node.hide()
		check(not select.projected_candidates(host.world.pool(), host.camera).any(func(v: Dictionary) -> bool: return v.entity_id == candidate.entity_id), "hidden production proxy excluded")
		node.show()
	check(select.resolve(Vector2(99999, 99999), candidates) == 0, "empty tap clears")
	check(host.session.snapshot() == before, "selection remap and projection never mutate authority")
	print("P1A3_SELECTION nearest/tie/radius/hidden/remap/removal/empty=PASS")
	host.free()

func test_inspection() -> void:
	var host: Node3D = shell()
	var source: Dictionary = host.session.snapshot()
	var original: Dictionary = source.duplicate(true)
	var id: int = source.world.villagers[0].id
	var card: RefCounted = Inspection.build(source, id)
	var data: Dictionary = card.snapshot()
	check(data.entity_id == id and data.household_id == source.world.villagers[0].household_id and data.settlement_id == source.world.villagers[0].settlement_id, "inspection identity/household/settlement faithful")
	check(data.alive == source.world.villagers[0].alive and data.state == source.world.spatial.presences[0].state and data.site_id == source.world.spatial.presences[0].site_id, "inspection life/site/state faithful")
	check(data.action == "No current intent" and data.cues.size() == 5 and data.health == "Good", "bounded visible physical cues and absent intent")
	data.cues[0].cue = "MUTATED"; data.label = "MUTATED"
	check(not str(card.snapshot()).contains("MUTATED"), "inspection reads deeply isolated")
	host.panel.apply_card(card)
	var panel_data: Dictionary = host.panel.card(); panel_data.cues.clear()
	check(host.panel.card().cues.size() == 5 and card.snapshot().cues.size() == 5, "panel reads cannot mutate DTO")
	source.world.villagers[0].traits.hidden = "PRIVATE_SENTINEL"
	source.world.villagers[0].beliefs.append({"hidden": "PRIVATE_SENTINEL"})
	source.world.villagers[0].memory_ids.append("PRIVATE_SENTINEL")
	source.world.villagers[0].health.extra = "PRIVATE_SENTINEL"
	source.world.villagers[0].needs.extra = "PRIVATE_SENTINEL"
	source.ledger.events.append({"facts": {"secret": "PRIVATE_SENTINEL"}})
	source.world.hidden = "PRIVATE_SENTINEL"
	check(Inspection.build(source, id).snapshot() == card.snapshot() and not JSON.stringify(Inspection.build(source, id).snapshot()).contains("PRIVATE_SENTINEL"), "hidden ledger/belief/memory/trait/extra sentinels excluded")
	source.world.villagers[0].health.condition_bps = 0
	source.world.villagers[0].health.acute_urgency_bps = 10000
	source.world.villagers[0].needs.hunger_bps = 10000
	source.world.villagers[0].needs.energy_bps = 5000
	source.world.villagers[0].current_intent = {"action_key": "rest", "private": "PRIVATE_SENTINEL"}
	var revised: Dictionary = Inspection.build(source, id).snapshot()
	check(revised.health == "Poor" and revised.cues[0].cue == "Urgent" and revised.cues[1].cue == "Raised" and revised.action == "rest", "physical cue thresholds and current action are faithful")
	check(not JSON.stringify(revised).contains("PRIVATE_SENTINEL") and card.snapshot().health == "Good", "intent whitelist and constructor detached from later source mutation")
	var object_id: int = original.world.spatial.objects[0].entity_id
	var object_card: Dictionary = Inspection.build(original, object_id).snapshot()
	check(object_card.kind == "world_object" and object_card.object_type == "stone" and object_card.selected and object_card.entity_id == object_id, "object bounded card type identity selected")
	check(not object_card.has("cues") and not object_card.has("beliefs") and object_card.size() == 7, "object exact display whitelist")
	check(Inspection.build(original, 999999).snapshot().is_empty(), "absent entity yields no inspection")
	check(host.session.snapshot() == original, "panel and adversarial read mutations cannot affect live session")
	print("P1A3_INSPECTION detached=PASS bounded=PASS private_sentinel_leaks=0")
	host.free()

func test_runner() -> void:
	var session := Session.new(91)
	var runner := Runner.new(session.advance_time)
	var before: Dictionary = session.snapshot()
	check(runner.step(1000) == 0 and session.snapshot() == before, "default pause consumes no authoritative ticks")
	check(runner.set_speed("1x") and runner.step(0.25) == 0 and runner.step(0.75) == 1 and session.snapshot().world.tick == 1, "1x fractional accumulator requests fixed integer ticks")
	check(runner.set_speed("Fast") and runner.step(1.0) == 4 and session.snapshot().world.tick == 5, "Fast exactly four fixed ticks per second")
	check(runner.step(100.0) == 4 and runner.status().pending_ticks == 396.0 and runner.status().catching_up, "large elapsed obeys hard four tick cap and retains backlog")
	runner.set_speed("Pause")
	check(runner.step(100.0) == 0 and runner.status().pending_ticks == 396.0 and session.snapshot().world.tick == 9, "paused backlog neither drains nor accumulates")
	runner.set_speed("1x")
	for frame: int in range(99): check(runner.step(0) == 4, "bounded backlog drain frame " + str(frame))
	check(not runner.status().catching_up and runner.status().pending_ticks == 0 and session.snapshot().world.tick == 405, "all requested ticks eventually processed without truncation")
	check(not runner.set_speed("8x") and runner.status().speed == "1x", "unsupported speeds rejected")
	for bad: float in [-1.0, NAN, INF]: check(runner.step(bad) == 0 and session.snapshot().world.tick == 405, "invalid elapsed rejected")
	check(runner.step(1e30) == 0 and runner.status().pending_ticks == 0 and not runner.status().error.is_empty(), "unrepresentable scheduling workload explicitly rejected without corruption")
	var fractional := Runner.new(session.advance_time)
	fractional.set_speed("1x"); fractional.step(0.5); fractional.set_speed("Pause"); fractional.step(100)
	check(fractional.status().pending_ticks == 0.5, "pause preserves fractional work without adding paused wall time")
	fractional.set_speed("Fast")
	check(fractional.step(0.125) == 1 and session.snapshot().world.tick == 406, "resume at new speed retains fractional backlog")
	var state: Dictionary = runner.status(); state.pending_ticks = 999
	check(runner.status().pending_ticks == 0, "status detached")
	var failed := Runner.new(func(_ticks: int) -> bool: return false)
	failed.set_speed("1x")
	check(failed.step(2) == 0 and failed.status().pending_ticks == 2 and failed.status().catching_up and not failed.status().error.is_empty(), "rejected authoritative request retains backlog and reports error")
	var ticks: Array = []
	var spy := Runner.new(func(value: int) -> bool: ticks.append(value); return true, 2.0)
	spy.set_speed("Fast"); spy.step(1)
	check(ticks == [1, 1, 1, 1] and spy.status().pending_ticks == 4, "configurable base rate cannot alter fixed tick or hard budget")
	var control := Session.new(91); control.advance_time(406)
	check(session.snapshot() == control.snapshot(), "schedule equals explicit fixed authoritative advancement")
	var a: RefCounted = Fixture.create(); var b: RefCounted = Fixture.create()
	var actual := Runner.new(a.advance_time); actual.set_speed("Fast")
	for frame: int in range(3): actual.step(1)
	b.advance_time(12)
	check(a.snapshot() == b.snapshot(), "actual human cadence/intent/events match explicit fixed ticks")
	print("P1A3_RUNNER tick_size=UNCHANGED 1x=1 Fast=4 budget=4 backlog=RETAINED pause=ZERO deterministic=PASS")

func violation(source: String) -> bool:
	return source.contains("res://presentation/") or source.contains("res://app/gameplay/")
func scan(path: String) -> int:
	var count: int = 0; var dir := DirAccess.open(path)
	for file: String in dir.get_files():
		if file.ends_with(".gd"):
			count += 1
			check(not violation(FileAccess.get_file_as_string(path.path_join(file))), "domain/simulation independent of gameplay " + file)
	for folder: String in dir.get_directories(): count += scan(path.path_join(folder))
	return count

func test_shell_and_boundaries() -> void:
	var host: Node3D = shell()
	var before: Dictionary = host.session.snapshot()
	check(host.world != null and host.camera_controller != null and host.selection != null and host.panel != null and host.time_controls != null, "production scene contains actual controllers and UI")
	check(ProjectSettings.get_setting("application/run/main_scene") == "res://app/gameplay/gameplay_shell.tscn", "production gameplay shell runnable from project")
	for speed: String in ["Pause", "1x", "Fast"]:
		var button: Button = host.time_controls.buttons[speed]
		check(button.custom_minimum_size.x >= 48 and button.custom_minimum_size.y >= 48, "time button logical touch minimum " + speed)
		button.pressed.emit()
		check(host.coordinator.runner.status().speed == speed and button.button_pressed, "actual button connected to runner " + speed)
	host.set_speed("Pause")
	check(host.step(100) == 0, "host pause responsive without advance")
	var candidates: Array = host.selection.projected_candidates(host.world.pool(), host.camera)
	check(not candidates.is_empty(), "shell visible selectable proxies")
	if not candidates.is_empty():
		var point: Vector2 = candidates[0].screen
		host.selection.select_at(point, host.world.pool(), host.camera); host.refresh_ui()
		check(host.panel.visible and host.get_node("SelectionRing").visible, "selection shows bounded card and shape marker")
		var id: int = host.selection.selected_id()
		host.camera_controller.pan(Vector2(20, 0)); host.refresh()
		check(host.selection.selected_id() == id and host.panel.card().entity_id == id, "camera and completed refresh preserve EntityId")
		host.panel.clear_requested.emit()
		check(host.selection.selected_id() == 0 and not host.panel.visible and not host.get_node("SelectionRing").visible, "production clear UI hides card and marker")
	var camera_before: Dictionary = host.camera_controller.state()
	var ui_point: Vector2 = host.time_controls.position + Vector2(20, 20)
	host.handle_world_input(mouse(ui_point, MOUSE_BUTTON_WHEEL_UP, true))
	check(host.camera_controller.state() == camera_before, "HUD input cannot zoom world")
	check(host.session.snapshot() == before, "all camera/selection/HUD-only actions leave authority unchanged")
	if not candidates.is_empty():
		var removed_id: int = candidates[0].entity_id
		host.selection.resolve(Vector2.ZERO, [{"entity_id": removed_id, "screen": Vector2.ZERO, "visible": true}])
		var replacement: Dictionary = before.duplicate(true)
		replacement.world.spatial.presences = replacement.world.spatial.presences.filter(func(p: Dictionary) -> bool: return p.entity_id != removed_id)
		check(host.session.restore_candidate(replacement) and host.refresh() and host.selection.selected_id() == 0 and not host.panel.visible, "actual completed authoritative removal clears shell card and identity")
		check(host.session.restore_candidate(before) and host.refresh(), "restore accepted fixture through application API")
	host.set_speed("Fast"); check(host.step(3) == 4 and host.coordinator.tick() == 4, "shell advances only via bounded runner")
	check(host.time_controls.status_text().contains("Catching up"), "actual UI shows catch-up")
	host.set_speed("Pause"); check(host.step(200) == 0 and host.coordinator.tick() == 4, "UI pause retains pending ticks")
	check(host.time_controls.status_text().contains("Paused") and host.time_controls.status_text().contains("Catching up"), "pause and retained backlog both visible")
	var count: int = scan("res://domain") + scan("res://simulation")
	check(violation('preload("res://presentation/ui/inspection_panel.gd")'), "negative control presentation edge")
	check(violation('preload("res://app/gameplay/simulation_runner.gd")'), "negative control runner edge")
	for path: String in ["presentation/interaction/camera_controller.gd", "presentation/interaction/selection_controller.gd", "presentation/read_models/inspection_view_builder.gd", "presentation/read_models/inspection_view_state.gd", "presentation/ui/inspection_panel.gd", "presentation/ui/time_controls.gd"]:
		var source: String = FileAccess.get_file_as_string("res://" + path)
		check(not source.contains("res://domain/") and not source.contains("res://simulation/") and not source.contains("res://app/") and not source.contains("res://tests/") and not source.contains("advance_time"), "controller/panel DTO-only boundary " + path)
	print("P1A3_BOUNDARIES files=", count, " negative_controls=PASS shell=PRODUCTION UI_authority=UNCHANGED")
	host.free()
	var overloaded: RefCounted = Fixture.create()
	var specs: Array = []
	for index: int in range(11): specs.append(preload("res://domain/humans/human_store.gd").villager_spec(index, -2000000))
	var extra: Dictionary = overloaded.register_household(overloaded.snapshot().world.villagers[0].settlement_id, "home", specs)
	for id: int in extra.member_ids: check(overloaded.register_spatial_presence({"entity_id": id, "x_cm": 0, "z_cm": 0, "site_id": 0, "state": "stationary"}), "over-capacity fixture through validated API")
	var rejected: Node3D = Shell.instantiate(); rejected.session = overloaded; rejected.automatic = false
	t.root.add_child(rejected)
	check(rejected.coordinator.last_error == "pool_exhausted" and not rejected.panel.visible and rejected.time_controls.status_text() == "pool_exhausted", "initial refresh failure remains inspectably empty with visible error")
	rejected.free()
