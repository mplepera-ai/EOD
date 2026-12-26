extends SceneTree
const Starting = preload("res://app/gameplay/starting_island.gd")
const Validation = preload("res://persistence/snapshots/validation.gd")
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var args: PackedStringArray = OS.get_cmdline_user_args()
	var count: int = 600 if args.size() < 2 else int(args[1])
	var session: RefCounted = Starting.create()
	var rows: Array = []
	for tick: int in range(count):
		var start: int = Time.get_ticks_usec()
		var ok: bool = session.advance_time(1)
		var elapsed: float = (Time.get_ticks_usec() - start) / 1000.0
		assert(ok); rows.append(elapsed)
	var snapshot: Dictionary = session.snapshot(); assert(Validation.valid_snapshot(snapshot))
	var file := FileAccess.open(args[0], FileAccess.WRITE)
	file.store_string(JSON.stringify({"milliseconds": rows, "events": snapshot.ledger.events.size(), "edges": snapshot.ledger.edges.size(), "ticks": count, "full_validation": true}, "\t")); file.close()
	var sorted: Array = rows.duplicate(); sorted.sort()
	print("DIAGNOSTIC count=", count, " mean=", rows.reduce(func(a: float, b: float) -> float: return a+b, 0.0)/count, " p99=", sorted[ceili(count*0.99)-1])
	quit()
