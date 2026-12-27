extends RefCounted
## Provisional Document 24 constants; balance changes require explicit review.
const CADENCE: int = 12
const DRIFT: Dictionary = {"hunger_bps": 220, "energy_bps": 160, "social_bps": 25}
const TICKS_PER_YEAR: int = 288 * 360

static func band(value: int) -> String:
	if value < 2500: return "low"
	if value < 5000: return "moderate"
	if value < 7500: return "high"
	return "critical"

static func life_stage(age: int) -> String:
	if age < 4 * TICKS_PER_YEAR: return "young_child"
	if age < 13 * TICKS_PER_YEAR: return "child"
	if age < 18 * TICKS_PER_YEAR: return "adolescent"
	if age < 60 * TICKS_PER_YEAR: return "adult"
	return "elder"
