extends SceneTree
## Independent legacy reference. Run with debug assertions and a fresh output directory.
const Island = preload("res://app/gameplay/starting_island.gd")
const Selector = preload("res://ai/humans/utility_selector.gd")
const Book = preload("res://presentation/read_models/village_book.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
# Existing 1E.2 audit STATE 1800, silence and Rain respectively.
const DIGESTS := {
	"quiet":"26f59b6d6fa1b5353122948d051bc93e367bac8ea998a98076acb4e8681001af",
	"rain":"0bc2fec6a6748613e3eda2c07ffa534df4d11a5a711d307cba0c68980c4f8ca9"
}
const COUNTS := {"quiet":[1404,4060,0], "rain":[1396,4113,1]}

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	assert(OS.is_debug_build() and args.size()==1)
	for route in DIGESTS:
		var s = Island.create(true,true,true,true,true,true)
		assert(s.awaken("village"))
		if route=="rain":
			assert(s.advance_time(20) and s.cast_power(s.preview_power("rain",0)).ok)
		assert(s.advance_time(1800-s.display_state().world.tick))
		var snapshot: Dictionary = s.snapshot()
		var digest := Codec.new().encode(snapshot).sha256_text()
		assert(digest==DIGESTS[route], digest)
		var counts := survey(snapshot,route,args[0])
		assert(counts==COUNTS[route], str(counts))
		print("REFERENCE ",route," ",counts," ",digest)
	print("LEGACY_OK")
	quit()

func survey(snapshot: Dictionary, route: String, out: String) -> Array:
	var book := Book.new()
	var roster := {}
	for v in snapshot.world.villagers:
		roster[v.id] = v
	var csv := FileAccess.open(out.path_join(route+"-legacy.csv"),FileAccess.WRITE)
	csv.store_line("event,tick,worker,offers_without_idle,selected,target,draw")
	var counts := [0,0,0]
	var controls := []
	for e in snapshot.ledger.events:
		if e.event_type!="human.decision": continue
		var f: Dictionary = e.facts
		var id: int = e.actors[0]
		assert(Selector.valid_trace(f,id,roster,true,true,true))
		var read := book._offers(f)
		assert(not read.is_empty())
		var jobs: Array = read.jobs
		counts[mini(2,jobs.size())] += 1
		var offered := PackedStringArray()
		for row in jobs:
			offered.append(row.action_key)
		csv.store_csv_line([str(e.event_id),str(e.tick),str(id),"|".join(offered),
			f.selected_action,str(f.selected_target),str(f.tie_break.get("draw",""))])
		if route=="quiet" and e.event_id in [46,110,219]:
			assert(jobs.size()==int(e.event_id==46))
			assert(f.selected_action==("set_table" if e.event_id==46 else "idle"))
			controls.append(e)
		if jobs.size()>1:
			assert(route=="rain" and e.event_id==751 and id==11 and e.tick==96)
			assert(f.selected_action=="socialize" and f.selected_target==12)
			assert(f.input.context.field=={"action":"pray","site":65,"evidence":216})
			assert(f.candidates.map(func(row): return row.final_score)==[5,18,20])
			controls.append(e)
	assert(controls.size()==(3 if route=="quiet" else 1))
	var records := FileAccess.open(out.path_join(route+"-controls.json"),FileAccess.WRITE)
	records.store_line(JSON.stringify(controls,"  "))
	return counts
