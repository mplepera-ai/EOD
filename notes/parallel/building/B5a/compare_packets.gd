extends SceneTree
## Only use packets freshly issued by the two pinned local writers.
const Crew = preload("res://prototypes/eod_build/temple_workers.gd")
const Storage = Crew.Run.Storage
var identical := 0
var corrected := 0
var errors := 0

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	assert(OS.is_debug_build() and args.size() == 2)
	var before: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[0].path_join("restart.json"))).runs
	var after: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(args[1].path_join("restart.json"))).runs
	for example: String in Crew.Fixtures.EXAMPLES:
		var past: Array = before[example].fingerprints
		var fresh: Array = after[example].fingerprints
		assert(past.size() == fresh.size())
		for tick in past.size():
			var name := "%s-%d.bin" % [example, tick]
			var old := FileAccess.get_file_as_bytes(args[0].path_join(name))
			var current := FileAccess.get_file_as_bytes(args[1].path_join(name))
			assert(not old.is_empty() and not current.is_empty())
			var run := Crew.start(example)
			var origin := run.fingerprint()
			var accepted := run.restore(old, past[tick])
			var changed := example == "home" and tick >= 14
			if changed:
				# The replayer must reject receipts it can no longer reproduce.
				var decoded: Dictionary = bytes_to_var(Storage.unpack(old))
				var event: Dictionary = decoded.history.events[13]
				assert(event.event_id == 14 and event.facts.holds == ["shelter", "timber"])
				event.facts.holds.append("labor")
				if accepted or run.fingerprint() != origin or past[tick] == fresh[tick] \
						or var_to_bytes(decoded) != Storage.unpack(current):
					print("FAIL unexpected changed packet ", name)
					errors += 1
				corrected += 1
			else:
				if not accepted or old != current or run.fingerprint() != fresh[tick]:
					print("FAIL unexpected drift ", name)
					errors += 1
				identical += 1
			if example == "home" and tick == 13:
				var result := run.step(Crew.order(run))
				if not result.ok or run.fingerprint() != fresh[14]: errors += 1
				print("Home 13 continued to 14, corrected holds=", run.view().receipt.facts.holds)
	print("PACKETS identical=", identical, " corrected=", corrected, " errors=", errors)
	quit(0 if identical == 219 and corrected == 22 and not errors else 1)
