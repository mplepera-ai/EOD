extends RefCounted
## Local recipes only. The home reads the original cumulative B3 rows.
const HOME := 501
const SHED := 502

static func cottage(fixture: Dictionary) -> Dictionary:
	var stages := []
	for row: Array in fixture.home.stages:
		stages.append({"name": row[0], "installed": int(row[1]), "labor": int(row[2])})
	if OS.is_debug_build():
		var final_stage: Dictionary = stages.back()
		var required_timber := int(fixture.home.required_timber)
		assert(final_stage.installed == required_timber)
		var required_work := int(fixture.home.required_work)
		assert(final_stage.labor == required_work)
	return {"name": "Cottage", "need": "shelter", "owner": int(fixture.household.id),
		"units": int(fixture.home.added_shelter), "priority": 1, "stages": stages,
		"radius": Vector2i(3, 3), "center": Vector2i(int(fixture.home.pos[0]), int(fixture.home.pos[1])),
		"work": Vector2i(400, 400)}

static func stockpile() -> Dictionary:
	return {"name": "Stockpile shed", "need": "storage", "owner": 102,
		"units": 3, "priority": 2, "radius": Vector2i(2, 2), "center": Vector2i(800, 400),
		"work": Vector2i(625, 400), "stages": [
			{"name": "footprint", "installed": 0, "labor": 0},
			{"name": "posts", "installed": 2, "labor": 1},
			{"name": "canopy", "installed": 3, "labor": 2},
			{"name": "open", "installed": 3, "labor": 3}]}

static func installment(stages: Array, index: int) -> int:
	var row: Dictionary = stages[index]
	var next: Dictionary = stages[index + 1]
	assert(next.labor == row.labor + 1 and next.installed >= row.installed)
	return next.installed - row.installed
