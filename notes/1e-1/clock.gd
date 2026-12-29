extends "res://preview/discovery_capture.gd"
var reject := false
var attempts := 0

func step_one(n: int) -> bool:
	assert(n==1)
	attempts+=1
	return not reject and g.session.advance_time(n)

func balance(expected: int) -> void:
	var state: Dictionary=g.coordinator.runner.status()
	var actual: int=g.fields.tick*1000000+roundi(state.pending_ticks*1000000)
	print("BALANCE ",g.name," ",state.speed," ",actual," expected=",expected," tick=",g.fields.tick," attempts=",attempts)
	check(actual==expected and g.play_clock.requested_us==expected,"lost or duplicated credit")

func speed(value: String) -> void:
	if g.has_method("action"): press(value)
	else: g.set_speed(value)

func run() -> void:
	root.size=Vector2i(1280,720)
	for scene in [preload("res://preview/sacred_focus.tscn"),Play]:
		now=0
		attempts=0
		g=scene.instantiate()
		root.add_child(g)
		current_scene=g
		g.set_process(false)
		g.play_clock=g.PlayClock.new(func():return now)
		g.coordinator.runner._advance=step_one
		now+=250000
		speed("Fast")
		frame(250000)
		balance(1250000)
		speed("Pause")
		frame(250000)
		balance(1250000)
		speed("1x")
		now+=100000
		g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		frame(1250000)
		g.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		frame(210000000)
		balance(1350000)
		g.notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		frame(9000000)
		balance(10350000)
		check(g.fields.tick==5 and attempts==5,"cap")
		speed("Pause")
		frame(1000000)
		speed("Fast")
		speed("1x")
		check(g.fields.tick==5,"queued controls never drain")
		frame(0)
		reject=true
		frame(0)
		check(g.fields.tick==9 and g.coordinator.runner.status().speed=="Pause","rejected")
		balance(10350000)
		reject=false
		speed("1x")
		frame(0)
		check(g.fields.tick==10 and attempts==11,"one retry")
		balance(10350000)
		if g.has_method("action"):
			press("rain")
			now+=150000
			aim(point(-20,-10))
			var quote: Dictionary=g.pending.duplicate(true)
			check(g.held=="1x" and quote.power=="rain","hold")
			frame(1000000)
			check(g.pending==quote,"preserve preview")
			press("cancel")
			check(g.coordinator.runner.status().speed=="1x","restore")
			balance(10500000)
			press("Fast")
			now+=50000
			press("rain")
			aim(point(-20,-10))
			aim(point(-31,0))
			check(not g.held and not g.pending and g.coordinator.runner.status().speed=="Fast","invalid releases hold")
			aim(point(-20,-10))
			press("Pause")
			key(KEY_ESCAPE)
			frame(1000000)
			check(not g.held and g.coordinator.runner.status().speed=="Pause","manual pause wins")
			balance(10700000)
			press("rain")
			aim(point(-20,-10))
			var before: Dictionary=g.session.snapshot()
			var at:=button("confirm")
			touch(at,true)
			g.notification(Node.NOTIFICATION_WM_SIZE_CHANGED)
			touch(at,false)
			check(not g.pending and g.session.snapshot()==before,"resize rejects queued release")
			press("1x")
			press("rain")
			aim(point(-20,-10))
			g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
			frame(5000000)
			g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
			check(not g.pending and g.coordinator.runner.status().speed=="1x","focus cancels hold")
			balance(10700000)
			press("rain")
			aim(point(-20,-10))
			now+=125000
			press("confirm")
			check(g.coordinator.runner.status().speed=="1x","confirm resumes")
			frame(50000)
			balance(10750000)
		g.free()
	print("PORT_CLOCK_OK ",checks)
	quit()
