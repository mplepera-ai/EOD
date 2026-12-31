extends RefCounted
## M1 only. A detached, single-owner reply fixture, never a live B or save adapter.
## One seeded piece is represented by one position and one custody tag.
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Same = preload("res://persistence/snapshots/meaning_validation.gd")
const INPUT := "res://prototypes/eod_miracles/first-home.json"
const PIECE := "300-1" # One earlier harvest outside the JSON's three standing trees.
const START := Vector2i(800, 200)
const DOCK := Vector2i(500, 400)
const SAFE := Vector2i(600, 400)
const GRID := 100
const PATCH := Rect2i(-100, -100, 1500, 800)
const REACH := Spell.Targets.RANGE_CM
const COST := Spell.COST.move
const DELAY := Spell.DELAY.move

var example: Dictionary
var trees: Array[Vector2i] = []
var forester: Vector2i
var worker: Vector2i
var home: Vector2i
var meal: Vector2i
var position := START
var custody := "loose"
var handoff := true
var accessible := true
var owner_online := true
var tick := 0
var revision := 0
var reserve := Spell.POWER_RESERVE
var ready := 0
var transfers: Array[Dictionary] = []
var charges: Array[Dictionary] = []
var effects: Array[Dictionary] = []
var history: Array[Dictionary] = []
var _serial := 0
var _pending := {}
var _accepted := {}

static func point(pos: Array) -> Vector2i:
	return Vector2i(int(pos[0]), int(pos[1]))

func _init() -> void:
	example = JSON.parse_string(FileAccess.get_file_as_string(INPUT))
	assert(example.fixture == "eod.first-home.v1" and example.loose_timber == 0)
	tick = int(example.tick)
	forester = point(example.workers[0].pos)
	worker = point(example.workers[1].pos)
	home = point(example.home.pos)
	meal = point(example.meal.pos)
	for tree: Dictionary in example.trees:
		trees.append(point(tree.pos))
	_record("carrier_drop", 0, START)

func conserved() -> bool:
	# Reservations stay on the ground. No harvest, installation or losses in M1.
	var loose := int(custody in ["loose", "reserved"])
	var carried := int(custody == "cargo")
	var stock := int(custody == "site")
	var installed := int(custody == "installed")
	if trees.size() != example.trees.size(): return false
	for i in trees.size():
		if trees[i] != point(example.trees[i].pos): return false
	return int(example.loose_timber) + 1 == loose + carried + stock + installed \
		and (not carried or position == worker) and (not stock or position == DOCK) \
		and installed == 0 and transfers.size() == charges.size() and charges.size() == effects.size()

func toggle_receiver() -> void:
	if custody == "site": return
	cancel()
	handoff = not handoff
	revision += 1

func _record(kind: String, command_id: int, source: Vector2i) -> void:
	history.append({"id":history.size() + 1, "parent":history.size(), "tick":tick,
		"kind":kind, "piece":PIECE, "from":source, "to":position, "custody":custody,
		"command_id":command_id, "revision":revision})
	if OS.is_debug_build():
		var timber_conserved := conserved()
		assert(timber_conserved)

func source_error(piece: String) -> String:
	if piece != PIECE: return "No such timber"
	match custody:
		"cargo": return "The carrier has this log"
		"reserved": return "A worker reserved this log"
		"installed": return "Already installed"
		"site": return "Already delivered"
		"loose": return ""
	return "No loose timber"

static func water(p: Vector2i) -> bool:
	return (p.x >= 700 and p.y >= 500) or (p.x >= 400 and p.y >= 600)

func terrain_error(p: Vector2i) -> String:
	if not PATCH.has_point(p) or p.x % GRID or p.y % GRID: return "Outside the clearing"
	if water(p): return "Water cannot hold timber"
	if p in trees or p == forester or p == meal: return "Space occupied"
	if absi(p.x - home.x) <= GRID and absi(p.y - home.y) <= GRID:
		return "Keep the cottage plot clear"
	return ""

func _refusal(reason: String) -> Dictionary:
	return {"ok":false, "error":reason, "cost":COST}

func fallback() -> Vector2i:
	# Three adjacent dry tiles, at most one log and one carrier in this fixture.
	for p: Vector2i in [SAFE, Vector2i(500,300), Vector2i(400,400)]:
		if p != position and p != worker and terrain_error(p).is_empty(): return p
	return SAFE

func _proposal(piece: String, to: Vector2i, id: int) -> Dictionary:
	var reason := source_error(piece)
	if reason: return _refusal(reason)
	if not owner_online: return _refusal("Material owner unavailable")
	if to == position: return _refusal("Choose another spot")
	if not PATCH.has_point(to):
		# Bound coordinates before squaring distances.
		return _refusal("Outside the clearing")
	if Spell.Targets.Spatial.distance_squared(position.x, position.y, to.x, to.y) > REACH * REACH:
		return _refusal("Beyond 14 m reach")
	reason = terrain_error(to)
	if reason: return _refusal(reason)
	if to == worker: return _refusal("Space occupied")
	if to == DOCK:
		if not accessible: return _refusal("Cottage approach blocked")
		if not handoff: return _refusal("No receiving point")
	if reserve < COST: return _refusal("Not enough reserve")
	if tick < ready: return _refusal("Ready in %d ticks" % (ready - tick))
	return {"ok":true, "command_id":id, "piece":piece, "source":position,
		"destination":to, "site":int(example.home.id) if to == DOCK else 0,
		"revision":revision, "tick":tick, "range_cm":REACH, "cost":COST}

func quote(piece: String, to: Vector2i) -> Dictionary:
	cancel()
	_serial += 1
	var q := _proposal(piece, to, _serial)
	if q.ok: _pending = q.duplicate(true)
	return q

func cancel() -> void:
	_pending = {}

func confirm(q: Dictionary) -> Dictionary:
	var id: Variant = q.get("command_id")
	if not id is int: return _refusal("Missing command")
	if _accepted.has(id):
		var past: Dictionary = _accepted[id]
		if not Same.same_data(q, past.request): return _refusal("Command already used")
		return {"ok":true, "receipt":past.receipt.duplicate(true), "replay":true}
	if not Same.same_data(q, _pending): return _refusal("Aim changed or cancelled")
	cancel()
	var current := _proposal(q.piece, q.destination, id)
	if not current.ok: return current
	if not Same.same_data(current, q): return _refusal("World changed. Aim again")
	return _accept(current)

func _accept(q: Dictionary) -> Dictionary:
	# The fixture is both the fixed B reply and the transaction boundary. All
	# denials precede this synchronous publication. No await, signals or UI writes.
	var receipt := {"id":history.size() + 1, "command_id":q.command_id,
		"piece":q.piece, "tick":tick, "site":q.site, "source":position,
		"destination":q.destination, "before":custody, "after":"site" if q.site else "loose",
		"parent":history.size(), "revision":revision + 1}
	var charge := {"command_id":q.command_id, "receipt":receipt.id, "tick":tick,
		"before":reserve, "amount":q.cost, "after":reserve - q.cost, "ready":tick + DELAY}
	var effect := _displacement(receipt)
	position = receipt.destination
	custody = receipt.after
	reserve = charge.after
	ready = charge.ready
	revision = receipt.revision
	transfers.append(receipt)
	charges.append(charge)
	effects.append(effect)
	_record("hand_delivery" if q.site else "hand_drop", q.command_id, q.source)
	_accepted[q.command_id] = {"request":q, "receipt":receipt.duplicate(true)}
	return {"ok":true, "receipt":receipt.duplicate(true), "replay":false}

static func _cm(p: Vector2i) -> Dictionary:
	return {"x_cm":p.x, "z_cm":p.y}

func _displacement(r: Dictionary) -> Dictionary:
	# Feed only public geometry to the existing two-endpoint sight predicate.
	var event := {"tick":tick, "event_id":r.id, "location":_cm(r.destination),
		"state_deltas":{"before":_cm(r.source)}, "facts":{"sight":"displacement"}}
	var candidates := []
	for i in 2:
		var actor := _cm(forester if i == 0 else worker)
		actor.merge({"entity_id":int(example.workers[i].id), "site_id":0, "state":"stationary"})
		if Spell.Sight.inspect_at(actor, event, [], tick).get("reason") == "eligible":
			candidates.append(actor.entity_id)
	return {"command_id":r.command_id, "receipt":r.id, "tick":tick, "piece":PIECE,
		"from":r.source, "to":r.destination, "possible_observers":candidates,
		"radius_cm":Spell.Sight.RADIUS.displacement, "duration_ms":650,
		"stage":r.after, "intensity_bps":Spell.Sight.SALIENCE.displacement}

func advance() -> void:
	tick += 1
	revision += 1
	# Fixed response for the absent V/B handoff. The carrier takes one grid
	# step per tick after a one-tick wait. Never chase a delivered piece.
	if tick == 1 or not owner_online: return
	if custody == "loose":
		worker = _step_toward(position)
		if worker == position:
			custody = "cargo"
			_record("worker_pickup", 0, position)
	elif custody == "cargo" and handoff and accessible:
		var previous := position
		worker = _step_toward(DOCK)
		position = worker
		if worker == DOCK:
			custody = "site"
			_record("worker_delivery", 0, previous)
		else:
			_record("worker_step", 0, previous)

func _step_toward(goal: Vector2i) -> Vector2i:
	# Shortest clear path on the small fixture, with stable tie order.
	var queue := [worker]
	var first := {worker:worker}
	var i := 0
	while i < queue.size():
		var cell: Vector2i = queue[i]
		i += 1
		if cell == goal: return first[cell]
		for offset: Vector2i in [Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT,
				Vector2i.UP, Vector2i(1,1), Vector2i(-1,1), Vector2i(1,-1), Vector2i(-1,-1)]:
			var next := cell + offset * GRID
			if first.has(next) or terrain_error(next): continue
			first[next] = next if cell == worker else first[cell]
			queue.append(next)
	return worker
