extends SceneTree
const Island=preload("res://app/gameplay/starting_island.gd")
func _initialize() -> void:
	var args:=OS.get_cmdline_user_args()
	var s:=Island.create(true,true,true,true,args[0]=="focus")
	assert(s.awaken(args[0]) and s.advance_time(20))
	if args[1]=="rain20": assert(s.cast_power(s.preview_power("rain",0)).ok)
	for mark in [600,1800]:
		assert(s.advance_time(mark-1-s.snapshot().world.tick))
		Engine.set_meta("qa",{})
		assert(s.advance_time(1))
		print("READS ",mark," ",JSON.stringify(Engine.get_meta("qa")))
		Engine.remove_meta("qa")
	print("READS_OK")
	quit()
