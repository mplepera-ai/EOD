extends RefCounted
## A read cursor over fixed supplier responses. Only a matching receipt
## advances an observation. No harvest, reservation or transfer API here.
const Cases = preload("choice_cases.gd")
const PATH := Cases.ROOT+"crew-replies.json"
var data := Cases.read(PATH)
var phase := {301:0,302:0}
var portions: int
var carry_limit: int
var seen := {}
var retired := {}
var source_parent := {301:0,302:0,401:0}

func _init(home: Dictionary) -> void:
	portions = home.meal.portions
	carry_limit = home.carry_limit
	for source in phase:
		for sample in data.sources[str(source)]:
			for key in ["loose","cargo","site"]: sample[key].make_read_only()
			sample.make_read_only()

func read(source: int) -> Dictionary:
	return data.sources[str(source)][phase[source]]

func total(key: String) -> int:
	return read(301)[key].size()+read(302)[key].size()

func cargo() -> Array:
	return read(301).cargo+read(302).cargo

func view() -> Dictionary:
	return {"301":read(301),"302":read(302),"portions":portions}

func answer(key: String, actor: int, offer: Dictionary, proposed: int, tick: int) -> Dictionary:
	var reply: Dictionary = data.answers.get(key,{})
	if reply.is_empty() or tick<proposed+reply.delay: return {}
	if tick>=offer.expires or tick>=reply.expires: return {"refusal":"Offer expired before confirmation."}
	if reply.worker!=actor or reply.task!=offer.id or reply.revision!=offer.revision or offer!=data.offers[key]:
		return {"refusal":"Mismatched task or revision."}
	if reply.refusal: return reply
	if not reply.claim or reply.units<0 or reply.units>offer.remaining or (reply.units==0)!=offer.approach:
		return {"refusal":"Invalid rights in reply."}
	if offer.kind=="haul" and reply.units>carry_limit:
		return {"refusal":"Load exceeds carrying capacity."}
	if offer.kind=="haul" and not offer.approach and reply.units>read(offer.source).loose.size():
		return {"refusal":"No longer available at source."}
	return reply

# A station and an actual arrival are required even after a claim. Returning
# an empty record rejects a duplicate, stale or out-of-order observation.
func inspect(worker: Dictionary, op: String, tick: int) -> Dictionary:
	var record: Dictionary = data.receipts.get(worker.key+"/"+op,{})
	if record.is_empty() or seen.has(record.id): return {}
	var reply: Dictionary = data.answers[worker.key]
	if reply.claim!=worker.claim or worker.claim!=record.claim or record.worker!=worker.id: return {}
	if retired.has(worker.claim) or not worker.claim or tick>=worker.expires or tick>=reply.expires: return {}
	var offer: Dictionary = data.offers[worker.key]
	if record.action!=op or record.source!=offer.source or record.site!=offer.site: return {}
	if worker.request!=offer or worker.task!=reply.task or reply.revision!=offer.revision: return {}
	var place: Array = offer.position
	if op=="deliver": place = data.plot
	elif op=="rest": place = data.mat
	if worker.stage not in ["on_site","releasing"]: return {}
	var required: String = {"cut":"fell","half":"fell","release":"fell","meal":"eat","pickup":"haul"}.get(op,op)
	if worker.leg!=required: return {}
	if worker.pos!=place or worker.goal!=place or worker.arrived<0 or tick<=worker.arrived: return {}
	if op in ["meal","rest"] and tick-worker.arrived<3: return {}
	if op in ["half","cut"] and tick-worker.arrived<2: return {}
	if op=="release" and worker.stage!="releasing": return {}
	if op=="meal":
		if portions!=record.before: return {}
	else:
		if phase[record.source]!=record.before: return {}
		if op=="deliver" and read(record.source).cargo.size()!=reply.units: return {}
		if op=="pickup":
			var next: Dictionary = data.sources[str(record.source)][record.after]
			if next.cargo.size()!=reply.units: return {}
	return record

func observe(worker: Dictionary, op: String, tick: int) -> Dictionary:
	var record := inspect(worker,op,tick)
	if record.is_empty(): return {}
	seen[record.id] = true
	if op in ["release","deliver","cut","meal"]: retired[worker.claim] = true
	if op=="meal": portions = record.after
	else: phase[record.source] = record.after
	var prior: int = source_parent[record.source]
	source_parent[record.source] = record.id
	return {"record":record,"previous_receipt":prior}
