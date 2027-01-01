extends SceneTree
## Run writer and reader in separate processes against the same new directory.
## Packets are local to this build and disposable. Nothing touches a game slot.
const Crew = preload("res://prototypes/eod_build/building_workers.gd")
const Run = Crew.Run
var folder: String
var source: Run.Source

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] not in ["write", "read"] or not DirAccess.dir_exists_absolute(args[1]):
		quit(2)
		return
	folder = args[1]
	seed(104)
	source = Run.Source.new()
	var ok := _write() if args[0] == "write" else _read()
	quit(0 if ok else 1)

func _save(name: String, bytes: PackedByteArray) -> bool:
	var path := folder.path_join(name)
	if bytes.is_empty() or FileAccess.file_exists(path): return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file or not file.store_buffer(bytes): return false
	file.close()
	return FileAccess.get_file_as_bytes(path) == bytes

func _step(run: Run, profile: String) -> bool:
	var cmd := Crew.order(run.view(), profile)
	if cmd.is_empty(): return false
	var result := run.step(cmd)
	return result.ok and not result.replay

func _write() -> bool:
	var report := {"seed": 104, "supplier": source.digest, "origins": source.origins, "runs": {}}
	for profile: String in Crew.SCENARIOS:
		var run := Crew.start(source, profile)
		var hashes := []
		for tick: int in 90:
			if not _save("%s-%d.bin" % [profile, tick], run.snapshot()): return false
			hashes.append(run.fingerprint())
			if Crew.order(run.view(), profile).is_empty(): break
			if not _step(run, profile): return false
		var end := run.view()
		if not Crew.order(end, profile).is_empty(): return false
		var records := ""
		for event: Dictionary in run.history().events: records += JSON.stringify(event) + "\n"
		if not _save(profile + ".jsonl", records.to_utf8_buffer()): return false
		report.runs[profile] = {"decision_tick": end.initial, "fingerprints": hashes,
			"end": end.balance, "lost": end.lost, "stored": end.stored, "yard": end.yard,
			"cottage": end.cards[501].used, "shed": end.cards[502].used}
		print("WRITE ", profile, " ticks=", end.tick, " sha256=", hashes.back())
	return _save("restart.json", (JSON.stringify(report, "  ") + "\n").to_utf8_buffer())

func _read() -> bool:
	var report: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("restart.json")))
	if not report is Dictionary or report.get("supplier") != source.digest: return false
	var total := 0
	var matches := 0
	for profile: String in Crew.SCENARIOS:
		var hashes: Array = report.runs[profile].fingerprints
		var later := 0
		for i: int in hashes.size():
			var copy := Crew.start(source, profile)
			var packet := FileAccess.get_file_as_bytes(folder.path_join("%s-%d.bin" % [profile, i]))
			if not copy.restore(packet, hashes[i]) or copy.fingerprint() != hashes[i]: return false
			total += 1
			for j: int in range(i + 1, hashes.size()):
				if not _step(copy, profile) or copy.fingerprint() != hashes[j]: return false
				later += 1
			if not Crew.order(copy.view(), profile).is_empty(): return false
		matches += later
		print("READ ", profile, " restores=", hashes.size(), " matched later ticks=", later)
	print("MATCH restores=", total, " later ticks=", matches)
	return true
