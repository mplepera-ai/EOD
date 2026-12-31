extends "res://preview/discovery_capture.gd"
const Island=preload("res://app/gameplay/starting_island.gd")
const Job=preload("res://app/gameplay/checkpoint_job.gd")

func select_actor(id: int) -> void:
	g.cluster=[id]
	g.inspect_entity(id)
	g.rebuild()
	layout()

func card() -> Array:
	return [g.inspection_card(),g._links,g.hud.captions,g.hud.paint.filter(func(op):return op[0]=="text").map(func(op):return op[2])].duplicate(true)

func run() -> void:
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	await process_frame
	await process_frame
	g.rebuild()
	press("Pause")
	advance(24)
	var quiet: Dictionary=g.session.snapshot()
	select_actor(26)
	press("close")
	select_actor(15)
	var direct:=card()
	print("QUIET ",JSON.stringify(direct))
	check("Saw wilting crops at West Ridge." in direct[0].copy,"direct after neighbor")
	for i in 3:
		for link in ["why","beliefs"]:
			press(link)
			press("back")
			check(card()==direct,"return "+link)
	var rain:=Island.create(true,true,true,true,true,true)
	check(rain.awaken("village") and rain.advance_time(20),"start second world")
	check(rain.cast_power(rain.preview_power("rain",0)).ok and rain.advance_time(4),"second world")
	var wet: Dictionary=rain.snapshot()
	check(wet!=quiet and Job.write("village",wet).ok,"write different world")
	press("why")
	var old=g.book
	key(KEY_F8)
	check(g.busy,"pending replacement")
	await finish_worker()
	check(g.fields.tick==24 and g.session.snapshot()==wet and g.book!=old,"different world at same tick")
	check(not g.reading and not g.trail and not g.details and not g._links,"no previous selection")
	select_actor(15)
	var first:=card()
	print("RAIN ",JSON.stringify(first))
	check(first!=direct and "Saw wilting" not in first[0].copy,"stale observation")
	for link in ["why","beliefs"]:
		press(link)
		press("back")
		check(first==card(),"replacement return "+link)
	press("close")
	check(Job.write("village",quiet).ok,"restore original fixture")
	key(KEY_F8)
	await finish_worker()
	select_actor(15)
	check(g.session.snapshot()==quiet and card()==direct,"quiet recovered exactly")
	print("REPLACEMENT_OK ",checks)
	quit()
