extends Node
const Gameplay = preload("res://app/gameplay/gameplay_shell.tscn")
const Load = preload("res://performance/representative_load.gd")
const Config = preload("res://performance/spike_config.gd")
const Metrics = preload("res://performance/bounded_metrics.gd")
const Runner = preload("res://app/gameplay/simulation_runner.gd")
var host: Node3D
var spike: Node3D
var _frames: RefCounted
var _ticks: RefCounted
var _inputs: RefCounted
var _samples: Array = []
var _input_labels: Array = []
var _profile: String = "C"
var _output: String = "user://benchmark"
var _start: int = 0
var _last_frame: int = 0
var _next_sample: float = 0.0
var _next_action: float = 0.0
var _action: int = 0
var _input_start: int = 0
var _warm: bool = true
var _done: bool = false
var _capture_pending: bool = true
var _initial: Dictionary
var _load_ms: float = 0.0
var _first_visible_ms: float = 0.0
var _launch: int = 0
var _label: Label
var _smoke: bool = false
var _launch_unix_ms: float = 0.0
var _wall_first_ms: Variant = null

func _ready() -> void:
	_launch = Time.get_ticks_usec()
	var args: PackedStringArray = OS.get_cmdline_user_args()
	for index: int in range(args.size()):
		if args[index] == "--profile" and index + 1 < args.size(): _profile = args[index + 1]
		if args[index] == "--output" and index + 1 < args.size(): _output = args[index + 1]
		if args[index] == "--smoke": _smoke = true
		if args[index] == "--launch-unix-ms" and index + 1 < args.size(): _launch_unix_ms = args[index + 1].to_float()
	if args.is_empty() and FileAccess.file_exists("user://benchmark_profile.txt"):
		var selected := FileAccess.get_file_as_string("user://benchmark_profile.txt").strip_edges()
		if selected in ["A", "B", "C", "D"]: _profile = selected
	if not Config.DURATIONS.has(_profile) or DisplayServer.get_name() == "headless":
		push_error("Benchmark requires A/B/C/D and a real display")
		get_tree().quit(1); return
	DirAccess.make_dir_recursive_absolute(_output)
	Engine.max_fps = 120
	if not OS.has_feature("mobile"): get_window().size = Vector2i(1280, 900)
	host = Gameplay.instantiate(); host.automatic = false
	add_child(host)
	_initial = host.session.snapshot()
	spike = Load.new(); add_child(spike)
	if _profile != "A": spike.install(host)
	host.coordinator.runner = Runner.new(_timed_advance)
	_frames = Metrics.new(Config.FRAME_CAP); _ticks = Metrics.new(Config.TICK_CAP); _inputs = Metrics.new(Config.INPUT_CAP)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)
	RenderingServer.frame_post_draw.connect(_after_draw)
	var layer := CanvasLayer.new(); add_child(layer)
	_label = Label.new(); _label.position = Vector2(820, 18); _label.add_theme_font_size_override("font_size", 16); _label.mouse_filter = Control.MOUSE_FILTER_IGNORE; layer.add_child(_label)
	_load_ms = (Time.get_ticks_usec() - _launch) / 1000.0
	_start = Time.get_ticks_usec(); _last_frame = _start
	print("BENCH_START profile=", _profile, " duration=", Config.DURATIONS[_profile], " warmup=", Config.WARMUP_SECONDS, " smoke=", _smoke)

func _timed_advance(ticks: int) -> bool:
	var begin: int = Time.get_ticks_usec()
	var ok: bool = host.session.advance_time(ticks)
	_ticks.record((Time.get_ticks_usec() - begin) / 1000.0)
	return ok

func _process(_delta: float) -> void:
	if _done or host == null: return
	var now: int = Time.get_ticks_usec()
	var elapsed: float = (now - _start) / 1000000.0
	if _warm:
		_label.text = "RENDERER SPIKE " + _profile + " · Warming up"
		if elapsed < (1.0 if _smoke else Config.WARMUP_SECONDS): return
		_warm = false; _start = now; _last_frame = now
		if _profile == "C": host.set_speed("1x")
		return
	var frame_ms: float = (now - _last_frame) / 1000.0
	_last_frame = now
	_frames.record(frame_ms)
	if _profile == "C":
		if host.step(frame_ms / 1000.0) > 0: spike.refresh_shadow_policy(host)
		# Deterministic, smooth cosmetic tour; does not change authoritative positions.
		host.camera_controller.rotate_by(frame_ms / 1000.0 * 0.08)
		host.camera_controller.pan(Vector2(sin(elapsed * 0.05), cos(elapsed * 0.05)) * frame_ms * 0.01)
	elif _profile == "D":
		if host.step(frame_ms / 1000.0) > 0: spike.refresh_shadow_policy(host)
	if _profile == "D" and elapsed >= _next_action:
		_interact(); _next_action += 1.0
	if elapsed >= _next_sample:
		_sample(elapsed); _next_sample += 1.0
		_label.text = "SPIKE %s · %ds / %ds · %d FPS" % [_profile, int(elapsed), int(Config.DURATIONS[_profile]), int(Performance.get_monitor(Performance.TIME_FPS))]
	if elapsed >= (3.0 if _smoke else Config.DURATIONS[_profile]):
		_done = true
		call_deferred("_finish", elapsed)

func _sample(elapsed: float) -> void:
	if _samples.size() >= Config.SAMPLE_CAP: return
	var rid: RID = get_viewport().get_viewport_rid()
	var cpu: float = RenderingServer.viewport_get_measured_render_time_cpu(rid)
	var gpu: float = RenderingServer.viewport_get_measured_render_time_gpu(rid)
	_samples.append({"seconds": elapsed, "engine_fps": Performance.get_monitor(Performance.TIME_FPS),
		"engine_process_ms": Performance.get_monitor(Performance.TIME_PROCESS) * 1000.0,
		"viewport_render_cpu_ms": cpu if cpu > 0.0 else null, "viewport_render_gpu_ms": gpu if gpu > 0.0 else null,
		"static_memory_bytes": Performance.get_monitor(Performance.MEMORY_STATIC), "video_memory_bytes": Performance.get_monitor(Performance.RENDER_VIDEO_MEM_USED),
		"draw_calls": Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME), "visible_objects": Performance.get_monitor(Performance.RENDER_TOTAL_OBJECTS_IN_FRAME),
		"primitives": Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME), "tick": host.coordinator.tick(), "pending_ticks": host.coordinator.runner.status().pending_ticks})

func _interact() -> void:
	_input_start = Time.get_ticks_usec()
	var name: String = ""
	match _action % 8:
		0:
			name = "pan"
			var down := InputEventScreenTouch.new(); down.index = 0; down.position = Vector2(300, 200); down.pressed = true; host.handle_world_input(down)
			var motion := InputEventScreenDrag.new(); motion.index = 0; motion.position = Vector2(330, 220); host.handle_world_input(motion)
			down.position = motion.position; down.pressed = false; host.handle_world_input(down)
		1:
			name = "zoom"
			var wheel := InputEventMouseButton.new(); wheel.position = Vector2(300, 200); wheel.button_index = MOUSE_BUTTON_WHEEL_UP if _action % 16 == 1 else MOUSE_BUTTON_WHEEL_DOWN; wheel.pressed = true; host.handle_world_input(wheel)
		2: name = "rotate"; host.camera_controller.rotate_by(0.1)
		3:
			name = "select"
			var candidates: Array = host.selection.projected_candidates(host.world.pool(), host.camera)
			for item: Dictionary in candidates:
				if host.blocks_world(item.screen): continue
				var tap := InputEventScreenTouch.new(); tap.index = 0; tap.position = item.screen; tap.pressed = true; host.handle_world_input(tap); tap.pressed = false; host.handle_world_input(tap); break
		4: name = "clear"; host.panel.clear_requested.emit()
		5: name = "Pause"; host.time_controls.buttons["Pause"].pressed.emit()
		6: name = "1x"; host.time_controls.buttons["1x"].pressed.emit()
		7: name = "Fast"; host.time_controls.buttons["Fast"].pressed.emit()
	if _input_labels.size() < Config.INPUT_CAP: _input_labels.append({"action": name, "selected": host.selection.selected_id(), "speed": host.coordinator.runner.status().speed})
	_action += 1

func _after_draw() -> void:
	if _first_visible_ms == 0.0:
		_first_visible_ms = (Time.get_ticks_usec() - _launch) / 1000.0
		if _launch_unix_ms > 0: _wall_first_ms = Time.get_unix_time_from_system() * 1000.0 - _launch_unix_ms
	if _input_start > 0:
		_inputs.record((Time.get_ticks_usec() - _input_start) / 1000.0)
		_input_start = 0
	if _capture_pending and _warm and (Time.get_ticks_usec() - _start) / 1000000.0 >= (0.5 if _smoke else Config.WARMUP_SECONDS - 1.0):
		_capture_pending = false
		get_viewport().get_texture().get_image().save_png(_output.path_join(_profile + ".png"))

func _write_numbers(path: String, values: PackedFloat64Array) -> void:
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_line("milliseconds")
	for value: float in values: file.store_line(str(value))

func _finish(elapsed: float) -> void:
	await RenderingServer.frame_post_draw
	var frame_stats: Dictionary = _frames.summary()
	var control: RefCounted = preload("res://app/gameplay/starting_island.gd").create()
	control.advance_time(host.coordinator.tick())
	var authority_equal: bool = control.snapshot() == host.session.snapshot()
	var metadata: Dictionary = {"device_model": OS.get_model_name(), "cpu": OS.get_processor_name(), "os": OS.get_name(), "os_version": OS.get_version(),
		"gpu": RenderingServer.get_video_adapter_name(), "gpu_vendor": RenderingServer.get_video_adapter_vendor(), "rendering_method": RenderingServer.get_current_rendering_method(),
		"engine": Engine.get_version_info().string, "resolution": [get_window().size.x, get_window().size.y], "physical_mobile_test": OS.has_feature("android") or OS.has_feature("ios")}
	var result: Dictionary = {"profile": _profile, "smoke_only": _smoke, "elapsed_seconds": elapsed, "config": Config.manifest(), "hardware": metadata,
		"scene_construct_ms": _load_ms, "scene_first_post_draw_ms": _first_visible_ms, "launcher_to_first_post_draw_ms": _wall_first_ms,
		"frame_ms": frame_stats, "effective_fps": 1000.0 / frame_stats.mean, "tick_ms": _ticks.summary(), "input_to_post_draw_ms": _inputs.summary(),
		"input_events": _input_labels, "samples": _samples, "caps": spike.counts(host), "authoritative_population": host.session.snapshot().world.villagers.size(),
		"authority_unchanged": host.session.snapshot() == _initial if _profile in ["A", "B"] else null, "final_tick": host.coordinator.tick(),
		"control_without_spike_snapshot_equal": authority_equal, "initial_snapshot_digest": JSON.stringify(_initial, "", true).sha256_text(), "final_snapshot_digest": JSON.stringify(host.session.snapshot(), "", true).sha256_text(),
		"runner": host.coordinator.runner.status(), "unavailable": {"thermal": "Not collected by Godot; see physical-device helper/procedure", "process_rss": "See external launcher samples if available",
		"full_cpu_frame": "Engine process and viewport CPU render timings are partial stages, not a synthesized total", "input_to_photon": "Post-draw is a scripted engine proxy, not physical touch-to-display latency", "zero_render_timing": "Null means monitor unsupported/unavailable, never zero cost"}}
	var file := FileAccess.open(_output.path_join(_profile + ".json"), FileAccess.WRITE); file.store_string(JSON.stringify(result, "	", true)); file.close()
	_write_numbers(_output.path_join(_profile + "-frames.csv"), _frames.values())
	_write_numbers(_output.path_join(_profile + "-ticks.csv"), _ticks.values())
	_write_numbers(_output.path_join(_profile + "-input.csv"), _inputs.values())
	print("BENCH_COMPLETE profile=", _profile, " elapsed=", elapsed, " fps=", result.effective_fps, " frames=", frame_stats.count, " tick=", result.final_tick, " dropped=", frame_stats.dropped)
	spike.uninstall()
	get_tree().quit(0)
