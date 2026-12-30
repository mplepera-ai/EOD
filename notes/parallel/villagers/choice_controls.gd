extends SceneTree
## Optional argument captures the same interactions on Mobile.
const Scene = preload("res://prototypes/eod_agents/people_demo.tscn")
var out := ""
var scene: Node3D
var panel: CanvasLayer

func _initialize() -> void:
	assert(OS.is_debug_build())
	var args := OS.get_cmdline_user_args()
	if args:
		assert(RenderingServer.get_current_rendering_method()=="mobile")
		out = args[0]
	call_deferred("check_scene")

func shot(key: String) -> void:
	await process_frame
	if out:
		await RenderingServer.frame_post_draw
		var img := root.get_texture().get_image()
		assert(img.save_jpg(out.path_join(key+".jpg"),0.94)==OK)

func check_scene() -> void:
	root.size = Vector2i(1280,720)
	scene = Scene.instantiate()
	root.add_child(scene)
	scene.set_process(false)
	panel = scene.hud.choices
	scene.play.rate = 4
	scene.play.spend(2875000)
	scene.show_frame()
	assert(scene.play.seconds()==11.5 and scene.play.source.tick==12)
	var before: Dictionary = scene.play.source.session.snapshot()
	scene.selected = 37
	scene.hud.open_button.pressed.emit()
	assert(panel.visible and not scene.hud.visible)
	assert(panel.result.preference.action=="fell")
	await shot("forester")
	panel.slider.value = 8200
	assert(panel.result.preference.action=="eat")
	var p: Dictionary = panel.result.preference
	panel.switches[2].button_pressed = true
	panel.switches[2].pressed.emit()
	assert(panel.result.preference==p and panel.result.household.late_hold)
	await shot("meal-held")
	panel.reset.pressed.emit()
	assert(panel.result.preference.action=="fell" and not panel.result.household.late_hold)
	panel.tabs[1].pressed.emit()
	assert(panel.result.preference.action=="haul")
	await shot("carrier")
	panel.slider.value = 7800
	assert(panel.result.preference.action=="rest")
	for i in [1,0]:
		panel.switches[i].button_pressed = false
		panel.switches[i].pressed.emit()
	assert(panel.result.preference.action=="idle" and panel.result.excluded.size()==2)
	await shot("idle")
	panel.tabs[2].pressed.emit()
	assert(panel.result.preference.action=="socialize")
	await shot("fern")
	panel.slider.value = 2000
	assert(panel.result.preference.action=="pray")
	await shot("prayer")
	panel.slider.value = 5000
	assert(panel.result.tie_break.action_keys==["pray","socialize"])
	root.size = Vector2i(832,468)
	await shot("tie")
	panel.tabs[3].pressed.emit()
	assert(panel.person==37 and panel.records[37].tick==0 and not panel.records[37].mutual)
	await shot("neighbor")
	panel.nav[1].pressed.emit()
	assert(panel.person!=37)
	panel.nav[0].pressed.emit()
	assert(panel.person==37)
	scene._process(1.0)
	assert(scene.play.seconds()==11.5 and scene.play.rate==4 and scene.play.source.session.snapshot()==before)
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = KEY_ESCAPE
	panel._input(event)
	assert(not panel.visible and scene.hud.visible)
	scene._process(0.125)
	assert(scene.play.seconds()==12 and scene.review.values().front().tick==12)
	scene.play.rate = 0
	event.keycode = KEY_C
	scene._unhandled_input(event)
	assert(panel.visible and panel.records.values().front().tick==12)
	panel.back.pressed.emit()
	assert(scene.play.rate==0 and not panel.visible)
	print("CHOICE_UI_OK 3 scenarios, reset, hold, idle, tie, neighbor, no lookahead, freeze, resume")
	quit()
