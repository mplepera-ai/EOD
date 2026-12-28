extends SceneTree
const Clock = preload("res://app/gameplay/play_clock.gd")
var now := 0
func _initialize():
	call_deferred("run")

func run():
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")):
		printerr("Use a fresh isolated test profile")
		quit(2)
		return
	var args := OS.get_cmdline_user_args()
	var which := args[0]
	var action := args[1]
	var shortcut := args[2]
	assert(which in ["sacred_focus","touch_discovery"] and action in ["Fast","Pause"] and shortcut in ["F7","F8"])
	var scene = load("res://preview/"+which+".tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.set_process(false)
	await process_frame
	var runner = scene.coordinator.runner
	scene.play_clock = Clock.new(func(): return now)
	assert(runner.status().speed=="1x")
	var base := float(runner.status().pending_ticks)
	now=250000
	if which=="touch_discovery": scene.action(action)
	else: scene.set_speed(action)
	now=500000
	scene._process(0.25)
	var got: float=scene.fields.tick+runner.status().pending_ticks-base
	print("CLOCK ",which," ",action," expected=",1.25 if action=="Fast" else 0.25," actual=",got)
	if which=="touch_discovery": scene.action("Pause")
	else: scene.set_speed("Pause")
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	print("FOCUS_OUT ",which," foreground=",scene.play_clock.foreground())
	scene.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	assert(scene.play_clock.foreground())
	var key:=InputEventKey.new()
	key.keycode=KEY_F8 if shortcut=="F8" else KEY_F7
	key.pressed=true
	root.push_input(key,true)
	print(shortcut," ",which," started=",scene.checkpoint_worker!=null)
	for frame in 4: await process_frame
	print("PROBE_END ",which)
	quit()
