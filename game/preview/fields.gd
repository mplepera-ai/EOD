extends RefCounted
## Detached view of one completed session. Standalone preview checks use the same commands.
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Starting = preload("res://app/gameplay/starting_island.gd")
const NAMES := ["West Ridge", "Mill Field", "East Meadow"]
const CENTRES := Spell.CENTRES
const CELL := 5
const DURATION := Spell.DURATION
const CHARGES := Spell.CHARGES
var session: RefCounted
var tick := 0
var reserve := 0
var ready_at := 0
var cells: Array = []
var history: Array = []
var profile := "rain"
var divine: Dictionary = {}

func _init(owner: RefCounted = null) -> void:
	session = owner
	if session == null:
		session = Starting.create()
		if session == null or not session.awaken():
			session = null
			push_error("Could not start the standalone rain island")
			return
	read(session.snapshot())

func read(snapshot: Dictionary) -> void:
	var world: Dictionary = snapshot.world
	tick = world.tick
	profile = world.spell.profile
	divine = world.spell.divine.duplicate(true)
	reserve = divine.reserve
	ready_at = divine.ready.rain
	cells = world.spell.cells.duplicate(true)
	history.clear()
	for e: Dictionary in snapshot.ledger.events:
		if e.source_system != Spell.SOURCE: continue
		var entry: Dictionary = e.facts.duplicate(true)
		entry.kind = e.initiating_command
		entry.tick = e.tick
		entry.delta = e.state_deltas.duplicate(true)
		entry.location = e.location.duplicate(true)
		history.append(entry)

func plot_at(pos: Vector3) -> int:
	var id := Spell.bed_at(cells,floori(pos.x*100),floori(pos.z*100))
	return cells[id-1].plot if id else -1

func advance_to(target: int) -> void:
	if session.advance_time(target-tick): read(session.snapshot())

func blocked(plot: Variant) -> String:
	return session.preview_power("rain",plot).get("error","")

func rain(plot: Variant) -> bool:
	var result: Dictionary = session.cast_power(session.preview_power("rain",plot))
	if result.ok: read(session.snapshot())
	return result.ok

func summary(plot: int = -1) -> Dictionary:
	var s := {"healthy":0,"stressed":0,"recovering":0,"damaged":0,"water":0,"total":0,"dry":0,"last":-1}
	for c: Dictionary in cells:
		if plot != -1 and c.plot != plot: continue
		s[c.state] += 1
		s.water += c.water
		s.total += 1
		s.dry = maxi(s.dry,c.dry)
	for e: Dictionary in history:
		if e.kind == "rain" and e.command.target == plot: s.last = tick-e.tick
	s.water = roundi(float(s.water)/maxi(1,s.total)/100.0)
	return s
