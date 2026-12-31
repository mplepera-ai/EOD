extends RefCounted
## Replay the actual supplier once per comparison. B4 reads committed B2
## balances on either side of unloading the last log, without reissuing stock.
const Supply = preload("res://prototypes/eod_build/supply_run.gd")
const Crew = preload("res://prototypes/eod_build/supply_workers.gd")
var fixture: Dictionary
var before: Dictionary
var after: Dictionary
var origins := {}
var digest: String

func _init() -> void:
	fixture = JSON.parse_string(FileAccess.get_file_as_string(Supply.FIXTURE))
	var supply := Supply.new()
	for tick: int in 133:
		var input := supply.view()
		if tick == 132: before = input
		var result := supply.step(Crew.order(input))
		assert(result.ok and not result.replay)
	after = supply.view()
	assert(before.cargo == ["302-3"] and before.carrier == 201 and after.delivered == before.delivered + before.cargo)
	if OS.is_debug_build():
		var supply_complete: bool = after.trees[303].standing and after.delivered.size() == 6
		assert(supply_complete)
	for e: Dictionary in supply.history().events:
		if e.event_type != "timber.deliver": continue
		for id: String in e.facts.logs: origins[id] = e.event_id
	digest = supply.fingerprint()
	assert(digest == "bd44540ff55997fa323ee1a76e2a11e9c688878a588176b3999ae8150d8b0bb8")
