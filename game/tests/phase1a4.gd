extends RefCounted
const Gameplay = preload("res://app/gameplay/gameplay_shell.tscn")
const Load = preload("res://performance/representative_load.gd")
const Metrics = preload("res://performance/bounded_metrics.gd")
const Config = preload("res://performance/spike_config.gd")
var t: SceneTree
func _init(tree: SceneTree) -> void: t = tree
func check(ok: bool, label: String) -> void: t.check(ok, label)
func test_buffers() -> void:
	var buffer := Metrics.new(10)
	for number: int in range(1, 101): buffer.record(number)
	check(buffer.capacity() == 10 and buffer.values().size() == 10 and buffer.dropped == 90, "metric storage bounded under overflow")
	var summary: Dictionary = buffer.summary()
	check(summary.mean == 5.5 and summary.median == 5 and summary.p95 == 10 and summary.p99 == 10 and summary.max == 10, "nearest-rank statistics recomputable from raw data")
	var detached: PackedFloat64Array = buffer.values(); detached[0] = 999
	check(buffer.values()[0] == 1, "metric readback isolated")
	buffer.record(NAN); buffer.record(INF); buffer.record(-1)
	check(buffer.dropped == 90, "invalid values never pollute metric distribution")
	var empty := Metrics.new(0)
	check(empty.capacity() == 1 and empty.summary().mean == null, "unavailable metric has null rather than zero")
	check(Metrics.new(999999999).capacity() == Config.FRAME_CAP, "allocation capacity hard bound")
	check(Config.DURATIONS == {"A": 60.0, "B": 180.0, "C": 600.0, "D": 60.0} and Config.WARMUP_SECONDS == 10.0, "frozen profile durations plus explicit warm-up")
	check(Config.FRAME_CAP >= 120 * 600 and Config.SAMPLE_CAP >= 601 and Config.TICK_CAP >= 600 and Config.INPUT_CAP >= 60, "bounded capacities cover complete profiles")
	print("P1A4_METRICS bounded=PASS percentiles=nearest_rank unavailable=null overflow=EXPLICIT")

func test_spike() -> void:
	var host: Node3D = Gameplay.instantiate(); host.automatic = false
	t.root.add_child(host)
	var before: Dictionary = host.session.snapshot()
	var spike := Load.new(); t.root.add_child(spike)
	var original_shadows: Dictionary = {}
	for node: Node in host.find_children("*", "GeometryInstance3D", true, false): original_shadows[node] = node.cast_shadow
	spike.install(host)
	var counts: Dictionary = spike.counts(host)
	check(counts.shadow_casters == Config.SHADOW_CASTERS and counts.lights == Config.LIGHTS and counts.shadow_lights == 1, "explicit total live shadow/light caps")
	check(counts.particle_capacity == 560 and counts.crop_instances == 256 and counts.spike_nodes == 86, "representative particles/props/crops bounded and material")
	spike.install(host)
	check(spike.counts(host) == counts, "repeated install cannot multiply benchmark load")
	check(host.world.pool().mapping().size() == 43 and before.world.villagers.size() == 40, "accepted 40-villager three-object production pool remains")
	for label: String in ["Rain", "SignSparks"]:
		var particles: GPUParticles3D = spike.get_node(label)
		check(particles.amount <= Config.RAIN_PARTICLES and particles.use_fixed_seed and particles.draw_pass_1 != null and particles.emitting, "real seeded bounded visible particle system " + label)
	for child: Node in spike.get_children(): check(not child.is_processing() and not child.is_physics_processing(), "no per-prop simulation callbacks")
	spike.get_node("Rain").emitting = false
	spike.get_node("SignSparks").emitting = false
	host.camera_controller.pan(Vector2(40, 20)); host.camera_controller.rotate_by(0.2)
	host.set_speed("Pause"); host.step(20)
	check(host.session.snapshot() == before, "VFX toggles and benchmark cosmetic controls cannot mutate authority")
	spike.uninstall()
	check(spike.get_child_count() == 0, "spike removable without retained props")
	for node: Node in original_shadows: check(node.cast_shadow == original_shadows[node], "original production shadow settings restored")
	check(host.session.snapshot() == before and host.world.pool().mapping().size() == 43, "spike removal preserves session and production shell")
	spike.install(host)
	host.set_speed("1x")
	for frame: int in range(3):
		host.step(1.0); spike.refresh_shadow_policy(host)
		check(spike.counts(host).shadow_casters == 64 and spike._prior_shadows.size() == original_shadows.size(), "completed refresh preserves caster cap and bounded restoration inventory")
	spike.uninstall()
	check(spike.get_child_count() == 0, "removal safe after production replaces site nodes")
	check(load("res://performance/benchmark.tscn") is PackedScene, "benchmark production scene loads")
	var driver: String = FileAccess.get_file_as_string("res://performance/benchmark.gd")
	check(driver.contains('res://app/gameplay/gameplay_shell.tscn') and driver.contains('host.session.advance_time(ticks)') and not driver.contains('res://tests/'), "benchmark uses production shell and existing fixed tick API")
	var source: String = FileAccess.get_file_as_string("res://performance/representative_load.gd")
	check(not source.contains("res://domain/") and not source.contains("res://app/") and not source.contains("advance_time") and not source.contains("record_event"), "visual load has no authoritative dependency or command path")
	print("P1A4_SPIKE particles=560 crops=256 shadow_casters=64 lights=2 authority=UNCHANGED removable=PASS production_shell=PASS")
	spike.free(); host.free()
