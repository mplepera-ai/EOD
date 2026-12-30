extends RefCounted
## One crew, one shared yard, one commit boundary for all building types.
const Source = preload("res://prototypes/eod_build/building_supply.gd")
const Plans = preload("res://prototypes/eod_build/building_plans.gd")
const Tasks = preload("res://prototypes/eod_build/building_tasks.gd")
const Land = Tasks.Land
const Shape = Source.Supply.Shape
const Ledger = Source.Supply.Ledger
const Storage = Source.Supply.Storage
const BUILDER := 202
const FORMAT := "eod.b4.detached.v1"

var _source: RefCounted
var _s: Dictionary
var _commands := {}
var _ledger := Ledger.new()

func _init(source: RefCounted, late := false, pad := "") -> void:
	_source = source
	if source is Source:
		_start_yard(source, late, pad)
	else:
		_s = source.initial_state()

func _start_yard(source: Source, late: bool, pad: String) -> void:
	var input := source.before if late else source.after
	var plans := {Plans.HOME: Plans.cottage(source.fixture), Plans.SHED: Plans.stockpile()}
	_s = {"tick": 0, "initial": input.tick, "supplier_tick": input.tick, "plans": plans, "land": Land.parcel(),
		"needs": {"shelter": int(source.fixture.household.shelter_shortfall), "storage": 3},
		"limit": int(source.fixture.carry_limit), "projects": {}, "pos": Land.RACK, "job": {},
		"yard": input.delivered.duplicate(), "incoming": input.cargo.duplicate(), "stored": [],
		"cargo": [], "lost": [], "paused": false, "labor": 0}
	# This optional experiment is absent from the shared first-home input.
	if not pad.is_empty():
		assert(pad in ["present", "missing"])
		var f: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://prototypes/eod_build/stone-pad.json"))
		assert(f.fixture == "eod.b4.stone-pad.v1" and f.scope == "isolated_example")
		plans[int(f.site)].fitting = f
		_s.pad = pad
		_s.fitting = "on_site" if pad == "present" else "missing"

func view() -> Dictionary:
	var result := _s.duplicate(true)
	result.cards = {}
	for site: int in _s.projects:
		result.cards[site] = Tasks.card(_s, _s.projects[site])
	result.balance = Tasks.balance(_s)
	result.receipt = _ledger.event(_s.tick)
	return result

func history() -> Dictionary:
	return _ledger.snapshot()

static func command(s: Dictionary, kind: String, site: int) -> Dictionary:
	var worker := BUILDER
	if kind in ["propose", "reserve", "damage"]: worker = 0
	if kind == "unload": worker = 201
	return {"revision": s.tick, "kind": kind, "site": site, "worker": worker}

func actor(kind: String, site: int) -> int:
	return command(_s, kind, site).worker

static func _deny(reason: String) -> Dictionary:
	return {"ok": false, "reason": reason}

func step(cmd: Dictionary) -> Dictionary:
	if not Shape.exact(cmd, ["revision", "kind", "site", "worker"]) or not cmd.kind is String:
		return _deny("invalid_command")
	for field: String in ["revision", "site", "worker"]:
		if not Shape.integer(cmd[field]): return _deny("invalid_command")
	if _commands.has(cmd.revision):
		if _commands[cmd.revision] != cmd: return _deny("stale_revision")
		return {"ok": true, "replay": true, "receipt": cmd.revision + 1}
	if cmd.revision != _s.tick: return _deny("stale_revision")
	if cmd.worker != actor(cmd.kind, cmd.site): return _deny("wrong_worker")
	if not _s.plans.has(cmd.site): return _deny("unknown_site")
	var next := _s.duplicate(true)
	var facts := {"cause": cmd.kind, "site": cmd.site, "logs": [], "labor_delta": 0,
		"job": _s.job.get("kind", ""), "lost": [], "salvaged": []}
	var error := _apply(next, cmd, facts)
	if not error.is_empty(): return _deny(error)
	next.tick += 1
	if not _valid(next): return _deny("invalid_balance")
	var plan: Dictionary = next.plans[cmd.site]
	facts.owner = plan.owner
	facts.service = plan.need
	facts.stage = Tasks.card(next, next.projects[cmd.site]).stage if next.projects.has(cmd.site) else "discussion"
	facts.delivery_receipts = []
	for id: String in facts.logs:
		var origin: int = _source.origins[id]
		if origin not in facts.delivery_receipts: facts.delivery_receipts.append(origin)
	var pos: Vector2i = next.pos if cmd.worker else plan.center
	if cmd.kind == "unload": pos = _source.after.workers[201].pos
	if cmd.kind == "claim": facts.held = next.job.held.duplicate()
	var event := {"tick": next.tick, "actors": [cmd.worker] if cmd.worker else [],
		"targets": [cmd.site, plan.owner], "event_type": "building." + cmd.kind,
		"initiating_command": next.get("initiator", "scripted_yard"), "source_system": "eod_build.fixture",
		"location": {"x_cm": pos.x, "z_cm": pos.y}, "facts": facts,
		"state_deltas": {"before": Tasks.balance(_s), "after": Tasks.balance(next)},
		"parent_event_ids": [_s.tick] if _s.tick else [], "tags": ["fixture", next.get("chapter", "b4")],
		"importance": "notable", "retention_policy": "full"}
	if not Shape.event_shape(event): return _deny("invalid_receipt")
	var receipt := _ledger.record_event(event)
	if not receipt: return _deny("receipt_failed")
	_ledger.finish_tick()
	_commands[_s.tick] = cmd.duplicate()
	_s = next
	return {"ok": true, "replay": false, "receipt": receipt}

func _apply(s: Dictionary, cmd: Dictionary, facts: Dictionary) -> String:
	var site: int = cmd.site
	var plan: Dictionary = s.plans[site]
	var p: Dictionary = s.projects.get(site, {})
	var job: Dictionary = s.job
	if cmd.kind == "propose":
		if not p.is_empty(): return "existing_proposal"
		if s.needs[plan.need] <= 0: return "no_need"
		s.projects[site] = {"site": site, "plan": plan, "index": -1, "stock": [], "used": [],
			"cancelled": false, "damaged": false, "labor": 0, "repairs": 0, "teardown": 0}
		facts.cause = plan.need + "_shortfall"
		return ""
	if p.is_empty(): return "no_proposal"
	if cmd.kind == "reserve":
		if p.index >= 0 or p.cancelled: return "existing_site"
		var reason := Land.reserve(s.land, plan, site)
		if not reason.is_empty(): return reason
		p.index = 0
		facts.cells = Land.shape(plan).plots.size()
		facts.cause = "access_clear"
		return ""
	if cmd.kind == "unload":
		if site != _source.after.site or s.incoming.is_empty(): return "no_delivery"
		facts.logs = s.incoming.duplicate()
		facts.cause = "last_load"
		s.yard.append_array(s.incoming)
		s.incoming.clear()
		s.supplier_tick = _source.after.tick
		return ""
	if cmd.kind == "claim":
		var reason := Tasks.eligible(s, site)
		if not reason.is_empty(): return reason
		if Tasks.choice(s) != site: return "higher_priority"
		var kind := "repair" if p.damaged else "build"
		var held: Array = s.yard.slice(0, Tasks.remaining(p))
		s.job = {"kind": kind, "site": site, "held": held}
		facts.logs = held.duplicate()
		facts.job = kind
		facts.available = s.yard.size()
		facts.cause = "maintenance" if p.damaged else "need_priority"
		for other: Dictionary in s.projects.values():
			if not p.damaged and other.site != site and other.plan.priority < plan.priority and Tasks.eligible(_s, other.site) == "shortage":
				facts.cause = "shortage"
				facts.deferred = other.site
				facts.missing = Tasks.remaining(other) - s.yard.size()
		return ""
	if cmd.kind == "damage":
		if not job.is_empty() or not Tasks.capacity(p): return "not_in_service"
		var broken: String = p.used.pop_back()
		p.damaged = true
		s.lost.append(broken)
		facts.logs = [broken]
		facts.lost = [broken]
		facts.cause = "broken_beam"
		return ""
	if cmd.kind in ["store", "withdraw"]:
		if not job.is_empty(): return "crew_busy"
		if plan.need != "storage" or not Tasks.complete(p): return "storage_closed"
		if cmd.kind == "store" and p.damaged: return "storage_closed"
		var held: Array = []
		if cmd.kind == "store":
			held = s.yard.slice(0, Tasks.capacity(p) - s.stored.size())
		else:
			held = s.stored.slice(0, 1 if p.damaged else s.limit)
		if held.is_empty(): return "no_transfer"
		s.job = {"kind": cmd.kind, "site": site, "held": held}
		facts.logs = held.duplicate()
		facts.job = cmd.kind
		return ""
	if cmd.kind == "cancel" and job.is_empty() and p.index <= 0 and not p.cancelled:
		Land.release(s.land, site)
		p.cancelled = true
		facts.cause = "proposal_withdrawn"
		return ""
	if job.get("site") != site: return "wrong_job"
	if cmd.kind == "cancel": return _cancel(s, p, facts)
	if cmd.kind in ["pause", "resume"]:
		if s.paused == (cmd.kind == "pause"): return "no_change"
		s.paused = not s.paused
		return ""
	if s.paused: return "paused"
	var action := Tasks.next_action(s)
	if cmd.kind != action.kind: return "expected_" + action.kind
	if cmd.kind == "move":
		s.pos = action.position
		facts.logs = s.cargo.duplicate()
		facts.cause = "laden" if not s.cargo.is_empty() else "approach"
		return ""
	if cmd.kind == "work": return _work(s, p, facts)
	return _transfer(s, p, cmd.kind, facts)

static func _transfer(s: Dictionary, p: Dictionary, kind: String, facts: Dictionary) -> String:
	var job: Dictionary = s.job
	var source: Array = s.yard
	var destination: Array = p.stock
	match job.kind:
		"salvage":
			source = p.stock
			destination = s.yard
		"withdraw":
			source = s.stored
			destination = s.yard
		"store": destination = s.stored
	if kind == "pickup":
		var count: int = mini(s.limit, job.held.size())
		if job.kind in ["build", "repair"]: count = mini(count, Tasks.next_cost(p) - p.stock.size())
		if count <= 0 or not s.cargo.is_empty(): return "empty_claim"
		for i: int in count:
			var id: String = job.held.pop_front()
			if id not in source: return "missing_stock"
			source.erase(id)
			s.cargo.append(id)
		facts.logs = s.cargo.duplicate()
	elif kind == "deliver":
		if s.cargo.is_empty(): return "empty_hands"
		facts.logs = s.cargo.duplicate()
		if job.kind == "salvage":
			# Use the recovered pieces before drawing fresh yard stock.
			s.yard = s.cargo + s.yard
		else: destination.append_array(s.cargo)
		s.cargo.clear()
		if job.held.is_empty() and job.kind in ["store", "withdraw", "salvage"]:
			if job.kind == "salvage": Land.release(s.land, p.site)
			s.job = {}
	else: return "unknown_action"
	facts.cause = job.kind + "_" + kind
	return ""

# Update both balances on the transaction copy before a caller derives
# receipt facts such as the remaining labor for another project.
static func _spend_labor(s: Dictionary, p: Dictionary, facts: Dictionary) -> void:
	facts.labor_delta = 1
	p.labor += facts.labor_delta
	s.labor += facts.labor_delta

static func _work(s: Dictionary, p: Dictionary, facts: Dictionary) -> String:
	var reason := Land.survey(s.land, p.plan, p.site)
	if not reason.is_empty(): return reason
	var cost := Tasks.next_cost(p)
	if p.stock.size() < cost or not s.cargo.is_empty(): return "unfunded"
	facts.logs = p.stock.slice(0, cost)
	p.used.append_array(facts.logs)
	p.stock = p.stock.slice(cost)
	_spend_labor(s, p, facts)
	if p.damaged:
		p.damaged = false
		p.repairs += 1
		facts.cause = "repair"
	else:
		p.index += 1
		if p.plan.has("fitting") and p.plan.stages[p.index].name == p.plan.fitting.stage:
			if s.fitting != "on_site": return "missing_" + p.plan.fitting.material
			s.fitting = "installed"
			facts.fitting = p.plan.fitting.unit
		facts.cause = "install" if not Tasks.complete(p) else "commission"
	if Tasks.complete(p):
		facts.units = Tasks.capacity(p)
		s.job = {}
	return ""

static func _cancel(s: Dictionary, p: Dictionary, facts: Dictionary) -> String:
	if s.job.kind != "build" or p.cancelled: return "not_partial"
	if not s.cargo.is_empty(): return "finish_carry"
	if p.used.is_empty() and p.stock.is_empty():
		Land.release(s.land, p.site)
		s.job = {}
	else:
		if s.pos != p.plan.work: return "return_to_site"
		# Uncut pieces survive. One fixed joint is lost when dismantling a frame.
		if not p.used.is_empty():
			var cut: String = p.used.pop_back()
			s.lost.append(cut)
			facts.lost.append(cut)
		p.stock.append_array(p.used)
		p.used.clear()
		facts.salvaged = p.stock.duplicate()
		facts.logs = facts.salvaged + facts.lost
		_spend_labor(s, p, facts)
		p.teardown = 1
		s.job = {"kind": "salvage", "site": p.site, "held": p.stock.duplicate()}
		if p.stock.is_empty():
			Land.release(s.land, p.site)
			s.job = {}
	if p.plan.has("fitting") and s.fitting == "installed":
		facts.recovered_fitting = p.plan.fitting.unit
		s.fitting = "on_site"
	p.cancelled = true
	s.paused = false
	facts.cause = "project_withdrawn"
	return ""

func _valid(s: Dictionary) -> bool:
	# Rights are a subset of the source. Every physical ID is in exactly one place.
	var physical: Array = s.incoming + s.yard + s.cargo + s.stored + s.lost
	var spent := 0
	var capacity := 0
	var job: Dictionary = s.job
	if s.cargo.size() > s.limit or (job.is_empty() and (s.paused or not s.cargo.is_empty())): return false
	if not job.is_empty():
		if not s.projects.has(job.site): return false
		var available: Array = s.yard.duplicate()
		if job.kind == "salvage": available = s.projects[job.site].stock.duplicate()
		if job.kind == "withdraw": available = s.stored.duplicate()
		for id: String in job.held:
			if id not in available: return false
			available.erase(id)
	for site: int in s.projects:
		var p: Dictionary = s.projects[site]
		if p.plan != s.plans[site] or p.site != site: return false
		physical.append_array(p.stock)
		physical.append_array(p.used)
		spent += p.labor
		var clearing: bool = job.get("kind") == "salvage" and job.site == site
		if p.index >= 0 and (not p.cancelled or clearing):
			if not Land.survey(s.land, p.plan, site).is_empty(): return false
		elif site in s.land.plots.values() or site in s.land.paths.values(): return false
		if p.index < 0:
			if p.labor or not p.used.is_empty() or not p.stock.is_empty(): return false
			continue
		if p.index >= p.plan.stages.size(): return false
		var row: Dictionary = p.plan.stages[p.index]
		if p.labor != row.labor + p.repairs + p.teardown: return false
		if p.cancelled:
			if not p.used.is_empty() or (not clearing and not p.stock.is_empty()): return false
		elif p.used.size() + int(p.damaged) != row.installed: return false
		if job.get("site") == site and job.kind in ["build", "repair"]:
			if Tasks.remaining(p) != job.held.size() + s.cargo.size(): return false
		if p.plan.need == "storage" and Tasks.complete(p): capacity += p.plan.units
	physical.sort()
	return physical == _source.after.delivered and s.stored.size() <= capacity and s.labor == spent

func _bytes() -> PackedByteArray:
	return var_to_bytes({"format": _s.get("format", FORMAT), "supplier": _source.digest, "state": _s,
		"commands": _commands, "history": history()})

func fingerprint() -> String:
	return Storage.digest(_bytes()).hex_encode()

func snapshot() -> PackedByteArray:
	return Storage.pack(_bytes())

# Only trusted, same-engine test packets. Validate against the command history
# before replacing any live state. Resume directly from the detached values.
func restore(packet: PackedByteArray, expected: String) -> bool:
	var raw := Storage.unpack(packet)
	if raw.is_empty() or Storage.digest(raw).hex_encode() != expected: return false
	var data: Variant = bytes_to_var(raw)
	if not Shape.exact(data, ["format", "supplier", "state", "commands", "history"]): return false
	if data.format != _s.get("format", FORMAT) or data.supplier != _source.digest or not data.commands is Dictionary: return false
	# Keep the two input cases separate, even after both have all six logs.
	var check: RefCounted = get_script().new(_source, _s.initial == 132, _s.get("pad", ""))
	for i: int in data.commands.size():
		if not data.commands.get(i) is Dictionary: return false
		var result: Dictionary = check.step(data.commands[i])
		if not result.ok or result.replay: return false
	if check.fingerprint() != expected: return false
	var ledger := Ledger.new()
	ledger.restore_validated(data.history)
	if ledger.snapshot() != data.history: return false
	_s = data.state
	_commands = data.commands
	_ledger = ledger
	return true
