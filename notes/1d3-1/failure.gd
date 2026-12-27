extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
class Refusal extends Island.Session:
	var stones := 0
	func register_world_object(fields: Dictionary) -> int:
		stones+=1
		return 0 if stones==2 else super.register_world_object(fields)

func _initialize() -> void:
	var fault := Refusal.new(910003)
	assert(Island._build(fault,true,true,true,true,true)==null and fault.stones==2)
	var retry := Island.create(true,true,true,true,true)
	var clean := Island.create(true,true,true,true,true)
	assert(retry.awaken("focus") and clean.awaken("focus"))
	assert(retry.advance_time(2) and clean.advance_time(2) and retry.snapshot()==clean.snapshot())
	print("REFUSAL_OK failed stone 2, no publication, clean retry")
	quit()
