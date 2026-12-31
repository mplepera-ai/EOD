extends SceneTree
## Runs without revision-specific dependencies in both pinned game trees.
var folder: String
var stage: Node3D
var count := 0

func _initialize() -> void:
	call_deferred("run")

func swap(path: String) -> void:
	if stage:
		stage.free()
	stage = load("res://prototypes/eod_visual/"+path+".tscn").instantiate()
	root.add_child(stage)
	current_scene = stage
	stage.set_process(false)

func save_frame(label: String) -> void:
	for i in 4:
		await RenderingServer.frame_post_draw
	var screen := root.get_texture().get_image()
	var ok := screen.save_png(folder.path_join(label+".png"))
	assert(ok==OK)
	count += 1
	print(label," ",int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),
		" draws  ",int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))," primitives")

func run() -> void:
	folder = OS.get_cmdline_user_args()[0]
	if OS.is_debug_build():
		var rendering_method := RenderingServer.get_current_rendering_method()
		assert(rendering_method=="mobile")
	swap("showcase")
	stage.set_look(1)
	stage.home(25.6)
	stage.pose(0.9)
	await save_frame("grove")
	swap("labor")
	stage.select(0)
	stage.view = 2
	stage.sample(0.39)
	await save_frame("face")
	stage.select(-1)
	stage.sample(2.12)
	await save_frame("work")
	stage.sample(10.18)
	await save_frame("carry")
	swap("construction")
	stage.ui.visible = false
	stage.sample(41)
	await save_frame("cottage")
	stage.sample(8.2)
	await save_frame("timber")
	swap("village")
	stage.ui.visible = false
	stage.sample(31.5)
	stage.view(Vector3.ZERO,66)
	await save_frame("wide")
	stage.view(Vector3(-21.4,0,-19.4),25.6)
	await save_frame("lane")
	stage.view(Vector3(-23,0,8),25.6)
	await save_frame("water")
	stage.view(Vector3(-29,0,-20),19.2)
	await save_frame("homes")
	swap("sanctuary")
	stage.hud.visible = false
	stage.present(11)
	await save_frame("temple")
	stage.present(12)
	stage.view(Vector3(-34,3.21,1.6),10.48,3.866,0.417)
	await save_frame("gathering")
	print("REV_CAPTURE_OK matched ",count)
	quit()
