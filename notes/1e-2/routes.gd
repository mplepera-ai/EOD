extends "res://preview/discovery_capture.gd"
const Save=preload("res://persistence/save_service.gd")
const Job=preload("res://app/gameplay/checkpoint_job.gd")
const Island=preload("res://app/gameplay/starting_island.gd")
const MARKS=[0,7,20,24,28,34,56,108,109,110,111,300,600,1800]

func run() -> void:
	var args:=OS.get_cmdline_user_args()
	var reading:=args[1]=="read"
	var fast:=args[2]=="Fast"
	root.size=Vector2i(1280,720)
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	if fast: press("Fast")
	for t: int in MARKS:
		while g.fields.tick<t:
			frame(mini(4,t-g.fields.tick)*250000 if fast else 1000000)
			check(not g.coordinator.last_error and not g.coordinator.runner.status().error,"advance")
		check(g.fields.tick==t,"tick")
		if t==20 and args[0]=="rain":
			press("rain")
			aim(point(-20,-10))
			commit("rain",g.session.snapshot())
		if reading:
			var before: Dictionary=g.session.snapshot()
			if t%3==0: press("Pause")
			press("help")
			press("large")
			press("reduced")
			press("close")
			press("camera")
			press("left" if t%2 else "right")
			press("home")
			press("close")
			for v: Dictionary in before.world.villagers:
				if g.hud.hit(person(v.id))!="": continue
				aim(person(v.id))
				if not g.hud.hits.has("why"):
					g.cancel_mode()
					continue
				for key in (["why","beliefs"] if t%2 else ["beliefs","why"]):
					press(key)
					if g.hud.pages>1: press("more")
					print("READ ",t," ",key," ",g.selection.selected_id()," ",g.hud.page)
					press("back")
				press("close")
				break
			if t%3==0: press(args[2])
			check(g.session.snapshot()==before,"inspection changed authority")
		var d: Dictionary=g.session.snapshot()
		var store:=Job.Continuous.new("development")
		var raw:=Save.Codec.new().encode(store.make_envelope(d)).to_utf8_buffer().size()
		report()
		var clone:=Island.Session.new()
		check(clone.restore_candidate(d) and clone.advance_time(12),"restore")
		print("PROOF ",t," ",raw," ",d.world.entity_next," ",d.world.spell.divine.reserve," ",digest(d.world.memories)," ",digest(d.world.villagers)," ",digest(d.world.spell.jobs)," ",digest(clone.snapshot()))
	print("MATCH_OK ",args," ",checks)
	quit()
