extends "res://preview/discovery_capture.gd"

func run() -> void:
	root.size=Vector2i(640,360)
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	press("help")
	press("large")
	press("close")
	var total:=0
	for t in [0,5,12,20,24,34,56,108]:
		advance(t)
		if t==20:
			press("rain")
			aim(point(-20,-10))
			commit("rain",g.session.snapshot())
		for v in g.coordinator.display().world.villagers:
			g.cluster=[v.id]
			g.inspect_entity(v.id)
			var entries: Array=[["person",v.id,0],["why",v.id,v.current_intent.decision_event_id],["beliefs",v.id,0]]
			if v.beliefs: entries.append(["values",v.id,0])
			for m in v.memory_ids: entries.append(["memory",v.id,m])
			for a in entries:
				g.reading=a
				g.trail=[{}] if a[0]!="person" else []
				g.hud.page=0
				g.rebuild()
				var card: Dictionary=g.inspection_card()
				print("PAGES ",JSON.stringify([t,a,g.hud.pages,card.copy]))
				check(card.title!="Record unavailable","missing "+str(a))
				for i in g.hud.pages:
					g.hud.page=i
					g.rebuild()
					total+=1
					if g.hud.overflow: print("OVER ",a," ",g.hud.overflow," ",card)
					layout()
			g.cancel_mode()
	print("FIT_OK ",checks," pages ",total)
	quit()
