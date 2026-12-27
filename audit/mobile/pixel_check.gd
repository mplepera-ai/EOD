extends SceneTree
## Headless preflight for the disposable project only. Never starts a renderer gate.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	assert(ProjectSettings.get_setting("application/run/main_scene") == "res://performance/benchmark.tscn")
	assert(ProjectSettings.get_setting("rendering/renderer/rendering_method.mobile") == "mobile")
	var scene: PackedScene = load("res://performance/benchmark.tscn")
	var node := scene.instantiate()
	assert(node.has_method("_timed_advance"))
	node.free()
	var config = preload("res://performance/spike_config.gd")
	assert(config.DURATIONS.C == 156 and config.WARMUP_SECONDS == 10)
	var session: RefCounted = preload("res://app/gameplay/starting_island.gd").create()
	session.enable_cadence_diagnostics(16)
	for i in range(156): assert(session.advance_time(1))
	var rows: Array = session.cadence_diagnostics()
	assert(rows.size() == 13 and rows[11].tick == 144)
	var digest := JSON.stringify(session.snapshot(), "", true).sha256_text()
	print("HEADLESS_PIXEL_FIXTURE tick=156 stages=", rows.size(), " benchmark_digest=", digest)
	assert(digest == "381ff58f17606118b7854a46d991d9a32da1d43ba9d6742851ca1b48acdac621")
	print("PREFLIGHT_OK")
	quit()
