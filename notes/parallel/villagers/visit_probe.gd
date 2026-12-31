extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Visits = preload("res://prototypes/eod_agents/visit_options.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	assert(OS.is_debug_build() and args.size()==1)
	for route in ["quiet","rain"]: measure(route,args[0])
	print("VISITS_OK")
	quit()

func measure(route: String, out: String) -> void:
	var s = Island.create(true,true,true,true,true,true)
	assert(s.awaken("village"))
	var csv := FileAccess.open(out.path_join(route+"-visits.csv"),FileAccess.WRITE)
	var traces := FileAccess.open(out.path_join(route+"-pairs.jsonl"),FileAccess.WRITE)
	csv.store_line("event,tick,worker,home,service,pre_drift_social,existing_visits,excluded,partner,preference,mutual")
	var checked := 0
	var compared := 0
	var changed := 0
	var mutual := 0
	var ties := 0
	for t in range(0,1801,12):
		if t==24 and route=="rain":
			assert(s.advance_time(8) and s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(4))
		elif t: assert(s.advance_time(12))
		var w: Dictionary = s.display_state().world
		var people := {}
		for v in w.villagers: people[v.id] = v
		var rows := Visits.project(w,s)
		assert(rows==Visits.project(w,s))
		assert(rows.size()==w.spell.jobs.filter(func(j):return j.action in ["eat","rest"]).size())
		var ordered: Array = rows.values()
		ordered.sort_custom(func(a,b): return a.event<b.event)
		var homes := {}
		for r in ordered:
			checked += 1
			var f: Dictionary = r.proposal
			csv.store_csv_line([str(r.event),str(t),str(r.worker),str(r.home),r.original.selected_action,
				str(r.pre_drift_social),str(r.existing_visits),r.excluded,str(r.partner),
				f.get("selected_action",""),str(r.get("mutual",""))])
			if not r.partner:
				assert(f.is_empty() and r.excluded!="")
				continue
			assert(r.excluded.is_empty() and r.partner!=r.worker and rows[r.partner].partner==r.worker)
			assert(r.pre_drift_social>=1000 and r.home==rows[r.partner].home)
			assert(r.place==rows[r.partner].place and r.place>r.existing_visits and r.place<=3)
			if r.worker<r.partner:
				homes[r.home] = homes.get(r.home,r.existing_visits)+1
				assert(homes[r.home]==r.place)
			assert(Visits.Selector.valid_trace(f,r.worker,people,true,true,true))
			assert(f.candidates.size()==3 and r.original.candidates.size()==2)
			for row in r.original.candidates: assert(row in f.candidates)
			assert(r.mutual==(f.selected_action=="socialize" and rows[r.partner].proposal.selected_action=="socialize"))
			traces.store_line(JSON.stringify(r))
			compared += 1
			changed += int(f.selected_action!=r.original.selected_action)
			mutual += int(r.mutual)
			ties += int(not f.tie_break.is_empty())
	var digest := Codec.new().encode(s.snapshot()).sha256_text()
	print("SURVEY ",route," eligible service records ",checked," paired choices ",compared,
		" changed ",changed," mutual participants ",mutual," ties ",ties," state ",digest)
	assert(compared>0 and compared%2==0 and mutual%2==0 and changed>=mutual)
