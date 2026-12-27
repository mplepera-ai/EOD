extends SceneTree

const Fields = preload("res://preview/fields.gd")
const Scene = preload("res://preview/first_miracle.tscn")
var checks := 0
var failures := 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ",label)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var dry := Fields.new()
	dry.advance_to(72)
	check(dry.summary().damaged == 27, "silence")
	check(not dry.rain(0) and dry.reserve == 2, "closed")
	var saved := Fields.new()
	saved.advance_to(20)
	check(saved.summary(0).stressed == 9,"visible stress")
	var original := saved.cells.duplicate(true)
	var events := saved.history.size()
	check(not saved.rain(-1) and not saved.rain(4) and saved.reserve == 2 and saved.history.size() == events,"invalid command")
	check(saved.rain(0) and saved.summary(0).recovering == 9,"rescue")
	check(saved.history[events].kind == "rain" and saved.history[events].cells.size() == 9,"physical event")
	check(saved.cells.slice(9) == original.slice(9),"local")
	check(not saved.rain(1) and saved.reserve == 1,"cooldown")
	saved.advance_to(25)
	check(saved.summary(0).healthy == 9,"recovery takes time")
	saved.advance_to(32)
	check(saved.rain(1) and saved.reserve == 0, "second rain")
	saved.advance_to(44)
	check(not saved.rain(2), "finite reserve")
	saved.advance_to(72)
	check(saved.summary().damaged == 9, "two fields saved")
	var late := Fields.new()
	late.advance_to(48)
	check(late.rain(0) and late.summary(0).damaged == 9 and late.summary(0).water > 0,"damage persists")
	root.size = Vector2i(1152,648)
	var game = Scene.instantiate()
	root.add_child(game)
	current_scene = game
	game.set_process(false)
	check(game.world.pool().capacity().active == 43, "island")
	game.set_speed("Pause")
	game._process(1.0)
	check(game.fields.tick == 0, "pause")
	for plot in range(3):
		var xy: Vector2i = Fields.CENTRES[plot]
		var point = game.camera.unproject_position(Vector3(xy.x*5,0.2,xy.y*5))
		for down in [true,false]:
			var e := InputEventScreenTouch.new()
			e.index = 0
			e.position = point
			e.pressed = down
			game.handle_world_input(e)
		check(game.selected == plot and game.valley.outline.visible,"target " + str(plot))
	check(game.fields.reserve == 2,"aim free")
	game.cast.pressed.emit()
	check(game.fields.reserve == 1 and game.valley.showers.size()==1, "cast from HUD")
	game.set_speed("Fast")
	for i in 120: game._process(0.17)
	check(game.fields.tick == 72 and game.coordinator.tick()==72 and game.ended,"end in sync")
	check(game.fields.summary().damaged == 18,"one shower")
	check(game.cast.visible == false,"end card")
	game.restart.pressed.emit()
	await scene_changed
	var replay = current_scene
	replay.set_process(false)
	check(replay.fields.tick == 0 and replay.fields.reserve == 2, "replay restarts dry spell")
	for i in 4320: replay._process(1.0/60.0)
	check(replay.ended and replay.fields.summary().damaged == 27, "silence at 60fps")
	check("Last time 9" in replay.field_name.text, "compare completed runs")
	print("FIRST_MIRACLE checks=", checks," failures=", failures)
	quit(1 if failures else 0)
