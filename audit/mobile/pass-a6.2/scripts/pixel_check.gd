extends SceneTree
## Run from outside the disposable project. Do not use --quit-after.
const EXPECTED := {156: "381ff58f17606118b7854a46d991d9a32da1d43ba9d6742851ca1b48acdac621",
	288: "be5af9cfbd72d286c4e212203a550091d0dd057ffcf27d3707030ece14a95ffc"}
const MAIN := "res://performance/benchmark.tscn"
const SUCCESS := "A62_PREFLIGHT_OK"
var target: int
var scene: PackedScene
var control: Dictionary
var error := ""

class RejectSession extends RefCounted:
	func advance_time(_ticks: int) -> bool: return false

class RejectView extends Node3D:
	func apply_view(_view: RefCounted) -> Dictionary:
		return {"ok": false, "error": "Injected refresh failure"}

func _initialize() -> void:
	call_deferred("run")

func fail(message: String) -> bool:
	error = message
	return false

func run() -> void:
	if not verify():
		printerr("PREFLIGHT_FAIL ", error)
		quit(1)
		return
	print(SUCCESS)
	quit(0)

func verify() -> bool:
	var args := OS.get_cmdline_user_args()
	if args.is_empty(): return fail("missing workload")
	target = int(args[0])
	if not EXPECTED.has(target): return fail("invalid workload")
	if Engine.get_version_info().string != "4.7.2-stable (official)": return fail(Engine.get_version_info().string)
	if ProjectSettings.get_setting("application/run/main_scene") != MAIN: return fail("main scene")
	for key in ["rendering/renderer/rendering_method", "rendering/renderer/rendering_method.mobile"]:
		if ProjectSettings.get_setting(key) != "mobile": return fail("renderer " + key)
	for path in [MAIN, "res://performance/benchmark.gd", "res://performance/bounded_runner.gd", "res://performance/spike_config.gd"]:
		if not FileAccess.file_exists(path): return fail("missing " + path)
	scene = load(MAIN)
	if scene == null: return fail("cannot load benchmark")
	var probe = scene.instantiate()
	if probe == null or not probe.has_method("diagnostic_frame"): return fail("incomplete driver")
	var config = probe.Config
	var tag: String = probe.TAG
	var limit: int = probe.TARGET
	probe.free()
	if config.WARMUP_SECONDS != 10.0: return fail("warmup")
	if config.DURATIONS.C != target or limit != target: return fail("duration")
	if tag != "A6.2-8939e9e-C" + str(target): return fail("identifier")
	var session = load("res://app/gameplay/starting_island.gd").create()
	if not session.advance_time(target): return fail("independent control")
	control = session.snapshot()
	if control.world.villagers.size() != 40: return fail("population")
	print("CONFIG_OK ", tag)
	var cases := ["60fps"]
	if "suite" in args:
		cases.append_array(["30fps", "variable", "hitch", "backlog", "four", "three", "two", "2.1s", "large", "reject", "refresh"])
	for test: String in cases:
		if not exercise(test): return false
	print("VERIFIED target=", target, " cases=", cases.size(), " digest=", EXPECTED[target])
	return true

func exercise(test: String) -> bool:
	var driver = scene.instantiate()
	var host = driver.Gameplay.instantiate()
	host.automatic = false
	root.add_child(host)
	driver.host = host
	driver.spike = driver.Load.new()
	root.add_child(driver.spike)
	driver.spike.install(host)
	driver._frames = driver.Metrics.new(driver.Config.FRAME_CAP)
	driver._ticks = driver.Metrics.new(driver.Config.TICK_CAP)
	driver.begin_diagnostic()
	host.set_speed("1x")
	var result := deliver(driver, test)
	driver.spike.uninstall()
	driver.spike.free()
	host.free()
	driver.free()
	return result

func deliver(d: Node, test: String) -> bool:
	var host = d.host
	if test in ["reject", "refresh"]:
		var view := RejectView.new()
		if test == "reject": host.session = RejectSession.new()
		else: host.coordinator._world = view
		var ended: bool = d.diagnostic_frame(1000.0)
		view.free()
		var message := "Simulation advance rejected" if test == "reject" else "Injected refresh failure"
		if ended or not d._done or d.diagnostic_error != message: return fail(test + " status")
		if d._ticks._count != (0 if test == "reject" else 1): return fail(test + " count")
		if d.diagnostic_frame(9999.0): return fail(test + " repeated frame")
		print("CASE ", test, " rejected")
		return true
	var finish_count := 0
	var frames := 0
	var intervals := [10.0, 27.0, 59.0, 310.0, 7.0, 1100.0]
	var left: int = {"four": 4, "three": 3, "two": 2, "2.1s": 1, "large": 1, "backlog": 5}.get(test, 0)
	var supplied := 0.0
	while not d._done and frames < 30000:
		var dt := 1000.0
		match test:
			"60fps": dt = 1000.0 / 60.0
			"30fps": dt = 1000.0 / 30.0
			"variable": dt = intervals[frames % intervals.size()]
			"hitch": dt = 17000.0 if frames % 13 == 0 else 125.0
			_:
				if frames == target-left: dt = 2100.0 if test == "2.1s" else 60000.0
				elif frames > target-left: dt = 10.0
		supplied += dt / 1000.0
		if d.diagnostic_frame(dt): finish_count += 1
		frames += 1
		if d.diagnostic_error != "": return fail(test + " " + d.diagnostic_error)
	if d.diagnostic_frame(2000.0) or d.diagnostic_frame(2000.0) or finish_count != 1: return fail(test + " finalization")
	var tick: int = host.coordinator.tick()
	if tick != target or d._ticks._count != target or d._frames._count != frames: return fail(test + " terminal tick or samples")
	if left and d._frames.values()[target-left] != (2100.0 if test == "2.1s" else 60000.0): return fail("lost hitch")
	var pending: float = host.coordinator.runner.status().pending_ticks
	if absf(pending - (supplied - target)) > 0.00001: return fail("pending time")
	var rows: Array = host.session.cadence_diagnostics()
	if rows.size() * 12 != target: return fail("stage count")
	for i in range(rows.size()):
		if rows[i].tick != 12*(i+1): return fail("stage order")
		if rows[i].decision_events != (40 if i == 0 else 0): return fail("decision boundary")
		if rows[i].ledger_events != (40 if rows[i].tick in [12,144,192,276] else 0): return fail("threshold boundary")
	var snapshot: Dictionary = host.session.snapshot()
	if snapshot != control: return fail("control mismatch")
	if JSON.stringify(snapshot, "", true).sha256_text() != EXPECTED[target]: return fail("digest")
	print("CASE ", test, " tick=", tick, " samples=", d._ticks._count, " rows=", rows.size(), " pending=", pending, " control=true finishes=", finish_count)
	return true
