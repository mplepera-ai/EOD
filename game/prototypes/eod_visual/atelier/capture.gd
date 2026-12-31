extends "compare.gd"

var restores := 0

func series(label: String) -> void:
	for j in 3:
		stage.set_hour(j)
		await save_frame(label+str(j))
	stage.set_hour(0)
	for i in 3:
		await RenderingServer.frame_post_draw
	var first := Image.load_from_file(folder.path_join(label+"0.png"))
	var back := root.get_texture().get_image()
	first.convert(Image.FORMAT_RGB8)
	back.convert(Image.FORMAT_RGB8)
	assert(first.get_data()==back.get_data(),"day palette failed to restore "+label)
	restores += 1

func village_tour() -> void:
	swap("village")
	stage.ui.visible = false
	stage.sample(31.5)
	stage.view(Vector3.ZERO,66)
	await series("wide")
	stage.view(Vector3(-22,0,-19.4),25.6)
	await series("lane")
	stage.view(Vector3(-23,0,8),25.6)
	await series("water")
	swap("sanctuary")
	stage.hud.visible = false
	stage.present(11)
	await series("temple")
	stage.view(Vector3(-25,2.652,-21.7),8.45,0.39,0.52)
	await series("homes")
	stage.view(Vector3(-43.97,0.97,10.14),9.41,0.47,0.53)
	await series("bridge")
	stage.view(Vector3(-19.16,0.424,9.93),6.43,0.43,0.62)
	await series("bank")
	stage.present(12)
	stage.view(Vector3(-34,2.48,1.6),8.18,3.866,0.417)
	await series("gather")
	stage.view(Vector3(-33.8,3.341,1.98),8.744,0.51,0.29)
	await series("roof")
	stage.present(11)
	stage.view(Vector3(-33.8,3.272,1.38),10.74,3.824,0.419)
	await series("hall")

func early() -> void:
	swap("showcase")
	stage.home(25.6)
	for i in 2:
		stage.set_look(i)
		stage.pose(0.9)
		await series("grove"+str(i))
	swap("labor")
	stage.sample(10.18)
	await series("porter")
	swap("construction")
	stage.ui.visible = false
	for i in 4:
		stage.sample(stage.Sequence.PORTRAITS[i])
		await save_frame("course"+str(i))
	stage.sample(41)
	await series("finish")
	stage.sample(8.2)
	await series("logs")

func portraits() -> void:
	swap("atelier/river")
	for j in 4:
		stage.choose(j)
		stage.pose(0.37)
		stage.frame(0)
		await series("portrait"+str(j))
		stage.frame(1)
		stage.set_hour(0)
		await save_frame("standing"+str(j))
		stage.frame(2)
		stage.pose([0.396,0.47,0.279,1.281][j])
		await save_frame("tools"+str(j))

func run() -> void:
	folder = OS.get_cmdline_user_args()[0]
	match OS.get_cmdline_user_args()[1]:
		"faces": await portraits()
		"tour": await village_tour()
		"early": await early()
		"all":
			await portraits()
			await village_tour()
			await early()
		_: assert(false)
	print("REV_CAPTURE_OK ",count," day restores=",restores)
	quit()
