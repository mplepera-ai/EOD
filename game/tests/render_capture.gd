extends SceneTree
const Fixture = preload("res://tests/fixtures/presentation_scenario.gd")
const Builder = preload("res://presentation/read_models/world_view_builder.gd")
const WorldRoot = preload("res://presentation/world/world_root.tscn")

func _initialize() -> void:
	call_deferred("capture")

func capture() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	if args.size() != 1 or DisplayServer.get_name() == "headless":
		print("CAPTURE_FAILED expected output PNG and a real rendering display")
		quit(1)
		return
	root.size = Vector2i(1920, 1440)
	var session: RefCounted = Fixture.create()
	var before: Dictionary = session.snapshot()
	var view: RefCounted = Builder.build(before)
	var world: Node3D = WorldRoot.instantiate()
	root.add_child(world)
	var applied: Dictionary = world.apply_view(view)
	if not applied.ok or RenderingServer.get_current_rendering_method() != "mobile":
		print("CAPTURE_FAILED application or renderer mismatch ", applied)
		world.free()
		quit(1)
		return
	for frame: int in range(8):
		await process_frame
		await RenderingServer.frame_post_draw
	var image: Image = root.get_texture().get_image()
	var saved: Error = image.save_png(args[0])
	var intact: bool = session.snapshot() == before
	print("P1A2_RENDER engine=", Engine.get_version_info().string, " method=", RenderingServer.get_current_rendering_method(), " adapter=", RenderingServer.get_video_adapter_name())
	print("P1A2_CAPTURE width=", image.get_width(), " height=", image.get_height(), " villagers=", applied.visible.villager, " objects=", applied.visible.world_object, " view_digest=", view.material_digest(), " authority_unchanged=", intact, " save_error=", saved)
	world.free()
	quit(0 if saved == OK and intact else 1)
