extends "compare.gd"
## Exact 24 Hz samples from the same six scenes. No simulated frames.
const FPS := 24

func record() -> void:
	await RenderingServer.frame_post_draw
	var frame := root.get_texture().get_image()
	var result := frame.save_png(folder.path_join("frame-%04d.png"%count))
	assert(result==OK)
	count += 1

func people() -> void:
	swap("atelier/river")
	for j in 4:
		stage.choose(j)
		stage.frame(0)
		for i in 48:
			var t := i/47.0
			stage.view(stage.MARK+Vector3(0,2.04,0),2.412-0.26*t,0.038+0.173*t,0.234)
			stage.pose(0.068+i/float(FPS))
			await record()
		stage.frame(2)
		for i in 48:
			var t := i/47.0
			stage.view(stage.MARK+Vector3(0,1.36,0.565),4.366-0.156*t,-0.322-0.064*t,0.382)
			stage.pose(0.087+i/float(FPS))
			await record()
		print("Riverside ",j,"  ",count)

func town() -> void:
	swap("labor")
	for i in 72:
		stage.sample(8.28+i/float(FPS))
		await record()
	swap("construction")
	stage.ui.hide()
	for i in 72:
		stage.sample(41)
		var t := i/71.0
		stage._look(stage.FOCUS,Vector3(0.712-0.39*t,0.639,1),15.1-1.13*t)
		await record()
	swap("village")
	stage.ui.hide()
	for i in 72:
		var t := i/71.0
		stage.sample(31.5+i/float(FPS))
		stage.view(Vector3(-23.0+t*3.2,0,-19.7),20.1+2.48*t,0.17-0.19*t)
		await record()
	print("Lane  ",count)

func temple() -> void:
	swap("sanctuary")
	stage.hud.hide()
	stage.present(11)
	for i in 72:
		var t := i/71.0
		stage.view(Vector3(-43.76+2.05*t,1,10.32-t*1.4),10.04+0.35*t,0.41-0.12*t,0.56)
		stage.pose(3.5+i/float(FPS))
		for paint in stage.paints:
			paint.set_shader_parameter("dusk",smoothstep(0,1,t))
		await record()
	for i in 144:
		var t := smoothstep(0,1,i/143.0)
		stage.view(Vector3(-34,3.28,1.34-2.68*t),10.85+6.1*t,3.722+0.363*t,0.423+0.17*t)
		stage.pose(6.5+i/float(FPS))
		for paint in stage.paints:
			paint.set_shader_parameter("night",smoothstep(0.091,0.81,t))
		await record()
	print("Temple  ",count)

func run() -> void:
	folder = OS.get_cmdline_user_args()[0]
	if OS.is_debug_build():
		var rendering_method := RenderingServer.get_current_rendering_method()
		assert(rendering_method=="mobile")
	await people()
	await town()
	await temple()
	assert(count==816)
	print("REV_CAPTURE_OK ",count)
	quit()
