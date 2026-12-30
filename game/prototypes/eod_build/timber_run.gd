extends RefCounted
## First delivery and shared timber transactions. Fixture identities and receipts live in this run, never in WorldSession.
const Clock = preload("res://core/time/simulation_clock.gd")
const Ledger = preload("res://events/event_ledger.gd")
const Shape = preload("res://persistence/snapshots/schema1_snapshot.gd")
const Spatial = preload("res://domain/spatial/spatial_schema.gd")
const FIXTURE := "res://prototypes/eod_build/first-home.json"
const SOURCE := 301
const CUT_WORK := 3 # Test strokes, independent of construction labor.
const STEP_CM := 110

var _clock := Clock.new()
var _ledger := Ledger.new()
var _state: Dictionary
var _committed := {}
var _last := 0

func _init() -> void:
	# Godot JSON parses numbers as doubles. Convert the pinned, small fixture
	# integers only here. The command boundary accepts no coercions.
	var fixture: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(FIXTURE))
	assert(fixture.fixture == "eod.first-home.v1" and fixture.scope == "isolated_example")
	assert(fixture.tick == 0 and fixture.loose_timber == 0)
	var trees := {}
	var workers := {}
	for row: Dictionary in fixture.trees:
		trees[int(row.id)] = {"pos": _point(row), "yield": int(row.yield_timber), "standing": true}
	for row: Dictionary in fixture.workers:
		workers[int(row.id)] = {"pos": _point(row), "offers": row.offers}
	var tree: Vector2i = trees[SOURCE].pos
	var plot := _point(fixture.home)
	_state = {
		"trees": trees, "workers": workers, "site": int(fixture.home.id), "plot": plot,
		"needed": int(fixture.home.required_timber), "limit": int(fixture.carry_limit),
		"access": {"to_tree": tree + Vector2i(-115, 0), "to_logs": tree + Vector2i(-40, 105),
			"to_plot": plot + Vector2i(135, -50)},
		"phase": "open", "work": 0, "claim": {}, "carrier": 0,
		"loose": [], "reserved": [], "cargo": [], "delivered": []
	}

static func _point(row: Dictionary) -> Vector2i:
	return Vector2i(int(row.pos[0]), int(row.pos[1]))

func _offer() -> Dictionary:
	if _state.phase not in ["open", "ready"]: return {}
	var fell: bool = _state.phase == "open"
	return {"task_id": 601 if fell else 602, "kind": "fell" if fell else "haul_when_ready",
		"source": SOURCE, "site": _state.site, "remaining": 1 if fell else _state.loose.size(),
		"revision": _clock.tick(), "expiry": 0} # No expiry in B1.

func view() -> Dictionary:
	var result := _state.duplicate(true)
	result.tick = _clock.tick()
	result.offer = _offer()
	result.receipt = _ledger.event(_last)
	return result

func history() -> Dictionary:
	return _ledger.snapshot()

static func _harvested(s: Dictionary) -> Array:
	var expected := []
	var sources: Array = s.trees.keys()
	sources.sort()
	for source: int in sources:
		if s.trees[source].standing: continue
		for i: int in s.trees[source].yield:
			expected.append("%d-%d" % [source, i + 1])
	return expected

static func _balance(s: Dictionary) -> Dictionary:
	return {"harvested": _harvested(s).size(),
		"loose": s.loose.size(), "reserved": s.reserved.size(), "cargo": s.cargo.size(),
		"delivered": s.delivered.size(), "installed": 0, "losses": 0, "cut_work": s.work}

static func _balanced(s: Dictionary) -> bool:
	# A reservation is a subset of loose stock. The three physical locations
	# must form an exact partition of the identifiers minted by felling.
	var physical: Array = s.loose + s.cargo + s.delivered
	physical.sort()
	var reserved := {}
	for log_id: String in s.reserved:
		if log_id not in s.loose or reserved.has(log_id): return false
		reserved[log_id] = true
	return physical == _harvested(s) and s.delivered.size() <= s.needed \
		and s.cargo.size() <= s.limit and (s.carrier == 0) == s.cargo.is_empty() \
		and (s.reserved.is_empty() or (not s.claim.is_empty() and s.cargo.is_empty() \
			and s.reserved.size() <= s.limit and s.claim.units == s.reserved.size()))

static func _stroke(s: Dictionary, source: int) -> void:
	s.work += 1
	if s.work % CUT_WORK == 0:
		s.trees[source].standing = false
		for i: int in s.trees[source].yield:
			s.loose.append("%d-%d" % [source, i + 1])

static func _take(s: Dictionary, worker: int) -> void:
	s.cargo = s.reserved
	for piece: String in s.cargo: s.loose.erase(piece)
	s.reserved = []
	s.carrier = worker

static func _unload(s: Dictionary) -> void:
	s.delivered.append_array(s.cargo)
	s.cargo = []
	s.carrier = 0
	s.claim = {}

static func _denied(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}

## A command spends exactly one whole tick on success. An exact retry gets
## the original receipt ID, even if the worker has since moved on.
func step(cmd: Dictionary) -> Dictionary:
	if not Shape.exact(cmd, ["kind", "worker", "source", "site", "revision", "claim_id", "pos"]) \
			or not cmd.kind is String or not cmd.pos is Vector2i:
		return _denied("invalid_command")
	for field: String in ["worker", "source", "site", "revision", "claim_id"]:
		if not Shape.integer(cmd[field]): return _denied("invalid_command")
	if _committed.has(cmd.revision):
		var prior: Dictionary = _committed[cmd.revision]
		if prior.command != cmd: return _denied("stale_revision")
		return {"ok": true, "replay": true, "receipt": prior.receipt}
	if cmd.revision != _clock.tick(): return _denied("stale_revision")
	if cmd.source != SOURCE: return _denied("wrong_source")
	if cmd.site != _state.site: return _denied("wrong_plot")
	if not _state.workers.has(cmd.worker): return _denied("unknown_worker")
	if cmd.kind == "fell" and not _state.trees[SOURCE].standing: return _denied("stump")
	if cmd.claim_id != _state.claim.get("id", 0): return _denied("wrong_claim")
	if cmd.kind != "move" and cmd.pos != _state.workers[cmd.worker].pos:
		return _denied("wrong_position")

	var next := _state.duplicate(true)
	var refusal := _stage(next, cmd)
	if not refusal.is_empty(): return _denied(refusal)
	if not _balanced(next): return _denied("stock_mismatch")

	var receipt := 0
	# In-flight steps update the integer pose only. Arrival gets a receipt.
	if cmd.kind != "move" or next.phase != _state.phase:
		var draft := _draft(next, cmd)
		if not Shape.event_shape(draft): return _denied("invalid_receipt")
		receipt = _ledger.record_event(draft)
		if receipt == 0: return _denied("receipt_failed")
		_ledger.finish_tick()
		_last = receipt
	_state = next
	_committed[cmd.revision] = {"command": cmd.duplicate(), "receipt": receipt}
	var advanced := _clock.advance(1)
	assert(advanced)
	return {"ok": true, "replay": false, "receipt": receipt}

func _stage(s: Dictionary, cmd: Dictionary) -> String:
	var worker: Dictionary = s.workers[cmd.worker]
	if cmd.kind in ["fell", "haul_when_ready"]:
		var offer := _offer()
		if offer.is_empty() or offer.kind != cmd.kind: return "unavailable"
		if cmd.kind not in worker.offers: return "ineligible_worker"
		var cutting: bool = cmd.kind == "fell"
		if not cutting:
			s.reserved = s.loose.slice(0, mini(s.limit, s.needed - s.delivered.size()))
			if s.reserved.is_empty(): return "no_load"
		s.claim = {"id": _ledger.next_id(), "worker": cmd.worker, "task_id": offer.task_id,
			"units": 1 if cutting else s.reserved.size(), "revision": offer.revision, "expiry": offer.expiry}
		s.phase = "to_tree" if cutting else "to_logs"
		return ""

	if s.claim.is_empty() or s.claim.worker != cmd.worker: return "not_owner"
	match cmd.kind:
		"move":
			if not s.access.has(s.phase): return "no_trip"
			var start: Vector2i = worker.pos
			var end: Vector2i = s.access[s.phase]
			var pos: Vector2i = cmd.pos
			if not Spatial.integer(pos.x, -Spatial.MAX_CM, Spatial.MAX_CM) \
					or not Spatial.integer(pos.y, -Spatial.MAX_CM, Spatial.MAX_CM):
				return "outside_route"
			if Spatial.distance_squared(start.x, start.y, pos.x, pos.y) > STEP_CM * STEP_CM:
				return "step_too_far"
			worker.pos = pos
			if pos == end:
				s.phase = {"to_tree": "cut", "to_logs": "load", "to_plot": "unload"}[s.phase]
		"work":
			if not s.trees[SOURCE].standing: return "stump"
			if s.phase != "cut" or worker.pos != s.access.to_tree: return "not_at_tree"
			_stroke(s, SOURCE)
			if not s.trees[SOURCE].standing:
				s.claim = {}
				s.phase = "ready"
		"pickup":
			if s.phase != "load" or worker.pos != s.access.to_logs: return "not_at_source"
			_take(s, cmd.worker)
			s.phase = "to_plot"
		"deliver":
			if s.phase != "unload" or worker.pos != s.access.to_plot: return "not_at_plot"
			if s.carrier != cmd.worker or s.cargo.is_empty(): return "no_cargo"
			_unload(s)
			s.phase = "done"
		"cancel":
			# Release the right to collect. Cargo stays with its actual holder.
			s.claim = {}
			s.reserved = []
			s.phase = "interrupted"
		_:
			return "unknown_action"
	return ""

func _draft(next: Dictionary, cmd: Dictionary) -> Dictionary:
	var claim: Dictionary = _state.claim if next.claim.is_empty() else next.claim
	var kind: String = cmd.kind
	var cause: String
	var logs := []
	match cmd.kind:
		"fell", "haul_when_ready":
			kind = "reserve"
			cause = "standing_tree" if cmd.kind == "fell" else "loose_timber"
			logs = next.reserved
		"move":
			kind = "arrive"
			cause = _state.phase
		"work":
			kind = "harvest" if next.phase == "ready" else "work"
			cause = "cut_complete" if kind == "harvest" else "at_tree"
			logs = next.loose
		"pickup":
			cause = "reserved_at_source"
			logs = next.cargo
		"deliver":
			cause = "cargo_at_plot"
			logs = _state.cargo
		"cancel":
			cause = "fixture_interruption"
			logs = _state.reserved if _state.cargo.is_empty() else _state.cargo
	var facts := {"claim": claim, "source": SOURCE, "site": cmd.site, "cause": cause, "logs": logs,
		"cargo_delta": next.cargo.size() - _state.cargo.size(), "work_delta": next.work - _state.work}
	if kind == "reserve":
		facts.decision = {"adapter": "scripted", "id": claim.id, "considered": [claim.task_id],
			"selected": claim.task_id, "offer": _offer()}
	return {"source_system": "eod_build.fixture", "event_type": "timber." + kind,
		"initiating_command": cmd.kind, "tick": _clock.tick() + 1, "actors": [cmd.worker],
		"targets": [SOURCE, cmd.site], "parent_event_ids": [_last] if _last else [],
		"location": {"x_cm": cmd.pos.x, "z_cm": cmd.pos.y}, "facts": facts,
		"state_deltas": {"before": _balance(_state), "after": _balance(next)},
		"importance": "notable", "retention_policy": "full", "tags": ["fixture", "b1"]}
