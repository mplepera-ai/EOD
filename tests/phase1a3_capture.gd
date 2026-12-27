extends SceneTree
const Shell = preload("res://app/gameplay/gameplay_shell.tscn")
const Events = preload("res://tests/phase1a3.gd")
var failures: int = 0
var host: Node3D
var output: String

func _initialize() -> void:
	call_deferred("capture")

func verify(ok: bool, label: String) -> void:
	print("INTERACTION ", label, "=", "PASS" if ok else "FAIL")
	if not ok: failures += 1

func frames() -> void:
	for index: int in range(5):
		await process_frame
		await RenderingServer.frame_post_draw

func save_capture(name: String) -> void:
	await frames()
	var image: Image = root.get_texture().get_image()
	var result: Error = image.save_png(output.path_join(name + ".png"))
	verify(result == OK, "capture_" + name)
	print("CAPTURE ", name, " dimensions=", image.get_width(), "x", image.get_height(), " selected=", host.selection.selected_id(), " card_visible=", host.panel.visible, " status=", host.time_controls.status_text())

func tap(point: Vector2) -> void:
	host.handle_world_input(Events.touch(0, point, true))
	host.handle_world_input(Events.touch(0, point, false))

func point_for(id: int) -> Vector2:
	return host.camera.unproject_position(host.world.pool().visual_position(id) + Vector3(0, 1.5, 0))

func frame_target(id: int, target: Vector2) -> void:
	for index: int in range(10):
		host.camera_controller.pan(target - point_for(id))

func capture() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		print("CAPTURE_FAILED output directory and real display required")
		quit(1); return
	output = args[0]
	root.size = Vector2i(1280, 900)
	host = Shell.instantiate()
	host.automatic = false
	root.add_child(host)
	await frames()
	var before: Dictionary = host.session.snapshot()
	verify(RenderingServer.get_current_rendering_method() == "mobile", "Mobile_renderer")
	verify(before.world.villagers.size() == 40 and before.world.spatial.objects.size() == 3, "authoritative_population")
	await save_capture("overview")
	var initial: Dictionary = host.camera_controller.state()
	host.handle_world_input(Events.touch(0, Vector2(350, 220), true))
	host.handle_world_input(Events.drag(0, Vector2(420, 250)))
	host.handle_world_input(Events.touch(0, Vector2(420, 250), false))
	verify(host.camera_controller.state().focus != initial.focus and host.selection.selected_id() == 0, "pan_without_select")
	host.handle_world_input(Events.touch(0, Vector2(350, 220), true))
	host.handle_world_input(Events.touch(1, Vector2(450, 220), true))
	host.handle_world_input(Events.drag(1, Vector2(520, 270)))
	host.handle_world_input(Events.touch(1, Vector2(520, 270), false))
	host.handle_world_input(Events.touch(0, Vector2(350, 220), false))
	verify(host.camera_controller.state().zoom < initial.zoom and host.camera_controller.state().yaw != initial.yaw and host.selection.selected_id() == 0, "pinch_rotate_conflict")
	for index: int in range(3): host.handle_world_input(Events.mouse(Vector2(350, 220), MOUSE_BUTTON_WHEEL_UP, true))
	var id: int = before.world.villagers[0].id
	frame_target(id, Vector2(420, 400))
	tap(point_for(id) + Vector2(2, 1))
	verify(host.selection.selected_id() == id and host.panel.visible and host.get_node("SelectionRing").visible, "select_villager")
	await save_capture("selected-villager")
	tap(Vector2(30, 150))
	verify(host.selection.selected_id() == 0 and not host.panel.visible, "empty_tap_clear")
	tap(point_for(id))
	host.panel.clear_requested.emit()
	verify(host.selection.selected_id() == 0, "clear_button")
	root.size = Vector2i(390, 844)
	await frames()
	frame_target(id, Vector2(175, 250))
	tap(point_for(id))
	verify(host.selection.selected_id() == id, "phone_select")
	await frames()
	var bounds := Rect2(Vector2.ZERO, Vector2(390, 844))
	verify(bounds.encloses(host.panel.get_global_rect()) and bounds.encloses(host.time_controls.get_global_rect()), "phone_card_controls_fit")
	verify(not host.panel.get_global_rect().intersects(host.time_controls.get_global_rect()), "phone_card_controls_do_not_overlap")
	for speed: String in host.time_controls.buttons:
		var button: Button = host.time_controls.buttons[speed]
		verify(button.size.x >= 48 and button.size.y >= 48 and bounds.encloses(button.get_global_rect()), "phone_48px_" + speed)
	await save_capture("phone-selected")
	verify(host.session.snapshot() == before, "camera_selection_UI_authority_unchanged")
	host.time_controls.buttons["Pause"].pressed.emit()
	verify(host.step(100) == 0 and host.session.snapshot() == before, "Pause_zero_ticks")
	host.time_controls.buttons["1x"].pressed.emit()
	verify(host.step(1) == 1 and host.coordinator.tick() == 1, "1x_fixed_tick")
	host.time_controls.buttons["Fast"].pressed.emit()
	verify(host.step(3) == 4 and host.coordinator.tick() == 5 and host.time_controls.status_text().contains("Catching up"), "Fast_budget_catch_up")
	host.time_controls.buttons["Pause"].pressed.emit()
	verify(host.step(10) == 0 and host.coordinator.tick() == 5 and host.coordinator.runner.status().pending_ticks == 8, "pause_preserves_backlog")
	await save_capture("phone-catch-up")
	host.time_controls.buttons["1x"].pressed.emit()
	verify(host.step(0) == 4 and host.step(0) == 4 and not host.coordinator.runner.status().catching_up and host.coordinator.tick() == 13, "backlog_drained_without_loss")
	print("P1A3_RENDER engine=", Engine.get_version_info().string, " method=", RenderingServer.get_current_rendering_method(), " adapter=", RenderingServer.get_video_adapter_name())
	print("P1A3_INTERACTION failures=", failures, " final_tick=", host.coordinator.tick(), " selected=", host.selection.selected_id())
	host.free()
	quit(0 if failures == 0 else 1)
