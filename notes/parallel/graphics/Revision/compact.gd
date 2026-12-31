extends "res://prototypes/eod_visual/village/capture.gd"
## Optional review launcher. Keep UI and input coordinates at window resolution.
## Scaling lives only on this disposable review process's root window.
const SCALE := 0.75

func switch(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode==KEY_J and event.pressed and not event.echo:
		root.scaling_3d_scale = 1.0 if root.scaling_3d_scale<1.0 else SCALE
		print("Willow Bend  3D scale ",root.scaling_3d_scale,"   UI ",root.size)

func run() -> void:
	root.scaling_3d_scale = SCALE
	var args := OS.get_cmdline_user_args()
	if args.size()==2 and args[1]=="profile":
		await super.run()
		return
	root.window_input.connect(switch)
	var status := change_scene_to_packed(Scene)
	if status!=OK:
		quit(1)
		return
	await scene_changed
	print("Willow Bend  ·  J  75% / 100%    K  Lighting    Tab  Other studies")
	if args.size()==2 and args[1]=="check":
		folder = args[0]
		scene = current_scene
		scene.set_process(false)
		scene.view(Vector3(-21.4,0,-19.4),25.6)
		scene.sample(31.5)
		var actors: PackedVector3Array = scene.people.positions.duplicate()
		var target: Rect2 = scene.ui.button(2)
		var button := InputEventKey.new()
		button.keycode = KEY_J
		button.pressed = true
		for i in 3:
			await save("scale"+str(i))
			assert(root.scaling_3d_scale==(1.0 if i==1 else SCALE))
			assert(target==scene.ui.button(2) and actors==scene.people.positions)
			root.window_input.emit(button)
		print("SCALE_OK")
		quit()
