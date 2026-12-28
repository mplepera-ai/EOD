extends SceneTree
const Play=preload("res://preview/sacred_focus.tscn")
const Dry=preload("res://preview/drought_silence.tscn")
const Clock=preload("res://app/gameplay/play_clock.gd")
var now:=0
var game:Node
var due:=0
var fail:=false

func _initialize() -> void:
	call_deferred("run")

func advance(n:int) -> bool:
	assert(n==1)
	if fail:
		now+=130000
		due+=130000
		return false
	return game.session.advance_time(n)

func check(label:String) -> void:
	var status:Dictionary=game.coordinator.runner.status()
	var credited:int=game.fields.tick*1000000+roundi(status.pending_ticks*1000000)
	print("CLOCK ",label," now=",now," active=",game.play_clock.active_us," paused=",game.play_clock.paused_us," suspended=",game.play_clock.inactive_us," requested=",due," credited=",credited," tick=",game.fields.tick," debt=",status.pending_ticks," rate=",status.speed," error=",status.error)
	assert(due==credited and game.play_clock.requested_us==due)

func frame(us:int,rate:int=1) -> void:
	var before:int=game.fields.tick
	now+=us
	due+=us*rate
	game._process(0.001)
	assert(game.fields.tick-before<=4)

func run() -> void:
	for scene in [Play,Dry]:
		now=0
		due=0
		game=scene.instantiate()
		root.add_child(game)
		game.set_process(false)
		game.play_clock=Clock.new(func():return now)
		game.coordinator.runner._advance=advance
		for i in 16: frame(250000)
		check("delays")
		assert(game.fields.tick==4)
		for i in 100: frame(10000)
		for i in 10:
			frame(333333)
			frame(66667)
		check("regular_alternating")
		frame(13200000)
		check("stall")
		assert(game.coordinator.runner.status().catching_up and "Catching up" in game.time_controls.status_text())
		now+=100000
		due+=100000
		game.set_speed("Fast")
		now+=125000
		due+=500000
		game.set_speed("Pause")
		var paused:int=game.fields.tick
		frame(40000000,0)
		assert(game.fields.tick==paused)
		check("mixed")
		game.set_speed("1x")
		now+=100000
		due+=100000
		game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		frame(2000000,0)
		game._notification(Node.NOTIFICATION_APPLICATION_PAUSED)
		game._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		frame(240000000,0)
		assert(game.fields.tick==paused)
		game._notification(Node.NOTIFICATION_APPLICATION_RESUMED)
		check("suspended")
		for i in 3: frame(0)
		check("drain")
		assert(not game.coordinator.runner.status().catching_up)
		now-=1000000
		frame(0)
		now+=1000000
		frame(0)
		assert(game.play_clock.reversals==1)
		check("reverse")
		fail=true
		frame(200000)
		check("reject")
		assert(game.coordinator.runner.status().speed=="Pause" and not game.coordinator.runner.status().error.is_empty())
		frame(1000000,0)
		fail=false
		game.set_speed("1x")
		frame(0)
		check("retry")
		assert(game.coordinator.runner.status().error=="")
		game.free()
	print("CLOCK_OK")
	quit()
