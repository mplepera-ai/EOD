extends RefCounted
## Convert detached Village Life reservations to ordered motion requests.
## Keep turns, pickup and destination. Do not copy a deadline as a speed.
const Daily = preload("res://simulation/humans/daily_life.gd")
const Field = preload("res://simulation/humans/field_response.gd")
const Focus = preload("res://simulation/humans/sacred_focus.gd")
const Config = preload("res://simulation/humans/human_config.gd")
const POND = Vector2i(Field.POND[0], Field.POND[1])

static func point(p: Dictionary) -> Vector2i:
	return Vector2i(p.x_cm, p.z_cm)

static func request(j: Dictionary, arrival: int, effect: int, finish: int, path: Array) -> Dictionary:
	var out: Array[Vector2i] = []
	var back: Array[Vector2i] = []
	for i in range(1, finish + 1):
		if path[i] == path[i - 1]:
			continue
		if i <= arrival:
			out.append(path[i])
		elif i > effect:
			back.append(path[i])
	# The cloth goes to the short end of the table. Approach from the
	# aisle, not through its corner. Leave 32.5 cm beyond the tabletop.
	if j.action == "set_table":
		var goal := Vector2i(j.goal[0], j.goal[1] - signi(j.goal[1]) * 20)
		out.pop_back()
		out.append(Vector2i(out.back().x, goal.y))
		out.append(goal)
		back = out.slice(0, -1)
		back.reverse()
		back.append(path[0])
	return {
		"actor":j.actor, "decision":j.decision, "action":j.action, "start":j.start,
		"end":j.start + Config.CADENCE, "home":path[0], "out":out, "back":back,
		"partner":j.target if j.action == "socialize" else 0,
		"urgent":j.action in ["fetch_water", "tend_crops"],
		"hold":effect - arrival, "blocked":j.phase == "blocked"
	}

static func starts(w: Dictionary) -> Array:
	var requests := []
	for j: Dictionary in w.spell.jobs:
		if j.start != w.tick:
			continue
		var path := []
		for t in range(j.start, j.finish + 1):
			path.append(point(Daily.waypoint(j, t)))
		requests.append(request(j, j.arrival-j.start, j.effect-j.start, j.finish-j.start, path))
	for j: Dictionary in w.spell.response.trips:
		if j.start != w.tick:
			continue
		var path := []
		for age in range(Field.CADENCE + 1):
			path.append(point(Field.waypoint(j, age, 0)))
		# The carrier reaches the plot one tick before delivery. Preserve
		# the first return bend (age 11) on the way back to the row.
		var duration := Field.DELIVERY - 1 if j.action == "fetch_water" else Field.TEND
		requests.append(request(j, duration, duration + 1, Field.CADENCE, path))
	var group: Dictionary = w.spell.sacred.pending
	if not group.is_empty() and group.start == w.tick:
		for index in group.people.size():
			var row: Dictionary = group.people[index]
			var path := []
			for age in range(Config.CADENCE + 1):
				path.append(point(Focus.waypoint(row, index, age, group.site)))
			var j := {"actor":row.id, "decision":row.decision, "action":group.action,
				"start":group.start, "phase":group.phase}
			requests.append(request(j, 6, 8, Config.CADENCE, path))
	return requests

static func obstacles(w: Dictionary) -> Array:
	var result := []
	for site: Dictionary in w.spatial.sites:
		if site.site_type == "eat":
			# Actual slab is 135 x 375 cm, plus 25 cm clearance per side.
			var center := Vector2i(site.center_x_cm, site.center_z_cm)
			result.append({"table":center})
	for obj: Dictionary in w.spatial.objects:
		if obj.object_type == "stone":
			var p := Field.Spell.Targets.find(w.spatial.presences, obj.entity_id)
			result.append({"stone":point(p), "id":obj.entity_id})
	return result

# Check the swept segment, including intersections between two ticks.
static func obstruction(a: Vector2i, b: Vector2i, obstacles: Array) -> String:
	for obstacle: Dictionary in obstacles:
		if obstacle.has("table"):
			# Separating axes of an axis-aligned rectangle and a segment.
			var center: Vector2i = obstacle.table
			var half := Vector2i(93, 213)
			var d := b - a
			var v := center - a
			if a.min(b).x <= center.x + half.x and a.max(b).x >= center.x - half.x \
					and a.min(b).y <= center.y + half.y and a.max(b).y >= center.y - half.y \
					and absi(v.x*d.y - v.y*d.x) <= half.x*absi(d.y) + half.y*absi(d.x):
				return "meal table"
		else:
			var stone: Vector2i = obstacle.stone
			var d := b - a
			var v := stone - a
			var length_sq := d.length_squared()
			var along := v.x * d.x + v.y * d.y
			var cross := v.x * d.y - v.y * d.x
			var inside := v.length_squared() <= 135 * 135 if along <= 0 else (
				(b-stone).length_squared() <= 135 * 135 if along >= length_sq
				else cross * cross <= 135 * 135 * length_sq)
			if inside:
				return "stone %d" % obstacle.id
	return ""
