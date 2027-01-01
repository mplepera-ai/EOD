extends RefCounted
## Four isolated copies of the first-home example. Each uses the existing
## household's commons as origin. The work points and rota are test inputs.
const Cases = preload("choice_cases.gd")
const DAY := 288
const NAMES := ["West Ridge","East Orchard","South Meadow","River Bend"]
const ROLES := ["Worker","Caregiver","Farmer","Hauler","Builder"]
# Preferred trade, second skill and duty. Names are resolved from the book.
# Two people per trade and one lead per recurring duty in each household.
const ROTA := [
	[[0,4,"tools"],[1,2,"table"],[2,3,"tend"],[3,0,"water"],[4,2,"path"],
	 [1,0,"linen"],[3,4,"mats"],[0,2,"mill"],[2,1,"reap"],[4,3,"thatch"]],
	[[3,1,"linen"],[0,2,"reap"],[4,3,"thatch"],[2,0,"mill"],[1,4,"mats"],
	 [4,0,"path"],[2,3,"tend"],[1,2,"table"],[3,4,"water"],[0,1,"tools"]],
	[[2,1,"tend"],[4,2,"path"],[1,3,"table"],[0,4,"thatch"],[3,2,"water"],
	 [2,4,"reap"],[0,3,"tools"],[3,1,"linen"],[1,0,"mats"],[4,0,"mill"]],
	[[4,3,"thatch"],[3,0,"linen"],[0,1,"table"],[1,2,"mats"],[2,0,"reap"],
	 [3,2,"water"],[1,4,"path"],[4,1,"tools"],[0,2,"mill"],[2,3,"tend"]]
]
# Recurring requests are open to anyone. Temper the initial rush by staggering
# the first posting. The named lead has first preference, never exclusive rights.
const JOBS := {
	"tools":{"label":"Sharpen tools","role":0,"point":[-820,-365],"time":10,"period":46},
	"mill":{"label":"Mill grain","role":0,"point":[-820,340],"time":9,"period":42},
	"table":{"label":"Set a place","role":1,"point":[-480,-230],"time":8,"period":51},
	"mats":{"label":"Air bedding","role":1,"point":[410,-230],"time":9,"period":52},
	"water":{"label":"Carry water","role":3,"point":[-560,445],"to":[-90,475],"time":3,"period":47},
	"linen":{"label":"Bring linen","role":3,"point":[-520,255],"to":[620,-235],"time":3,"period":65},
	"tend":{"label":"Tend crops","role":2,"point":[-240,440],"time":11},
	"reap":{"label":"Harvest grain","role":2,"point":[-220,285],"time":10,"period":41},
	"path":{"label":"Mend the path","role":4,"point":[670,65],"time":9,"period":48},
	"thatch":{"label":"Bind thatch","role":4,"point":[120,105],"time":10,"period":43},
	"fell":{"label":"Cut timber","role":0,"time":8},
	"haul":{"label":"Haul logs","role":3,"time":3},
	"build":{"label":"Build home","role":4,"time":12}
}
const PLACES := {
	"eat":[[-525,-390],[-365,-390],[-205,-390]],
	"rest":[[190,-390],[350,-390],[510,-390]],
	"socialize":[[-375,0],[-110,-100],[275,-70]]
}
# Fixed anonymous supplier invitations. Columns are task, source, units,
# cumulative delivered timber, cumulative installed timber and house work
# after a matching service. Never applied to production or treated as a save.
const HOME_RUN := [
	["fell",301,3,0,0,0],["haul",301,2,2,0,0],["build",501,1,2,2,1],
	["haul",301,1,3,2,1],["fell",302,3,3,2,1],["haul",302,2,5,2,1],
	["build",501,1,5,4,2],["haul",302,1,6,4,2],["build",501,1,6,6,3],
	["build",501,1,6,6,4]
]
var home := Cases.read(Cases.HOME)
var offers := []
var pending := {}
var occupied := {}
var leads := {}
var extras := {"eat":0,"rest":0}
var prepared := {"eat":0,"rest":0}
var used := {"eat":0,"rest":0}
var ward: int
var rain: bool
var rain_rows := 0
var stages := [[0,0,0,0,0]]
var deliveries := []

func _init(index: int, wet: bool) -> void:
	ward = index
	rain = wet

func _post(now: int, key: String, parent := 0, step := -1) -> void:
	var spec: Dictionary = JOBS[key]
	var order := {"id":offers.size()+1,"key":key,"posted":now,"lead":leads.get(key,0),
		"role":spec.role,"time":spec.time,"parent":parent,"step":step,"worker":0,"end":-1,
		"point":spec.get("point",[]),"to":spec.get("to",[]),"units":int(spec.has("to"))}
	if step>=0:
		var line: Array = HOME_RUN[step]
		var source: int = line[1]
		order.units = line[2]
		order.point = home.home.pos if source==home.home.id else home.trees[source-301].pos
		if key=="haul": order.to = home.home.pos
		order.lead = leads[{"fell":"tools","haul":"water","build":"thatch"}[key]]
	offers.append(order)
	pending[order.id] = order

func release(now: int) -> void:
	if now==65+ward*346: _post(now,"fell",0,0)
	# Work already offered stays live overnight.
	var index := 0
	for key in JOBS:
		if not JOBS[key].has("period"): continue
		var age := now-5-(index*11+ward*7)%37
		index += 1
		if age<0 or age%JOBS[key].period: continue
		if now%DAY>=181 and now%DAY<255 and key not in ["water","mats","table"]: continue
		# Synthetic showers fill alternate irrigation rounds in the wet period.
		if key=="water" and rain and now>=20 and now<980 and age%(2*JOBS.water.period)==0:
			rain_rows += 1
			_post(now,"tend")
		else: _post(now,key)

func free_place(key: String, now: int) -> int:
	for seat in PLACES[key].size():
		if seat==2 and not extras.get(key,true): continue
		if occupied.get(key+str(seat),0)<=now: return seat
	return -1

func seat_for(key: String, seat: int, until: int) -> void:
	occupied[key+str(seat)] = until
	if seat==2 and extras.has(key):
		assert(extras[key])
		used[key] += 1
		extras[key] = 0

func available(order: Dictionary, now: int) -> bool:
	return occupied.get(order.key,0)<=now

func book(order: Dictionary, worker: int, until: int) -> void:
	if OS.is_debug_build():
		var awaiting_booking = pending.has(order.id)
		assert(awaiting_booking)
	pending.erase(order.id)
	order.worker = worker
	order.end = until
	occupied[order.key] = until

func complete(id: int, worker: int, now: int) -> void:
	var o: Dictionary = offers[id-1]
	assert(o.end==now and o.worker==worker)
	if o.key=="water":
		deliveries.append(now)
		_post(now,"tend",o.id)
	if o.key in ["table","mats"]:
		var service := "eat" if o.key=="table" else "rest"
		extras[service] = id
		prepared[service] += 1
	if o.step<0: return
	if OS.is_debug_build():
		var last_stage = stages.size()-1
		assert(o.step==last_stage)
	var r: Array = HOME_RUN[o.step]
	stages.append([now,r[3],r[4],r[5],id])
	if o.step+1<HOME_RUN.size():
		_post(now,HOME_RUN[o.step+1][0],id,o.step+1)
