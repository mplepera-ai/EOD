extends "res://preview/discovery_capture.gd"

func inspect(id: int) -> void:
	aim(person(id))
	for i in g.cluster.size():
		if g.details.get("entity_id")==id: break
		press("next")
	check(g.details.get("entity_id")==id and g._ring.visible,"identity "+str(id))
	var copy: String=g.inspection_card().copy
	print("STORY ",id," ",JSON.stringify(copy))
	match id:
		6: check("Heard from 7" in copy and "Saw" not in copy,"listener")
		7: check("Saw · Rain" in copy and "Told Villager 6" in copy and "No belief recorded" in g.details.judgment,"speaker")
		12: check("Basis · Saw rain" in copy and "Later · Heard from 13 · rain?" in copy,"attribution")
		105: check("6" in copy and "12" in copy and "13" in copy,"builders")
	for i in g.hud.pages:
		await shot("card-%s-%s"%[id,i])
		if i+1<g.hud.pages: press("more")
	press("close")

func run() -> void:
	g=Play.instantiate()
	root.add_child(g)
	current_scene=g
	g.play_clock=g.PlayClock.new(func(): return now)
	advance(20)
	press("rain")
	aim(point(-20,-10))
	commit("rain",g.session.snapshot())
	report()
	for t in [24,32,56,60,68,108]:
		advance(t)
		report()
		if t==56:
			var event: Dictionary=g.session.event(486)
			check(g.sacred.object==105 and g.sacred.cause==486 and event.actors==[6,12,13],"construction")
			print("CAIRN ",g.sacred.object," ",JSON.stringify(event))
		if t==60:
			var before: Dictionary=g.session.snapshot()
			for id in [12,7,6,13,105]: await inspect(id)
			check(g.session.snapshot()==before,"cards read only")
	print("MEANING_OK ",checks)
	quit()
