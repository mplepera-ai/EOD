extends SceneTree
# Runs unchanged with production assertions removed from a disposable archive.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	if g.session==null or g.fields.profile!="village" or g.work.is_empty() or g.checkpoint_slot()!="village":
		quit(2)
		return
	if not g.session.advance_time(20) or not g.session.cast_power(g.session.preview_power("rain",0)).ok or not g.session.advance_time(36):
		quit(3)
		return
	var s: Dictionary=g.session.snapshot()
	if not g.session.restore_candidate(s):
		quit(4)
		return
	print("START_OK ",g.Saves.Codec.new().encode(s).sha256_text())
	quit()
