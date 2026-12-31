extends SceneTree
## Use real viewport input on the direct sandbox, including the small layout.
const Scene = preload("res://prototypes/eod_agents/people_demo.tscn")
const Run = preload("res://prototypes/eod_agents/crew_run.gd")
const INTEREST := [23,66,21,25,42,26,16]
var out := ""
var scene: Node3D
var panel: CanvasLayer

func _initialize() -> void:
	assert(OS.is_debug_build())
	var args := OS.get_cmdline_user_args()
	if args:
		assert(RenderingServer.get_current_rendering_method()=="mobile")
		out = args[0]
	call_deferred("test")

func click(button: Control, fraction := 0.5) -> void:
	var p := button.get_global_transform_with_canvas()*(button.size*Vector2(fraction,0.5))
	var motion := InputEventMouseMotion.new()
	motion.position = p
	motion.global_position = p
	root.push_input(motion,true)
	for down in [true,false]:
		var e := InputEventMouseButton.new()
		e.position = p
		e.global_position = p
		e.button_index = MOUSE_BUTTON_LEFT
		e.pressed = down
		root.push_input(e,true)
		await process_frame

func key(code: Key) -> void:
	for pressed in [true,false]:
		var input := InputEventKey.new()
		input.pressed = pressed
		input.keycode = code
		root.push_input(input,true)

func shot(name: String) -> void:
	await process_frame
	if out:
		await RenderingServer.frame_post_draw
		var image := root.get_texture().get_image()
		assert(image.save_jpg(out.path_join(name+".jpg"),0.95)==OK)

func test() -> void:
	root.size = Vector2i(1280,720)
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	panel = scene.hud.crew
	panel.set_process(false)
	scene.play.rate = 4
	scene.play.spend(500000)
	scene.show_frame()
	var before: Dictionary = scene.play.source.session.snapshot()
	await process_frame
	await shot("entry")
	await click(scene.hud.crew_button)
	assert(panel.visible and not scene.hud.visible and panel.board.frame.tick==0)
	panel._process(1.0)
	assert(panel.board.frame.tick==1)
	await click(panel.speed)
	panel._process(0.25)
	assert(panel.board.frame.tick==2)
	await click(panel.play)
	assert(not panel.playing)
	await click(panel.next)
	assert(panel.board.frame.tick==9)
	key(KEY_LEFT)
	assert(panel.board.frame.tick==2)
	await click(panel.slider,0.51)
	assert(panel.board.frame.tick in [36,37,38] and not panel.playing)
	for i in Run.KEYS.size():
		await click(panel.tabs[i])
		assert(panel.board.key==Run.KEYS[i])
		var original := JSON.stringify(panel.data).sha256_text()
		panel.seek(INTEREST[i])
		await shot(Run.KEYS[i])
		panel.seek(999)
		assert(panel.board.frame.done)
		assert(panel.board.frame.delivered==(3 if i==4 else 6))
		await click(panel.play)
		assert(panel.playing and panel.board.frame.tick==0)
		panel._process(100)
		assert(panel.board.frame.done and not panel.playing)
		assert(original==JSON.stringify(panel.data).sha256_text())
	scene._process(1.0)
	assert(scene.play.seconds()==2 and scene.play.source.session.snapshot()==before)
	key(KEY_ESCAPE)
	assert(not panel.visible and scene.hud.visible)
	scene._process(0.25)
	assert(scene.play.seconds()==3 and scene.play.rate==4)
	root.size = Vector2i(832,468)
	await process_frame
	scene.show_frame()
	await process_frame
	key(KEY_K)
	assert(panel.visible)
	await click(panel.tabs[1])
	panel.seek(64)
	await shot("approach-small")
	await click(panel.back)
	assert(not panel.visible)
	scene.selected = 37
	key(KEY_C)
	await click(scene.hud.choices.tabs[3])
	var row: Dictionary = scene.hud.choices.records[37]
	assert(row.scheduled=="rest" and row.proposal.selected_action=="socialize" and not row.visit_agreed)
	await shot("priority-small")
	key(KEY_ESCAPE)
	assert(scene.hud.visible and not scene.hud.choices.visible)
	print("CREW_UI_OK cases, click, seek, previous, next, 1x and 4x, replay, pause, return, priority")
	quit()
