extends SceneTree
## A second process checks both sides of move-in. Only write to a fresh
## absolute scratch directory. Never bind a world or open a game slot.
const Home = preload("res://prototypes/eod_build/cottage_run.gd")
const Crew = Home.Crew
var folder: String

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 2 or args[0] not in ["write", "read"] or not args[1].is_absolute_path() \
			or args[1].contains("://") or not DirAccess.dir_exists_absolute(args[1]):
		printerr("Pass -- write or -- read followed by an absolute scratch directory.")
		quit(2)
		return
	folder = args[1]
	seed(104)
	var ok := _write() if args[0] == "write" else _read()
	if not ok: printerr("Cottage checkpoint comparison failed in ", args[0], " mode.")
	quit(0 if ok else 1)

func _save(name: String, data: PackedByteArray) -> bool:
	var path := folder.path_join(name)
	if data.is_empty() or FileAccess.file_exists(path): return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file or not file.store_buffer(data): return false
	file.close()
	return FileAccess.get_file_as_bytes(path) == data

func _write() -> bool:
	var home := Home.new()
	var summary := {"seed": 104, "format": Home.FORMAT}
	for i: int in 150:
		var s := home.view()
		var h: Dictionary = s.home
		if h.stage in ["roof", "occupied"]:
			var packet := home.snapshot()
			if not _save(h.stage + ".bin", packet): return false
			summary[h.stage] = {"tick": h.tick, "installed": h.used, "stock": h.stock, "labor": h.labor,
				"shortfall": h.shortfall, "shelter": h.shelter, "receipt": h.receipt.event_id,
				"sha256": home.fingerprint(), "packet_sha256": Home.Storage.digest(packet).hex_encode()}
			print("WRITE ", h.stage, " tick=", h.tick, " grant=", h.grant, " sha256=", home.fingerprint())
		var cmd := Crew.order(s)
		if cmd.is_empty(): break
		if not home.step(cmd).ok: return false
	if not summary.has("roof") or not summary.has("occupied") or home.view().home.shelter != 1: return false
	summary.supplier_sha256 = home.timber.fingerprint()
	var records := ""
	for event: Dictionary in home.history().events: records += JSON.stringify(event) + "\n"
	return _save("construction.jsonl", records.to_utf8_buffer()) \
		and _save("move-in.json", (JSON.stringify(summary, "  ") + "\n").to_utf8_buffer())

func _read() -> bool:
	var summary: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("move-in.json")))
	if not summary is Dictionary or summary.get("format") != Home.FORMAT: return false
	var command := {}
	for stage: String in ["roof", "occupied"]:
		var run := Home.new()
		var packet := FileAccess.get_file_as_bytes(folder.path_join(stage + ".bin"))
		if Home.Storage.digest(packet).hex_encode() != summary[stage].packet_sha256: return false
		if not run.restore(packet, summary[stage].sha256) or run.fingerprint() != summary[stage].sha256: return false
		if run.view().home.stage != stage: return false
		if stage == "roof":
			if run.view().home.shelter != 0 or run.view().home.shortfall != 1: return false
			command = Crew.order(run.view())
			if not run.step(command).ok: return false
		if run.fingerprint() != summary.occupied.sha256: return false
		for i: int in 32:
			var card: Dictionary = run.view().home
			if card.grant != {"household": 101, "site": 501, "places": 1} or card.shortfall != 0: return false
			card.grant.clear()
			var retry := run.step(command)
			if not retry.ok or not retry.replay or retry.receipt != int(summary.occupied.receipt): return false
		if run.propose().ok or not Crew.order(run.view()).is_empty(): return false
		if run.fingerprint() != summary.occupied.sha256 or run.timber.fingerprint() != summary.supplier_sha256: return false
		print("READ ", stage, " to occupied, 32 card reads and retries, grants=1 sha256=", run.fingerprint())
	return true
