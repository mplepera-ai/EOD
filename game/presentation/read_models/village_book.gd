extends RefCounted
## Scene-local, read-only investigation. No world object or event is handed to the HUD.
## Addresses are (section, owner, anchor), never pool indices or display names.
const Names = ["Alder","Briar","Clover","Dara","Elio","Fern","Gale","Holly","Iris","Juniper",
	"Kit","Linden","Moss","Nell","Oren","Pip","Quinn","Reed","Sage","Thyme",
	"Una","Vale","Wren","Yarrow","Zinnia","Ash","Bay","Corin","Dawn","Elm",
	"Flint","Hazel","Ivy","Jade","Lark","Maple","Olive","Poppy","Robin","Willow"]
const TASK = {"eat":"Eat a meal","rest":"Take a rest","set_table":"Set another place",
	"socialize":"Talk","fetch_water":"Fetch water","tend_crops":"Tend the crops",
	"construct_sacred_focus":"Build the cairn","attend_focus":"Visit the cairn","pray":"Pray","idle":"At home"}
const TOPIC = {"shower":"rain","shoots":"new shoots","steadier":"someone recovering","displacement":"a moving stone",
	"glow":"a brief light","upright":"crops recovering","wilting":"wilting crops","lost":"withered crops"}
const READING = {"possible_keeper":"Perhaps the valley keeper.","unsure":"Unsure what caused it.",
	"passing_cloud":"A passing cloud seems likely.","good_soil":"Perhaps the soil was good.",
	"second_wind":"Perhaps a second wind.","loose_stone":"Maybe the stone came loose.",
	"sun_glint":"Perhaps a glint of sun.","dry_weather":"Perhaps dry weather.","normal_recovery":"It seemed like natural recovery."}
const DIMENSIONS = ["recognition","trust","devotion","reverence","fear","dependence"]
const LIMIT = 10
const INTENT_TICKS = 12
const FIELDS = ["West Ridge","Mill Field","East Meadow"]
const SIGHTS = {"island.rain":["shower"],"island.growth":["shoots"],"island.heal":["steadier"],
	"island.move":["displacement"],"island.sign":["glow"],"island.field_stress":["wilting"],
	"island.crop":["wilting","upright","lost"]}
# Labels for the recorded trace only. Never rerun the selector in the notebook.
const PRESSURE = {"idle":"","eat":"hunger_bps","set_table":"hunger_bps","fetch_water":"hunger_bps",
	"tend_crops":"hunger_bps","rest":"energy_bps","socialize":"social_bps","pray":"social_bps",
	"attend_focus":"social_bps","construct_sacred_focus":"social_bps","seek_care":"health_bps","seek_safety":"safety_bps"}
var _source: RefCounted
var _view := {}
var _people := {}
var _memories := {}
var _made := {}
var _names := {}
var _cursor := 1
var _receipts := {}
var _consumers := {}
var _shared := {}
var _updates := {}
var _visits := {}
var _last_visit := 0

static func valid(id: Variant) -> bool:
	return id is int and id>0

static func address(kind: String, owner: int, anchor:=0) -> Array:
	return [kind,owner,anchor]

func bind(source: RefCounted, display: Dictionary) -> bool:
	if source==_source and is_same(display,_view): return false
	var replaced: bool=source!=_source or _view.is_empty() or display.world.tick<=_view.world.tick or display.ledger.event_next<_cursor
	if replaced:
		_cursor=1
		_receipts.clear()
		_consumers.clear()
		_shared.clear()
		_updates.clear()
		_made.clear()
		_visits.clear()
		_last_visit=0
	_source=source
	_view=display
	_people.clear()
	_memories.clear()
	for v: Dictionary in display.world.villagers:
		if valid(v.id) and v.alive: _people[v.id]=v
	_names.clear()
	var counts:={}
	for id in _people:
		var seed: Variant=_people[id].name_seed
		var label: String=Names[seed%Names.size()] if seed is int and seed>=0 else "Neighbor"
		counts[label]=counts.get(label,0)+1
		_names[id]=label if counts[label]==1 else label+" "+String.chr(64+counts[label])
	for m: Dictionary in display.world.memories:
		if valid(m.get("id")): _memories[m.id]=m
	return replaced

func name_of(id: Variant) -> String:
	if not valid(id) or not _people.has(id): return "Someone"
	return _names[id]

func event(id: Variant, kind: String="", person: Variant=0) -> Dictionary:
	if not valid(id) or id>=_view.ledger.event_next or not person is int: return {}
	var e: Dictionary=_source.event(id)
	if not valid(e.get("event_id")) or e.event_id!=id or not e.get("tick") is int or e.tick<0 or e.tick>_view.world.tick: return {}
	if not e.get("facts") is Dictionary or not e.get("event_type") is String: return {}
	for key in ["actors","targets","parent_event_ids"]:
		if not e.get(key) is Array: return {}
	if kind and e.event_type!=kind: return {}
	if person and e.actors!=[person]: return {}
	for list in [e.actors,e.targets,e.parent_event_ids]:
		for ref in list:
			if not valid(ref): return {}
	for ref in e.parent_event_ids:
		if ref>=id: return {}
	return e

# Lazily index just forward links. Each published id is visited at most once in
# a session. The scene can close and reopen the panel without rebuilding this.
func index_links() -> void:
	while _cursor<_view.ledger.event_next:
		var id:=_cursor
		_cursor+=1
		var e:=event(id)
		if not e: continue
		var f: Dictionary=e.facts
		var refs: Array=[]
		match e.event_type:
			"human.task_completed","human.task_cancelled","human.field_reserved","human.field_home",\
			"human.field_blocked","human.field_cancelled","human.field_pickup","island.tend_crops","island.water_crops":
				refs=[f.get("decision",e.parent_event_ids.front() if e.parent_event_ids else 0)]
				if f.get("action")=="eat" and e.state_deltas.get("extra_place")==-1:
					for ref in e.parent_event_ids:
						if ref!=f.decision: _consumers[ref]=id
			"human.claim_shared","human.visit_completed":
				refs=e.parent_event_ids
				if e.event_type=="human.claim_shared":
					for ref in refs: _shared[ref]=id
			"human.memory_created":
				if f.get("record") is Dictionary and valid(f.record.get("id")): _made[f.record.id]=id
			"human.belief_updated":
				if valid(f.get("memory_created_event_id")): _updates[f.memory_created_event_id]=id
			"human.focus_built","human.focus_visited","human.focus_interrupted","human.focus_arrived","human.focus_willing":
				for row in f.people: refs.append(row.get("decision",0))
				if e.event_type=="human.focus_visited":
					_visits[id]=_last_visit
					_last_visit=id
		for ref in refs:
			if not valid(ref) or ref>=id: continue
			if not _receipts.has(ref): _receipts[ref]=[]
			_receipts[ref].append(id)

func _page(title: String, tag: String, copy: String, links: Dictionary={}) -> Dictionary:
	return {"title":title.left(30),"chapter":tag.left(34),"copy":copy.left(850),"links":links}

func missing() -> Dictionary:
	return _page("Record unavailable","History","There isn’t enough evidence to follow this part of the story.")

# A direct account must agree with the original public projection. A listener
# can verify the words addressed to them, never the speaker's private evidence.
func _direct(source: Dictionary, f: Dictionary) -> bool:
	if source.get("source_system")!="island.spell" or f.has("report"): return false
	if f.get("sight") not in SIGHTS.get(source.event_type,[]): return false
	if source.facts.get("place")!=f.get("place"): return false
	for key in f:
		if not is_same(source.facts.get(key),f[key]): return false
	if source.event_type in ["island.field_stress","island.crop"]:
		var plot: Variant=source.facts.get("plot")
		if not plot is int or plot<0 or plot>=FIELDS.size() or f.get("place")!=FIELDS[plot]: return false
	return true

func _shared_with(claim: Dictionary, person: int, made: Dictionary, f: Dictionary) -> int:
	if not claim or claim.tick<made.tick or claim.targets.size()!=1 or made.event_id not in claim.parent_event_ids: return 0
	if not is_same(claim.facts.get("heard_from"),person) or not is_same(claim.facts.get("report"),f.sight): return 0
	if claim.facts.get("place")!=f.get("place"): return 0
	# Cross-check the named listener against the speaker's conversation.
	for ref in claim.parent_event_ids:
		var d:=event(ref,"human.decision",person)
		if d and d.tick==claim.tick and d.facts.get("selected_action")=="socialize" and is_same(d.facts.get("selected_target"),claim.targets[0]):
			return claim.targets[0]
	return 0

func _valid_change(f: Dictionary) -> bool:
	for column in ["old_values","new_values","signed_deltas"]:
		if not f.get(column) is Dictionary: return false
		for key: String in DIMENSIONS:
			if not f[column].get(key+"_bps") is int: return false
	return true

func _memory(person: int, id: Variant) -> Dictionary:
	if not valid(id) or not _people.has(person) or not _people[person].memory_ids.has(id): return {}
	var m: Dictionary=_memories.get(id,{})
	if not valid(m.get("owner_id")) or m.owner_id!=person or not valid(m.get("source_event_id")): return {}
	if not m.get("encoded_facts") is Dictionary or not m.get("created_tick") is int: return {}
	var seen:=event(m.get("observation_event_id"),"human.observation",person)
	var reading:=event(m.get("interpretation_event_id"),"human.interpretation",person)
	var made:=event(_made.get(id),"human.memory_created",person)
	if not seen or not reading or not made or made.targets!=[id] or made.facts.get("record")!=m: return {}
	if not valid(seen.facts.get("source_event_id")) or not valid(reading.facts.get("observation_event_id")): return {}
	if seen.parent_event_ids!=[m.source_event_id] or seen.facts.source_event_id!=m.source_event_id: return {}
	if reading.parent_event_ids!=[seen.event_id] or reading.facts.observation_event_id!=seen.event_id: return {}
	if made.parent_event_ids!=[seen.event_id,reading.event_id]: return {}
	var source:=event(m.source_event_id)
	# All four records are emitted synchronously, including heard claims.
	if not source or source.tick!=m.created_tick or seen.tick!=m.created_tick \
		or reading.tick!=m.created_tick or made.tick!=m.created_tick: return {}
	if not reading.facts.get("candidates") is Array: return {}
	var selected:={}
	for row in reading.facts.candidates:
		if not row is Dictionary or not row.get("candidate") is Dictionary: return {}
		if row.candidate.get("interpretation_key")==reading.facts.get("selected_key"): selected=row
	if not selected or not selected.get("trait_contributions") is Array or not selected.get("evidence_contributions") is Array: return {}
	if not selected.get("support_bps") is int or not is_same(selected.support_bps,reading.facts.get("confidence_bps")): return {}
	var f: Dictionary=m.encoded_facts
	if seen.facts.get("perceived_facts")!=f: return {}
	var heard:=f.has("heard_from")
	var topic: String=TOPIC.get(f.get("report" if heard else "sight"),"")
	var meaning: String=READING.get(reading.facts.get("selected_key"),"")
	if topic.is_empty() or meaning.is_empty(): return {}
	if f.get("place") in FIELDS: topic+=" at "+f.place
	var who:=0
	var how:="Saw "+topic+"."
	if heard:
		if not valid(f.heard_from) or f.heard_from==person or f.has("sight"): return {}
		if source.event_type!="human.claim_shared" or source.actors!=[f.heard_from] or source.targets!=[person]: return {}
		if f.get("tone") not in ["plain","tentative"]: return {}
		for key in ["heard_from","report","tone","place"]:
			if not is_same(source.facts.get(key),f.get(key)): return {}
		who=f.heard_from
		how="Heard from "+name_of(who)+" · "+topic+("?" if f.tone=="tentative" else ".")
	else:
		if not _direct(source,f): return {}
		var told:=event(_shared.get(made.event_id),"human.claim_shared",person)
		who=_shared_with(told,person,made,f)
		if who: how+=" Told "+name_of(who)+"."
	var update:=event(_updates.get(made.event_id),"human.belief_updated",person)
	var subject: Variant=_view.world.spell.divine.god
	if not valid(subject) or not update or update.tick!=made.tick or not _valid_change(update.facts) \
		or not is_same(reading.facts.get("attributed_subject_id"),subject) \
		or not is_same(update.facts.get("memory_created_event_id"),made.event_id) or update.targets!=[subject] or not valid(update.facts.get("subject_id")) \
		or update.facts.subject_id!=subject or not valid(update.facts.get("interpretation_event_id")) \
		or update.parent_event_ids!=[reading.event_id,made.event_id] or update.facts.interpretation_event_id!=reading.event_id:
		update={}
	return {"id":id,"who":who,"how":how,"meaning":meaning,"tick":m.created_tick,"update":update,"reading":selected,"creation":made.event_id}

func _belief(person: int) -> Dictionary:
	var subject: Variant=_view.world.spell.divine.god
	for b: Dictionary in _people[person].beliefs:
		if valid(subject) and valid(b.get("subject_id")) and b.subject_id==subject: return b
	return {}

func _basis(person: int, update_id: Variant) -> Dictionary:
	var update:=event(update_id,"human.belief_updated",person)
	if not update: return {}
	var made:=event(update.facts.get("memory_created_event_id"),"human.memory_created",person)
	if not made or not made.facts.get("record") is Dictionary: return {}
	var account:=_memory(person,made.facts.record.get("id"))
	return account if account.get("update")==update else {}

func _values(person: int, b: Dictionary) -> Dictionary:
	if not b: return missing()
	var basis:=_basis(person,b.get("last_update_event_id"))
	var lines:=["The valley keeper","Current levels in basis points.","Attitudes, not odds of a miracle."]
	if basis: lines.append("Last change · %d s"%basis.tick)
	else: lines.append("Last change unavailable.")
	for key: String in DIMENSIONS:
		var prop:=key+"_bps"
		if not b.get(prop) is int: return missing()
		var change: String=""
		if basis:
			var f: Dictionary=basis.update.facts
			if f.new_values.get(prop)!=b[prop]: return missing()
			if f.signed_deltas[prop]: change="  (%+d)"%f.signed_deltas[prop]
		lines.append(key.capitalize()+"   "+str(b[prop])+change)
	return _page(name_of(person),"Belief levels","\n".join(lines))

# Pin the original evidence on entry. Later publications may change current
# levels, but never silently substitute the memory being read.
func pin(at: Array) -> Array:
	if at[0]!="beliefs" or at[2]!=0 or not _people.has(at[1]): return at
	index_links()
	var person: int=at[1]
	var b:=_belief(person)
	var ids: Array=_people[person].memory_ids
	if b: return address("beliefs",person,_basis(person,b.get("last_update_event_id")).get("id",-2))
	return address("beliefs",person,ids.back() if ids and valid(ids.back()) else -1)

func _beliefs(person: int, id: int) -> Dictionary:
	var ids: Array=_people[person].memory_ids
	var b:=_belief(person)
	var latest: int=pin(address("beliefs",person))[2]
	if id==0: id=latest
	var links:={}
	if b: links.values=address("values",person)
	var account:=_memory(person,id)
	var body:="This account is incomplete."
	if id==-1: body="No memory of an unusual event." if not ids else "There was no memory when you looked."
	if account:
		links.account=address("memory",person,id)
		body=account.how+"\n"+account.meaning
		if account.update: body+="\nBelief changed at %d s."%account.tick
	if not b: body+="\nNo settled belief about the keeper."
	elif id==-2: body="The basis for this belief is missing."
	if id!=latest:
		body+="\nThe record has changed."
		links.newer=address("beliefs",person,latest)
	return _page(name_of(person),"Beliefs" if latest==id else "Earlier account",body,links)

func _account(person: int, id: int) -> Dictionary:
	var a:=_memory(person,id)
	if not a: return missing()
	var ids: Array=_people[person].memory_ids
	var i:=ids.find(id)
	var links:={}
	if i>0 and valid(ids[i-1]): links.older=address("memory",person,ids[i-1])
	if i<ids.size()-1 and valid(ids[i+1]): links.newer=address("memory",person,ids[i+1])
	var body: String=a.how+"\n"+a.meaning
	if a.who and _people.has(a.who):
		links.follow=address("beliefs",a.who)
		body+="\nView "+name_of(a.who)+"’s own account."
	for item in a.reading.evidence_contributions:
		if not item is Dictionary or not item.get("contribution_bps") is int: return missing()
		if item.get("evidence_key")=="observation_quality_bps" and item.contribution_bps!=0:
			body+="\nClarity "+("favored" if item.contribution_bps>0 else "weighed against")+" this reading."
	for item in a.reading.trait_contributions:
		if not item is Dictionary or not item.get("contribution_bps") is int: return missing()
		if item.contribution_bps!=0 and item.get("trait_key") in ["curiosity","caution","skepticism"]:
			body+=" "+item.trait_key.capitalize()+(" added weight." if item.contribution_bps>0 else " reduced its weight.")
	if a.update:
		body+="\nKeeper · change in basis points"
		for key: String in DIMENSIONS:
			var f: Dictionary=a.update.facts
			if f.signed_deltas[key+"_bps"]:
				body+="\n%s   %d → %d"%[key.capitalize(),f.old_values[key+"_bps"],f.new_values[key+"_bps"]]
	else: body+="\nNo linked belief change."
	return _page(name_of(person),"Memory · %d s"%a.tick,body,links)

# An idle row still needs an explicit zero pressure and a complete trace.
func _candidate(row: Dictionary, needs: Dictionary) -> bool:
	var pressure: String=PRESSURE[row.action_key]
	if not is_same(row.get("pressure_key"),pressure): return false
	var need: Variant=needs.get(pressure) if pressure else 0
	if not need is int or need<0 or need>10000 or not is_same(row.get("need_bps"),need): return false
	for key in ["base_desire","continuation_component","bounded_adjustment","final_score"]:
		if not row.get(key) is int: return false
	if not row.get("trait_contributions") is Array or not row.get("modifiers") is Array or row.modifiers.size()!=2: return false
	for item in row.trait_contributions:
		if not item is Dictionary or not item.get("trait_key") is String or not item.get("contribution_bps") is int: return false
	for i in 2:
		var step: Variant=row.modifiers[i]
		if not step is Dictionary or step.get("key")!=["trait","context"][i]: return false
		if not step.get("input") is int or not step.get("output") is int or not step.get("bps") is int: return false
	return true

# Only the recorded opportunity set is visible. Check it against the original
# offer flags to catch a missing row, without rerunning allocation or scoring.
func _offers(f: Dictionary) -> Dictionary:
	if not f.get("candidates") is Array or not f.get("input") is Dictionary: return {}
	if not f.input.get("context") is Dictionary or not f.input.get("needs") is Dictionary: return {}
	var context: Dictionary=f.input.context
	var expected:={"idle":0}
	for key: String in ["food","rest","care","safety_destination"]:
		if not context.get(key+"_available") is bool: return {}
		if context[key+"_available"]:
			expected[{"food":"eat","rest":"rest","care":"seek_care","safety_destination":"seek_safety"}[key]]=0
	if not context.get("social_partner_id") is int: return {}
	if context.social_partner_id:
		if not valid(context.social_partner_id): return {}
		expected.socialize=context.social_partner_id
	if context.has("field"):
		var field: Variant=context.field
		if not field is Dictionary or not valid(field.get("site")) or not valid(field.get("evidence")): return {}
		if field.get("action") not in ["pray","attend_focus","construct_sacred_focus","fetch_water","tend_crops","set_table"]: return {}
		expected[field.action]=field.site
	var jobs:=[]
	var selected:={}
	for row in f.candidates:
		if not row is Dictionary or not expected.has(row.get("action_key")): return {}
		var action: String=row.action_key
		if not row.get("target_id") is int or expected[action]!=row.target_id or not _candidate(row,f.input.needs): return {}
		expected.erase(action)
		if action!="idle": jobs.append(row)
		if action==f.get("selected_action") and f.get("selected_target") is int and row.target_id==f.selected_target:
			selected=row
	var hunger: Variant=f.input.needs.get("hunger_bps")
	if expected or not selected or not hunger is int or hunger<0 or hunger>10000: return {}
	if not f.get("tie_break") is Dictionary or (f.tie_break and not f.tie_break.get("action_keys") is Array): return {}
	return {"jobs":jobs,"selected":selected}

func _task(row: Dictionary) -> String:
	if row.action_key=="socialize": return "Talk with "+name_of(row.target_id)
	return TASK.get(row.action_key,"Another task")

func _matches(intent: Dictionary, e: Dictionary) -> bool:
	return not e.is_empty() and intent.get("target_id") is int and intent.get("action_key") is String \
		and is_same(intent.get("decision_event_id"),e.event_id) \
		and is_same(intent.get("start_tick"),e.tick) and is_same(intent.get("planned_end_tick"),e.tick+INTENT_TICKS) \
		and is_same(intent.get("action_key"),e.facts.get("selected_action")) \
		and is_same(intent.get("target_id"),e.facts.get("selected_target")) \
		and e.targets==([intent.target_id] if intent.target_id else [])

func _field_site(place: String, site: int) -> bool:
	# Field sites are published in plot order. Resolve the live site id
	# from the display instead of assuming a particular allocator offset.
	var plot:=FIELDS.find(place)
	if plot<0: return false
	for entry in _view.world.spatial.sites:
		if entry.site_type!="field": continue
		if plot==0: return entry.site_id==site
		plot-=1
	return false

func _reason(e: Dictionary, offers: Dictionary, links: Dictionary={}) -> String:
	if not offers: return "The list of available tasks is incomplete."
	var f: Dictionary=e.facts
	var action: String=f.selected_action
	if action=="idle":
		var line:="No task was offered." if not offers.jobs else "No task was accepted."
		return line+" No recorded cause."
	if action in ["construct_sacred_focus","pray","attend_focus"]:
		index_links()
		var evidence: int=f.input.context.field.evidence
		var basis:=_basis(e.actors[0],evidence)
		if evidence not in e.parent_event_ids or not basis or basis.tick>e.tick:
			return "The belief behind this task is unavailable."
		links.follow=address("memory",e.actors[0],basis.id)
	var why: String={
		"eat":"A meal was offered.",
		"rest":"A rest mat was offered.",
		"set_table":"No meal was offered." if not f.input.context.food_available else "A place to set was offered.",
		"socialize":"There was a chance for company.",
		"construct_sacred_focus":"A belief about the keeper led to a joint building plan.",
		"pray":"A belief about the keeper and a chance to pray mattered.",
		"attend_focus":"A belief about the keeper and a chance to visit mattered."
	}.get(action,"")
	if action in ["fetch_water","tend_crops"]:
		why="Water was available for dry crops." if action=="fetch_water" else "There were moist beds to tend."
		var field: Dictionary=f.input.context.get("field",{})
		if field.evidence not in e.parent_event_ids: return why
		for mid in _people[e.actors[0]].memory_ids:
			if not valid(mid): continue
			var m: Dictionary=_memories.get(mid,{})
			if not valid(m.get("interpretation_event_id")) or m.interpretation_event_id!=field.evidence: continue
			# A person card can precede every history page. Resolve the creation
			# receipt through the same incremental index before verifying ownership.
			index_links()
			var account:=_memory(e.actors[0],mid)
			if not account or account.tick>e.tick or account.creation>=e.event_id: continue
			if m.encoded_facts.get("sight")=="wilting" and _field_site(m.encoded_facts.place,field.site):
				why="Saw wilting crops at "+m.encoded_facts.place+". "+why
				break
	return why

func _choice(f: Dictionary, offers: Dictionary) -> String:
	if not offers: return ""
	var jobs: Array=offers.jobs
	var picked: Dictionary=offers.selected
	var text:=""
	if jobs.size()==1 and picked.action_key=="idle":
		text="\nOnly task offered · "+_task(jobs[0])+"."
	elif jobs.size()>1:
		var scores:=[]
		for job: Dictionary in jobs: scores.append("%s %d"%[_task(job),job.final_score])
		text="\nTask scores · "+", ".join(scores)+"."
		if f.get("tie_break") and picked in jobs and picked.action_key in f.tie_break.action_keys:
			text+=" A draw broke the tie."
		# Attribute a difference only if the recorded steps isolate it.
		elif jobs.size()==2 and picked in jobs:
			var other: Dictionary=jobs[1] if jobs[0]==picked else jobs[0]
			var traits: Array=picked.get("trait_contributions",[])
			var mods: Array=picked.get("modifiers",[])
			if traits.size()==1 and traits[0].get("trait_key")=="sociability" and mods and mods[0].get("key")=="trait" \
					and picked.get("base_desire")==other.get("base_desire") and mods[0].get("input")==other.final_score \
					and mods[0].get("output")==picked.final_score and picked.final_score>other.final_score:
				text+=" Sociability lifted conversation from %d to %d."%[other.final_score,picked.final_score]
	var need: String={"hunger_bps":"Hunger","energy_bps":"Fatigue","social_bps":"Need for company"}.get(picked.get("pressure_key"),"")
	if need and picked.get("need_bps") is int:
		text+="\n%s then · %s."%[need,"urgent" if picked.need_bps>=7500 else "raised" if picked.need_bps>=3500 else "low"]
	return text

func _outcome(e: Dictionary, links: Dictionary) -> String:
	var actor: int=e.actors[0]
	var id: int=e.event_id
	var action: String=e.facts.selected_action
	var parts:=[]
	var pickup:=0
	var scheduled:=0
	for ref in _receipts.get(id,[]):
		var r:=event(ref)
		if not r or r.tick<e.tick: continue
		if r.event_type=="human.claim_shared":
			if action!="socialize" or id not in r.parent_event_ids: continue
			if not valid(e.facts.selected_target): continue
			var other: int=e.facts.selected_target
			if not TOPIC.has(r.facts.get("report")): continue
			if r.actors==[actor] and r.targets==[other]: parts.append("Told "+name_of(other)+" about "+TOPIC[r.facts.report]+".")
			elif r.targets==[actor] and r.actors==[other]: parts.append("Heard from "+name_of(other)+".")
			else: continue
			links.follow=address("beliefs",actor)
		elif r.event_type=="human.visit_completed":
			if action!="socialize" or actor not in r.actors or e.facts.selected_target not in r.actors: continue
			parts.append("Met "+name_of(e.facts.selected_target)+" at %d s. Both had company. No story passed."%r.tick)
		elif r.event_type.begins_with("human.focus_"):
			if actor not in r.actors: continue
			match r.event_type:
				"human.focus_willing": parts.append("Agreed at %d s."%r.tick)
				"human.focus_arrived": parts.append("Reached the clearing at %d s."%r.tick)
				"human.focus_built","human.focus_visited":
					parts.append(("Built the cairn" if r.event_type=="human.focus_built" else "Visited the cairn")+" at %d s."%r.tick)
					if r.targets==[_view.world.spell.sacred.object]: links.follow=address("site",r.targets[0])
				"human.focus_interrupted": parts.append("The trip was interrupted.")
		elif r.actors==[actor] and valid(r.facts.get("decision",id)) and r.facts.get("decision",id)==id:
			match r.event_type:
				"human.task_cancelled": parts.append("Interrupted. No benefit recorded.")
				"human.task_completed":
					if id not in r.parent_event_ids or r.facts.action!=action: continue
					if action=="set_table" and r.state_deltas.get("extra_place")==1:
						var meal:=event(_consumers.get(ref),"human.task_completed")
						parts.append("Set a place at %d s."%r.tick)
						if meal and meal.targets==r.targets and meal.facts.action=="eat" and ref in meal.parent_event_ids and meal.actors.size()==1:
							var diner: int=meal.actors[0]
							var choice:=event(meal.facts.decision,"human.decision",diner)
							if choice and choice.facts.selected_action=="eat" and choice.event_id in meal.parent_event_ids and _people.has(diner) and meal.tick>=r.tick:
								parts.append("%s used it at %d s."%[name_of(diner),meal.tick])
								links.follow=address("why",diner,choice.event_id)
							else: parts.append("Diner unavailable.")
						elif _view.world.spell.daily.ready.get(str(r.targets[0]))==ref:
							parts.append("Still available. Nobody has used it yet.")
						else: parts.append("Later use unknown.")
						parts.append("No meal for setting it.")
					elif action=="eat":
						parts.append("Ate at %d s. Hunger fell."%r.tick)
						if r.state_deltas.get("extra_place")==-1:
							for p in r.parent_event_ids:
								var setup:=event(p,"human.task_completed")
								if setup and setup.targets==r.targets and setup.facts.action=="set_table" and setup.actors.size()==1 \
									and setup.state_deltas.get("extra_place")==1 and event(setup.facts.decision,"human.decision",setup.actors[0]):
									parts.append(name_of(setup.actors[0])+" set this place.")
									links.follow=address("why",setup.actors[0],setup.facts.decision)
					elif action=="rest": parts.append("Rested at %d s. Fatigue fell."%r.tick)
				"human.field_reserved": scheduled=ref
				"human.field_pickup":
					if scheduled and scheduled in r.parent_event_ids: pickup=ref
				"human.field_cancelled","human.field_blocked":
					var reason: String={"No dry beds":"No dry beds left.","No eligible beds":"No beds still qualified.",
						"Last load claimed":"The last load was taken.","Place taken":"The place was taken.",
						"Intent changed":"The plan changed."}.get(r.facts.reason,"Reason unavailable.")
					parts.append(("Blocked. " if r.facts.phase=="blocked" else "Stopped at %d s. "%r.tick)+reason)
					if action=="fetch_water" and r.state_deltas.get("free")==1:
						if r.state_deltas.get("held")==-1: parts.append("Released before pickup.")
						elif pickup and pickup in r.parent_event_ids: parts.append("Returned the load after pickup.")
						parts.append("No water delivered.")
				"island.water_crops":
					if pickup and pickup in r.parent_event_ids and r.state_deltas.get("delivered")==1:
						parts.append("Watered %d beds at %d s."%[r.facts.cells.size(),r.tick])
				"island.tend_crops": parts.append("Tended the crop at %d s."%r.tick)
				"human.field_home": parts.append("Back home at %d s."%r.tick)
	if pickup: parts.push_front("Picked up water at %d s."%event(pickup).tick)
	return " ".join(parts)

func _why(v: Dictionary, id: int, current: String) -> Dictionary:
	var e:=event(id,"human.decision",v.id)
	var prior: Variant=e.facts.input.get("previous_intent") if e and e.facts.get("input") is Dictionary else null
	if not e or not TASK.has(e.facts.get("selected_action")) or not e.facts.get("selected_target") is int \
		or e.targets!=([e.facts.selected_target] if e.facts.selected_target else []) \
		or (prior is Dictionary and (not prior.get("start_tick") is int or prior.start_tick>=e.tick)):
		return _page(name_of(v.id),"Decision unavailable","The original decision is missing or incomplete. Available tasks are unknown.")
	var offers:=_offers(e.facts)
	if not offers: return _page(name_of(v.id),"Decision · %d s"%e.tick,_reason(e,offers))
	# Repeated actions retain their first decision ID beyond the original
	# window. The latest denial can only explain the current window.
	var live: bool=v.current_intent!=null and _matches(v.current_intent,e) \
		and _view.world.tick<v.current_intent.planned_end_tick
	var tag: String=("Why" if live else "Earlier")+" · %d s"%e.tick
	var links:={}
	if prior is Dictionary and valid(prior.get("decision_event_id")) and prior.decision_event_id<id:
		links.older=address("why",v.id,prior.decision_event_id)
	var outcome:=_outcome(e,links)
	var chosen: String=TASK[e.facts.selected_action]
	if e.facts.selected_action=="socialize": chosen+=" with "+name_of(e.facts.selected_target)
	if offers.jobs.size()==1 and e.facts.selected_action!="idle":
		chosen="Only task offered · "+chosen
	var lines:=[chosen,_reason(e,offers,links)]
	if outcome: lines.append(outcome)
	elif not live and e.facts.selected_action!="idle": lines.append("No completion recorded.")
	if live:
		if current.begins_with("Missed"): current=current.trim_suffix(" · No recorded cause.")
		lines.append("Now · "+current)
	return _page(name_of(v.id),tag,"\n".join(lines)+_choice(e.facts,offers),links)

func _site(id: int, kind: String, anchor: int) -> Dictionary:
	var focus: Dictionary=_view.world.spell.sacred
	if not valid(focus.object) or focus.object!=id: return missing()
	var built:=event(focus.cause,"human.focus_built")
	if not built or built.targets!=[id] or built.parent_event_ids.size()!=1: return missing()
	var arrived:=event(built.parent_event_ids[0],"human.focus_arrived")
	if not arrived or arrived.actors!=built.actors or arrived.parent_event_ids.size()!=1: return missing()
	var willing:=event(arrived.parent_event_ids[0],"human.focus_willing")
	if not willing or willing.actors!=built.actors or willing.tick>arrived.tick or arrived.tick>built.tick: return missing()
	var names:=[]
	var choices:=[]
	for row in built.facts.people:
		if not valid(row.id) or not valid(row.decision) or row.id not in built.actors or row.decision not in willing.parent_event_ids: return missing()
		var decision:=event(row.decision,"human.decision",row.id)
		if not decision or decision.facts.selected_action!="construct_sacred_focus": return missing()
		names.append(name_of(row.id))
		choices.append(address("why",row.id,row.decision))
	if not choices or choices.size()!=built.actors.size(): return missing()
	var links:={}
	var body:="%d s · Agreed to build\n%d s · Reached the clearing\n%d s · Built the cairn together\n%s"%[willing.tick,arrived.tick,built.tick,", ".join(names)]
	if kind=="site":
		links.builders=address("builders",id)
		if _last_visit: links.visits=address("visits",id,_last_visit)
	elif kind=="builders":
		if anchor<0 or anchor>=choices.size(): return missing()
		body=names[anchor]+" · Builder\n"+body
		links.follow=choices[anchor]
		if choices.size()>1: links.another=address("builders",id,(anchor+1)%choices.size())
	elif kind=="visits":
		var visit:=event(anchor,"human.focus_visited")
		if not visit or visit.targets!=[id] or built.event_id not in visit.parent_event_ids: return missing()
		names.clear()
		for actor in visit.actors: names.append(name_of(actor))
		body="A visit at %d s\n%s"%[visit.tick,", ".join(names)]
		if _visits.get(anchor,0): links.older=address("visits",id,_visits[anchor])
		if visit.actors and _people.has(visit.actors[0]): links.follow=address("person",visit.actors[0])
	return _page("Stone clearing","Public history",body,links)

func activity(v: Dictionary) -> String:
	var line:=preload("res://presentation/read_models/inspection_view_builder.gd").activity(_view,v)
	# The generic cue prefixes a meal trip with a need judgement. Keep the
	# actual travel phase here and let the separate live band describe need.
	if line.begins_with("Hungry · "):
		line="Off to the meal table" if "off to" in line else "Meal table next"
	if line.begins_with("Table full"):
		line="Off to set a place" if "off to" in line else "Assigned to set a place"
	if line in ["Missed a table place","Missed a rest mat"]:
		var intent: Variant=v.current_intent
		if not intent is Dictionary or intent.action_key!="idle": return "At home"
		return line+" · No recorded cause."
	if v.current_intent!=null and v.current_intent.action_key=="socialize":
		var target: Variant=v.current_intent.target_id
		if valid(target) and line.ends_with(" "+str(target)):
			line=line.trim_suffix(str(target))+name_of(target)
	return line

func page(at: Array) -> Dictionary:
	if at.size()!=3 or not at[0] is String or not valid(at[1]) or not at[2] is int: return missing()
	var person: int=at[1]
	var id: int=at[2]
	if at[0]!="person": index_links()
	if at[0] in ["site","builders","visits"]: return _site(person,at[0],id)
	if not _people.has(person): return missing()
	var v: Dictionary=_people[person]
	match at[0]:
		"person":
			var card: Dictionary=preload("res://presentation/read_models/inspection_view_builder.gd").build(_view,person).snapshot()
			if card.is_empty(): return missing()
			var links:={}
			var lines:=[activity(v)]
			if v.current_intent!=null:
				var e:=event(v.current_intent.get("decision_event_id"),"human.decision",person)
				var matches:=_matches(v.current_intent,e)
				if matches: links.why=address("why",person,e.event_id)
				if not matches:
					lines.append("The original decision is unavailable.")
				elif _view.world.tick>=v.current_intent.planned_end_tick:
					lines.append("No new decision recorded. Why? shows the earlier one.")
				else:
					var offers:=_offers(e.facts)
					if offers and e.facts.selected_action=="idle" and lines[0].begins_with("Missed"):
						lines.append("No task was offered." if not offers.jobs else "No task was accepted.")
					else: lines.append(_reason(e,offers))
			links.beliefs=address("beliefs",person)
			lines.append("Health "+card.health.to_lower()+" · Hunger "+card.cues[0].cue.to_lower())
			lines.append("Fatigue "+card.cues[1].cue.to_lower()+" · Company need "+card.cues[3].cue.to_lower())
			var group: int=_view.world.villagers.find_custom(func(other): return other.household_id==v.household_id)
			var home: String=["Northwest","Northeast","Southwest","Southeast"][group/10]
			return _page(name_of(person),home+" household","\n".join(lines),links)
		"why": return _why(v,id,activity(v))
		"beliefs": return _beliefs(person,id)
		"values": return _values(person,_belief(person))
		"memory": return _account(person,id)
	return missing()
