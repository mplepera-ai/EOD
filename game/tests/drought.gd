extends "res://tests/dry_spell.gd"
const Response = preload("res://simulation/humans/field_response.gd")
const World = preload("res://domain/world/world_state.gd")
const Ledger = preload("res://events/event_ledger.gd")

func supply(r: Dictionary) -> Array:
	return [r.free,r.held,r.carried,r.delivered]

func events(d: Dictionary, kind: String) -> Array:
	return d.ledger.events.filter(func(e):return e.event_type==kind)

func advance(s: RefCounted, t: int) -> Dictionary:
	check(s.advance_time(t-s.snapshot().world.tick),"advance to "+str(t))
	var d: Dictionary = s.snapshot()
	var r: Dictionary = d.world.spell.response
	var units := supply(r)
	check(units.all(func(n):return n is int and n>=0) and units.reduce(func(a,b):return a+b)==Spell.WATER_UNITS
		and events(d,"island.water_crops").size()==r.delivered,"accounting "+str(t))
	return d

func cast_at(s: RefCounted, key: String, target: Variant) -> Dictionary:
	var cmd: Dictionary = s.preview_power(key,target)
	var receipt: Dictionary = s.cast_power(cmd)
	check(receipt.ok,"cast "+str(cmd))
	return receipt.get("event",{})

func matrix() -> void:
	var plans := {"silence":[],"early":[[20,"rain",0]],"late":[[42,"rain",0]],
		"repeat":[[20,"rain",0],[32,"rain",0]],"growth":[[20,"rain",0],[20,"growth",0]],
		"two_fields":[[20,"rain",0],[32,"rain",1]],"heal":[[3,"heal",9],[20,"rain",0]],
		"move_sign":[[0,"move",{"entity_id":67,"x_cm":1600,"z_cm":700}],[4,"sign",{"x_cm":1200,"z_cm":-500}]]}
	for label: String in plans:
		var s := fresh()
		var reserve := Spell.POWER_RESERVE
		for row: Array in plans[label]:
			var before := advance(s,row[0])
			if label=="late": check(before.world.spell.cells.slice(0,9).filter(func(c):return c.state=="damaged").size()==4,"four already lost")
			var effect := cast_at(s,row[1],row[2])
			check(effect.get("tick")==row[0] and effect.get("event_type")=="island."+row[1],"objective cast")
			reserve-=Spell.COST[row[1]]
			if row[1]=="growth": check(s.snapshot().world.spell.cells[0].recovery==2,"growth helps")
		if label=="heal":
			check(s.read_human("villagers",9).health.acute_urgency_bps==0 and s.preview_power("rain",1).has("error"),"healing tradeoff")
		var d := advance(s,66)
		var r: Dictionary = d.world.spell.response
		var h: Dictionary = r.harvest
		check(d.world.spell.divine.reserve==reserve and h.healed==int(label=="heal"),"reserve and heal "+label)
		var listeners := []
		var actions := []
		for e: Dictionary in d.ledger.events:
			if e.event_type=="human.claim_shared" and e.targets[0] not in listeners: listeners.append(e.targets[0])
			if e.event_type in ["island.water_crops","island.tend_crops"]:
				actions.append([e.tick,e.actors[0],e.initiating_command,e.facts.plot])
				check(not e.facts.has("command") and not e.facts.has("sight") and e.facts.cells.size()<=3,"physical labor only")
		var plots := []
		for plot in 3:
			var counts := {"healthy":0,"stressed":0,"recovering":0,"damaged":0}
			for cell: Dictionary in d.world.spell.cells:
				if cell.plot==plot: counts[cell.state]+=1
			check(h.beds[plot]==9-counts.damaged,"harvest matches field")
			plots.append(counts.values())
		if label=="silence":
			check(h.beds==[3,0,3] and r.free==0 and h.showers==0,"finite self-help")
			check(events(d,"island.tend_crops").size()==2 and events(d,"human.task_completed").size()>8,"work and daily life")
			check(not listeners.is_empty() and events(d,"human.belief_updated").is_empty(),"talk about drought without divine credit")
		if label=="early": check(h.beds==[9,0,3] and r.free==1,"early persistent rescue with partial supply")
		if label=="late": check(h.beds==[5,0,3],"late partial rescue")
		if label=="move_sign": check(Spell.Targets.find(d.world.spatial.objects,67).x_cm==1600,"stone stays moved")
		var later := advance(s,96)
		check(later.world.spell.response.harvest==h and later.world.tick==96,"post drought "+label)
		var continued: Array = events(later,"human.task_completed").filter(func(e):return e.tick>72)
		check(not continued.is_empty(),"routine beyond preview "+label)
		print("MATRIX ",label," ",plans[label]," plots=",plots," beds=",h.beds," reserve=",reserve,
			" supply=",supply(r)," actions=",actions," listeners=",listeners," meals/rest after 72=",continued.size(),
			" t96=",Codec.new().encode(later).sha256_text())

func run() -> void:
	var s := Island.create(true,true,true,true)
	check(s.awaken("drought"),"awaken")
	initial=s.snapshot()
	matrix()
	print("DROUGHT checks=",checks," failures=",failures)
	quit(int(failures>0))
