extends SceneTree
## Fail closed when a scene or continuous profile is added without a routing case.
const Job=preload("res://app/gameplay/checkpoint_job.gd")
const SCENES={"first_miracle":"rain","divine_powers":"powers","local_witnesses":"witnesses",
	"stories_travel":"stories","working_settlement":"settlement","drought_silence":"drought",
	"sacred_focus":"focus","touch_discovery":"focus","village_life":"village"}

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	if DirAccess.dir_exists_absolute(ProjectSettings.globalize_path("user://profiles/development")):
		printerr("Refusing an existing development profile")
		quit(2)
		return
	root.size=Vector2i(1280,720)
	var policy:=Job.Continuous.new("development")
	var scenes:=0
	for file in DirAccess.get_files_at("res://preview"):
		if not file.ends_with(".tscn"): continue
		scenes+=1
		assert(SCENES.has(file.get_basename()),"Register new scenario and storage expectations")
		var profile: String=SCENES[file.get_basename()]
		var continuous:=profile in ["focus","drought","village"]
		var slot: String="dry_spell" if profile=="rain" else profile
		var view=load("res://preview/"+file).instantiate()
		root.add_child(view)
		current_scene=view
		view.set_speed("Pause")
		assert(view.fields.profile==profile and view.checkpoint_slot()==slot)
		assert((view.play_clock!=null)==continuous)
		var state: Dictionary=view.session.snapshot()
		for target: String in ["focus","drought","village","dry_spell","rain","ungoverned"]:
			assert(policy._accepts_slot(target,state)==(continuous and target==profile))
		var path: String=view.store.slot_path(slot)
		if continuous:
			var saved:=Job.write(slot,state)
			assert(saved.ok and saved.compressed)
			assert(FileAccess.get_file_as_bytes(path).slice(0,4).get_string_from_ascii()=="EODZ")
			var checked:=Job.read(slot)
			assert(checked.ok and not checked.recovered and checked.session.snapshot()==state)
			# Reach actual dispatch, then close before the first post-draw.
			view.checkpoint(true)
			assert(view.checkpoint_worker)
		else:
			view.checkpoint(false)
			assert(not view.checkpoint_worker and view.notice=="Checkpoint saved")
			assert(FileAccess.get_file_as_bytes(path)[0]==123)
			assert(view.session.advance_time(1))
			view.checkpoint(true)
			assert(view.notice=="Checkpoint restored" and view.session.snapshot()==state)
		print("PROFILE ",file," ",profile," ",slot," ",("EODZ" if continuous else "JSON"))
		view.free()
	assert(scenes==SCENES.size())
	print("PROFILES_OK ",scenes)
	quit()
