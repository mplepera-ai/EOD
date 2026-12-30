extends SceneTree
class InputLog extends Node:
	var pressed=[]
	func _input(e):
		if (e is InputEventMouseButton or e is InputEventScreenTouch) and e.pressed:
			pressed.append([e.get_class(),e.device])

func _initialize():
	assert(OS.is_debug_build())
	call_deferred("_go")

func _go():
	var scene=preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	var observer=InputLog.new()
	root.add_child(scene)
	root.add_child(observer)
	current_scene=scene
	var show=scene.get_node("Temple")
	var failures=0
	print("live scene default emulation=",Input.emulate_mouse_from_touch," processing=",show.is_processing())
	assert(show.is_processing())
	for kind in ["touch","mouse"]:
		show._reset("hall")
		while show.state.tick<9: await process_frame
		await RenderingServer.frame_post_draw
		assert(show.state.tick==9 and show.state.cargo.size()==2)
		var position=show.strip.targets.pause.get_center()
		var before=show.run.fingerprint()
		observer.pressed.clear()
		for press in [true,false]:
			var e
			if kind=="touch":
				e=InputEventScreenTouch.new()
				e.index=0
			else:
				e=InputEventMouseButton.new()
				e.button_index=MOUSE_BUTTON_LEFT
			e.pressed=press
			e.position=position
			Input.parse_input_event(e)
			await process_frame
			await RenderingServer.frame_post_draw
		for i in 8: await process_frame
		var ok=show.paused and before==show.run.fingerprint()
		print("PROBE ",kind," pause @9 events=",observer.pressed," paused=",show.paused," tick=",show.state.tick," cargo=",show.state.cargo," success=",ok)
		if not ok: failures+=1
	quit(1 if failures else 0)
