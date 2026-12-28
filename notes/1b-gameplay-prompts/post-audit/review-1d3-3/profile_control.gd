extends SceneTree
const Island=preload("res://app/gameplay/starting_island.gd")
const Save=preload("res://persistence/save_service.gd")
const Job=preload("res://app/gameplay/checkpoint_job.gd")
func _initialize():
	# This diagnostic substitutes files. Refuse any existing development profile.
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")):
		printerr("Use a new empty test profile. Existing development data detected.")
		quit(2)
		return
	var a=Island.create(true,true,true,true,true)
	var b=Island.create(true,true,true,true)
	assert(a.awaken("focus") and b.awaken("drought"))
	assert(a.advance_time(12) and b.advance_time(12))
	var disk=Save.new("development")
	var path=disk.slot_path("focus")
	var first=a.snapshot()
	assert(Job.write("focus",first).ok)
	assert(a.advance_time(1))
	assert(Job.write("focus",a.snapshot()).ok)
	assert(disk._write_buffer(path,"bad".to_utf8_buffer()))
	var r=Job.read("focus")
	print("CORRUPT PRIMARY recovered focus ",r.ok and r.recovered and r.session.snapshot()==first)
	assert(Job.write("focus",a.snapshot()).ok)
	var previous=FileAccess.get_file_as_bytes(path)
	var w=Job.write("focus",b.snapshot())
	print("DIRECT WRONG PROFILE accepted ",w.ok," primary preserved ",previous==FileAccess.get_file_as_bytes(path))
	print("F8 after wrong write ",Job.read("focus").ok)
	quit()
