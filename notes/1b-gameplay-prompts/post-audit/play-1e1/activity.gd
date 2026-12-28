extends "res://preview/discovery_capture.gd"
const View = preload("res://presentation/read_models/inspection_view_builder.gd")
const Jobs = preload("res://simulation/humans/settlement_routine.gd")

func run() -> void:
	root.size=Vector2i(1280,720)
	for rain in [true,false]:
		now=0
		g=Play.instantiate()
		root.add_child(g)
		current_scene=g
		g.set_process(false)
		g.play_clock=g.PlayClock.new(func():return now)
		var prev := {}
		for t in range(121):
			if t>0: frame(1000000)
			check(g.fields.tick==t,"tick")
			if rain and t==20:
				press("rain")
				aim(point(-20,-10))
				commit("rain",g.session.snapshot())
			var s: Dictionary=g.session.snapshot()
			var roster: Array=g.coordinator.display().world.villagers
			check(roster.size()==40,"villagers")
			var map: Dictionary=g.world.pool().mapping()
			var result := []
			for v: Dictionary in roster:
				var pos: Vector3=instance_from_id(map[v.id]).position
				var here := Vector2(pos.x,pos.z)
				var moved: bool=here.distance_to(prev.get(v.id,here))>0.01
				prev[v.id]=here
				var label := View.activity(s,v)
				result.append([v.id,moved,label,Jobs.on_lane(v.name_seed)])
			print("ACT ",int(rain)," ",t," ",JSON.stringify(result))
		g.free()
	print("ACTIVITY_OK")
	quit()
