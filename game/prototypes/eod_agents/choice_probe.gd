extends SceneTree
## Deterministic, unsaved V2 scenarios. The independent legacy survey checks
## the complete ledger, including the inputs used in the Fern comparison.
const Cases = preload("choice_cases.gd")
const Model = preload("choice_model.gd")
const Island = preload("res://app/gameplay/starting_island.gd")
const FIXTURE := "f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff"
var trace: FileAccess
var count := 0

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var valid_fixture_args: bool = OS.is_debug_build() and args.size()==1 and FileAccess.get_sha256(Cases.HOME)==FIXTURE
	assert(valid_fixture_args)
	trace = FileAccess.open(args[0].path_join("scenarios.jsonl"),FileAccess.WRITE)
	var reference := fern_reference()
	for key in Cases.KEYS:
		experiment(key,reference)
	exclusions()
	controls()
	sweep(args[0])
	trace.close()
	print("CHOICES_OK ",count," cases")
	quit()

func fern_reference() -> Dictionary:
	var s = Island.create(true,true,true,true,true,true)
	var rain_started: bool = s.awaken("village") and s.advance_time(20) and s.cast_power(s.preview_power("rain",0)).ok
	assert(rain_started)
	var reached_fern_event = s.advance_time(76)
	assert(reached_fern_event)
	var f := Cases.read(Cases.FERN)
	var event: Dictionary = s.event(f.event)
	assert(event.tick==f.tick and event.actors==[f.worker] and event.facts.input==f.input)
	var other: Dictionary = s.event(f.partner_event)
	assert(other.actors==[f.input.context.social_partner_id] and other.tick==f.tick)
	assert(other.facts.selected_action=="socialize" and other.facts.selected_target==f.partner_target)
	var w: Dictionary = s.display_state().world
	var person: Dictionary = w.villagers.filter(func(v):return v.id==f.worker).front()
	assert(w.spell.sacred.object==f.focus_object and f.belief in person.beliefs)
	if OS.is_debug_build():
		var field_evidence = s.event(f.input.context.field.evidence)
		assert(field_evidence.actors==[person.id])
	return event.facts

func check(tag: String, d: Dictionary, expected: String, jobs: int, held := false) -> Dictionary:
	var before := d.duplicate(true)
	var r := Model.evaluate(d,held)
	if OS.is_debug_build():
		var repeated_choice = Model.evaluate(d,held)
		assert(r==repeated_choice and d==before)
	var shuffled := d.duplicate(true)
	shuffled.tasks.reverse()
	if OS.is_debug_build():
		var shuffled_choice = Model.evaluate(shuffled,held)
		assert(shuffled_choice==r)
	assert(r.preference.action==expected and not r.household.awarded,tag)
	if OS.is_debug_build():
		var all_jobs_scored: bool = r.considered.size()==jobs and r.scores.size()==jobs+1
		assert(all_jobs_scored)
		var all_tasks_accounted_for: bool = r.excluded.size()+jobs==d.tasks.size()
		assert(all_tasks_accounted_for)
	var idle := 0
	var best := 0
	var top := []
	for row in r.scores:
		if row.action_key=="idle": idle += 1
		else: assert(row.action_key in r.eligible)
		var points: int = row.base_desire
		for modifier in row.modifiers:
			assert(points==modifier.input)
			points = (points*modifier.bps+5000)/10000
			assert(points==modifier.output)
		assert(points+row.continuation_component==row.final_score)
		if row.final_score>best:
			best = row.final_score
			top.clear()
		if row.final_score==best: top.append(row.action_key)
	assert(idle==1 and expected in top)
	if top.size()>1:
		if OS.is_debug_build():
			var tie_resolved_as_expected: bool = top==r.tie_break.action_keys and top[r.tie_break.draw%top.size()]==expected
			assert(tie_resolved_as_expected)
	else: assert(r.tie_break.is_empty())
	if expected=="idle": assert(r.preference.task=="idle" and r.household.status=="No request")
	else: assert(r.preference.task==r.eligible[expected])
	trace.store_line(JSON.stringify({"test":tag,"situation":d,"result":r}))
	count += 1
	return r

func experiment(key: String, reference: Dictionary) -> void:
	var d := Cases.make(key)
	var start: String = {"forester":"fell","carrier":"haul","fern":"socialize"}[key]
	var other: String = {"forester":"eat","carrier":"rest","fern":"pray"}[key]
	var first := check(key,d,start,2)
	if key=="fern":
		assert(first.scores==reference.candidates and first.tie_break==reference.tie_break)
		assert(first.preference.action==reference.selected_action and first.preference.target==reference.selected_target)
	else:
		var job: Dictionary = first.scores.filter(func(row):return row.action_key==start).front()
		if OS.is_debug_build():
			var expected_units = (3 if key=="forester" else 2)
			assert(job.units==expected_units)
			var travel_and_score_match: bool = job.walking_ticks==(7 if key=="forester" else 14) and job.final_score==(43 if key=="forester" else 24)
			assert(travel_and_score_match)
	var changed := d.duplicate(true)
	match key:
		"forester": changed.person.needs.hunger_bps = 8200
		"carrier": changed.person.needs.energy_bps = 7800
		"fern": changed.person.traits.sociability = 2000
	var second := check(key+" relevant",changed,other,2)
	assert(first.considered==second.considered)
	var neutral := d.duplicate(true)
	neutral.person.traits.curiosity = 9999
	var third := check(key+" unrelated",neutral,start,2)
	assert(third.scores==first.scores and third.preference==first.preference and third.tie_break==first.tie_break)
	var hold := check(key+" late hold",d,start,2,true)
	assert(hold.household.status!=first.household.status)
	hold.household = first.household
	assert(hold==first)
	print("PAIR ",key," ",start," -> ",other," | curiosity -> ",start," | late hold -> ",start," unawarded")

func exclusions() -> void:
	for key in Cases.KEYS:
		var d := Cases.make(key)
		var kept: String = d.tasks[0].kind
		d.tasks[1].expires = d.tick
		check(key+" expired",d,kept,1)
		d.tasks[1].revision += 1
		check(key+" stale",d,kept,1)
		d.tasks[0].reachable = false
		check(key+" no routes",d,"idle",0)
	var d := Cases.make("forester")
	d.fixture.meal.portions = 0
	check("last meal gone",d,"fell",1)
	d.tasks[1].source = 303
	check("unrequested control tree",d,"idle",0)
	d = Cases.make("forester")
	d.fixture.household.shelter_shortfall = 0
	check("no shelter shortfall",d,"eat",1)
	d = Cases.make("forester")
	d.tasks[1].expires = d.tick+7
	check("deadline on arrival",d,"eat",1)
	d = Cases.make("forester")
	d.person.needs.hunger_bps = 999
	check("below meal threshold",d,"fell",1)
	d = Cases.make("carrier",false)
	assert(d.tick==0 and not d.loose)
	var one := check("initial zero loose",d,"rest",1)
	assert(one.excluded[0].reason=="No loose timber here")
	d.mat = false
	check("no mat or stock",d,"idle",0)
	d = Cases.make("carrier")
	d.fixture.carry_limit = 0
	check("no carrying capacity",d,"rest",1)
	d = Cases.make("carrier")
	d.basis = "Later observation · both marked trees cut, six units delivered"
	d.at_site = 6
	d.loose = 0
	d.felled = [301,302]
	d.tasks[1].remaining = 0
	check("timber accounted for",d,"rest",1)
	d = Cases.make("fern")
	d.context.social_partner_id = 0
	check("missing partner",d,"pray",1)
	d = Cases.make("fern")
	d.partner_target = 12
	check("no reply",d,"pray",1)
	d = Cases.make("fern")
	d.context.erase("field")
	check("belief without offer",d,"socialize",1)
	d = Cases.make("fern")
	d.person.beliefs[0].devotion_bps = 119
	check("devotion threshold",d,"socialize",1)
	d = Cases.make("fern")
	d.tasks[1].source = 215
	check("mismatched prayer evidence",d,"socialize",1)

func controls() -> void:
	var d := Cases.make("forester")
	d.person.needs.hunger_bps = 4300
	var tied := Model.evaluate(d)
	assert(tied.tie_break.action_keys==["eat","fell"])
	check("equal scores",d,tied.preference.action,2)
	d = Cases.make("fern")
	d.person.traits.sociability = 5000
	tied = Model.evaluate(d)
	assert(tied.tie_break.action_keys==["pray","socialize"])
	check("equal belief scores",d,tied.preference.action,2)
	# Vary distance only in a labeled stress case. The worker is now 66 m
	# from the tree. A 49-tick approach is worth less than waiting even
	# though the 60-tick offer is still live.
	d = Cases.make("forester")
	d.basis = "Long approach sensitivity"
	d.worker.pos = [-5700,0]
	d.tasks[0].remaining = 0
	check("idle beats available work",d,"idle",1)
	d = Cases.make("carrier")
	d.person.current_intent = {"action_key":"rest","target_id":0}
	check("no immediate repeat",d,"haul",1)
	d.tasks.clear()
	check("known empty",d,"idle",0)
	d.erase("tasks")
	if OS.is_debug_build():
		var missing_offers = Model.evaluate(d)
		assert(missing_offers.error=="Unknown offer list")
	d = Cases.make("carrier")
	d.tasks.append(d.tasks.front())
	if OS.is_debug_build():
		var ambiguous_offer = Model.evaluate(d)
		assert(ambiguous_offer.error=="Ambiguous task")
	d = Cases.make("forester")
	d.tasks[0].erase("expires")
	if OS.is_debug_build():
		var incomplete_offer = Model.evaluate(d)
		assert(incomplete_offer.error=="Incomplete task")
	print("CONTROLS missing, duplicate and incomplete inputs remain unknown")

# One basis point at a time. For each independent case the growing score
# must cross its fixed rival once, without a switch back or an extra offer.
func sweep(out: String) -> void:
	var csv := FileAccess.open(out.path_join("sensitivity.csv"),FileAccess.WRITE)
	csv.store_line("scenario,from_bps,through_bps,non_idle_offers,preference,tied")
	for key in Cases.KEYS:
		var d := Cases.make(key)
		var prior := []
		var begin := 0
		var switched := false
		var growing: String = {"forester":"eat","carrier":"rest","fern":"socialize"}[key]
		var rival: String = {"forester":"fell","carrier":"haul","fern":"pray"}[key]
		for value in 10002:
			var state := []
			if value<=10000:
				match key:
					"forester": d.person.needs.hunger_bps = value
					"carrier": d.person.needs.energy_bps = value
					"fern": d.person.traits.sociability = value
				var r := Model.evaluate(d)
				assert(rival in r.eligible and r.preference.action in [rival,growing])
				if switched: assert(r.preference.action==growing)
				if r.preference.action==growing: switched = true
				state = [r.eligible.size(),r.preference.action,not r.tie_break.is_empty()]
			if prior!=state:
				if prior:
					csv.store_csv_line([key,str(begin),str(value-1),str(prior[0]),prior[1],str(prior[2])])
				prior = state
				begin = value
		assert(switched)
	print("SWEEP_OK 30003 inputs, one change per pair")
