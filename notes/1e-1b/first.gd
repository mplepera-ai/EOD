extends "res://preview/discovery_capture.gd"
const Job=preload("res://app/gameplay/checkpoint_job.gd")
func run() -> void:
	g=load("res://preview/village_life.tscn").instantiate()
	root.add_child(g)
	current_scene=g
	g.set_process(false)
	g.play_clock=g.PlayClock.new(func():return now)
	var j: Dictionary=g.work.filter(func(x):return x.action=="set_table")[0]
	print("CHOICE ",j," ",g.session.event(j.decision).facts.input.needs)
	for t in range(1,j.effect+1):
		frame(1000000)
		check(g.fields.tick==t,"step")
		var proxy:=instance_from_id(g.world.pool().mapping()[j.actor]) as Node3D
		print("WORK ",t," ",proxy.position," ",proxy.rotation)
		if t==j.arrival+1: await shot("first")
	var d: Dictionary=g.session.snapshot()
	check(d.world.spell.daily.ready.has(str(j.site)),"extra place")
	check(Job.write("village",d).ok,"write")
	var reloaded:=Job.read("village")
	check(reloaded.ok and reloaded.session.snapshot()==d,"read")
	check(reloaded.session.advance_time(20) and g.session.advance_time(20) and reloaded.session.snapshot()==g.session.snapshot(),"continue")
	print("FIRST_OK ",checks)
	quit()
