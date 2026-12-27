extends "res://tests/phase1a42a_passa61.gd"
## Reduce between-process noise by alternating both validator scripts on one transaction.
const CALLS := 100

func batch(validator: Script, owner: RefCounted, tx: Dictionary) -> int:
	var count := 0
	var start := Time.get_ticks_usec()
	for i: int in range(CALLS):
		if validator.valid_threshold_only_maintenance(owner._world, tx.world, owner._ledger, tx.ledger):
			count += 1
	var elapsed := Time.get_ticks_usec() - start
	assert(count == CALLS)
	return elapsed

func run() -> void:
	var base: Script = load(OS.get_cmdline_user_args()[0])
	assert(base != TickValidation)
	for tick: int in [192, 276]:
		var owner := session_at(tick - 12)
		var tx := candidate(owner)
		batch(base, owner, tx)
		batch(TickValidation, owner, tx)
		for pair: int in range(24):
			var a: int
			var b: int
			if pair % 2 == 0:
				a = batch(base, owner, tx)
				b = batch(TickValidation, owner, tx)
			else:
				b = batch(TickValidation, owner, tx)
				a = batch(base, owner, tx)
			print(JSON.stringify({"tick": tick, "pair": pair, "calls": CALLS, "a61_us": a, "fix_us": b}))
	print("PAIRED_OK")
	quit()
