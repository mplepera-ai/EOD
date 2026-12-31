extends "day_yard.gd"
## V5 disturbances are public fixture inputs. The yard issues invitations,
## never persistent claims. Only matching completed service advances a stage.
const CASES := ["quiet","shortage","bridge","relief","crops","shrine","surplus","combined"]
const LABELS := ["Quiet","Shortage","Bridge","Relief","Crops","Shrine","Surplus","Combined"]
const CACHE := [-820,120]
const STAGING := [475,320]
const VIA := [650,370]
const GATE := [550,200]
const SHRINE_RUN := [["haul",2,2,0,0],["haul",1,3,0,0],["build",1,3,2,1],["build",1,3,3,2]]
const FIRST_ALARM := 44
const CLEARANCE := 60
const REOPEN := 36
const REPAIR := 6
const PARTIAL := 5
var scenario := "quiet"
var journal := []
var bridge := -1
var stopped := -1
var first_loss := -1
var locked := false
var alarms := []
var shrine := []
var proposal := false
var reserve := 0
var last_reason := ""
var blocked_order := 0
var staging_clear := true

func enabled(kind: String) -> bool:
	return scenario==kind or scenario=="combined"

func note(now: int, kind: String, reason: String, worker := 0, order := 0, partner := 0) -> void:
	journal.append({"seq":journal.size()+1,"tick":now,"kind":kind,"reason":reason,
		"worker":worker,"order":order,"partner":partner})

func emergency(now: int) -> void:
	_post(now,"water")
	var task: Dictionary = offers.back()
	task.alarm = alarms.size()+1
	alarms.append({"start":now,"water":task.id,"tend":0,"finish":-1})
	note(now,"wilt","A crop row needs water and a follow-up visit to the field.",0,task.id)

func danger() -> bool:
	for row in alarms:
		if row.finish<0: return true
	return false

func release(now: int) -> void:
	super(now)
	if enabled("crops") and now in [FIRST_ALARM,FIRST_ALARM+3]:
		emergency(now)
	if now==65+ward*346 and (enabled("shrine") or scenario=="surplus"):
		proposal = true
		# Separate stock observation only in the positive controls. It is
		# never a credit from cutting the two trees for the home.
		reserve = 3 if scenario in ["surplus","combined"] else 0
		note(now,"request","An open shrine needs three spare logs and two work units.")
	if bridge>=0 and now==bridge+REOPEN:
		note(now,"reopen","The crossing is clear. Later loads can use the short route.")
	if stopped>=0 and now==stopped+REPAIR:
		note(now,"safe","The site is safe again. Seven ticks of frame work remain.")
	if locked and scenario=="combined" and now==first_loss+CLEARANCE:
		locked = false
		note(now,"permit","The supplier cleared tree 302. Request the cut again.",0,blocked_order)
	# The second invitation can be withdrawn before anyone leaves to cut.
	if enabled("shortage") and first_loss<0:
		for o: Dictionary in pending.values():
			if o.step!=4: continue
			first_loss = now
			locked = true
			blocked_order = o.id
			var why := "Tree 302 is gone. Finish other work and leave tree 303 standing."
			if scenario=="combined": why = "Tree 302 is off limits. The crew asks for clearance and takes other work."
			note(now,"lost",why,0,o.id)
	if proposal and shrine.is_empty(): consider_shrine(now)

static func roof_hold(home_ready: bool, food_risk: bool, spare: int, allowed: bool) -> String:
	if not home_ready: return "Shelter comes first. Keep the house crew available."
	if food_risk: return "Save the crops before committing a crew to the shrine."
	if spare<3: return "No spare timber. Leave the stones open and keep the request on hold."
	if not allowed: return "No safe staging area has been confirmed."
	return ""

func consider_shrine(now: int) -> void:
	var why := roof_hold(stages.back()[3]==home.home.required_work,danger(),reserve,staging_clear)
	if why!="":
		if last_reason!=why:
			last_reason = why
			note(now,"defer",why)
		return
	last_reason = ""
	shrine.append([now,0,0,0,0])
	note(now,"spare","Home and crops are secure. Three separate logs are available.")
	_roof_offer(now,0,0)

func _roof_offer(now: int, step: int, parent: int) -> void:
	var line: Array = SHRINE_RUN[step]
	_post(now,line[0],parent)
	var task: Dictionary = offers.back()
	task.roof = step
	task.point = CACHE if line[0]=="haul" else STAGING
	task.to = STAGING if line[0]=="haul" else []
	task.units = line[1]
	task.lead = leads["water" if line[0]=="haul" else "thatch"]

func available(order: Dictionary, now: int) -> bool:
	if order.id==blocked_order and locked: return false
	if order.has("roof") and danger(): return false
	if order.step==3 and bridge>=0 and now<bridge+REOPEN: return false
	return super(order,now)

func reroute(w: Dictionary, now: int, legs: Array, finish: int) -> void:
	var e: Dictionary = w.current
	var task: Dictionary = offers[e.order-1]
	assert(bridge<0 and task.step==1 and task.worker==w.id and task.end==e.end)
	bridge = now
	e.legs = legs
	e.end = finish
	task.end = finish
	occupied.haul = finish
	note(now,"bridge","Bridge closed at pickup. Keep both logs and take the upper ford.",w.id,task.id)

func interrupt(w: Dictionary, now: int) -> void:
	var e: Dictionary = w.current
	var task: Dictionary = offers[e.order-1]
	assert(stopped<0 and task.step==2 and task.worker==w.id and task.end==e.end)
	var work_leg: Array = e.legs.back()
	assert(work_leg[0]=="work" and now-work_leg[1]==PARTIAL)
	stopped = now
	work_leg[2] = now
	e.end = now
	e.cancelled = true
	w.pos = e.point
	w.free = true
	w.last_work = now
	task.cancelled = true
	task.end = now
	occupied.build = now+REPAIR
	_post(now,"build",task.id,task.step)
	var replacement: Dictionary = offers.back()
	replacement.time -= PARTIAL
	replacement.replaces = w.id
	note(now,"stop","A support slips. Five ticks of work are saved and the site closes.",w.id,task.id)

func can_receive(id: int, worker: int, now: int) -> bool:
	if id<=0 or id>offers.size() or not worker: return false
	var task: Dictionary = offers[id-1]
	return task.worker==worker and task.end==now and not task.has("cancelled") and not task.has("received")

func complete(id: int, worker: int, now: int) -> void:
	if not can_receive(id,worker,now):
		push_error("Rejected duplicate, early, cancelled or mismatched service")
		return
	var task: Dictionary = offers[id-1]
	task.received = true
	super(id,worker,now)
	if task.has("alarm"):
		var row: Dictionary = alarms[task.alarm-1]
		if task.key=="water":
			if OS.is_debug_build():
				var tending_follows_water: bool = row.water==id and offers.back().parent==id
				assert(tending_follows_water)
			row.tend = offers.back().id
			offers.back().alarm = task.alarm
			note(now,"water","Water delivered. A field worker can now tend the row.",worker,id)
		else:
			assert(row.tend==id and task.key=="tend")
			row.finish = now
			note(now,"tended","The row has been watered and tended.",worker,id,offers[row.water-1].worker)
	if task.step>=0:
		var why := {"fell":"Tree cut. Three logs can be collected.","haul":"Load delivered to the home.",
			"build":"Home work confirmed."}
		if task.has("replaces"): why.build = "The relief worker finished the remaining seven ticks."
		if task.step==9: why.build = "The home has six logs and all four units of work."
		note(now,"home",why[task.key],worker,id)
		if task.step==9 and scenario=="combined": emergency(now)
	if task.has("roof"):
		var line: Array = SHRINE_RUN[task.roof]
		if OS.is_debug_build():
			var shrine_stage_count = shrine.size()
			assert(shrine_stage_count==task.roof+1)
		shrine.append([now,line[2],line[3],line[4],id])
		note(now,"shrine",["Two spare logs unloaded.","The third spare log arrived.",
			"Two posts fitted.","The roof is in place. The stone clearing stays open."][task.roof],worker,id)
		if task.roof+1<SHRINE_RUN.size(): _roof_offer(now,task.roof+1,id)
