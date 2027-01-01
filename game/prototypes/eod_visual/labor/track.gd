extends RefCounted
## V1 interval end ticks 25..28 and 57..66. Distances are in centimetres
## on ordered polylines. These two excerpts are straight, including the
## extra waypoints at 59 and 63, so their stations can be rigidly reoriented.
const Trace = preload("motion.json")
var offsets := PackedFloat64Array([0.0])
var length := 0.0

func _init(loaded: bool) -> void:
	var intervals: Array = Trace.data["loaded_walk" if loaded else "walk"]
	for path: Array in intervals:
		for j in range(1,path.size()):
			var a := Vector2(path[j-1][0],path[j-1][1])
			var b := Vector2(path[j][0],path[j][1])
			length += a.distance_to(b)*0.01
		offsets.append(length)

func at(seconds: float) -> float:
	var t := clampf(seconds,0,offsets.size()-1)
	var tick := mini(floori(t),offsets.size()-2)
	return lerpf(offsets[tick],offsets[tick+1],t-tick)
