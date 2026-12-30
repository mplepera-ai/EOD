extends SceneTree
## Two original roster projections, plus matched controls with one influence
## removed. Each run reads the same untouched starting session.
const Run = preload("day_run.gd")
const Visits = Run.Visits
const Yard = Run.Yard
const Care = Run.Care

func _bounds(src: RefCounted) -> void:
	var r := Run.new(src,0,false)
	var a: Dictionary = r.people[6]
	var b: Dictionary = r.people[7]
	for w in [a,b]:
		w.next_visit = 0
		w.person.needs.hunger_bps = 779
		w.person.needs.energy_bps = 639
	var ok := r.social.invite(a,b,6,13)
	assert(ok.score>0)
	for w in [a,b]:
		w.person.needs.hunger_bps = 780
		assert(r.social.invite(a,b,6,12).is_empty())
		assert(not r.social.invite(a,b,6,11).is_empty())
		w.person.needs.hunger_bps = 779
		w.person.needs.energy_bps = 640
		assert(r.social.invite(a,b,6,12).is_empty())
		w.person.needs.energy_bps = 639
		w.free = false
		assert(r.social.invite(a,b,6,11).is_empty())
		w.free = true
	r.social.record(4,6,7,"cover")
	assert(r.social.invite(a,b,6,13).score>ok.score)
	a.last_friend = b.id
	assert(r.social.invite(a,b,6,13).is_empty())
	assert(not r.crosses_bedtime(a,Run.bedtime(a,0)))
	assert(r.crosses_bedtime(a,Run.bedtime(a,0)+1))
	print("VISIT_GUARDS_OK either participant, both thresholds, future pulse, off shift, helping, immediate repeat")

func _record(r: RefCounted) -> Dictionary:
	var y: RefCounted = r.yard
	var rows := []
	for w: Dictionary in r.people.values():
		var row := w.duplicate()
		row.erase("current")
		rows.append(row)
	return {"ward":y.ward,"rain":y.rain,"people":rows,"orders":y.offers,
		"stages":y.stages,"water":y.deliveries,"rain_rows":y.rain_rows,"places":y.used,
		"conflicts":r.conflicts,"ties":r.social.history,"avoided":r.social.protected_pairs}

func _measure(r: RefCounted) -> Array:
	var primary := 0
	var duties := 0
	var work := 0
	var pairs := []
	for w: Dictionary in r.people.values():
		for e: Dictionary in w.events:
			if e.end>Run.LENGTH: continue
			if e.key=="socialize" and w.id<e.partner: pairs.append([e.end,w.id,e.partner])
			if not e.order: continue
			var order: Dictionary = r.yard.offers[e.order-1]
			work += 1
			primary += int(w.role==order.role)
			duties += int(w.id==order.lead)
	return [work,primary,duties,pairs.size(),JSON.stringify(pairs).sha256_text()]

func _initialize() -> void:
	assert(OS.is_debug_build() and Yard.DAY*360==Run.Config.TICKS_PER_YEAR)
	var src := Run.Source.new(false)
	var state: Dictionary = src.session.snapshot()
	var initial := JSON.stringify(src.initial)
	_bounds(src)
	var dir := OS.get_cmdline_user_args()[0]
	var evidence := FileAccess.open(dir+"/days.jsonl",FileAccess.WRITE)
	var controls := FileAccess.open(dir+"/controls.csv",FileAccess.WRITE)
	controls.store_line("route,ward,setting,work,trade_matches,lead_matches,paired_visits,ordered_visits_sha256")
	for wet in [false,true]:
		var route := "rain" if wet else "quiet"
		for h in 4:
			for mode in ["full","no_skills","no_duties","no_rapport"]:
				var r := Run.new(src,h,wet)
				r.prefer_skills = mode!="no_skills"
				r.use_duties = mode!="no_duties"
				r.social.use_rapport = mode!="no_rapport"
				r.simulate()
				var counts := _measure(r)
				controls.store_csv_line(PackedStringArray([route,h,mode]+counts))
				if mode!="full": continue
				assert(r.tick==1800 and r.yard.stages.back()[3]==4)
				var row := JSON.stringify(_record(r))
				r.advance()
				assert(row==JSON.stringify(_record(r)))
				evidence.store_line(row)
				print("DAY ",route," ",Yard.NAMES[h]," through ",r.tick," home ",r.yard.stages.back()[0],
					" delivered water ",r.yard.deliveries.size()," work ",counts[0]," visits ",counts[3])
	evidence.close()
	controls.close()
	assert(src.session.snapshot()==state and JSON.stringify(src.initial)==initial)
	print("DAYS_OK two routes, four households, 40 villagers, source state intact")
	quit()
