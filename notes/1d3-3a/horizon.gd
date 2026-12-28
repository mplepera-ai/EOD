extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Job = preload("res://app/gameplay/checkpoint_job.gd")
const Save = preload("res://persistence/save_service.gd")
const END = "cccd78b4431431a1bdd4898cd230500979250dd448aa79bc9d6b77813d67db8b"

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not OS.is_debug_build() or args.size()!=1 or args[0] not in ["write","read"]:
		quit(2)
		return
	var s: RefCounted
	if args[0]=="write":
		if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")):
			printerr("Refusing existing development profile")
			quit(2)
			return
		s = Island.create(true,true,true,true,true)
		assert(s.awaken("focus") and s.advance_time(20))
		assert(s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(4203))
		var ok := Job.write("focus",s.snapshot())
		assert(ok.ok and ok.raw_bytes<=Save.Storage.MAX_DECODED)
		var before := FileAccess.get_file_as_bytes(ok.path)
		print("LAST 4223 ",ok.raw_bytes," ",before.size())
		assert(s.advance_time(1))
		var live: Dictionary = s.snapshot()
		var failed := Job.write("focus",live)
		assert(not failed.ok and "decoded safety limit" in failed.error)
		assert(s.snapshot()==live and before==FileAccess.get_file_as_bytes(ok.path))
		print("REFUSED 4224 ",failed.error)
		assert(s.advance_time(12))
	else:
		var loaded := Job.read("focus")
		assert(loaded.ok and not loaded.recovered)
		s = loaded.session
		assert(s.snapshot().world.tick==4223 and s.advance_time(13))
	var digest := Save.Codec.new().encode(s.snapshot()).sha256_text()
	assert(digest==END)
	print("HORIZON_OK ",args[0]," 4236 ",digest)
	quit()
