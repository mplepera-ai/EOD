extends "res://prototypes/eod_build/timber_run.gd"
## Continuation of the real B1 run. One open task, two competing workers.
## Collection rights, physical custody and permission to move are distinct.
const Route = preload("res://prototypes/eod_build/supply_route.gd")
const Storage = preload("res://persistence/codecs/continuous_storage.gd")
const FORMAT := "eod.b2.detached.v1"
const SECOND := 302
const FIRST_TASK := 603
var _fixture_hash := FileAccess.get_sha256(FIXTURE)

static func source_pieces(s: Dictionary, source: int) -> Array:
	var pieces := []
	for id: String in s.loose:
		if id.begins_with(str(source) + "-"): pieces.append(id)
	pieces.sort()
	return pieces

static func _task(s: Dictionary, id: int, kind: String, source: int) -> void:
	s.task = {"task_id": id, "kind": kind, "source": source, "site": s.site, "owner": 0}
	s.phase = "offered"
	s.trip = {}

static func _next_load(s: Dictionary) -> void:
	if s.delivered.size() == s.needed:
		s.phase = "supplied"
		s.task.owner = 0
		s.trip = {}
		return
	# Exhaust the earlier source before taking a load from the second.
	var source := SOURCE if not source_pieces(s, SOURCE).is_empty() else SECOND
	_task(s, s.task.task_id + 1, "haul", source)

func _offer() -> Dictionary:
	if not _state.has("task"): return super._offer()
	if _state.phase != "offered": return {}
	var offer: Dictionary = _state.task.duplicate()
	var cutting: bool = offer.kind == "fell"
	var available := source_pieces(_state, offer.source)
	offer.remaining = 1 if cutting else available.size()
	offer.units = mini(offer.remaining, _state.limit)
	offer.revision = _clock.tick()
	offer.expiry = _clock.tick() + 2
	offer.eligible = []
	offer.quotes = []
	for worker: int in [201, 202]:
		# B2 explicitly lets the forester cover hauling after the second cut.
		# The original fixture's role list remains unchanged.
		if cutting and "fell" not in _state.workers[worker].offers: continue
		if worker == _state.off_shift or (offer.owner != 0 and offer.owner != worker): continue
		offer.eligible.append(worker)
		offer.quotes.append(Route.quote(_state, worker, _clock.tick() + 1, 2 * CUT_WORK - _state.work if cutting else 1))
	return offer

static func _valid(s: Dictionary) -> bool:
	if not _balanced(s) or not s.trees[303].standing or s.trees[SOURCE].standing: return false
	if s.work < CUT_WORK or s.work > 2 * CUT_WORK or s.trees[SECOND].standing != (s.work < 2 * CUT_WORK): return false
	if s.phase == "supplied" and (s.task.owner or s.delivered.size() != s.needed): return false
	if s.task.owner != 0 and not s.workers.has(s.task.owner): return false
	if s.claim.is_empty() != (s.phase not in ["approach", "cut", "missed", "load"]): return false
	if s.task.source not in [SOURCE, SECOND] or s.task.site != s.site: return false
	if not s.claim.is_empty():
		if s.claim.worker != s.task.owner or s.claim.task_id != s.task.task_id: return false
		if (s.task.kind == "haul") == s.reserved.is_empty(): return false
		for piece: String in s.reserved:
			if not piece.begins_with(str(s.task.source) + "-"): return false
	if s.carrier != 0:
		return s.custody.get("holder") == s.carrier and s.task.owner == s.carrier \
			and s.custody.logs == s.cargo and s.claim.is_empty() and s.custody.claim.worker == s.carrier \
			and s.phase in ["to_plot", "unload", "blocked"] and (s.custody.permit == 0) == (s.phase == "blocked")
	return s.custody.is_empty() and s.phase not in ["to_plot", "unload", "blocked"]

static func _event(kind: String, cause: String, worker: int, extra := {}) -> Dictionary:
	return {"kind": kind, "cause": cause, "worker": worker, "extra": extra}

func _claim(s: Dictionary, bids: Array, tick: int) -> Dictionary:
	if s.phase != "offered": return _denied("already_claimed")
	var offer := _offer()
	if offer.units <= 0: return _denied("shortage")
	var decisions := []
	var best := {}
	for worker: int in bids:
		var i: int = offer.eligible.find(worker)
		if i == -1: return _denied("not_eligible")
		var quote: Dictionary = offer.quotes[i]
		decisions.append({"worker": worker, "decision_id": tick * 1000 + worker,
			"tick": tick, "considered": [offer.task_id], "selected": offer.task_id,
			"reason": "scripted_relief" if worker == 201 and offer.kind == "haul" else "scripted_role"})
		# Bids are normalized by actor ID before ranking by ETA.
		if best.is_empty() or quote.arrival < best.arrival: best = quote
	s.task.owner = best.worker
	s.claim = {"id": _ledger.next_id(), "worker": best.worker, "task_id": offer.task_id,
		"units": offer.units, "revision": offer.revision, "expiry": best.expiry}
	s.trip = best.approach.duplicate(true)
	s.phase = "approach"
	if offer.kind == "haul":
		s.reserved = source_pieces(s, offer.source).slice(0, offer.units)
	return _event("claim", "earliest_arrival" if bids.size() == 2 else "available_worker",
		best.worker, {"offer": offer, "decisions": decisions, "logs": s.reserved})

func _release(s: Dictionary, tick: int, cause: String) -> Dictionary:
	var worker: int = s.task.owner
	s.off_shift = worker
	s.previous = s.claim
	s.reserved = []
	s.claim = {}
	s.trip = {}
	s.task.owner = 0
	s.phase = "reassign"
	s.since = tick
	return _event("expiry" if cause == "deadline" else "interruption", cause, worker,
		{"logs": _state.reserved, "released": true})

func _travel(s: Dictionary, cmd: Dictionary) -> Dictionary:
	if s.phase not in ["approach", "to_plot"]: return _denied("no_trip")
	if cmd.pos != Route.position(s.trip, true): return _denied("wrong_waypoint")
	s.workers[cmd.worker].pos = cmd.pos
	s.trip.progress = mini(s.trip.ticks, s.trip.progress + 1)
	if s.trip.progress < s.trip.ticks: return {}
	var loaded: bool = s.phase == "to_plot"
	s.phase = "unload" if loaded else ("cut" if s.task.kind == "fell" else "load")
	return _event("arrive", "at_plot" if loaded else "at_source", cmd.worker, {"path": s.trip})

func _stage_supply(s: Dictionary, cmd: Dictionary, tick: int) -> Dictionary:
	var worker: int = cmd.worker
	if not s.has("task"):
		if cmd.kind != "request" or worker != 0 or cmd.pos != Vector2i.ZERO: return _denied("no_task")
		s.custody = {}
		s.previous = {}
		s.off_shift = 0
		s.since = tick
		_task(s, FIRST_TASK, "fell", SECOND)
		var shortfall: int = s.needed - s.delivered.size() - s.loose.size()
		return _event("shortage", "missing_timber", 0, {"shortfall": shortfall})
	if s.phase == "supplied": return _denied("site_full")
	if cmd.kind == "claim":
		if worker != 0 or cmd.pos != Vector2i.ZERO: return _denied("batch_required")
		return _claim(s, cmd.bids, tick)
	if cmd.kind == "handoff":
		if s.phase != "reassign" or worker == s.off_shift or not s.workers.has(worker): return _denied("no_handoff")
		if cmd.pos != s.workers[worker].pos: return _denied("wrong_position")
		s.task.owner = worker
		s.phase = "offered"
		return _event("handoff", "uncollected_load", worker, {"previous_claim": s.previous})
	if worker != s.task.owner or not s.workers.has(worker): return _denied("not_owner")
	if cmd.kind != "move" and cmd.pos != s.workers[worker].pos: return _denied("wrong_position")
	# Equality is already too late, including a pickup attempted on that tick.
	if not s.claim.is_empty() and tick >= s.claim.expiry:
		if s.task.kind == "fell":
			s.claim = {}
			s.task.owner = 0
			s.phase = "offered"
			s.trip = {}
			return _event("expiry", "deadline", worker)
		return _release(s, tick, "deadline")
	match cmd.kind:
		"move":
			return _travel(s, cmd)
		"wait":
			if s.phase not in ["missed", "blocked", "approach", "load", "cut", "to_plot"]: return _denied("no_wait")
			return {}
		"miss":
			if s.task.kind != "haul" or s.phase != "approach": return _denied("no_shift")
			s.phase = "missed"
			return _event("interruption", "missed_shift", worker)
		"meal", "blocked_path":
			if s.phase in ["approach", "load"] and s.task.kind == "haul":
				return _release(s, tick, cmd.kind)
			if s.phase != "to_plot": return _denied("no_haul")
			s.phase = "blocked"
			s.since = tick
			s.custody.permit = 0
			s.custody.pause_reason = cmd.kind
			return _event("interruption", cmd.kind, worker, {"logs": s.cargo, "released": false})
		"resume":
			if s.phase != "blocked": return _denied("not_blocked")
			s.phase = "to_plot"
			s.custody.permit = _ledger.next_id()
			var reason := "route_reopened" if s.custody.pause_reason == "blocked_path" else "meal_over"
			s.custody.erase("pause_reason")
			return _event("resume", reason, worker, {"logs": s.cargo})
		"work":
			if not s.trees[cmd.source].standing: return _denied("stump")
			if s.phase != "cut" or cmd.pos != Route.source_point(s): return _denied("not_at_tree")
			_stroke(s, cmd.source)
			if s.trees[cmd.source].standing: return _event("work", "at_tree", worker)
			s.claim = {}
			_next_load(s)
			return _event("harvest", "cut_complete", worker, {"logs": source_pieces(s, cmd.source)})
		"pickup":
			if s.phase != "load" or cmd.pos != Route.source_point(s): return _denied("not_at_source")
			if s.reserved.is_empty() or not s.cargo.is_empty(): return _denied("no_load")
			_take(s, worker)
			# Close the collection lease. Its old deadline cannot consume cargo.
			s.custody = {"holder": worker, "claim": s.claim, "logs": s.cargo.duplicate(),
				"pickup": _ledger.next_id(), "permit": _ledger.next_id()}
			s.claim = {}
			s.trip = Route.leg(cmd.pos, Route.destination(s, worker), true)
			s.phase = "to_plot"
			return _event("pickup", "collected_on_time", worker, {"logs": s.cargo, "path": s.trip})
		"deliver":
			if s.phase != "unload" or cmd.pos != Route.destination(s, worker): return _denied("not_at_plot")
			if s.carrier != worker or s.cargo.is_empty(): return _denied("no_cargo")
			_unload(s)
			s.custody = {}
			if s.needed - s.delivered.size() == 1: s.off_shift = 0
			_next_load(s)
			return _event("deliver", "cargo_at_plot", worker, {"logs": _state.cargo})
	return _denied("unknown_action")

func _record(ledger: RefCounted, action: Dictionary, before: Dictionary, after: Dictionary,
		task: Dictionary, tick: int, parent: int) -> int:
	var actor: int = action.worker
	var point: Vector2i = after.workers[actor].pos if actor else after.plot
	var claim: Dictionary = after.claim if action.kind == "claim" else before.claim
	if claim.is_empty(): claim = before.get("custody", {}).get("claim", {})
	var facts := {"source": task.source, "site": task.site, "task_id": task.task_id,
		"cause": action.cause, "claim": claim, "owner": after.task.owner,
		"custody": after.custody, "logs": [], "reserved": after.reserved,
		"cargo_delta": after.cargo.size() - before.cargo.size(), "work_delta": after.work - before.work}
	facts.merge(action.extra, true)
	var event := {"tick": tick, "actors": [actor] if actor else [], "targets": [task.source, task.site],
		"source_system": "eod_build.fixture", "event_type": "timber." + action.kind,
		"initiating_command": "scripted_supply", "location": {"x_cm": point.x, "z_cm": point.y},
		"facts": facts, "state_deltas": {"before": _balance(before), "after": _balance(after)},
		"parent_event_ids": [parent], "importance": "notable", "retention_policy": "full", "tags": ["fixture", "b2"]}
	if not Shape.event_shape(event): return 0
	return ledger.record_event(event)

func step(input: Dictionary) -> Dictionary:
	if not input.has("task_id"):
		if _state.has("task") and not _committed.has(input.get("revision")): return _denied("task_required")
		return super.step(input)
	if not Shape.exact(input, ["revision", "task_id", "source", "site", "worker", "ticket", "kind", "pos", "bids"]) \
			or not input.kind is String or not input.pos is Vector2i or not input.bids is Array:
		return _denied("invalid_command")
	for key: String in ["revision", "task_id", "source", "site", "worker", "ticket"]:
		if not Shape.integer(input[key]): return _denied("invalid_command")
	if not Shape.unique_ids(input.bids) or (input.kind == "claim") == input.bids.is_empty():
		return _denied("invalid_bids")
	var cmd := input.duplicate(true)
	cmd.bids.sort()
	if _committed.has(cmd.revision):
		var prior: Dictionary = _committed[cmd.revision]
		if prior.command != cmd: return _denied("stale_revision")
		return {"ok": true, "replay": true, "receipt": prior.receipt}
	if cmd.revision != _clock.tick(): return _denied("stale_revision")
	if not _state.has("task") and _state.phase != "done": return _denied("first_load_pending")
	var task: Dictionary = _state.get("task", {"source": SECOND, "task_id": FIRST_TASK, "site": _state.site})
	if cmd.source != task.source or cmd.task_id != task.task_id: return _denied("wrong_task")
	if cmd.site != task.site: return _denied("wrong_plot")
	if cmd.ticket != _state.claim.get("id", _state.get("custody", {}).get("permit", 0)):
		return _denied("stale_ticket")
	var tick := _clock.tick() + 1
	var next := _state.duplicate(true)
	var action := _stage_supply(next, cmd, tick)
	if action.has("reason"): return action
	if not _valid(next): return _denied("stock_mismatch")
	var receipt := 0
	if not action.is_empty():
		# Commit a contested award and its refusal together, or neither.
		var fork := _ledger.fork_tick()
		receipt = _record(fork, action, _state, next, task, tick, _last)
		if receipt == 0: return _denied("receipt_failed")
		if action.kind == "claim" and cmd.bids.size() > 1:
			for worker: int in cmd.bids:
				if worker == action.worker: continue
				var denial := _event("denied", "already_claimed", worker, {"logs": next.reserved})
				if _record(fork, denial, next, next, task, tick, receipt) == 0: return _denied("receipt_failed")
		fork.finish_tick()
		_ledger = fork
		_last = receipt
	_state = next
	_committed[cmd.revision] = {"command": cmd, "receipt": receipt}
	var advanced := _clock.advance(1)
	assert(advanced)
	return {"ok": true, "replay": false, "receipt": receipt}

## Detached, same-engine test packets only. The trusted reference digest comes
## from the control run. No slots, object decoding or game schema extensions.
func _bytes() -> PackedByteArray:
	return var_to_bytes({"format": FORMAT, "fixture": _fixture_hash, "tick": _clock.tick(),
		"state": _state, "history": history(), "commands": _committed, "last": _last})

func fingerprint() -> String:
	return Storage.digest(_bytes()).hex_encode()

func snapshot() -> PackedByteArray:
	return Storage.pack(_bytes())

func restore(packet: PackedByteArray, expected: String) -> bool:
	var raw := Storage.unpack(packet)
	if raw.is_empty() or Storage.digest(raw).hex_encode() != expected: return false
	var data: Variant = bytes_to_var(raw)
	if not data is Dictionary or not Shape.exact(data, ["format", "fixture", "tick",
			"state", "history", "commands", "last"]): return false
	if data.format != FORMAT or data.fixture != _fixture_hash or not Shape.integer(data.tick, 1) \
			or not data.commands is Dictionary or data.commands.size() != data.tick \
			or not data.history is Dictionary or not data.state is Dictionary \
			or not data.state.has("task") or not _valid(data.state): return false
	var events: Array = data.history.events
	if data.history.event_next != events.size() + 1 or not Shape.integer(data.last, 1) or data.last > events.size(): return false
	for i: int in events.size():
		if events[i].event_id != i + 1 or events[i].tick > data.tick: return false
	var ledger := Ledger.new()
	ledger.restore_validated(data.history)
	if ledger.snapshot() != data.history: return false
	# Install the decoded values together. No replay of earlier commands.
	_clock = Clock.new(data.tick)
	_ledger = ledger
	_state = data.state
	_committed = data.commands
	_last = data.last
	return true
