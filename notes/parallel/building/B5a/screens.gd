extends SceneTree
class SeeInput extends Node:
	var events: Array=[]
	func _input(e):
		if (e is InputEventScreenTouch or e is InputEventMouseButton) and e.pressed:
			events.append([e.get_class(),e.position,e.device])

var s:Node
var listener=SeeInput.new()
var out:String
func _initialize():
	assert(OS.is_debug_build())
	out=OS.get_cmdline_user_args()[0]
	call_deferred("_run")

func _event(at:Vector2, touch:bool, direct:bool):
	listener.events.clear()
	for pressed in [true,false]:
		var e
		if touch:
			e=InputEventScreenTouch.new()
			e.index=0
		else:
			e=InputEventMouseButton.new()
			e.button_index=MOUSE_BUTTON_LEFT
		e.position=at
		e.pressed=pressed
		if direct: root.push_input(e,true)
		else:
			Input.parse_input_event(e)
			Input.flush_buffered_events()
	await process_frame
	await RenderingServer.frame_post_draw
	print("input=",listener.events," direct=",direct," paused=",s.paused," inspect=",s.inspect," menu=",s.menu," profile=",s.profile)

func _capture(filename):
	await RenderingServer.frame_post_draw
	assert(root.get_texture().get_image().save_png(out.path_join(filename+".png"))==OK)
	print("SHOT ",filename," ",s.profile," ",s.state.tick," order=",s.order.get("kind","stop")," ",s.strip._story())

func _advance(tick):
	for i in 150:
		if s.order.is_empty() or s.state.tick==tick:
			break
		s._process(s._duration()-s.elapsed+0.000001)
	assert(s.state.tick==tick)

func _run():
	var scene=preload("res://prototypes/eod_build/worksite.tscn").instantiate()
	root.add_child(scene)
	root.add_child(listener)
	current_scene=scene
	s=scene.get_node("Temple")
	s.set_process(false)
	print("EMULATION=",ProjectSettings.get_setting("input_devices/pointing/emulate_mouse_from_touch"))
	for case in ["home","withdrawn","inspection","interrupted","hall"]:
		s._reset(case)
		s._present()
		var ticks={"home":[14,34,35],"withdrawn":[14,15],"inspection":[80,81],"interrupted":[7,8],"hall":[79,80,81]}
		for t in ticks[case]:
			_advance(t)
			await _capture(case+str(t))
	s._reset("hall")
	s._present()
	_advance(9)
	await RenderingServer.frame_post_draw
	var pos=s.strip.targets.pause.get_center()
	var inspect=s.strip.targets.inspect.get_center()
	var close:Vector2
	var mark=s.run.fingerprint()
	for direct in [true,false]:
		for touch in [true,false]:
			await _event(pos,touch,direct)
			if s.paused: await _event(pos,touch,direct)
			await _event(inspect,touch,direct)
			if s.inspect:
				close=s.strip.targets.close.get_center()
				await _event(close,touch,direct)
			assert(s.run.fingerprint()==mark)
	var menu=s.strip.targets.menu.get_center()
	await _event(menu,false,true)
	await _capture("more")
	await _event(s.strip.targets["inspection"].get_center(),false,true)
	print("DONE")
	quit()
