extends RefCounted
## One detached first-home rehearsal. The planner can request a task and
## walk. Supply and progress come only from the fixed response fixture.
const Cases = preload("choice_cases.gd")
const Model = preload("choice_model.gd")
const Care = preload("care_priority.gd")
const Records = preload("crew_records.gd")
const Walker = preload("walker.gd")
const Routes = preload("routes.gd")
const KEYS := ["supply","last_log","meal","rest","shortage","blocked","relief"]
const TITLES := ["Supply","Last log","Meal","Rest","Shortage","Blocked path","Relief"]
const LIMIT := 220
var scenario: String
var home := Cases.read(Cases.HOME)
var supplier := Records.new(home)
var crew := {}
var events := []
var tick := 0
var done := false
var failure := ""
var closed_at := -1
var no_more_trees := false
var contest_open := false
var began := {}
# Controlled need inputs, independent of whether the break is selected.
var hunger_at_half := 0
var fatigue_at_pickup := 0

func _init(key: String) -> void:
	assert(key in KEYS)
	scenario = key
	if key=="meal": hunger_at_half = 1900
	if key=="rest": fatigue_at_pickup = 1500
	for spec in home.workers:
		var id: int = spec.id
		var who := Cases.Store.villager_spec(id-201,-2000000)
		who.merge({"id":id,"alive":true,"current_intent":null})
		crew[id] = {"id":id,"person":who,"pos":spec.pos,"goal":spec.pos,"pace":Walker.new(_point(spec.pos),who.name_seed).pace,
			"stage":"free","key":"","claim":0,"expires":0,"last":0,"decision":0,
			"arrived":-1,"reason":"","activity":"Waiting","task":0,"loaded":false}
	_assign()

static func _point(p: Array) -> Vector2i:
	return Vector2i(p[0],p[1])

func _event(w: Dictionary, op: String, reason: String, extra := {}) -> void:
	var seq := events.size()+1
	var e := {"seq":seq,"after":w.last,"tick":tick,"actor":w.id,"decision":w.decision,
		"task":w.task,"claim":w.claim,"key":w.key,"op":op,"pos":w.pos,"reason":reason}
	e.merge(extra)
	events.append(e)
	w.last = seq
	w.reason = reason

func _stop(w: Dictionary, message: String) -> void:
	failure = message
	done = true
	w.activity = "Stopped"
	_event(w,"stopped",message)

func _wait(w: Dictionary, message: String) -> void:
	if w.reason==message: return
	w.activity = "Waiting"
	w.decision = events.size()+1
	_event(w,"wait",message,{"choice":"idle","considered":[]})

func _assign() -> void:
	if done: return
	if home.household.shelter_shortfall<=0:
		for worker in crew.values(): _wait(worker,"The household has enough shelter.")
		done = true
		return
	var first: int = supplier.phase[301]
	var second: int = supplier.phase[302]
	if crew[201].stage=="ready" and crew[202].stage=="ready":
		contest_open = true
		for w in crew.values(): _free(w)
	for w in crew.values():
		if w.stage!="free": continue
		var key := ""
		if w.id==201:
			if Care.due(w.person)=="eat" and supplier.portions:
				key = "supper"
			elif first==0: key = "oak"
			elif first==1 and began.has("supper") and supplier.portions==0: key = "resume"
			elif first>=2 and second==0 and not no_more_trees:
				key = "empty" if scenario=="shortage" else "pine"
			elif scenario=="last_log" and second==4:
				key = "contender" if contest_open else "access_a"
		else:
			if first==1 and scenario=="relief" and began.has("released"): key = "cover"
			elif first==2: key = "oak_rest" if scenario=="rest" else "oak_pair"
			elif first==4: key = "oak_last"
			elif second==2: key = "pine_pair"
			elif second==4:
				key = ("winner" if contest_open else "access_b") if scenario=="last_log" else "pine_last"
		if not key.is_empty() and not began.has(key):
			_propose(w,key)
		elif first<2 and w.id==202:
			_wait(w,"Waiting for cut timber from tree 301.")
		elif no_more_trees and w.id==201:
			continue # Keep the explicit shortage refusal visible.
		elif supplier.total("site")>=home.home.required_timber:
			_wait(w,"All six logs are at the plot.")
		elif w.id==201:
			_wait(w,"Cutting is done. The carrier has the route.")
		else:
			_wait(w,"No loose timber offered. Wait for supply.")
	if supplier.total("site")==home.home.required_timber or (no_more_trees and first==6):
		done = true
		if contest_open:
			_free(crew[201])
			_wait(crew[201],"The carrier delivered the last log.")

func _proposal(w: Dictionary, offer: Dictionary) -> Dictionary:
	var spec: Dictionary = home.workers[w.id-201].duplicate(true)
	var sample := home.duplicate(true)
	spec.pos = w.pos
	# The two relief invitations are explicit additions to the example,
	# never standing permissions to take another worker's task.
	if w.key=="cover": spec.offers.append("fell")
	if w.key in ["access_a","contender"]: spec.offers.append("haul_when_ready")
	var available := 0
	if offer.kind!="eat":
		Model._tree(sample,offer.source).pos = offer.position
		sample.home.pos = supplier.data.plot
		available = supplier.read(offer.source).loose.size()
		if offer.kind=="fell": available = supplier.total("loose")
	sample.meal.portions = supplier.portions
	var felled := []
	for source in supplier.phase:
		if supplier.phase[source]>=2: felled.append(source)
	var input := {"approach_via":_via(w),"case":"crew","basis":scenario,"tick":tick,"decision":w.decision,
		"person":w.person,"fixture":sample,"worker":spec,"tasks":[offer],"revision":offer.revision,
		"loose":available,"felled":felled,"at_site":supplier.total("site"),"in_transit":supplier.total("cargo")}
	return Model.evaluate(input)

func _propose(w: Dictionary, key: String) -> void:
	var offer: Dictionary = supplier.data.offers[key]
	began[key] = tick
	w.key = key
	w.task = offer.id
	w.request = offer.duplicate(true)
	w.decision = events.size()+1
	var result := _proposal(w,offer)
	var need := {"shelter":home.household.shelter_shortfall,"required":home.home.required_timber,
		"delivered":supplier.total("site"),"care":Care.due(w.person)}
	var why := "Request the load from tree %d."%offer.source
	if offer.kind=="fell": why = "Request a cut at tree %d for shelter."%offer.source
	if offer.approach: why = "Ask to approach, without claiming the log."
	match key:
		"supper": why = "A meal is due. Request the last portion."
		"cover": why = "Cover the released cut. Two strokes remain."
		"resume": why = "Meal finished. Reclaim the unfinished cut."
		"contender","winner": why = "At the stump. Request the one remaining log."
	w.activity = "Awaiting reply"
	w.stage = "pending"
	_event(w,"propose",why,{"need":need,"ranking":result,"source_receipt":supplier.source_parent[offer.source]})
	if result.preference.task!=offer.id:
		_stop(w,"No eligible work selected.")

func _free(w: Dictionary) -> void:
	w.stage = "free"
	w.claim = 0
	w.task = 0
	w.key = ""
	w.arrived = -1
	w.goal = w.pos

func _reply(w: Dictionary) -> void:
	var offer: Dictionary = w.request
	var reply := supplier.answer(w.key,w.id,offer,began[w.key],tick)
	if reply.is_empty(): return
	if reply.refusal:
		_event(w,"refused",reply.refusal,{"reply":reply})
		if w.key=="empty": no_more_trees = true
		elif w.key!="contender":
			_stop(w,reply.refusal)
			return
		w.stage = "declined"
		w.activity = "Request declined"
		return
	w.claim = reply.claim
	w.expires = reply.expires
	var reason := "Confirmed. Walk to tree %d."%offer.source
	if offer.approach: reason = "Approach only. Pickup still needs a claim."
	elif offer.kind=="eat": reason = "A place is held at the meal table."
	elif offer.kind=="haul": reason = "Confirmed for %d. Collect at tree %d."%[reply.units,offer.source]
	_event(w,"accepted",reason,{"reply":reply})
	_leg(w,offer.position,"approach" if offer.approach else offer.kind)

# Leave a metre of clearance around the worker waiting at the gate.
# The outgoing relief worker uses the parallel lane in the other direction.
func _via(w: Dictionary) -> Array:
	if w.key=="oak": return [[0,-135]]
	return []

func _leg(w: Dictionary, goal: Array, leg: String) -> void:
	w.stage = "walking"
	w.goal = goal
	w.arrived = -1
	w.leg = leg
	w.via = [[805,-135]] if leg=="leave" else _via(w)
	w.activity = {"fell":"To the tree","haul":"To the logs","approach":"To the stump",
		"eat":"To the table","rest":"To the mat","deliver":"Carrying timber","leave":"Leaving the shift"}[leg]
	if w.pos==goal: _arrive(w)

func _arrive(w: Dictionary) -> void:
	w.arrived = tick
	w.stage = "on_site"
	var message: String = {"fell":"At the cut. Work may start next tick.",
		"haul":"At the logs. Awaiting pickup.",
		"approach":"At the stump. Wait for both approaches.",
		"deliver":"At the plot. Waiting for the unload receipt.",
		"eat":"At the table. The meal comes first.",
		"rest":"Rest is due. Keep both logs on the claim.",
		"leave":"Off shift. Waiting for cover to finish."}[w.leg]
	w.activity = {"fell":"At the tree","haul":"At the logs","approach":"Waiting at stump",
		"deliver":"At the plot","eat":"Taking a meal","rest":"Resting with load","leave":"Off shift"}[w.leg]
	if w.leg=="approach": w.stage = "ready"
	if w.leg=="leave": w.stage = "away"
	_event(w,"arrived",message,{"leg":w.leg,"goal":w.goal})

func _walk(w: Dictionary) -> void:
	var a := _point(w.pos)
	var b := _point(w.goal if w.via.is_empty() else w.via[0])
	var pace: int = (w.pace*3)>>2 if w.loaded else w.pace
	var next := Walker.toward(a,b,pace,Walker.length_cm(b-a))
	if scenario=="blocked" and w.key=="oak_pair" and w.leg=="deliver":
		var obstacle := [{"id":1,"stone":_point(supplier.data.gate)}]
		if Routes.obstruction(a,next,obstacle):
			if closed_at<0:
				closed_at = tick
				w.activity = "Path closed"
				_event(w,"blocked","Keep the load here. The plot path is blocked.")
			if tick-closed_at<4: return
	w.pos = [next.x,next.y]
	if w.activity=="Path closed":
		w.activity = "Carrying timber"
		_event(w,"reopened","The path is clear. Resumed with both logs.")
	if next==b:
		if w.via.is_empty(): _arrive(w)
		else: w.via.pop_front()

func _receipt(w: Dictionary, op: String, why: String) -> bool:
	var receipt := supplier.observe(w,op,tick)
	if receipt.is_empty():
		_stop(w,"Receipt failed its arrival or claim check.")
		return false
	receipt.arrival = w.arrived
	receipt.leg = w.leg
	_event(w,"receipt",why,receipt)
	return true

func _work(w: Dictionary) -> void:
	var elapsed: int = tick-w.arrived
	var task: Dictionary = supplier.data.offers[w.key]
	match w.leg:
		"fell":
			w.activity = "Cutting timber"
			if elapsed%2!=0: return
			if supplier.phase[task.source]==0:
				if not _receipt(w,"half","Two strokes recorded. Two more to cut."): return
				if task.source==301: w.person.needs.hunger_bps = hunger_at_half
				var hungry := Care.due(w.person)=="eat"
				if hungry or (task.source==301 and scenario=="relief"):
					w.stage = "releasing"
					w.activity = "Releasing cut"
					var why := "Meal due. Release the cut first." if hungry else "Leaving halfway. Request a relief worker."
					_event(w,"interrupt",why,{"hunger_bps":w.person.needs.hunger_bps})
				return
			if not _receipt(w,"cut","Tree %d down. Three logs ready."%task.source): return
			_free(w)
		"haul":
			if not _receipt(w,"pickup","Collected %d. Carry to the plot."%supplier.data.answers[w.key].units): return
			w.loaded = true
			# The example permits a stop on this claim. The need decides
			# whether the carrier uses it. The logs remain in custody.
			if task.source==301 and task.remaining==3:
				w.person.needs.energy_bps = fatigue_at_pickup
			if Care.due(w.person)=="rest":
				var reply: Dictionary = supplier.data.answers[w.key]
				if reply.get("rest_place")!=supplier.data.mat:
					_stop(w,"Rest due. Hold the load and request a place.")
					return
				_event(w,"break","Rest first. Take the load to the nearby mat.",
					{"energy_bps":w.person.needs.energy_bps,"place":reply.rest_place})
				_leg(w,reply.rest_place,"rest")
			else: _leg(w,supplier.data.plot,"deliver")
		"deliver":
			if not _receipt(w,"deliver","The plot confirmed the load."): return
			w.loaded = false
			_free(w)
		"eat","rest":
			if elapsed<3: return
			var eating: bool = w.leg=="eat"
			if not _receipt(w,"meal" if eating else "rest","Meal confirmed." if eating else "Rest confirmed. Resume with the same load."): return
			var need: String = Care.Daily.PRESSURE[w.leg]
			w.person.needs[need] = maxi(0,w.person.needs[need]-Care.Daily.RELIEF[w.leg])
			if eating: _free(w)
			else: _leg(w,supplier.data.plot,"deliver")

func advance() -> void:
	if done: return
	tick += 1
	for w in crew.values():
		if tick>=LIMIT or (w.claim and tick>=w.expires):
			_stop(w,"Deadline reached. Await a new response.")
			return
		match w.stage:
			"pending": _reply(w)
			"walking": _walk(w)
			"on_site": _work(w)
			"releasing":
				if not _receipt(w,"release","Cut released. Two strokes stay recorded."): return
				began.released = tick
				_free(w)
				if scenario=="relief": _leg(w,[0,-145],"leave")
			"away":
				if supplier.phase[301]>=2: _free(w)
		if done: return
	_assign()

func frame() -> Dictionary:
	var actors := []
	for w in crew.values():
		actors.append({"id":w.id,"pos":w.pos,"goal":w.goal,"via":w.get("via",[]).duplicate(),"stage":w.stage,"activity":w.activity,
			"hunger_bps":w.person.needs.hunger_bps,"energy_bps":w.person.needs.energy_bps,
			"reason":w.reason,"claim":w.claim,"loaded":w.loaded,"task":w.task,"last":w.last,
			"care":Care.due(w.person),"decision":w.decision,"arrival":w.arrived})
	return {"tick":tick,"actors":actors,"supply":supplier.view(),"delivered":supplier.total("site"),
		"closed":closed_at>=0 and tick-closed_at<4,"done":done,"failure":failure,"last":events.size()}

func replay() -> Dictionary:
	var frames := [frame()]
	while not done:
		advance()
		frames.append(frame())
	return {"case":scenario,"frames":frames,"events":events}
