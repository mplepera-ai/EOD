extends RefCounted
## Provisional Document 24 constants; balance changes require explicit review.
const CADENCE: int = 12
const DRIFT: Dictionary = {"hunger_bps": 220, "energy_bps": 160, "social_bps": 25}
const TICKS_PER_YEAR: int = 288 * 360

static func band(value: int) -> String:
	match band_index(value):
		0: return "low"
		1: return "moderate"
		2: return "high"
		_: return "critical"

static func band_index(value: int) -> int:
	if value < 2500: return 0
	if value < 5000: return 1
	if value < 7500: return 2
	return 3

static func crosses_band(old_value: int, new_value: int) -> bool:
	return band_index(old_value) != band_index(new_value)

static func life_stage(age: int) -> String:
	if age < 4 * TICKS_PER_YEAR: return "young_child"
	if age < 13 * TICKS_PER_YEAR: return "child"
	if age < 18 * TICKS_PER_YEAR: return "adolescent"
	if age < 60 * TICKS_PER_YEAR: return "adult"
	return "elder"
