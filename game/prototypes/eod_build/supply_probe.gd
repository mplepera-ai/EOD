extends SceneTree
## Two independent process invocations. Pass -- write /empty/temp/dir,
## then -- read /same/temp/dir. No autoloads, user slots or world changes.
const Run = preload("res://prototypes/eod_build/supply_run.gd")
const Crew = preload("res://prototypes/eod_build/supply_workers.gd")
const CHECKPOINT := 95
const FINISH := 133
const PAIR := ["302-1", "302-2"]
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
	var ok := _run(args[0] == "write")
	if not ok: printerr("B2 probe failed in ", args[0], " mode.")
	quit(0 if ok else 1)

func _save(name: String, bytes: PackedByteArray) -> bool:
	var path := folder.path_join(name)
	if FileAccess.file_exists(path): return false
	var file := FileAccess.open(path, FileAccess.WRITE)
	if not file or not file.store_buffer(bytes): return false
	file.close()
	return FileAccess.get_file_as_bytes(path) == bytes

func _row(s: Dictionary, run: Run) -> Dictionary:
	var poses := []
	for id: int in [201, 202]:
		var pos: Vector2i = s.workers[id].pos
		poses.append([id, pos.x, pos.y])
	return {"tick": s.tick, "sha256": run.fingerprint(), "task": s.task.task_id, "owner": s.task.owner,
		"phase": s.phase, "positions_cm": poses, "carrier": s.carrier, "cargo": s.cargo, "loose": s.loose,
		"reserved": s.reserved, "delivered": s.delivered, "permit": s.custody.get("permit", 0),
		"last_receipt": s.receipt.event_id, "next_command": Crew.order(s).get("kind", "stop")}

func _publish(run: Run) -> bool:
	var tasks := ""
	var receipts := ""
	for event: Dictionary in run.history().events:
		receipts += JSON.stringify(event) + "\n"
		if event.event_type not in ["timber.claim", "timber.denied"]: continue
		var f: Dictionary = event.facts
		var sample := {"tick": event.tick, "receipt": event.event_id, "result": event.event_type,
			"worker": event.actors[0], "task_id": f.task_id, "reason": f.cause, "claim": f.claim,
			"logs": f.logs, "parents": event.parent_event_ids}
		if f.has("offer"):
			sample.offer = f.offer
			sample.decisions = f.decisions
		tasks += JSON.stringify(sample) + "\n"
	return _save("tasks.jsonl", tasks.to_utf8_buffer()) and _save("receipts.jsonl", receipts.to_utf8_buffer())

func _run(write: bool) -> bool:
	var run := Run.new()
	if write:
		for i: int in CHECKPOINT:
			if not run.step(Crew.order(run.view())).ok: return false
		var packet := run.snapshot()
		var info := _row(run.view(), run)
		info.format = Run.FORMAT
		info.seed = 104
		info.trip = run.view().trip
		info.custody = run.view().custody
		info.packet_bytes = packet.size()
		info.packet_sha256 = Run.Storage.digest(packet).hex_encode()
		if not _save("haul.bin", packet) or not _save("restart.json", (JSON.stringify(info, "  ") + "\n").to_utf8_buffer()):
			return false
	else:
		var info: Variant = JSON.parse_string(FileAccess.get_file_as_string(folder.path_join("restart.json")))
		if not info is Dictionary or not info.get("sha256") is String: return false
		var packet := FileAccess.get_file_as_bytes(folder.path_join("haul.bin"))
		if Run.Storage.digest(packet).hex_encode() != info.get("packet_sha256"): return false
		if run.view().tick != 0 or not run.restore(packet, info.sha256): return false
	var s := run.view()
	if s.tick != CHECKPOINT or s.cargo != PAIR or s.carrier != 202 or s.phase != "to_plot" \
			or s.trip.progress <= 0 or s.trip.progress >= s.trip.ticks: return false
	var mode := "continuous" if write else "restarted"
	print("B2 ", mode, " tick=", s.tick, " carrier=", s.carrier, " logs=", s.cargo,
		" leg=", s.trip.progress, "/", s.trip.ticks, " sha256=", run.fingerprint())
	var trace := JSON.stringify(_row(s, run)) + "\n"
	for tick: int in range(CHECKPOINT + 1, FINISH + 1):
		var cmd := Crew.order(s)
		var result := run.step(cmd)
		if not result.ok or result.replay: return false
		s = run.view()
		if s.tick != tick: return false
		trace += JSON.stringify(_row(s, run)) + "\n"
	if s.phase != "supplied" or s.delivered.size() != 6 or not s.trees[303].standing: return false
	if not _save(mode + ".jsonl", trace.to_utf8_buffer()): return false
	print("B2 ", mode, " tick=", s.tick, " deliveries=", s.delivered,
		" receipts=", run.history().events.size(), " sha256=", run.fingerprint())
	if write: return _publish(run)
	return trace.to_utf8_buffer() == FileAccess.get_file_as_bytes(folder.path_join("continuous.jsonl"))
