extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const Job = preload("res://app/gameplay/checkpoint_job.gd")
class StopRename extends Save:
	func _replace(src: String,dst: String)->bool:
		if dst.ends_with("focus.json"): return false
		return super._replace(src,dst)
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
	var disk=StopRename.new("development")
	var path=disk.slot_path("focus")
	assert(Job.write("focus",a.snapshot()).ok)
	assert(a.advance_time(1))
	assert(Job.write("focus",a.snapshot()).ok)
	assert(Job.write("drought",b.snapshot()).ok)
	var backup=FileAccess.get_file_as_bytes(path+".bak")
	print("VALID BACKUP ",disk._read(path+".bak").snapshot.world.spell.profile)
	assert(disk._write_buffer(path,FileAccess.get_file_as_bytes(disk.slot_path("drought"))))
	print("PRIMARY ",disk._read(path).snapshot.world.spell.profile)
	var load_result=Job.read("focus")
	print("FOCUS F8 ok ",load_result.ok," recovered ",load_result.get("recovered",false))
	assert(a.advance_time(1))
	print("F7 attempt ",disk.save_snapshot("focus",a.snapshot()))
	print("BACKUP EQUAL ",backup==FileAccess.get_file_as_bytes(path+".bak")," BACKUP PROFILE ",disk._read(path+".bak").snapshot.world.spell.profile)
	print("FOCUS F8 after failed primary rename ",Job.read("focus").ok)
	quit()
