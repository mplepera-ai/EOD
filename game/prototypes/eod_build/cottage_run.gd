extends RefCounted
## One household and one parcel. The supplier keeps the original cumulative
## delivery receipts. Only uninstalled IDs from that history are site stock.
const Supply = preload("res://prototypes/eod_build/supply_run.gd")
const Crew = preload("res://prototypes/eod_build/cottage_workers.gd")
const Plot = preload("res://prototypes/eod_build/cottage_plot.gd")
const Shape = Supply.Shape
const Ledger = Supply.Ledger
const Storage = Supply.Storage
const FORMAT := "eod.b3.detached.v1"

var timber := Supply.new()
var _ledger := Ledger.new()
var _stages := []
var _household: int
var _site: int
var _places: int
var _c: Dictionary
var _commands := {}

func _init(profile := "normal") -> void:
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Supply.FIXTURE))
	_household = int(fixture.household.id)
	_site = int(fixture.home.id)
	_places = int(fixture.home.added_shelter)
	for row: Array in fixture.home.stages:
		_stages.append({"name": row[0], "installed": int(row[1]), "labor": int(row[2])})
	assert(_stages.back().installed == int(fixture.home.required_timber))
	assert(_stages.back().labor == int(fixture.home.required_work))
	var control := Crew.setup(profile, int(fixture.household.shelter_shortfall), int(fixture.home.required_timber))
	_c = {"profile": profile, "shortfall": control.shortfall, "initial": control.shortfall,
		"limit": control.limit, "map": control.map, "proposed": false, "refusal": "",
		"index": -1, "installed": [], "labor": 0, "grant": {}, "paused": false,
		"interrupted": false, "elapsed": 0, "progress": 0}
	propose()

static func _deny(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}

func _stage(c: Dictionary) -> String:
	if c.index < 0: return "proposed" if c.proposed else "idle"
	return _stages[c.index].name

func _balance(c: Dictionary, s: Dictionary) -> Dictionary:
	return {"stage": _stage(c), "on_site": s.delivered.size() - c.installed.size(),
		"installed": c.installed.size(), "labor": c.labor, "shortfall": c.shortfall,
		"shelter": c.grant.get("places", 0), "reserved_cells": c.map.reserved.values().count(_site)}

func _record(kind: String, cause: String, before: Dictionary, after: Dictionary, s: Dictionary,
		extra: Dictionary, actor := 0, prior_supply := {}) -> int:
	var parent := _ledger.next_id() - 1
	var facts := {"cause": cause, "household": _household, "site": _site, "logs": [],
		"installed_delta": after.installed.size() - before.installed.size(),
		"labor_delta": after.labor - before.labor, "shelter_delta": before.shortfall - after.shortfall}
	facts.merge(extra, true)
	var event := {"tick": s.tick + after.elapsed, "actors": [actor] if actor else [],
		"targets": [_household, _site], "source_system": "eod_build.fixture", "event_type": "cottage." + kind,
		"initiating_command": "scripted_cottage", "location": {"x_cm": s.plot.x, "z_cm": s.plot.y},
		"facts": facts, "state_deltas": {"before": _balance(before, s if prior_supply.is_empty() else prior_supply),
			"after": _balance(after, s)},
		"parent_event_ids": [parent] if parent else [], "importance": "notable",
		"retention_policy": "full", "tags": ["fixture", "b3"]}
	if not Shape.event_shape(event): return 0
	var receipt := _ledger.record_event(event)
	_ledger.finish_tick()
	return receipt

# Initial planning precedes permission to gather. One project owns this need
# even when the survey fails. No second call can reserve or credit it again.
func propose() -> Dictionary:
	if _c.proposed: return _deny("existing_proposal")
	if _c.shortfall <= 0: return _deny("no_shortfall")
	var s := timber.view()
	var proposed := _c.duplicate(true)
	proposed.proposed = true
	if not _record("proposal", "shelter_shortfall", _c, proposed, s, {"missing": _c.shortfall}):
		return _deny("receipt_failed")
	_c = proposed
	var next := proposed.duplicate(true)
	var checked := Plot.reserve(next.map, _site)
	next.refusal = checked.reason
	var facts := {"cell_cm": Plot.CELL_CM}
	if checked.reason.is_empty():
		next.index = 0
		facts.footprint_cm = Plot.coordinates(checked.cells, s.plot)
		facts.access_cm = Plot.coordinates(checked.path, s.plot)
	var receipt := _record("footprint" if next.index == 0 else "deferred",
		"accessible_plot" if next.index == 0 else checked.reason, proposed, next, s, facts)
	if not receipt: return _deny("receipt_failed")
	_c = next
	return {"ok": true, "receipt": receipt}

func _valid(c: Dictionary, s: Dictionary) -> bool:
	if c.index < 0:
		return c.grant.is_empty() and c.installed.is_empty() and c.labor == 0 and s.tick == 0
	if c.index >= _stages.size() or not c.proposed or not c.refusal.is_empty(): return false
	var stage: Dictionary = _stages[c.index]
	if c.installed.size() != stage.installed or c.labor != stage.labor: return false
	if c.installed != s.delivered.slice(0, stage.installed) or not Supply._balanced(s): return false
	var steps: int = Crew.approach(s, c.progress).steps
	if c.progress < 0 or c.progress > steps or (c.labor > 0 and c.progress != steps): return false
	var at_site: int = s.delivered.size() - c.installed.size()
	if at_site < 0 or s.loose.size() + s.cargo.size() + at_site + c.installed.size() != Supply._harvested(s).size():
		return false
	if c.map.reserved.size() != Plot.footprint().size(): return false
	for cell: Vector2i in Plot.footprint():
		if c.map.reserved.get(cell) != _site: return false
	if stage.name == "occupied":
		if not Plot.survey(c.map, _site, true).reason.is_empty(): return false
		return c.grant == {"household": _household, "site": _site, "places": _places} \
			and c.shortfall == c.initial - _places and c.shortfall >= 0
	return c.grant.is_empty() and c.shortfall == c.initial and c.shortfall > 0

func _supplying(s: Dictionary) -> bool:
	return _c.index == 0 and s.delivered.size() < _c.limit

func _reason(s: Dictionary) -> String:
	if not _c.proposed: return "no_shortfall"
	if not _c.refusal.is_empty(): return _c.refusal
	if not _c.grant.is_empty(): return "occupied"
	if _supplying(s): return "supplying"
	if _stages[_c.index + 1].installed > s.delivered.size(): return "awaiting_timber"
	if _c.paused: return "labor_paused"
	var check := Plot.survey(_c.map, _site, true)
	if not check.reason.is_empty(): return check.reason
	var worker: Dictionary = s.workers[Crew.BUILDER]
	if "build_when_ready" not in worker.offers or s.carrier == Crew.BUILDER \
			or worker.pos != Supply.Route.destination(s, Crew.BUILDER): return "awaiting_builder"
	if _c.progress < Crew.approach(s, _c.progress).steps: return "approach"
	return "ready"

func _card(s: Dictionary) -> Dictionary:
	var card := _balance(_c, s)
	card.merge({"profile": _c.profile, "household": _household, "site": _site,
		"tick": s.tick + _c.elapsed, "proposed": _c.proposed, "supplying": _supplying(s),
		"reason": _reason(s), "interrupted": _c.interrupted, "grant": _c.grant.duplicate(),
		"stock": s.delivered.slice(_c.installed.size()), "used": _c.installed.duplicate(),
		"required": _stages.back().installed, "required_labor": _stages.back().labor,
		"missing": _stages.back().installed - s.delivered.size(), "next": "", "next_cost": 0,
		"receipt": _ledger.event(_ledger.next_id() - 1) if _ledger.next_id() > 1 else {}})
	if _c.index >= 0 and _c.index + 1 < _stages.size():
		var target: Dictionary = _stages[_c.index + 1]
		card.next = target.name
		card.next_cost = target.installed - card.installed
	return card

func view() -> Dictionary:
	var s := timber.view()
	s.home = _card(s)
	if not s.home.supplying and s.tick > 0:
		var crew := Crew.approach(s, _c.progress)
		if s.home.reason == "approach": s.next_positions = Crew.approach(s, _c.progress + 1).positions
		for id: int in crew.positions: s.workers[id].pos = crew.positions[id]
	return s

func history() -> Dictionary:
	return _ledger.snapshot()

func _origins(logs: Array) -> Array:
	var ids := []
	for event: Dictionary in timber.history().events:
		if event.event_type != "timber.deliver": continue
		for piece: String in logs:
			if piece in event.facts.logs and event.event_id not in ids: ids.append(event.event_id)
	return ids

func step(cmd: Dictionary) -> Dictionary:
	var s := timber.view()
	if not cmd.has("household"):
		if not _supplying(s): return _deny("supply_closed")
		var result := timber.step(cmd)
		if result.ok and not result.replay and cmd.kind == "deliver":
			# Mirror a committed delivery into the project history. This is a
			# cross-reference to existing stock, never a second inventory.
			var arrived := timber.view()
			var id := _record("delivery", "cargo_at_plot", _c, _c, arrived,
				{"delivery_receipt": result.receipt, "logs": arrived.receipt.facts.logs}, cmd.worker, s)
			assert(id > 0)
		return result
	if not Shape.exact(cmd, ["kind", "worker", "site", "household", "revision", "stage"]) \
			or not cmd.kind is String or not cmd.stage is String: return _deny("invalid_command")
	for field: String in ["site", "household", "worker", "revision"]:
		if not Shape.integer(cmd[field]): return _deny("invalid_command")
	if _commands.has(cmd.revision):
		var prior: Dictionary = _commands[cmd.revision]
		if prior.command != cmd: return _deny("stale_revision")
		return {"ok": true, "replay": true, "receipt": prior.receipt}
	if cmd.revision != s.tick + _c.elapsed: return _deny("stale_revision")
	if cmd.site != _site or cmd.household != _household: return _deny("wrong_project")
	if cmd.worker != Crew.BUILDER: return _deny("wrong_builder")
	var reason := _reason(s)
	var next := _c.duplicate(true)
	var facts := {}
	var event: String = cmd.kind
	var cause := reason
	if cmd.kind == "approach":
		if reason != "approach" or cmd.stage != "frame": return _deny("no_approach")
		next.progress += 1
		var trip := Crew.approach(s, next.progress)
		event = "arrive" if next.progress == trip.steps else "move"
		cause = "at_worksite" if event == "arrive" else "clear_footprint"
		for id: int in trip.positions:
			var point: Vector2i = trip.positions[id]
			facts[str(id)] = [point.x, point.y]
	elif cmd.kind == "resume":
		if cmd.stage != _card(s).next: return _deny("wrong_stage")
		if reason == "labor_paused": next.paused = false
		elif reason == "entrance_blocked" and next.index >= 0: next.map.occupied.erase(Plot.DOOR)
		else: return _deny("no_interruption")
		cause = "labor_resumed" if reason == "labor_paused" else "entrance_cleared"
	else:
		if reason != "ready": return _deny(reason)
		var target: Dictionary = _stages[_c.index + 1]
		if cmd.stage != target.name: return _deny("wrong_stage")
		match cmd.kind:
			"pause", "block":
				next.interrupted = true
				if cmd.kind == "pause": next.paused = true
				else: next.map.occupied.append(Plot.DOOR)
				cause = "labor_paused" if next.paused else "entrance_blocked"
			"build":
				# Consume exactly the difference between consecutive cumulative rows.
				var logs: Array = s.delivered.slice(_c.installed.size(), target.installed)
				if logs.size() != target.installed - _c.installed.size(): return _deny("awaiting_timber")
				if target.labor != _c.labor + 1: return _deny("invalid_work")
				next.installed.append_array(logs)
				next.labor += 1
				next.index += 1
				event = target.name
				cause = "materials_and_work"
				var pos: Vector2i = Crew.approach(s, _c.progress).positions[cmd.worker]
				facts = {"logs": logs, "delivery_receipts": _origins(logs), "builder_cm": [pos.x, pos.y]}
				if target.name == "occupied":
					if not _c.grant.is_empty() or _c.shortfall < _places: return _deny("already_housed")
					next.grant = {"household": _household, "site": _site, "places": _places}
					next.shortfall -= _places
					facts.grant = next.grant
					cause = "entrance_clear"
			_: return _deny("unknown_action")
	next.elapsed += 1
	if not _valid(next, s): return _deny("invalid_balance")
	var receipt := _record(event, cause, _c, next, s, facts, cmd.worker)
	if not receipt: return _deny("receipt_failed")
	_c = next
	_commands[cmd.revision] = {"command": cmd.duplicate(), "receipt": receipt}
	return {"ok": true, "replay": false, "receipt": receipt}

func resume() -> Dictionary:
	var h: Dictionary = view().home
	return step({"kind": "resume", "site": _site, "household": _household,
		"worker": Crew.BUILDER, "revision": h.tick, "stage": h.next})

# Detached construction checkpoints. The B2 packet preserves the supplier's
# receipts and retry table. Zero-supply controls reconstruct an empty source.
# This exercise never reads or writes a world save.
func _bytes() -> PackedByteArray:
	return var_to_bytes({"format": FORMAT, "fixture": FileAccess.get_sha256(Supply.FIXTURE),
		"site": _c, "history": history(), "commands": _commands,
		"supply": timber.snapshot() if timber.view().tick else PackedByteArray(),
		"supply_digest": timber.fingerprint()})

func fingerprint() -> String:
	return Storage.digest(_bytes()).hex_encode()

func snapshot() -> PackedByteArray:
	if _supplying(timber.view()): return PackedByteArray()
	return Storage.pack(_bytes())

func restore(packet: PackedByteArray, expected: String) -> bool:
	var raw := Storage.unpack(packet)
	if raw.is_empty() or Storage.digest(raw).hex_encode() != expected: return false
	var data: Variant = bytes_to_var(raw)
	if not data is Dictionary or not Shape.exact(data, ["format", "fixture", "site", "history",
			"commands", "supply", "supply_digest"]): return false
	if data.format != FORMAT or data.fixture != FileAccess.get_sha256(Supply.FIXTURE) \
			or not data.supply is PackedByteArray or not data.supply_digest is String \
			or not data.site is Dictionary or not data.commands is Dictionary or not data.history is Dictionary:
		return false
	var supplier := Supply.new()
	if not data.supply.is_empty() and not supplier.restore(data.supply, data.supply_digest): return false
	if supplier.fingerprint() != data.supply_digest or not Shape.exact(data.site, _c.keys()): return false
	var s := supplier.view()
	if not _valid(data.site, s) or data.commands.size() != data.site.elapsed: return false
	if data.history.event_next != data.history.events.size() + 1: return false
	var ledger := Ledger.new()
	ledger.restore_validated(data.history)
	if ledger.snapshot() != data.history: return false
	var last := ledger.next_id() - 1
	if last and ledger.event(last).state_deltas.after != _balance(data.site, s): return false
	timber = supplier
	_ledger = ledger
	_c = data.site
	_commands = data.commands
	return true
