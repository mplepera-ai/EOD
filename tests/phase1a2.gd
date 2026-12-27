extends RefCounted
const Builder = preload("res://presentation/read_models/world_view_builder.gd")
const View = preload("res://presentation/read_models/world_view_state.gd")
const WorldRoot = preload("res://presentation/world/world_root.tscn")
const Fixture = preload("res://tests/fixtures/presentation_scenario.gd")
const Session = preload("res://app/bootstrap/world_session.gd")
var t: SceneTree

func _init(runner: SceneTree) -> void:
	t = runner

func check(ok: bool, label: String) -> void:
	t.check(ok, label)

func test_projection() -> void:
	var s: RefCounted = Fixture.create()
	var source: Dictionary = s.snapshot()
	var original: Dictionary = source.duplicate(true)
	var view: RefCounted = Builder.build(source)
	check(source == original and s.snapshot() == original, "builder never mutates completed source or live session")
	var data: Dictionary = view.snapshot()
	check(data.world_id == source.world.world_id and data.tick == source.world.tick, "view provenance from one completed snapshot")
	check(data.island.width_cm == 16000 and data.island.depth_cm == 16000 and data.island.origin == "center_xz", "island dimensions preserved as integers")
	check(view.entities().size() == 43 and view.sites().size() == 4, "40 villagers and three world objects projected")
	var last: int = 0
	var villagers: int = 0
	for entity: Dictionary in data.entities:
		check(entity.entity_id > last, "visual entities in stable EntityId order")
		last = entity.entity_id
		var presence: Dictionary = s.read_spatial("presences", entity.entity_id)
		check(entity.x_cm is int and entity.z_cm is int and entity.x_cm == presence.x_cm and entity.z_cm == presence.z_cm and entity.site_id == presence.site_id and entity.state == presence.state, "authoritative presence fidelity " + str(last))
		if entity.kind == "villager":
			villagers += 1
			check(entity.display == {"alive": s.read_human("villagers", last).alive}, "minimal human display whitelist")
		else:
			check(entity.display == {"object_type": s.read_spatial("objects", last).object_type}, "minimal object display whitelist")
	check(villagers == 40, "exactly one visual per authored villager presence")
	last = 0
	for site: Dictionary in data.sites:
		check(site.site_id > last and site == s.read_spatial("sites", site.site_id), "ordered faithful detached sites")
		last = site.site_id
	var digest: String = view.material_digest()
	data.entities[0].x_cm = -999
	data.entities[0].display.alive = false
	data.sites[0].tags.clear()
	data.island.width_cm = 1
	var returned: Array = view.entities()
	returned[0].display.clear()
	var returned_sites: Array = view.sites()
	returned_sites[0].tags.append("leak")
	check(view.material_digest() == digest and s.snapshot() == original and source == original, "all nested public DTO reads are detached")
	source.world.spatial.presences[0].x_cm += 1
	source.world.spatial.sites[0].tags.clear()
	source.world.villagers[0].alive = false
	check(view.material_digest() == digest and s.snapshot() == original, "view retains no source aliases")
	var shuffled: Dictionary = original.duplicate(true)
	for field: String in ["sites", "presences", "objects"]: shuffled.world.spatial[field].reverse()
	shuffled.world.villagers.reverse()
	check(Builder.build(shuffled).material_digest() == digest, "equivalent shuffled sources produce identical ordered view digest")
	var hidden: Dictionary = original.duplicate(true)
	hidden.ledger = {"hidden_objective_fact": "SECRET_SENTINEL"}
	hidden.world.villagers[0].private_fact = "SECRET_SENTINEL"
	hidden.world.villagers[0].beliefs = [{"hidden": "SECRET_SENTINEL"}]
	check(Builder.build(hidden).material_digest() == digest and not JSON.stringify(view.snapshot()).contains("SECRET_SENTINEL"), "projection excludes ledger hidden facts beliefs and unrequested fields")
	check(Builder.build(Session.new().snapshot()).entities().is_empty(), "unlocated generic world gains no visual entities")
	print("P1A2_VIEW villagers=40 objects=3 sites=4 digest=", digest)

func test_refresh_and_pool() -> void:
	var s: RefCounted = Fixture.create()
	var before: Dictionary = s.snapshot()
	var view: RefCounted = Builder.build(before)
	var world: Node3D = WorldRoot.instantiate()
	t.root.add_child(world)
	var pool: Node3D = world.pool()
	check(pool.capacity() == {"villager": 50, "world_object": 8, "active": 0}, "production pool preallocates bounded inert proxies")
	check(world.apply_view(view).ok, "production WorldRoot accepts completed view")
	var mapping: Dictionary = pool.mapping()
	check(mapping.size() == 43 and pool.get_child_count() == 58, "all entities visible without allocating beyond pool")
	for entity: Dictionary in view.entities():
		check(pool.visual_position(entity.entity_id) == Vector3(entity.x_cm / 100.0, 0, entity.z_cm / 100.0), "centimeters convert at visual boundary")
	check(world.apply_view(view).ok and pool.mapping() == mapping and s.snapshot() == before, "reapplying identical view preserves proxy identity and authority")
	var reduced: Dictionary = view.snapshot()
	var removed: int = reduced.entities[0].entity_id
	reduced.entities.remove_at(0)
	check(world.apply_view(View.new(reduced)).ok and not pool.mapping().has(removed), "removed entity releases proxy")
	for id: int in pool.mapping(): check(pool.mapping()[id] == mapping[id], "retained entity keeps its proxy")
	var replacement: Dictionary = view.entities()[0]
	replacement.entity_id = 100000
	reduced.entities.append(replacement)
	check(world.apply_view(View.new(reduced)).ok and pool.mapping()[100000] == mapping[removed] and pool.get_child_count() == 58, "new entity reuses released proxy without growth")
	check(world.apply_view(view).ok, "original complete view restores display")
	var hidden_proxy: Node3D = pool.get_child(0)
	hidden_proxy.visible = false
	var expanded: Dictionary = view.snapshot()
	var additional: Dictionary = view.entities()[0]
	additional.entity_id = 400000
	expanded.entities.append(additional)
	check(world.apply_view(View.new(expanded)).ok and hidden_proxy.visible, "refresh restores visibility of an owned proxy")
	var instances: Dictionary = {}
	for instance_id: int in pool.mapping().values(): instances[instance_id] = true
	check(instances.size() == 44 and pool.mapping()[view.entities()[0].entity_id] == mapping[view.entities()[0].entity_id], "cosmetic hiding cannot free an owned slot or alias visual identities")
	check(world.apply_view(view).ok, "temporary added visual releases normally")
	var stable: Dictionary = pool.mapping()
	var displayed: Dictionary = world.applied_view()
	var over: Dictionary = view.snapshot()
	for index: int in range(11):
		var added: Dictionary = view.entities()[0]
		added.entity_id = 200000 + index
		over.entities.append(added)
	var exhausted: Dictionary = world.apply_view(View.new(over))
	check(not exhausted.ok and exhausted.error == "pool_exhausted" and exhausted.required.villager == 51, "villager pool exhaustion explicit")
	check(pool.mapping() == stable and world.applied_view() == displayed and pool.get_child_count() == 58, "failed refresh leaves entire previous display intact")
	over = view.snapshot()
	for index: int in range(6):
		var added: Dictionary = view.entities()[-1]
		added.entity_id = 300000 + index
		over.entities.append(added)
	check(world.apply_view(View.new(over)).get("error") == "pool_exhausted" and pool.mapping() == stable, "object pool exhaustion explicit and atomic")
	for mode: String in ["duplicate", "float", "bad_kind", "display", "site"]:
		var bad: Dictionary = view.snapshot()
		match mode:
			"duplicate": bad.entities.append(bad.entities[0].duplicate(true))
			"float": bad.entities[0].x_cm = 1.0
			"bad_kind": bad.entities[0].kind = "unknown"
			"display": bad.entities[0].display = null
			"site": bad.sites[0].radius_cm = true
		check(not world.apply_view(View.new(bad)).ok and pool.mapping() == stable and world.applied_view() == displayed, "malformed display rejected before any refresh " + mode)
	# Scene nodes can move cosmetically; they have no path back into authority.
	pool.get_child(0).position = Vector3(999, 999, 999)
	var readback: Dictionary = world.applied_view()
	readback.entities.clear()
	check(s.snapshot() == before and world.applied_view() == displayed and view.snapshot() == displayed, "visual/readback mutation cannot write authoritative state or completed DTO")
	check(world.apply_view(view).ok, "accepted view overwrites cosmetic drift")
	var children: Array = pool.get_children()
	for proxy: Node in children: check(proxy.get_script() == null and not proxy.is_processing() and not proxy.is_physics_processing(), "pooled proxy inert without per-entity callbacks")
	check(world.apply_view(Builder.build(Session.new().snapshot())).ok and pool.mapping().is_empty(), "empty completed world releases all visuals")
	check(world.apply_view(view).ok and pool.get_child_count() == 58, "released capacity reusable across complete worlds")
	check(s.snapshot() == before, "all refresh success/failure paths preserve full session material state")
	print("P1A2_POOL villager_capacity=50 object_capacity=8 reuse=PASS removal=PASS exhaustion=EXPLICIT_ATOMIC authority=UNCHANGED")
	world.free()

func forbidden(source: String) -> bool:
	return source.contains("res://presentation/")

func scan(path: String) -> int:
	var count: int = 0
	var dir := DirAccess.open(path)
	for file: String in dir.get_files():
		if file.ends_with(".gd"):
			count += 1
			check(not forbidden(FileAccess.get_file_as_string(path.path_join(file))), "authoritative dependency excludes presentation " + file)
	for folder: String in dir.get_directories(): count += scan(path.path_join(folder))
	return count

func test_boundaries_and_smoke() -> void:
	var files: int = scan("res://domain") + scan("res://simulation")
	check(forbidden('preload("res://presentation/read_models/world_view_state.gd")'), "negative control reverse presentation dependency")
	for path: String in ["presentation/read_models/world_view_state.gd", "presentation/read_models/world_view_builder.gd", "presentation/world/world_root.gd", "presentation/entities/entity_visual_pool.gd"]:
		var source: String = FileAccess.get_file_as_string("res://" + path)
		check(not source.contains("res://app/") and not source.contains("res://domain/") and not source.contains("res://simulation/") and not source.contains("res://persistence/") and not source.contains("res://tests/"), "presentation cannot retain live authoritative dependency " + path)
		check(not source.contains("func _process(") and not source.contains("func _physics_process(") and not source.contains("Input."), "no frame-driven simulation or controls " + path)
	var world: Node3D = WorldRoot.instantiate()
	t.root.add_child(world)
	check(world.get_node("Camera3D") is Camera3D and world.get_node("Sun") is DirectionalLight3D and world.get_node("WorldEnvironment") is WorldEnvironment, "production scene instantiates fixed camera light environment")
	var s: RefCounted = Fixture.create()
	check(world.apply_view(Builder.build(s.snapshot())).ok and world.get_node("FirstMiracleIslandShell").visible, "production island shell and complete fixture smoke")
	check(world.get_node("FirstMiracleIslandShell/Land").scale == Vector3(80, 3, 80), "island shell matches configured dimensions")
	check(world.get_node("FirstMiracleIslandShell/Sites").get_child_count() == 4, "noninteractive site display markers instantiated")
	check(ProjectSettings.get_setting("rendering/renderer/rendering_method") == "mobile", "accepted Mobile renderer unchanged")
	world.free()
	print("P1A2_SCENE production=WorldRoot shell=FirstMiracleIslandShell smoke=PASS; boundary_files=", files, " reverse_dependency_negative_control=PASS")
