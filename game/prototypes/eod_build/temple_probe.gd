extends "res://prototypes/eod_build/building_probe.gd"
## Same disposable file writer as B4. Each history includes the opening
## review, every transfer, work and hold, and the final empty order.
const Village = preload("res://prototypes/eod_build/temple_workers.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if not OS.is_debug_build() or args.size() != 2 or args[0] not in ["write", "read"] \
			or not DirAccess.dir_exists_absolute(args[1]):
		quit(2)
		return
	folder = args[1]
	seed(104)
	var ok := _write() if args[0] == "write" else _read()
	quit(0 if ok else 1)

func _write() -> bool:
	var report := {"seed": 104, "format": "eod.b5.detached.v1", "runs": {}}
	for profile: String in Village.Fixtures.EXAMPLES:
		var run := Village.start(profile)
		var hashes := []
		for tick in 150:
			if not _save("%s-%d.bin" % [profile, tick], run.snapshot()): return false
			hashes.append(run.fingerprint())
			var cmd := Village.order(run)
			if cmd.is_empty(): break
			var result := run.step(cmd)
			if not result.ok or result.replay: return false
		if Village.order(run) or run.view().tick != hashes.size() - 1: return false
		var s := run.view()
		var lines := ""
		for e: Dictionary in run.history().events: lines += JSON.stringify(e) + "\n"
		if not _save(profile + ".jsonl", lines.to_utf8_buffer()): return false
		report.runs[profile] = {"fingerprints": hashes, "end": s.balance, "holds": s.holds,
			"yard": s.yard, "cargo": s.cargo, "cards": s.cards, "support": s.support}
		print("WRITE ", profile, " ticks=", s.tick, " sha256=", hashes.back())
	return _save("restart.json", (JSON.stringify(report, "  ") + "\n").to_utf8_buffer())

func _read() -> bool:
	var report: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("restart.json")))
	if not report is Dictionary or report.get("format") != "eod.b5.detached.v1": return false
	var restores := 0
	var matches := 0
	for profile: String in Village.Fixtures.EXAMPLES:
		var hashes: Array = report.runs[profile].fingerprints
		var later := 0
		for i: int in hashes.size():
			var run := Village.start(profile)
			var bytes := FileAccess.get_file_as_bytes(folder.path_join("%s-%d.bin" % [profile, i]))
			if not run.restore(bytes, hashes[i]) or run.fingerprint() != hashes[i]:
				print("DIVERGED restore ", profile, " tick=", i)
				return false
			for j in range(i + 1, hashes.size()):
				var result := run.step(Village.order(run))
				if not result.ok or result.replay or run.fingerprint() != hashes[j]:
					print("DIVERGED ", profile, " from=", i, " tick=", j)
					return false
				later += 1
			if Village.order(run): return false
		restores += hashes.size()
		matches += later
		print("READ ", profile, " restores=", hashes.size(), " later=", later)
	print("MATCH restores=", restores, " later ticks=", matches)
	return true
