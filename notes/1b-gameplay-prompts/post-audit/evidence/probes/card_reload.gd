extends SceneTree
## Site and villager cards from an uninterrupted session vs a disk restore at 52 (fresh session object).
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const View = preload("res://presentation/read_models/inspection_view_builder.gd")
func cards(s) -> Dictionary:
	var snap: Dictionary = s.snapshot()
	var out := {"history": View.focus_history(snap, 105)}
	for id in [6, 7, 12, 13]: out[str(id)] = View.judgment(snap, s.read_human("villagers", id))
	return out
func _initialize() -> void:
	var s = Island.create(true, true, true, true, true)
	assert(s.awaken("focus"))
	assert(s.advance_time(20))
	assert(s.cast_power(s.preview_power("rain", 0)).ok)
	for t in range(21, 53): assert(s.advance_time(1))
	var disk = Save.new("test")
	assert(disk.save_snapshot("card52", s.snapshot()).ok)
	for t in range(53, 61): assert(s.advance_time(1))
	var live := cards(s)
	var r = Island.Session.new()
	var loaded: Dictionary = disk.load_slot("card52")
	assert(loaded.ok and r.restore_candidate(loaded.snapshot))
	for t in range(53, 61): assert(r.advance_time(1))
	var restored := cards(r)
	print("CARD live=", JSON.stringify(live))
	print("CARD same_after_reload=", live == restored, " same_snapshot=", s.snapshot() == r.snapshot())
	# Remove the claim record from a copy: the card must degrade to the incomplete-story message.
	var snap: Dictionary = s.snapshot().duplicate(true)
	var claim: int = 241
	snap.ledger.events[claim - 1].event_type = "human.other"
	print("CARD broken_chain=", JSON.stringify(View.focus_history(snap, 105)))
	quit(0)
