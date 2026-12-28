extends "res://preview/drought_capture.gd"
const Play=preload("res://preview/sacred_focus.tscn")
const Codec=preload("res://persistence/codecs/canonical_json.gd")
class Sample extends Node:
	var before := 0
	var delta := 0.0
	func _process(dt: float) -> void:
		before=Time.get_ticks_usec()
		delta=dt

var start := 0
var total_sim := 0
var failures := 0
var times := {}
var committed := 0

func advance(n: int) -> bool:
	var t := Time.get_ticks_usec()
	assert(n==1)
	var ok: bool=game.session.advance_time(n)
	var end := Time.get_ticks_usec()
	total_sim+=end-t
	if ok:
		committed+=1
		times[committed]=end-start
	else: failures+=1
	return ok

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var mode := args[1]
	var goal := int(args[2])
	var load_ms := int(args[3])
	var rate := 4 if mode=="Fast" else 1
	var pre:=Sample.new()
	var post:=Sample.new()
	pre.process_priority=-100
	post.process_priority=100
	root.add_child(pre)
	game=Play.instantiate()
	root.add_child(game)
	current_scene=game
	root.add_child(post)
	game.set_speed("Pause")
	game.coordinator.runner._advance=advance
	for i in 6: await (process_frame if load_ms else RenderingServer.frame_post_draw)
	assert(game.fields.tick==0 and Engine.time_scale==1.0)
	print("BEGIN ",mode," ",goal," delay_ms=",load_ms," ",Time.get_datetime_string_from_system(true))
	start=Time.get_ticks_usec()
	game.time_controls.buttons[mode].pressed.emit()
	var measured:bool="play_clock" in game
	if measured: print("INITIAL ",game.play_clock.requested_us," ",game.play_clock.paused_us)
	var previous:=start
	var engine:=0.0
	var tick:=0
	var deadline:=false
	var cumulative:=0
	var loaded:=0
	var frames:=0
	while true:
		if loaded<16 and load_ms>0:
			OS.delay_msec(load_ms)
			loaded+=1
		await (process_frame if load_ms else RenderingServer.frame_post_draw)
		var now:=Time.get_ticks_usec()
		var status: Dictionary=game.coordinator.runner.status()
		var count:=committed-tick
		tick=committed
		assert(tick==game.fields.tick and status.speed==mode and count<=4 and status.error=="" and game.coordinator.last_error=="")
		engine+=pre.delta
		frames+=1
		var sim:=total_sim-cumulative
		cumulative=total_sim
		var other:=post.before-pre.before-sim
		var elapsed:=now-start
		if measured:
			var admitted:=tick*1000000+roundi(status.pending_ticks*1000000)
			assert(admitted==game.play_clock.requested_us)
			if count or frames==16:
				print("ACCOUNT ",frames," ",game.play_clock.active_us," ",game.play_clock.paused_us," ",game.play_clock.inactive_us," ",game.play_clock.requested_us," ",admitted)
		print("F ",frames," ",elapsed," ",now-previous," ",pre.delta," ",engine," ",tick," ",status.pending_ticks," ",count," ",sim," ",other," ",now-post.before," ",failures," ",times.get(tick,0)," ",pre.before-start)
		previous=now
		if loaded==16 and frames==16: print("LOADED ",elapsed," ",tick+status.pending_ticks)
		if not deadline and elapsed*rate>=goal*1000000:
			print("DEADLINE ",frames," ",elapsed," ",tick," ",status.pending_ticks)
			deadline=true
		if count and not load_ms:
			if tick>=20 and game.fields.divine.showers==0:
				assert(tick==20)
				game.buttons.rain.pressed.emit()
				touch(Vector3(-20,0.2,-10))
				assert(game.pending.target==0)
				game.cast.pressed.emit()
				assert(game.fields.divine.showers==1)
				print("RAIN ",tick)
			if tick>=56:
				assert(game.sacred.object==105 and game.sacred.cause==486 and game.session.event(486).actors==[6,12,13])
			for mark in [60,600,1080]:
				if tick>=mark and tick-count<mark:
					var id:=12 if mark==60 else 105
					touch(game.world.pool().visual_position(id)+Vector3.UP*1.5)
					assert(game.panel.card().entity_id==id)
					print("CARD ",tick," ",JSON.stringify(game.panel.card()))
				if tick>=mark+6 and tick-count<mark+6: game.panel.clear_requested.emit()
		if tick>=goal and (frames>=16 if load_ms else deadline): break
	game.set_speed("Pause")
	if measured: print("STOP ",game.play_clock.requested_us," ",game.coordinator.runner.status().pending_ticks)
	print("END ",tick," ",times[goal]," ",previous-start," ",engine," ",failures," ",frames," ",Time.get_datetime_string_from_system(true))
	if not load_ms:
		await capture("endpoint")
		print("DIGEST ",tick," ",Codec.new().encode(game.session.snapshot()).sha256_text())
	print("SCENE_OK")
	quit()
