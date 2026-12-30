extends SceneTree
## Recheck the exact V2 windows, preserving raw preferences and authority.
const Island = preload("res://app/gameplay/starting_island.gd")
const Visits = preload("res://prototypes/eod_agents/visit_options.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const DIGEST := {"quiet":"26f59b6d6fa1b5353122948d051bc93e367bac8ea998a98076acb4e8681001af",
	"rain":"0bc2fec6a6748613e3eda2c07ffa534df4d11a5a711d307cba0c68980c4f8ca9"}

func _initialize() -> void:
	assert(OS.is_debug_build())
	var out := OS.get_cmdline_user_args()[0]
	var log := FileAccess.open(out.path_join("priority.csv"),FileAccess.WRITE)
	log.store_line("route,tick,event,worker,booked,partner,raw_preference,both_prefer_visit,scheduled,visit_agreed")
	for route in DIGEST: check(route,log)
	print("PRIORITY_OK")
	quit()

func check(route: String, log: FileAccess) -> void:
	var s = Island.create(true,true,true,true,true,true)
	assert(s.awaken("village"))
	var counts := {"eat":0,"rest":0,"paired":0,"would_switch":0,"mutual":0,"displaced":0}
	for t in range(0,1801,12):
		if t==24 and route=="rain":
			assert(s.advance_time(8) and s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(4))
		elif t: assert(s.advance_time(12))
		var w: Dictionary = s.display_state().world
		var rows := Visits.schedule(w,s)
		assert(rows.size()==w.spell.jobs.filter(func(j):return j.action in ["eat","rest"]).size())
		var order := rows.values()
		order.sort_custom(func(a,b):return a.event<b.event)
		for r in order:
			var booked: String = r.original.selected_action
			var wanted: String = r.proposal.get("selected_action",booked)
			counts[booked] += 1
			counts.paired += int(r.partner!=0)
			counts.would_switch += int(wanted=="socialize")
			counts.mutual += int(r.get("mutual",false) and r.worker<r.partner)
			counts.displaced += int(r.scheduled!=booked)
			assert(r.scheduled==booked and not r.visit_agreed)
			log.store_csv_line([route,str(t),str(r.event),str(r.worker),booked,str(r.partner),
				wanted,str(r.get("mutual",false)),r.scheduled,str(r.visit_agreed)])
	var digest := Codec.new().encode(s.snapshot()).sha256_text()
	assert(digest==DIGEST[route])
	assert([counts.paired,counts.would_switch,counts.mutual]==([766,744,366] if route=="quiet" else [708,677,329]))
	print("PRIORITY ",route," ",JSON.stringify(counts)," ",digest)
