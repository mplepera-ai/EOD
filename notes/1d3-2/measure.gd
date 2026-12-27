extends SceneTree
## Run unchanged against either tree. Godot debug executable required.
const Focus = preload("res://preview/sacred_focus.tscn")
const Drought = preload("res://preview/drought_silence.tscn")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Inspection = preload("res://presentation/read_models/inspection_view_builder.gd")

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var args := OS.get_cmdline_user_args()
	var game = (Focus if args[0]=="focus" else Drought).instantiate()
	root.add_child(game)
	current_scene = game
	game.set_process(false)
	game.set_speed("Pause")
	await process_frame
	var s = game.session
	assert(s.advance_time(20))
	var cmd: Dictionary = s.preview_power("rain",0)
	var bad := cmd.duplicate(true)
	bad.cost = 0
	var prefix: Dictionary = s.snapshot()
	var start := Time.get_ticks_usec()
	assert(not s.cast_power(bad).ok)
	print("INVALID us=",Time.get_ticks_usec()-start)
	assert(s.snapshot()==prefix)
	if args[1]=="rain20":
		start = Time.get_ticks_usec()
		assert(s.cast_power(cmd).ok)
		print("CAST us=",Time.get_ticks_usec()-start)
	var now := 20
	for value in args[2].split(","):
		var mark := int(value)
		var span := int(args[3])
		var first := maxi(now+1,mark-span)
		assert(s.advance_time(first-1-now))
		for t in range(first,mark+span+1):
			start = Time.get_ticks_usec()
			assert(s.advance_time(1))
			var elapsed := Time.get_ticks_usec()-start
			start = Time.get_ticks_usec()
			assert(game.refresh())
			game._sync()
			var display := Time.get_ticks_usec()-start
			assert(game.fields.tick==t)
			var row := {"tick":t,"advance_us":elapsed,"refresh_us":display,"maintenance":t%12==0,
				"events":s._ledger.next_id()-1}
			if s.has_method("live_work"): row.work = s.live_work()
			print("STEP ",JSON.stringify(row))
			if t==mark:
				var snap: Dictionary = s.snapshot()
				print("DIGEST ",t," ",Codec.new().encode(snap).sha256_text())
				if s.has_method("live_work"):
					var display_state: Dictionary = s.display_state()
					for id in s.ordered_ids():
						assert(Inspection.build(snap,id).snapshot()==Inspection.build(display_state,id).snapshot())
			now=t
	print("MEASURE_OK ",now)
	quit()
