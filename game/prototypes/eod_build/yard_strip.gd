extends "res://prototypes/eod_build/receipt_strip.gd"
## Two project cards, one shared count. Inspection is detached from dispatch.
const Plans = preload("res://prototypes/eod_build/building_plans.gd")
const TITLES := {"six": "Six logs ready", "late": "One late log", "partial": "Work paused",
	"repair": "Repair the shed", "cancel": "Recover the frame"}
var profile: String
var targets := {}

func update_yard(s: Dictionary, scenario: String, stopped: bool, end: bool, opened: bool) -> void:
	state = s
	profile = scenario
	paused = stopped
	finished = end
	inspect = opened
	queue_redraw()

func _project(x: float, id: int) -> void:
	var plan: Dictionary = state.plans[id]
	var p: Dictionary = state.cards.get(id, {})
	_box(Rect2(x, 20, 373, 108), INK, 15)
	var tone := GOLD if id == Plans.HOME else CYAN
	_text(x + 21, 51, plan.name, 22, CREAM, true)
	_text(x + 279, 49, "PLOT %s" % id, 15, tone, true)
	var label := "Needs a site"
	if not p.is_empty():
		label = p.stage.capitalize()
		if p.damaged: label = "Under repair" if p.active else "Needs repair"
		elif state.receipt.get("facts", {}).get("deferred") == id: label = "Waiting for the sixth log"
		elif p.units: label = "Household 101 is home" if id == Plans.HOME else "%d of %d spaces filled" % [state.stored.size(), p.units]
		elif p.reason == "salvage": label = "Cancelled   ·   Recovering timber"
		elif p.reason == "paused": label += "   ·   Paused"
		elif p.missing: label += "   ·   Short by %d" % p.missing
		elif p.active: label += "   ·   In progress"
		elif p.reason == "ready": label += "   ·   Ready"
	_text(x + 21, 79, label, 18, tone, true)
	var required: int = plan.stages.back().installed
	var count: int = p.get("used", []).size()
	for j: int in required:
		var width := 111.0 / required
		_box(Rect2(x + 21 + width * j, 99, width - 4, 8), tone if j < count else Color("527067"), 3)
	_text(x + 143, 109, "%d / %d logs" % [count, required], 16, SOFT)
	_text(x + 248, 109, "%d work" % p.get("labor", 0), 16, SOFT)

func _story() -> Array:
	var b: Dictionary = state.balance
	if finished:
		if state.paused: return ["The frame can wait", "Two logs installed. Four still in the yard under claim."]
		if b.shelter: return ["One household sheltered", "The shed needs three more logs. Its plot stays clear."]
		if profile == "cancel": return ["The salvaged log is in the shed", "301-1 was reused. One cut joint was lost during teardown."]
		if profile == "repair": return ["Storage restored", "302-1 replaced a broken beam. Two logs are under cover."]
		return ["Three logs under cover", "The cottage needs three more logs to shelter household 101."]
	if state.receipt.is_empty(): return ["Two needs, one yard", "A home needs six logs. A stockpile shed needs three."]
	var e: Dictionary = state.receipt
	var f: Dictionary = e.facts
	var site: String = state.plans[f.site].name
	var logs := "  +  ".join(f.logs)
	match f.cause:
		"shelter_shortfall": return ["One shelter place needed", "Household 101 proposes a cottage on plot 501."]
		"storage_shortfall": return ["Dry storage needed", "The shed can protect three logs once it opens."]
		"access_clear": return [site + " plot reserved", "Footprint and entrance clear. The service lane stays open."]
		"need_priority":
			if state.cards[Plans.HOME].stage == "cancelled":
				return ["The shed gets the next load", "Three logs set aside, including recovered log 301-1."]
			return [site + " goes first", "%d logs set aside. Carriers may take two at a time." % f.logs.size()]
		"shortage": return ["The shed goes first", "Five available. Worker 201 still holds the sixth log."]
		"last_load": return ["The last log arrives", "Worker 201 delivered 302-3. Three logs are already claimed."]
		"install": return [site + "   ·   " + f.stage.capitalize(), "Builder 202 installed " + logs + "   ·   1 work"]
		"commission": return [site + " in service", "Worker 202 checked the entrance. No extra timber was used."]
		"maintenance": return ["A repair takes priority", "One replacement log is set aside. Storage is suspended."]
		"broken_beam": return ["A beam broke", "301-3 is a recorded loss. The shed needs a replacement."]
		"repair": return ["The shed is sound again", "Builder 202 fitted " + logs + "   ·   1 work"]
		"project_withdrawn": return ["Dismantling the frame", "301-1 can be reused. 301-2 was cut and cannot be recovered."]
		"store": return ["Bring the spare logs inside", "Worker 202 will move the remaining timber under cover."]
		"approach": return ["Worker 202 returns for timber", "The next load stays reserved until pickup."]
		"laden": return ["Worker 202 is carrying timber", logs + "   ·   " + ("To the yard" if f.job == "salvage" else "To the " + site.to_lower())]
		"salvage_deliver": return ["Recovered timber returned", "The cottage plot is clear. " + logs + " can be used again."]
		"store_deliver": return ["Timber stored", logs + "   ·   Under cover in plot 502"]
	if e.event_type == "building.pickup": return ["Worker 202 picked up timber", logs + "   ·   In hand"]
	if e.event_type == "building.deliver": return [site + " delivery", logs + "   ·   Ready for the builder"]
	return [site, f.cause.capitalize()]

func _where(id: String) -> String:
	if id in state.incoming: return "With carrier 201"
	if id in state.cargo: return "With builder 202"
	if id in state.yard: return "Claimed in yard" if id in state.job.get("held", []) else "Available in yard"
	if id in state.stored: return "In shed storage"
	if id in state.lost: return "Recorded loss"
	for p: Dictionary in state.projects.values():
		if id in p.stock: return "At plot %s" % p.site
		if id in p.used: return "Built into %s" % p.site
	return "Unknown"

func _inventory(w: float, h: float) -> void:
	var x := w / 2 - 207
	var y := (h - 348) / 2
	_box(Rect2(x, y, 414, 348), INK, 16)
	_text(x + 24, y + 40, "Timber ledger", 24, CREAM, true)
	_text(x + 24, y + 69, "Log ID", 16, GOLD, true)
	_text(x + 155, y + 69, "Current location", 16, GOLD, true)
	for i: int in 6:
		var id := "%d-%d" % [301 if i < 3 else 302, i % 3 + 1]
		var line := y + 101 + i * 33
		_text(x + 24, line, id, 18, CYAN, true)
		_text(x + 155, line, _where(id), 18)
	draw_line(Vector2(x + 24, y + 286), Vector2(x + 390, y + 286), Color("53786b"), 1.5)
	_text(x + 24, y + 320, "Work spent    %d" % state.labor, 17, SOFT)
	_text(x + 213, y + 320, "Shelter gap    %d" % state.balance.shortfall, 17, SOFT)

func _draw() -> void:
	if state.is_empty(): return
	var factor := minf(size.x / 1280.0, size.y / 720.0)
	if factor <= 0: return
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * factor)
	var w := size.x / factor
	var h := size.y / factor
	var mid := w / 2
	_project(22, Plans.HOME)
	_project(w - 395, Plans.SHED)
	_box(Rect2(mid - 192, 20, 384, 108), INK, 15)
	_text(mid, 50, "B4    /    SHARED TIMBER", 16, GOLD, true, true)
	for i: int in 2:
		var key := "six" if i == 0 else "late"
		var at := Rect2(mid - 178 + 180 * i, 66, 175, 48)
		var selected := key == profile
		_box(at, CYAN if selected else Color("35544c"), 10)
		_text(at.get_center().x, 96, str(i + 1) + "   " + TITLES[key], 17, INK if selected else CREAM, true, true)
		targets[key] = Rect2(at.position * factor, at.size * factor)
	var y := h - 151
	_box(Rect2(22, y, w - 44, 129), INK, 16)
	var info := _story()
	var header := "SCRIPTED CREW   /   %s    /    RECEIPT %02d" % [TITLES[profile].to_upper(), state.tick]
	_text(47, y + 31, header, 15, GOLD, true)
	_text(47, y + 71, info[0], 28, CREAM, true)
	_text(47, y + 105, info[1], 17, SOFT)
	var start := w - 640
	draw_line(Vector2(start, y + 17), Vector2(start, y + 111), Color("42665c"), 1.5)
	var b: Dictionary = state.balance
	var amounts := [b.yard, b.cargo + b.incoming, b.staged, b.installed, b.stored, b.lost]
	for i: int in 6:
		var x := start + 51 + i * 102
		_text(x, y + 45, ["Yard", "Carried", "At site", "Built in", "Stored", "Lost"][i], 16, SOFT, false, true)
		_text(x, y + 88, str(amounts[i]), 29, CYAN if i == 4 else (GOLD if i == 3 else CREAM), true, true)
	var buttons := [["inspect", "I   Close" if inspect else "I   Inspect"], ["pause", "Space   Play" if paused else "Space   Pause"], ["reset", "R   Replay"]]
	var right := w - 22
	for i: int in [2, 1, 0]:
		var key: String = buttons[i][0]
		if key == "pause" and finished:
			targets.erase(key)
			continue
		var width := 146 if i == 1 else 114
		var rect := Rect2(right - width, y - 48, width, 38)
		_box(rect, INK, 10)
		_text(rect.get_center().x, y - 23, buttons[i][1], 16, CYAN if i == 0 else CREAM, true, true)
		targets[key] = Rect2(rect.position * factor, rect.size * factor)
		right -= width + 8
	if inspect: _inventory(w, h)
