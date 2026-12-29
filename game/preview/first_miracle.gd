extends "res://presentation/gameplay/gameplay_host.gd"
const Fields = preload("res://preview/fields.gd")
const Valley = preload("res://preview/valley.gd")
const Saves = preload("res://persistence/save_service.gd")
const PREVIOUS := &"eod_last_harvest"
var fields: RefCounted
var valley := Valley.new()
var selected := -1
var card := PanelContainer.new()
var field_name := Label.new()
var condition := Label.new()
var cast := Button.new()
var cancel := Button.new()
var restart := Button.new()
var clock := ProgressBar.new()
var ended := false
var effects := true
var pending := {}
var notice := ""
const Job = preload("res://app/gameplay/checkpoint_job.gd")
var checkpoint_worker: Thread
signal checkpoint_pulse
var checkpoint_closing := false
const PlayClock = preload("res://app/gameplay/play_clock.gd")
var play_clock: RefCounted
var store := Saves.new("development")

func start_session() -> bool:
	session = StartingIsland.create()
	return session != null and session.awaken()

func _ready() -> void:
	automatic = false
	if not start_session():
		startup_failed()
		return
	fields = Fields.new(session)
	super._ready()
	add_child(valley)
	valley.build(fields)
	camera_controller.rotate_by(-0.39)
	camera_controller.zoom_by(0.37)
	_title.text = "THE FIRST MIRACLE"
	for label in [_title,_hint]:
		label.add_theme_color_override("font_color",Color("fff4d4"))
		label.add_theme_color_override("font_outline_color",Color("273d31"))
		label.add_theme_constant_override("outline_size",6)
	_hud.add_child(card)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation",6)
	card.add_child(col)
	field_name.add_theme_font_size_override("font_size",19)
	field_name.add_theme_color_override("font_color",Color("f4d796"))
	col.add_child(field_name)
	condition.add_theme_font_size_override("font_size",15)
	condition.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	condition.max_lines_visible = 2
	condition.size = Vector2(366,44)
	condition.custom_minimum_size.y = 43
	col.add_child(condition)
	var actions := HBoxContainer.new()
	col.add_child(actions)
	for b in [cast,cancel,restart]:
		b.custom_minimum_size.y = 44
		b.add_theme_font_size_override("font_size",15)
		actions.add_child(b)
	cast.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cast.pressed.connect(confirm)
	cancel.text = "Cancel"
	cancel.pressed.connect(cancel_target)
	restart.text = "Replay"
	restart.pressed.connect(_replay)
	_hud.add_child(clock)
	clock.max_value = Fields.DURATION
	clock.show_percentage = false
	clock.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color("f3c075")
	fill.set_corner_radius_all(4)
	clock.add_theme_stylebox_override("fill",fill)
	_layout()
	if fields.profile in ["drought","focus","village"]:
		play_clock = PlayClock.new(Time.get_ticks_usec)
	set_speed("1x")
	_update_fields()

func _replay() -> void:
	if ended:
		var s: Dictionary = fields.summary()
		get_tree().root.set_meta(PREVIOUS,s.total-s.damaged)
	get_tree().reload_current_scene()

func _layout() -> void:
	if fields == null: return
	super._layout()
	if not card.is_inside_tree(): return
	var size := get_viewport().get_visible_rect().size
	card.size = Vector2(minf(394,size.x-32),132)
	card.position = Vector2(16,size.y-card.size.y-(111 if size.x < 790 and not ended else 18))
	clock.position = Vector2(20,78)
	clock.size = Vector2(236,8)
	_hint.text = "Dry spell   ·   %ds left   ·   %d showers" % [Fields.DURATION-fields.tick,fields.reserve]
	if ended: _hint.text = "Dry spell ended   ·   %d showers used" % fields.divine.showers
	if coordinator.last_error == "" and coordinator.runner.status().error.is_empty() and not coordinator.runner.status().catching_up:
		time_controls._status.text = "Drag to pan   ·   Pinch to zoom   ·   Twist to orbit"

func blocks_world(point: Vector2) -> bool:
	return card.get_global_rect().has_point(point) or (panel.visible and panel.get_global_rect().has_point(point)) or (time_controls.visible and time_controls.get_global_rect().has_point(point))

func _notification(what: int) -> void:
	if play_clock and coordinator:
		match what:
			NOTIFICATION_APPLICATION_FOCUS_OUT: play_clock.focus(coordinator.runner,false)
			NOTIFICATION_APPLICATION_FOCUS_IN: play_clock.focus(coordinator.runner,true)
			NOTIFICATION_APPLICATION_PAUSED: play_clock.suspend(coordinator.runner,true)
			NOTIFICATION_APPLICATION_RESUMED: play_clock.suspend(coordinator.runner,false)
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT and fields != null and card.is_inside_tree(): cancel_target()

func _unhandled_key_input(e: InputEvent) -> void:
	if not e is InputEventKey or not e.pressed or e.echo: return
	if e.keycode == KEY_ESCAPE: cancel_target()
	if e.keycode == KEY_F7: checkpoint(false)
	if e.keycode == KEY_F8: checkpoint(true)

func checkpoint_slot() -> String:
	return "dry_spell" if fields.profile == "rain" else fields.profile

func _write_checkpoint(data: Dictionary) -> void:
	notice = "Checkpoint saved" if store.save_snapshot(checkpoint_slot(),data).ok else "Save failed"

func checkpoint(load_saved: bool) -> void:
	if checkpoint_worker: return
	cancel_target()
	set_speed("Pause")
	if fields.profile in ["drought","focus","village"]:
		await _continuous_checkpoint(load_saved)
		if not checkpoint_closing: _sync()
		return
	if load_saved:
		var result: Dictionary = store.load_slot(checkpoint_slot(),false)
		if not result.ok or not result.snapshot.world.has("spell") or result.snapshot.world.spell.profile != fields.profile or not session.restore_candidate(result.snapshot):
			notice = "No valid development save"
		else:
			coordinator.runner = coordinator.Runner.new(session.advance_time)
			for rain in valley.showers: rain.root.queue_free()
			valley.showers.clear()
			clear_selection()
			refresh()
			notice = "Checkpoint restored"
	else:
		session.request_checkpoint(_write_checkpoint)
	_sync()

func cancel_target() -> void:
	selected = -1
	pending = {}
	notice = ""
	valley.focus(-1)
	_update_fields()

func handle_world_input(event: InputEvent) -> void:
	if event is InputEventMouse or event is InputEventScreenTouch or event is InputEventScreenDrag:
		if blocks_world(event.position):
			camera_controller.cancel_gesture()
			return
	var tap: Variant = camera_controller.handle(event)
	if tap == null:
		if camera_controller._dragged or camera_controller._multi or camera_controller._mouse_rotate or (event is InputEventScreenTouch and event.canceled):
			cancel_target()
		return
	notice = ""
	var hit = Plane(Vector3.UP,0.2).intersects_ray(camera.project_ray_origin(tap),camera.project_ray_normal(tap))
	pick(tap,hit)

func pick(tap: Vector2, hit: Variant) -> void:
	selected = fields.plot_at(hit) if hit != null and not ended else -1
	valley.focus(selected)
	if selected >= 0:
		clear_selection()
	else:
		selection.select_at(tap,world.pool(),camera)
		refresh_ui()
	_update_fields()

func confirm() -> void:
	if pending.is_empty(): return
	var command := pending
	pending = {}
	var result: Dictionary = session.cast_power(command)
	if not result.ok:
		notice = result.error
		_update_fields()
		return
	if effects: valley.shower(selected)
	if not refresh(): set_speed("Pause")
	_sync()

func set_speed(speed: String) -> void:
	if checkpoint_worker: return
	if play_clock: play_clock.sample(coordinator.runner)
	super.set_speed("Pause" if ended else speed)

func _process(delta: float) -> void:
	if ended: return
	var state: Dictionary = coordinator.runner.status()
	if play_clock:
		if not play_clock.sample(coordinator.runner):
			coordinator.runner.set_speed("Pause")
			refresh_ui()
			return
		if not play_clock.foreground() or state.speed == "Pause": return
		var done: int = coordinator.step(0.0)
		if not coordinator.runner.status().error.is_empty():
			# Keep the rejected tick and charge through the refusal. A manual
			# resume retries it without spinning on every subsequent frame.
			set_speed("Pause")
		if done == 0: return
	else:
		if state.speed == "Pause": return
		var budget: float = Fields.DURATION-fields.tick-state.pending_ticks+0.0000001
		var rate: float = coordinator.runner.SPEEDS[state.speed]
		if coordinator.step(minf(delta,maxf(0.0,budget)/rate)) <= 0: return
	notice = ""
	_sync()

func _sync() -> void:
	fields.read(coordinator.display())
	ended = fields.profile not in ["drought","focus","village"] and fields.tick == Fields.DURATION
	time_controls.visible = not ended
	if ended:
		selected = -1
		valley.focus(-1)
		set_speed("Pause")
	refresh_ui()
	_update_fields()

func _update_fields() -> void:
	valley.refresh(fields)
	$WorldRoot/Sun.light_color = Color("fff2d6").lerp(Color("ffc17a"),fields.tick/96.0)
	clock.value = fields.tick
	var s: Dictionary = fields.summary(selected)
	if ended:
		field_name.text = "%d of %d beds survived" % [s.total-s.damaged,s.total]
		if get_tree().root.has_meta(PREVIOUS):
			field_name.text += "   ·   Last time %d" % get_tree().root.get_meta(PREVIOUS)
		condition.text = "%d lost to drought  ·  %d showers used" % [s.damaged,fields.divine.showers]
	elif selected < 0:
		field_name.text = "Three fields   ·   %d showers left" % fields.reserve
		condition.text = "Tap a field to preview rain. You can also let the sky stay clear." if s.damaged == 0 else "%d beds lost to drought. Tap a field for details." % s.damaged
	else:
		field_name.text = "%s   ·   %d%% moisture" % [Fields.NAMES[selected],s.water]
		condition.text = "%d healthy  ·  %d recovering  ·  %d stressed\n" % [s.healthy,s.recovering,s.stressed]
		condition.text += "%d lost forever  ·  " % s.damaged if s.damaged else ""
		condition.text += "Rain %ds ago" % s.last if s.last >= 0 else "Dry exposure up to %ds" % s.dry
	if notice != "": condition.text = notice
	var quote: Dictionary = session.preview_power("rain",selected)
	pending = {} if quote.has("error") else quote
	cancel.visible = selected >= 0
	cast.visible = not ended
	cast.disabled = pending.is_empty()
	cast.text = quote.get("error","Call rain   ·   1 shower")
	_layout()

# Never suspend an instance method directly on a global frame signal.
# Only a connection owned by this node may wake the checkpoint.
func _wake_checkpoint() -> void:
	checkpoint_pulse.emit()

func _start_job(task: Callable) -> Error:
	return checkpoint_worker.start(task)

func _continuous_checkpoint(restore: bool) -> void:
	var owner_session := session
	var revision: Dictionary = session._revision
	checkpoint_worker = Thread.new()
	for b: Button in time_controls.buttons.values()+[restart]: b.disabled=true
	var label := "Checking saved history" if restore else "Saving and checking history"
	var start := Time.get_ticks_msec()
	condition.text = label
	RenderingServer.frame_post_draw.connect(_wake_checkpoint,CONNECT_ONE_SHOT)
	await checkpoint_pulse
	if checkpoint_closing: return
	var slot := checkpoint_slot()
	var error: Error
	if not is_same(session,owner_session) or not is_same(session._revision,revision):
		error = ERR_BUSY
	elif restore:
		error = _start_job(Job.read.bind(slot))
	else:
		var boundary := {}
		session.request_checkpoint(func(data): boundary.snapshot=data)
		while boundary.is_empty():
			get_tree().process_frame.connect(_wake_checkpoint,CONNECT_ONE_SHOT)
			await checkpoint_pulse
			if checkpoint_closing: return
		error = _start_job(Job.write.bind(slot,boundary.snapshot))
	var result := {"ok":false}
	if error==OK:
		while checkpoint_worker.is_alive():
			condition.text = "%s · %d s · Paused" % [label,(Time.get_ticks_msec()-start)/1000]
			get_tree().process_frame.connect(_wake_checkpoint,CONNECT_ONE_SHOT)
			await checkpoint_pulse
			if checkpoint_closing: return
		result = checkpoint_worker.wait_to_finish()
	checkpoint_worker = null
	for b: Button in time_controls.buttons.values()+[restart]: b.disabled=false
	if not is_same(session,owner_session) or not is_same(session._revision,revision):
		notice = "Checkpoint finished for a previous state. Current play unchanged."
		return
	if not result.ok:
		if error!=OK: notice = "Could not start checkpoint. Try again."
		elif restore: notice = "No valid development save"
		else: notice = "Save failed · "+result.get("error","Worker unavailable")
		return
	if restore:
		# A newly verified world gets a fresh paused runner. The old
		# runner keeps its debt until this exact publication succeeds.
		session = result.session
		fields.session = session
		coordinator.replace_session(session)
		for rain in valley.showers: rain.root.queue_free()
		valley.showers.clear()
		clear_selection()
		refresh()
		notice = "Checkpoint restored from backup" if result.recovered else "Checkpoint restored"
	else:
		notice = "Checkpoint saved"
	if result.warning: notice += " · Save size warning (2 MB)"

func _exit_tree() -> void:
	if not checkpoint_worker: return
	checkpoint_closing = true
	for source: Signal in [RenderingServer.frame_post_draw,get_tree().process_frame]:
		if source.is_connected(_wake_checkpoint): source.disconnect(_wake_checkpoint)
	if checkpoint_worker.is_started(): checkpoint_worker.wait_to_finish()
	checkpoint_worker = null
	checkpoint_pulse.emit()
