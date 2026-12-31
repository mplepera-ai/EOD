extends RefCounted
## B5 study in integer cm. Each local parcel cell is 40 cm square with
## its lower corner relative to CENTER. Never place anything on site 65.
const CENTER := Vector2i(-3400, 160)
const CAIRN := Vector2i(-3400, -600)
const RACK := Vector2i(-2540, -70)
const DROP := Vector2i(-2770, -70)
const BAY := Vector2i(-2890, -70)
const HOME := Vector2i(-2360, 160)
const AISLE := Rect2i(-3840, 80, 1080, 160)
const EXITS := [Vector2i(-12, 0), Vector2i(16, 0)]
const DOOR := Vector2i(26, 7)
const POSTS := [-3740, -3515, -3285, -3060]
const SEATS := [-3630, -3400, -3170]

static func parcel(blocked: bool) -> Dictionary:
	var occupied := []
	# Conservative 400 cm exclusion including the half diagonal of each cell.
	for x in range(-11, 11):
		for z in range(-30, -8):
			var cell := Vector2i(x, z)
			var mid := CENTER + cell * 40 + Vector2i(20, 20)
			if mid.distance_squared_to(CAIRN) <= 429 * 429: occupied.append(cell)
	if blocked: occupied.append(EXITS[1])
	return {"bounds": Rect2i(-18, -32, 55, 46), "service": EXITS + [DOOR],
		"occupied": occupied, "plots": {}, "paths": {}}

static func area(hall: bool) -> Dictionary:
	var plots := []
	var paths := []
	if hall:
		# Reserve a through path as well as both wings. The extra 20 cm
		# on each side contains the whole 760 cm roof within the parcel.
		for x in range(-11, 16):
			for z in range(-6, 6):
				if z >= -2 and z < 2: paths.append(Vector2i(x, z))
				elif x >= -10 and x < 10: plots.append(Vector2i(x, z))
	else:
		for x in range(22, 30):
			for z in range(-4, 4): plots.append(Vector2i(x, z))
		for z in range(4, 7): paths.append(Vector2i(26, z))
	return {"plots": plots, "paths": paths}

static func layout_safe() -> bool:
	# The visitor aisle (including the central turning circle) remains free
	# even with six 45 cm visitor disks. Only the two outer rows have posts.
	for x: int in SEATS:
		for z: int in [25, 295]:
			var seat := Vector2i(x, z)
			if AISLE.grow(45).has_point(seat): return false
			for px: int in POSTS:
				for pz: int in [-40, 360]:
					if seat.distance_squared_to(Vector2i(px, pz)) < 60 * 60: return false
	# Nearest edges of roof, stock bay and carrier swept volume to the stones.
	return -80 - CAIRN.y > 400 and BAY.y - 60 - CAIRN.y > 400 and RACK.y - 60 - CAIRN.y > 400

static func route_safe(pos: Vector2i) -> bool:
	# Straight approach between store and work stands, including laden turns.
	return pos.y == RACK.y and pos.x >= DROP.x and pos.x <= HOME.x \
		and not AISLE.grow(60).has_point(pos) and pos.distance_squared_to(CAIRN) > 460 * 460
