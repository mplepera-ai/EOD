extends SceneTree
## Use a fresh user data root. Run write, then read in a second process.
const Job = preload("res://app/gameplay/checkpoint_job.gd")
const Save = preload("res://persistence/save_service.gd")
const Island = preload("res://app/gameplay/starting_island.gd")

class FinalFailure extends Job.Continuous:
	var attempted := false
	func _replace(src: String, dst: String) -> bool:
		if dst.ends_with(".json"):
			attempted = true
			return false
		return super._replace(src,dst)

var disk := Save.new("development")

func make_world(name: String) -> RefCounted:
	var s: RefCounted
	match name:
		"plain": return Island.create()
		"rain": s = Island.create()
		_: s = Island.create(true,true,true,true,name=="focus")
	assert(s.awaken(name) and s.advance_time(12))
	return s

func bytes(path: String) -> PackedByteArray:
	return FileAccess.get_file_as_bytes(path)

func install(path: String, primary: PackedByteArray, backup: PackedByteArray) -> void:
	assert(disk._write_buffer(path,primary))
	assert(disk._write_buffer(path+".bak",backup))

func expect_backup(slot: String, expected: Dictionary) -> void:
	var r := Job.read(slot)
	assert(r.ok and r.recovered and r.session.snapshot()==expected and not r.warning)

func cases(slot: String, other: String, plain: PackedByteArray, rain: PackedByteArray) -> void:
	var path := disk.slot_path(slot)
	var foreign := make_world(other).snapshot() as Dictionary
	var alien := Save.Storage.pack(Save.Codec.new().encode(disk.make_envelope(foreign)).to_utf8_buffer())
	var s := make_world(slot)
	var old: Dictionary = s.snapshot()
	assert(Job.write(slot,old).ok)
	var good := bytes(path)
	assert(s.advance_time(1) and Job.write(slot,s.snapshot()).ok)
	var primary := bytes(path)
	var current := Job.read(slot)
	assert(current.ok and not current.recovered and current.session.snapshot()==s.snapshot())
	assert(bytes(path+".bak")==good)
	var truncated := primary.slice(0,40)
	for bad: PackedByteArray in [truncated,alien,plain,rain]:
		install(path,bad,good)
		expect_backup(slot,old)
		assert(bytes(path)==bad and bytes(path+".bak")==good)
	assert(not Job.Reader.new("development").load_slot(slot,false).ok)
	for pair in [[alien,alien],[alien,truncated],[truncated,alien]]:
		install(path,pair[0],pair[1])
		assert(not Job.read(slot).ok)
		assert(bytes(path)==pair[0] and bytes(path+".bak")==pair[1])
	print("RECOVERY_OK ",slot," control, foreign, plain, rain, no eligible generation")
	install(path,primary,good)
	var temp := "leftover".to_utf8_buffer()
	for suffix in [".tmp",".bak.tmp"]: assert(disk._write_buffer(path+suffix,temp))
	var invalid := [foreign,{},{"world":{"spell":null}}]
	for value in [0,42.0,[],{},null,"",true]:
		invalid.append({"world":{"spell":{"profile":value}}})
	for wrong in invalid:
		assert(not Job.write(slot,wrong).ok)
		assert(bytes(path)==primary and bytes(path+".bak")==good)
		for suffix in [".tmp",".bak.tmp"]: assert(bytes(path+suffix)==temp)
	print("REFUSAL_OK ",slot," primary, backup and temporary bytes unchanged")
	assert(s.advance_time(1))
	var live: Dictionary = s.snapshot()
	for prior: PackedByteArray in [alien,truncated]:
		install(path,prior,good)
		assert(Job.write(slot,live).ok and bytes(path+".bak")==good)
		var loaded := Job.read(slot)
		assert(loaded.ok and not loaded.recovered and loaded.session.snapshot()==live)
		assert(disk._write_buffer(path,truncated))
		expect_backup(slot,old)
	print("ROTATION_OK ",slot," successful replacement preserves good backup")
	install(path,alien,good)
	var fail := FinalFailure.new("development")
	var result := fail.save_snapshot(slot,live)
	assert(fail.attempted and not result.ok and result.error=="Primary replacement failed")
	assert(bytes(path)==alien and bytes(path+".bak")==good and s.snapshot()==live)
	expect_backup(slot,old)
	print("FINAL_FAILURE_OK ",slot," live=14 backup=12")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not OS.is_debug_build() or args.size()!=1 or args[0] not in ["write","read"]:
		quit(2)
		return
	if args[0]=="read":
		for slot in ["focus","drought"]:
			var control := make_world(slot)
			var loaded := Job.read(slot)
			assert(loaded.ok and loaded.recovered and loaded.session.snapshot()==control.snapshot())
			assert(control.advance_time(12) and loaded.session.advance_time(12))
			assert(loaded.session.snapshot()==control.snapshot())
			print("RESTART_OK ",slot," 12 -> 24")
		quit()
		return
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")):
		printerr("Use an empty isolated profile")
		quit(2)
		return
	var plain: Dictionary = make_world("plain").snapshot()
	var focus: Dictionary = make_world("focus").snapshot()
	assert(not Job.write("focus",make_world("drought").snapshot()).ok)
	assert(not DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")))
	assert(disk.save_snapshot("legacy_copy",plain).ok and disk.load_slot("legacy_copy").snapshot==plain)
	assert(disk.save_snapshot("my_notes",focus).ok and disk.load_slot("my_notes").snapshot==focus)
	var rain: Dictionary = make_world("rain").snapshot()
	assert(disk.save_snapshot("rain_source",rain).ok)
	print("GENERIC_OK legacy_copy my_notes rain_source")
	for slot in ["focus","drought"]:
		cases(slot,"drought" if slot=="focus" else "focus",bytes(disk.slot_path("legacy_copy")),bytes(disk.slot_path("rain_source")))
	print("SCENARIO_OK")
	quit()
