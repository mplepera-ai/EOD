extends SceneTree
## Adversarial checks against the detached first-home fixture, without a scene or save slot.
const Hand = preload("res://prototypes/eod_miracles/hand_fixture.gd")

var checks := 0
var failures := 0

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		print("FAIL ", label)

func _initialize() -> void:
	print("M1_HAND detached transfer fixture | first-home + one previously harvested log")
	delivery()
	refusals()
	revalidation()
	interruption()
	fallback()
	sweep()
	print("M1_HAND checks=", checks, " failures=", failures)
	quit(int(failures > 0))

# Ignore the ephemeral aim and compare the full physical and spending records by value.
func published(h: RefCounted) -> Array:
	return [h.tick, h.revision, h.custody, h.position, h.reserve, h.ready, h.worker,
		h.history, h.transfers, h.charges, h.effects].duplicate(true)

func delivery() -> void:
	var h := Hand.new()
	var start := published(h)
	var q: Dictionary = h.quote(Hand.PIECE, Hand.DOCK)
	check(q.ok and q.piece == "300-1" and q.source == Hand.START and q.destination == Hand.DOCK
		and q.revision == h.revision and q.cost == 1 and q.range_cm == 1400, "bound quote")
	check(published(h) == start and h.custody == "loose" and h.reserve == 5 and h.conserved(),
		"aim has no custody, cost or clock effect")
	var accepted: Dictionary = h.confirm(q)
	check(accepted.ok and not accepted.replay, "first confirmation accepted")
	if not accepted.ok:
		return
	var end := published(h)
	var retry: Dictionary = h.confirm(q.duplicate(true))
	check(retry.ok and retry.replay and retry.receipt == accepted.receipt and published(h) == end,
		"same-tick retry returns the original receipt once")
	check(h.position == Hand.DOCK and h.custody == "site" and h.conserved(), "one log delivered only")
	check(h.reserve == 4 and h.ready == h.tick + 2 and h.charges.size() == 1
		and h.transfers.size() == 1 and h.effects.size() == 1, "one transfer, one charge, one effect")
	check(not h.transfers.is_empty() and not h.charges.is_empty()
		and h.transfers[0].get("command_id") == q.command_id and h.charges[0].get("command_id") == q.command_id,
		"linked by the accepted command")
	check(h.charges[0].receipt == accepted.receipt.id and h.effects[0].receipt == accepted.receipt.id
		and h.effects[0].possible_observers == [201,202] and h.history[1].parent == h.history[0].id,
		"ordered receipt, charge, effect and eligible observers")
	accepted.receipt.piece = "changed"
	check(h.confirm(q).receipt.piece == Hand.PIECE and published(h) == end, "receipt copy isolation")
	var forged := q.duplicate(true)
	forged.destination = Hand.SAFE
	check(not h.confirm(forged).ok and published(h) == end, "same ID with different payload denied")
	for i in 16:
		h.advance()
	check(h.custody == "site" and h.position == Hand.DOCK and h.conserved()
		and h.transfers.size() == 1 and h.reserve == 4, "later worker cannot duplicate delivery")

func denied_aim(h: RefCounted, piece: String, to: Vector2i, label: String) -> void:
	var before := published(h)
	var q: Dictionary = h.quote(piece, to)
	check(not q.ok and not q.get("error", "").is_empty() and q.get("cost") == 1
		and published(h) == before, label)

func refusals() -> void:
	var h := Hand.new()
	denied_aim(h, "301-1", Hand.DOCK, "standing tree is not timber")
	denied_aim(h, "absent", Hand.DOCK, "missing timber")
	denied_aim(h, Hand.PIECE, Hand.START, "no displacement")
	denied_aim(h, Hand.PIECE, Vector2i(700, 500), "water")
	denied_aim(h, Hand.PIECE, Vector2i(900, 0), "occupied cell")
	denied_aim(h, Hand.PIECE, Vector2i(200, 400), "protected footprint")
	denied_aim(h, Hand.PIECE, Vector2i(2300, 200), "outside fixture")
	denied_aim(h, Hand.PIECE, Vector2i(550, 200), "off grid")
	denied_aim(h, Hand.PIECE, h.worker, "carrier position")
	var edge := Hand.new()
	edge.position = Vector2i(-100,-100)
	check(edge.quote(Hand.PIECE, Vector2i(1300,-100)).ok, "exactly 14 m")
	check(edge.quote(Hand.PIECE, Vector2i(1300,0)).get("error") == "Beyond 14 m reach",
		"over 14 m inside patch")
	for state in ["cargo", "reserved", "installed", "site"]:
		h.custody = state
		denied_aim(h, Hand.PIECE, Hand.DOCK, "cannot lift from " + state)
	h.custody = "loose"
	h.accessible = false
	denied_aim(h, Hand.PIECE, Hand.DOCK, "inaccessible plot")
	h.accessible = true
	h.reserve = 0
	denied_aim(h, Hand.PIECE, Hand.DOCK, "zero reserve")

func denied_commit(h: RefCounted, q: Dictionary, label: String) -> void:
	var before := published(h)
	var result: Dictionary = h.confirm(q)
	check(not result.ok and not result.get("error", "").is_empty() and published(h) == before, label)

func revalidation() -> void:
	var changes := {"command_id":-1, "revision":-1, "piece":"301-1", "source":Hand.SAFE,
		"destination":Hand.SAFE, "range_cm":1500, "cost":0}
	for field in changes:
		var h := Hand.new()
		var q: Dictionary = h.quote(Hand.PIECE, Hand.DOCK)
		q[field] = changes[field]
		denied_commit(h, q, "tampered " + field)
	# Inject independent changes after aim, even with no revision bump.
	var world := {"position":Hand.SAFE, "custody":"reserved", "reserve":0, "owner_online":false,
		"ready":1, "accessible":false, "handoff":false}
	for field in world:
		var h := Hand.new()
		var q: Dictionary = h.quote(Hand.PIECE, Hand.DOCK)
		h.set(field, world[field])
		denied_commit(h, q, "recheck " + field)
	var stale := Hand.new()
	var old: Dictionary = stale.quote(Hand.PIECE, Hand.DOCK)
	stale.revision += 1
	denied_commit(stale, old, "stale revision alone")

func interruption() -> void:
	var h := Hand.new()
	var start := published(h)
	var q: Dictionary = h.quote(Hand.PIECE, Hand.DOCK)
	h.cancel()
	check(published(h) == start, "cancel owns nothing")
	denied_commit(h, q, "cancelled command cannot be revived")
	var race: Dictionary = h.quote(Hand.PIECE, Hand.DOCK)
	for i in 8:
		h.advance()
	check(h.custody == "cargo" and h.conserved(), "worker wins pickup while aiming")
	denied_commit(h, race, "losing confirmation cannot spend")
	for i in 8:
		h.advance()
	check(h.custody == "site" and h.position == Hand.DOCK and h.conserved() and h.reserve == 5
		and h.transfers.is_empty() and h.charges.is_empty() and h.effects.is_empty(), "quiet delivery")

func fallback() -> void:
	var h := Hand.new()
	h.handoff = false
	denied_aim(h, Hand.PIECE, Hand.DOCK, "no receiver, no deposit")
	var ground: Dictionary = h.quote(Hand.PIECE, Hand.SAFE)
	check(ground.ok and h.confirm(ground).ok and h.custody == "loose" and h.position == Hand.SAFE
		and h.reserve == 4 and h.conserved(), "explicit safe placement keeps loose custody")
	check(h.fallback() != h.position, "never suggest the current tile")
	var closed := Hand.new()
	closed.handoff = false
	for i in 16: closed.advance()
	check(closed.custody == "cargo" and closed.conserved() and closed.reserve == 5,
		"carrier waits without a receiving point")
	h.handoff = true
	denied_aim(h, Hand.PIECE, Hand.DOCK, "cooldown on cast tick")
	h.advance()
	denied_aim(h, Hand.PIECE, Hand.DOCK, "cooldown next tick")
	h.advance()
	var next: Dictionary = h.quote(Hand.PIECE, Hand.DOCK)
	check(next.ok and next.source == Hand.SAFE and next.command_id != ground.command_id,
		"re-aim from new ground after cooldown")
	check(h.confirm(next).ok and h.reserve == 3 and h.transfers.size() == 2 and h.charges.size() == 2
		and h.custody == "site" and h.conserved(), "two moves of the same piece")

func sweep() -> void:
	# Exhaust all grid centres. A legal ground drop must still allow a quiet
	# delivery. Retry the original accepted request after that later delivery.
	var legal := 0
	var refused := 0
	for x in range(-1,14):
		for z in range(-1,7):
			var p := Vector2i(x,z) * Hand.GRID
			var h := Hand.new()
			var before := published(h)
			var q := h.quote(Hand.PIECE,p)
			if not q.ok:
				refused += 1
				check(not h.confirm(q).ok and published(h) == before, "denied tile " + str(p))
				continue
			legal += 1
			var reply := h.confirm(q)
			check(reply.ok and h.position == p and h.conserved(), "accepted tile " + str(p))
			for i in 32:
				h.advance()
				if h.custody == "site": break
			check(h.custody == "site" and h.conserved() and h.reserve == 4, "recoverable " + str(p))
			var end := published(h)
			check(h.confirm(q).get("replay",false) and end == published(h), "late retry " + str(p))
	check(legal > 0 and refused > 0 and legal + refused == 120, "patch covered")
	print("M1_GRID 120 cells | accepted=", legal, " refused=", refused)
