extends "res://prototypes/eod_build/receipt_strip.gd"
## Reads detached state only. All controls are playback or inspection.
const Crew = preload("res://prototypes/eod_build/temple_workers.gd")
const BUTTON := Color("33544d")
const NAMES := {"hall": "Temple", "skeptical": "Skeptical", "home": "Home first",
	"divided": "Divided vote", "shortage": "Short supply", "declined": "No volunteer",
	"blocked": "Blocked exit", "interrupted": "Route closed", "withdrawn": "Support lost",
	"inspection": "Inspection due", "quiet": "Quiet village"}
var targets := {}
var factor := 1.0
var menu := false
var marker := Vector2.ZERO
var next_action := ""

func update_view(s: Dictionary, stopped: bool, action: String, opened: bool, choosing: bool, point: Vector2) -> void:
	state = s
	paused = stopped
	next_action = action
	finished = action.is_empty()
	inspect = opened
	menu = choosing
	marker = point
	queue_redraw()

func _story() -> Array:
	var b: Dictionary = state.balance
	if finished:
		match state.example:
			"hall": return ["The temple is open", "Six places, two open exits. The path to the stones is clear."]
			"home": return ["A family has a home", "The temple still needs six more logs and four more work units."]
			"skeptical": return ["Rain fell. No one asked to build.", "The stones stand as before. All twelve logs remain in the store."]
			"quiet": return ["A quiet clearing", "No Rain and no petition. The village keeps its timber."]
			"divided": return ["The village is divided", "Six back the hall and four object. The plan needs twice as many backers."]
			"shortage": return ["Two logs short", "Ten logs are available. The crew will wait for twelve."]
			"declined": return ["No one took the shift", "Alder supports the plan but declined the work. No timber was claimed."]
			"blocked": return ["The east exit is blocked", "No plot reserved. The original path to the cairn stays open."]
			"interrupted": return ["The carrier has stopped", "Alder keeps both logs. The other ten are free in the store."]
			"withdrawn": return ["Elio withdrew his support", "Five backers remain. The sills stay in place and ten logs are free."]
			"inspection": return ["Roof secured, hall closed", "The last shift was declined. Both exits still need inspection."]
	if state.food_short: return ["Food comes first", "The village is short of meals. Construction waits for a supply report."]
	if state.example == "home" and b.shortfall and not state.shift:
		return ["A family needs shelter", "Food is secure. The first six logs will go to a cottage."]
	if not state.reviewed: return ["Stone clearing", "The neighbors recall the three stones they raised here."]
	if not state.shift: return ["Six neighbors back the hall", "Fern and Iris ask for space to sing. The plan needs 12 logs and 8 work units."]
	var home: bool = state.shift == Crew.HOUSE
	var place := "cottage" if home else "temple"
	var card: Dictionary = state.cards[state.shift]
	var stage: String = card.stage
	var destination := "the " + place
	if stage == "proposed": return ["Alder volunteered", "The crew checks the plot and its access before reserving land."]
	if stage == "boards": return ["The roof is laid", "One shift to secure the boards. One more to check the exits."]
	if stage == "secured":
		var title := "Checking both exits" if next_action == "work" else "Awaiting inspection"
		return [title, "The hall stays closed until inspection is complete."]
	if home and stage == "roof" and next_action == "work":
		return ["Roof in place", "All six logs are installed. One work unit remains before move-in."]
	if b.cargo: return ["Carrying two logs", "Alder is taking %s and %s to %s." % [state.cargo[0], state.cargo[1], destination]]
	if b.staged: return ["Two logs delivered", "Both pieces are at %s. The next work unit will install them." % destination]
	if b.installed:
		var stock := "%d logs remain in the store." % b.yard
		if card.next_cost > 0 and next_action in ["move", "pickup"]:
			stock = "Alder returns for the next load. " + stock
		return [stage.capitalize() + " in place", stock]
	return ["Preparing " + destination, "%d logs in the store. A claim holds timber there until pickup." % b.yard]

func _hit(key: String, rect: Rect2) -> void:
	targets[key] = Rect2(rect.position * factor, rect.size * factor)

func _button(key: String, label: String, rect: Rect2, highlight := false) -> void:
	_box(rect, GOLD if highlight else BUTTON, 10)
	var p := rect.get_center()
	_text(p.x, p.y + 7, label, 18, INK if highlight else CREAM, true, true)
	_hit(key, rect)

func _ledger(x: float) -> void:
	_box(Rect2(x, 18, 548, 72), INK, 16)
	var b: Dictionary = state.balance
	var counts := [b.yard, b.cargo, b.staged, b.installed, b.labor]
	for i in 5:
		var cx := x + 55 + 109 * i
		if i: draw_line(Vector2(cx - 54, 34), Vector2(cx - 54, 74), Color("43665b"), 1.5)
		_text(cx, 44, ["Store", "Carried", "At site", "Installed", "Work"][i], 16, SOFT, false, true)
		_text(cx, 75, str(counts[i]), 24, GOLD if i == 3 else CREAM, true, true)

func _details(w: float, h: float) -> void:
	var x := w - 485
	var y := (h - 494)*0.5
	_box(Rect2(x, y, 465, 494), INK, 18)
	_text(x + 24, y + 41, "Stone clearing", 25, CREAM, true)
	_button("close", "Close", Rect2(x + 351, y + 16, 94, 40))
	_text(x + 24, y + 78, "THREE STONES   /   OBJECT 104", 15, GOLD, true)
	_text(x + 24, y + 107, "Alder, Fern and Iris built the cairn.", 18)
	_text(x + 24, y + 133, "Agreement 491   ›   Arrival 504   ›   Built 511", 17, SOFT)
	_text(x + 24, y + 177, "PUBLIC RECORD   /   PLAN 91000", 15, GOLD, true)
	var vote: Dictionary = state.support
	var support := "%d backers    ·    %d %s" % [vote.backers.size(), vote.objections.size(),
		"objection" if vote.objections.size() == 1 else "objections"]
	_text(x + 24, y + 205, support, 19, CREAM, true)
	var message := "Fern and Iris asked for a place to sing."
	if not state.record.voices: message = "No public request for a hall."
	elif state.example == "divided": message = "Briar, Dara, Gale and Holly object."
	elif state.hold == "insufficient_support": message = "Elio withdrew. Five still support the hall."
	_text(x + 24, y + 232, message, 17, SOFT)
	_text(x + 24, y + 275, "TIMBER   /   STORE IDs", 15, GOLD, true)
	for i in 12:
		var id := "store-%02d" % (i + 1)
		var at := "Absent"
		if id in state.yard: at = "Claimed" if id in state.job.get("held", []) else "Store"
		if id in state.cargo: at = "Alder"
		for p: Dictionary in state.projects.values():
			if id in p.stock: at = "At site"
			if id in p.used: at = "Home" if p.site == Crew.HOUSE else "Hall"
		var pos := Vector2(x + 24 + 140*(i % 3), y + 306 + 29 * floori(i / 3.0))
		_text(pos.x, pos.y, "%02d  %s" % [i + 1, at], 16, CYAN if at == "Hall" else CREAM)
	draw_line(Vector2(x + 24, y + 412), Vector2(x + 441, y + 412), Color("43665b"), 1.5)
	_text(x + 24, y + 442, "Power and devotion are unchanged.", 17, SOFT)
	_text(x + 24, y + 471, "Scripted example   ·   Playback held", 16, GOLD, true)

func _draw() -> void:
	targets.clear()
	if state.is_empty(): return
	factor = minf(size.x / 1152.0, size.y / 648.0)
	if factor <= 0: return
	draw_set_transform(Vector2.ZERO, 0, Vector2.ONE * factor)
	var w := size.x / factor
	var h := size.y / factor
	if inspect:
		_details(w, h)
		return
	_box(Rect2(20, 18, 546, 72), INK, 16)
	var x := 32.0
	for key: String in ["hall", "skeptical", "home", "menu"]:
		var span := 106 if key == "menu" else (125 if key == "hall" else 132)
		var label: String = "More  +" if key == "menu" else NAMES[key]
		_button(key, label, Rect2(x, 30, span, 48), state.example == key or (key == "menu" and menu))
		x += span + 9
	_ledger(w - 568)
	var pin := marker / factor
	_pin(pin, "Cairn", GOLD)
	_hit("cairn", Rect2(pin - Vector2(52, 42), Vector2(104, 161)))
	var y := h - 131
	_box(Rect2(20, y, w - 40, 113), INK, 16)
	var text := _story()
	var header := "STONE CLEARING    /    %s    /    RECEIPT %02d" % [NAMES[state.example].to_upper(), state.tick]
	if state.shift:
		var card: Dictionary = state.cards[state.shift]
		header = "%s    /    %d OF %d LOGS    /    WORK %d OF %d    /    RECEIPT %02d" % [
			"COTTAGE" if state.shift == Crew.HOUSE else "TEMPLE", card.used.size(), card.required,
			card.labor, card.required_labor, state.tick]
	_text(43, y + 26, header, 15, GOLD, true)
	_text(43, y + 62, text[0], 27, CREAM, true)
	_text(43, y + 91, text[1], 17, SOFT)
	var right := w - 34
	for key: String in ["reset", "pause", "inspect"]:
		if key == "pause" and finished: continue
		var label: String = {"reset": "Replay", "pause": "Play" if paused else "Pause", "inspect": "Inspect"}[key]
		right -= 110
		_button(key, label, Rect2(right, y + 31, 100, 50), key == "inspect")
	if menu:
		targets.clear()
		_box(Rect2(20, 18, 546, 340), INK, 16)
		_text(43, 63, "More village stories", 25, CREAM, true)
		_button("close", "Close", Rect2(440, 34, 106, 44))
		for i in 8:
			var key: String = Crew.Fixtures.EXAMPLES[i + 3]
			_button(key, NAMES[key], Rect2(40 + 256*(i % 2), 93 + 62 * floori(i / 2.0), 248, 52), key==state.example)
