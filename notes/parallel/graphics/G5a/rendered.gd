extends "res://prototypes/eod_visual/village/capture.gd"
## Native X11 events arrive through the window and normal unhandled-input path.
## A second frame with a reference caption checks the pixels the player saw.
const EXPECT := [38,36,39,37,38]
var downs := 0
var ups := 0
var last_pixel := Vector2.ZERO
var failures := 0
var reference := Control.new()
var caption := ""

func observe(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT and event.device!=-1:
		if event.pressed:
			downs += 1
		else:
			ups += 1
			last_pixel = event.position

func draw_reference() -> void:
	var k: float = scene.ui.scale_factor()
	var pts := roundi(15*k)
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(caption,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
	var screen := Vector2(root.size)
	var box_width := width+36*k
	reference.draw_rect(Rect2((screen.x-box_width)/2,screen.y-54*k,box_width,39*k),Color("112b2bec"))
	reference.draw_string(font,Vector2((screen.x-width)/2,screen.y-35*k+pts*0.343),caption,
		HORIZONTAL_ALIGNMENT_LEFT,-1,pts,Color("fff7de"))

func matches(actual: Image, area: Rect2i, nearby: int) -> bool:
	caption = scene.people.caption(scene.selected)
	if nearby>1:
		caption += "    ·    %d nearby"%nearby
	reference.queue_redraw()
	await settle(2)
	var rendered := root.get_texture().get_image().get_region(area)
	return actual.get_data()==rendered.get_data()

func inspect_pixels(label: String) -> int:
	await settle(2)
	var screen := root.get_texture().get_image()
	assert(screen.get_size()==root.size)
	var h := ceili(56*scene.ui.scale_factor())
	var area := Rect2i(0,root.size.y-h,root.size.x,h)
	var actual := screen.get_region(area)
	var err := actual.save_png(folder.path_join(label+".png"))
	assert(err==OK)
	if label.ends_with("-2"):
		err = screen.save_png(folder.path_join(label+"-full.png"))
		assert(err==OK)
	scene.ui.hide()
	reference.show()
	# Compare the actual footer to a known four-person label first. The
	# alternatives identify the historical failure without calling candidates.
	var result := -1
	for nearby: int in [4,1,3,2]:
		if await matches(actual,area,nearby):
			result = nearby
			break
	reference.hide()
	scene.ui.show()
	return result

func run() -> void:
	var args := OS.get_cmdline_user_args()
	assert(OS.is_debug_build() and Engine.get_version_info().hex==0x040702)
	assert(RenderingServer.get_current_rendering_method()=="mobile")
	assert(DisplayServer.get_name()=="X11")
	folder = args[0]
	scene = Scene.instantiate()
	root.add_child(scene)
	current_scene = scene
	scene.frozen = true
	reference.mouse_filter = Control.MOUSE_FILTER_IGNORE
	reference.hide()
	root.add_child(reference)
	reference.draw.connect(draw_reference)
	root.window_input.connect(observe)
	for size in [Vector2i(640,360),Vector2i(1280,720),Vector2i(2400,1080)]:
		root.size = size
		root.position = Vector2i(20,20)
		await settle(5)
		assert(root.get_visible_rect().size==Vector2(size))
		for scale: float in [1.0,0.75]:
			root.scaling_3d_scale = scale
			scene.command(KEY_HOME)
			scene.sample(28)
			await settle(4)
			assert(root.scaling_3d_scale==scale and scene.camera.size==66 and scene.clock==28)
			var aim: Vector2 = scene.actor_pixel(28)
			var pixel := Vector2i(aim.round())
			var label := "%dx%d-%d"%[size.x,size.y,roundi(scale*100)]
			print("VIEW ",label," projected=",aim," pixel=",pixel)
			var ids := []
			var footers := []
			for j in 5:
				var target := pixel+root.position
				var n := ups+1
				print("CLICK ",target.x," ",target.y)
				var until := Time.get_ticks_msec()+6000
				while ups<n and Time.get_ticks_msec()<until:
					await process_frame
				assert(ups==n and downs==n and last_pixel==Vector2(pixel),"native input missed")
				assert(scene.selected>=0)
				var id := int(scene.people.Trace.data.ids[scene.selected])
				var found := await inspect_pixels(label+"-"+str(j+1))
				ids.append(id)
				footers.append("no suffix" if found==1 else str(found))
				if id!=EXPECT[j] or found!=4:
					failures += 1
			print("INPUT ",label," ids=",ids," visible_nearby=",footers)
	print("G5A_RENDERED presses=",downs," releases=",ups," failures=",failures)
	quit(int(failures>0))
