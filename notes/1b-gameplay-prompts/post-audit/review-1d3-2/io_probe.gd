extends SceneTree
const Job=preload("res://app/gameplay/checkpoint_job.gd")
const Codec=preload("res://persistence/codecs/canonical_json.gd")
func _initialize():
	call_deferred("run")
func run():
	var game=preload("res://preview/sacred_focus.tscn").instantiate()
	root.add_child(game)
	current_scene=game
	game.set_process(false)
	game.set_speed("Pause")
	await process_frame
	var s=game.session
	assert(s.advance_time(20))
	assert(s.cast_power(s.preview_power("rain",0)).ok)
	assert(s.advance_time(1780))
	var a=s.snapshot()
	print("DIGEST ",Codec.new().encode(a).sha256_text())
	var t=Time.get_ticks_usec()
	var w=Job.write("focus",a)
	print("SAVE ",w.ok," usec ",Time.get_ticks_usec()-t)
	assert(w.ok)
	t=Time.get_ticks_usec()
	var r=Job.read("focus")
	print("LOAD ",r.ok," usec ",Time.get_ticks_usec()-t)
	assert(r.ok and r.session.snapshot()==a)
	assert(s.advance_time(12) and r.session.advance_time(12))
	assert(s.snapshot()==r.session.snapshot())
	print("CONTINUE_OK ",Codec.new().encode(s.snapshot()).sha256_text())
	quit()
