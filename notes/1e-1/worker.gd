extends "res://preview/discovery_capture.gd"
## This deliberately replaces files. Only run in a new isolated XDG profile.
const Island=preload("res://app/gameplay/starting_island.gd")
const Job=preload("res://app/gameplay/checkpoint_job.gd")

class Observed extends "res://preview/touch_discovery.gd":
	var attempts:=0
	var refuse:=false
	func _start_job(task: Callable) -> Error:
		attempts+=1
		if refuse: return ERR_CANT_CREATE
		return super._start_job(task)

func begin(code: int) -> void:
	var count: int=g.attempts
	key(code,true)
	check(not g.busy,"echo ignored")
	key(code)
	var worker: Thread=g.checkpoint_worker
	check(g.busy and worker!=null and g.coordinator.runner.status().speed=="Pause","worker acquired")
	check(not g.held and not g.power and not g.pending and not g.cluster and not g.details,"selection dismissed")
	key(KEY_F8)
	key(KEY_F7)
	key(KEY_ESCAPE)
	for control in ["rain","Fast","1x","replay","confirm","help","lens"]:
		check(not g.hud.hits.has(control),"control inactive "+control)
		g.action(control)
	tap(point(-20,-10))
	check(g.busy and g.checkpoint_worker==worker and g.coordinator.runner.status().speed=="Pause" and not g.power,"reentry")
	check(g.attempts==count,"no premature dispatch")

func finish(count: int, label: String) -> void:
	await finish_worker()
	var lines: Array=[]
	for op: Array in g.hud.paint:
		if op[0]=="text": lines.append(op[2])
	check(g.attempts==count and label in g.feedback and g.feedback in " ".join(lines) and text_has("Paused"),"completion "+label)
	check(g.coordinator.runner.status().speed=="Pause" and not g.held and not g.pending and not g.view_open,"paused")
	print("DISPATCH ",count," ",g.feedback," debt=",g.coordinator.runner.status().pending_ticks," tick=",g.fields.tick)

func backup_check(state: Dictionary) -> void:
	check(g.session.snapshot()==state and g.fields.tick==12,"exact backup")
	check(g.coordinator.runner.status().pending_ticks==0 and not g.selection.selected_id() and not g.details and not g.cluster,"clean replacement")
	check(not g.exchanges and not g.pulses and not g.valley.showers and not g.result and not g.fx.bursts.get_child_count() and not g.fx.aim.get_child_count(),"no old effects")

func run() -> void:
	g=Observed.new()
	g.name="TouchDiscovery"
	g.scene_file_path=Play.resource_path
	g.add_child(preload("res://presentation/world/world_root.tscn").instantiate())
	root.add_child(g)
	current_scene=g
	g.play_clock=g.PlayClock.new(func():return now)
	var path: String=ProjectSettings.globalize_path(g.store.slot_path("focus"))
	var foreign: String=ProjectSettings.globalize_path(g.store.slot_path("drought"))
	if not OS.get_environment("EOD_DISPOSABLE")=="yes" or DirAccess.dir_exists_absolute(path.get_base_dir()):
		push_error("Requires an empty disposable profile")
		quit(1)
		return
	advance(12)
	press("1x")
	frame(250000)
	var original: Dictionary=g.session.snapshot()
	press("rain")
	aim(point(-20,-10))
	check(g.held=="1x" and g.pending.power=="rain","live hold")
	begin(KEY_F8)
	await finish(1,"No valid")
	check(g.session.snapshot()==original and g.coordinator.runner.status().pending_ticks==0.25,"failed load preserves debt")
	await shot("missing")
	aim(person(9))
	check(g.details.entity_id==9,"inspect before refusal")
	g.refuse=true
	begin(KEY_F7)
	await finish(2,"Could not start")
	check(g.session.snapshot()==original and g.coordinator.runner.status().pending_ticks==0.25,"refused save preserves debt")
	g.refuse=false
	begin(KEY_F7)
	var old: Dictionary=g.camera_controller.state()
	press("camera")
	press("left")
	check(g.camera_controller.state().yaw!=old.yaw,"camera available")
	press("home")
	await process_frame
	await process_frame
	check(g.busy and text_has("Saving") and text_has("Paused") and " s" in g.progress,"elapsed visible")
	print("VISIBLE ",g.progress)
	await shot("progress")
	await finish(3,"Checkpoint saved")
	check(g.coordinator.runner.status().pending_ticks==0.25,"saved debt")
	var first:=FileAccess.get_file_as_bytes(path)
	check(DirAccess.copy_absolute(path,path+".bak")==OK,"fixture backup")
	var dry:=Island.create(true,true,true,true,false)
	check(dry.awaken("drought") and dry.advance_time(12),"foreign world")
	check(Job.write("drought",dry.snapshot()).ok,"foreign checkpoint")
	check(DirAccess.copy_absolute(foreign,path)==OK,"foreign primary")
	frame(0)
	press("1x")
	frame(750000)
	check(g.fields.tick==13,"resume debt")
	press("rain")
	aim(point(-20,-10))
	press("confirm")
	begin(KEY_F8)
	await finish(4,"from backup")
	backup_check(original)
	print("FOREIGN_TO_FOCUS ",digest(original))
	advance(24)
	report()
	begin(KEY_F7)
	await finish(5,"Checkpoint saved")
	check(FileAccess.get_file_as_bytes(path+".bak")==first,"foreign primary did not rotate")
	var primary:=FileAccess.get_file_as_bytes(path)
	check(primary!=first and primary.size()>40,"new generation")
	var truncated:=FileAccess.open(path,FileAccess.WRITE)
	truncated.store_buffer(primary.slice(0,40))
	truncated.close()
	begin(KEY_F8)
	await finish(6,"from backup")
	backup_check(original)
	print("TRUNCATED_TO_FOCUS ",digest(g.session.snapshot()))
	await shot("recovery")
	begin(KEY_F8)
	for i in 90:
		if g.checkpoint_worker and g.checkpoint_worker.is_started(): break
		await process_frame
	check(g.checkpoint_worker and g.checkpoint_worker.is_started(),"worker started")
	check(g.session.advance_time(1) and g.refresh(),"new revision")
	g._sync()
	var newer: Dictionary=g.session.snapshot()
	await finish(7,"previous state")
	check(g.fields.tick==13 and g.session.snapshot()==newer,"stale completion ignored")
	print("WORKER_OK ",checks)
	quit()
