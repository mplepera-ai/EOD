extends SceneTree
## Stale, duplicate, wrong-type, cooldown and reserve boundaries through the real WorldSession.
const Island = preload("res://app/gameplay/starting_island.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
var rows := []
func dg(s) -> String: return Codec.new().encode(s.snapshot()).sha256_text()
func expect_reject(s, label: String, cmd: Variant) -> void:
	var before := dg(s)
	var r: Dictionary = s.cast_power(cmd)
	rows.append([label, not r.ok and dg(s) == before, r.get("error", "")])
func _initialize() -> void:
	var s = Island.create(true)
	assert(s.awaken("powers"))
	assert(s.advance_time(10))
	var q: Dictionary = s.preview_power("rain", 0)
	var r: Dictionary = s.cast_power(q)
	rows.append(["rain accepted", r.ok, s.snapshot().world.spell.divine.reserve])
	expect_reject(s, "duplicate same quote", q)
	var g: Dictionary = s.preview_power("growth", 0)
	assert(s.advance_time(1))
	expect_reject(s, "stale growth quote after a tick", g)
	expect_reject(s, "rain cooldown (5 left)", s.preview_power("rain", 1))
	rows.append(["preview float plot", s.preview_power("rain", 1.0).has("error"), s.preview_power("rain", 1.0).get("error", "")])
	rows.append(["preview bool plot", s.preview_power("rain", true).has("error"), s.preview_power("rain", true).get("error", "")])
	rows.append(["preview string plot", s.preview_power("rain", "1").has("error"), s.preview_power("rain", "1").get("error", "")])
	rows.append(["preview heal float id", s.preview_power("heal", 4.0).has("error"), s.preview_power("heal", 4.0).get("error", "")])
	var forged: Dictionary = s.preview_power("sign", {"x_cm": 100, "z_cm": 100})
	forged.cost = 0
	expect_reject(s, "forged zero-cost sign", forged)
	var forged2: Dictionary = s.preview_power("sign", {"x_cm": 100, "z_cm": 100})
	forged2.serial = 99
	expect_reject(s, "forged serial", forged2)
	var f3: Dictionary = s.preview_power("sign", {"x_cm": 100.0, "z_cm": 100})
	rows.append(["sign float x", f3.has("error"), f3.get("error", "")])
	# spend to zero
	var sign1: Dictionary = s.cast_power(s.preview_power("sign", {"x_cm": 100, "z_cm": 100}))
	assert(s.advance_time(4))
	var sign2: Dictionary = s.cast_power(s.preview_power("sign", {"x_cm": -100, "z_cm": 100}))
	assert(s.advance_time(4))
	var sign3: Dictionary = s.cast_power(s.preview_power("sign", {"x_cm": 300, "z_cm": 100}))
	var empty: Dictionary = s.preview_power("sign", {"x_cm": 500, "z_cm": 100})
	rows.append(["three signs then empty", sign1.ok and sign2.ok and sign3.ok and empty.get("error", "") == "Not enough reserve", s.snapshot().world.spell.divine.reserve])
	expect_reject(s, "non-dictionary command", 7)
	expect_reject(s, "command with Object value", {"power": "sign", "target": Node.new()})
	var bad := 0
	for row in rows:
		print("PW ", JSON.stringify(row))
		if not row[1]: bad += 1
	print("PW_DONE failed_expectations=", bad)
	quit(0)
