extends Node2D
## Isolated Session 6 laboratory. Only explicit confirmation can publish a request.
const Grove = preload("res://prototypes/eod_miracles/grove/grove_fixture.gd")
const Valley = preload("res://prototypes/eod_miracles/grove/valley.gd")
const Art = preload("res://prototypes/eod_miracles/grove/grove_art.gd")
const CANVAS := Vector2(1440,810)
const INK := Color("102a29")
const DEEP := Color("163733")
const CREAM := Color("fff3d5")
const GOLD := Color("ffd07d")
const SAGE := Color("b8d4c4")
const MINT := Color("a8e499")
const AQUA := Color("7fdedc")
const ROSE := Color("ffb198")
const COST_TEXT := {"spring":"Open spring","growth":"Confirm growth","harvest":"Test harvest"}
const MARKS := {701:Vector2(180,442),304:Vector2(597,474),305:Vector2(1020,474),501:Vector2(1266,407)}
var model := Grove.new()
var scenery := Art.new()
var buttons := {}
var pending := {}
var reason := ""
var speed := 0
var fraction := 0.0
var focus := 0
var notes := false
var _pointer := -1
var _pointed := 0
var _sans := SystemFont.new()
var _bold := SystemFont.new()
var _serif := SystemFont.new()

func _ready() -> void:
	_sans.font_names = ["Segoe UI","DejaVu Sans"]
	_bold.font_names = _sans.font_names
	_bold.font_weight = 700
	_serif.font_names = ["Georgia","DejaVu Serif"]
	var land := Valley.new()
	land.show_behind_parent = true
	add_child(land)
	scenery.show_behind_parent = true
	scenery.model = model
	add_child(scenery)
	get_viewport().size_changed.connect(_resize)
	_resize()
	_button("back","←  Divine Hand",Rect2(355,18,157,44),_back)
	_button("pause","Pause",Rect2(923,18,94,44),_play.bind(0))
	_button("one","1×",Rect2(1025,18,67,44),_play.bind(1))
	_button("four","4×",Rect2(1100,18,67,44),_play.bind(4))
	_button("step","Step",Rect2(1175,18,92,44),_step)
	_button("reset","Restart",Rect2(1280,18,124,44),_reset)
	_button("spring","Spring    ·    2",Rect2(36,701,222,55),_aim.bind("spring",Grove.SPRING))
	_button("growth","Forest Growth    ·    1",Rect2(272,701,268,55),_aim.bind("growth",Grove.WILLOW))
	_button("harvest","Harvest test",Rect2(554,701,222,55),_aim.bind("harvest",Grove.WILLOW))
	# A second press at Confirm must not hit one of the power buttons.
	_button("cancel","Cancel",Rect2(409,629,131,55),_cancel)
	_button("confirm","Confirm",Rect2(554,629,222,55),_confirm)
	_button("notes","Field notes",Rect2(610,765,166,36),_toggle_notes)
	_sync()

func _resize() -> void:
	var window := get_viewport_rect().size
	scale = Vector2.ONE * minf(window.x/CANVAS.x,window.y/CANVAS.y)
	position = (window - CANVAS*scale) * 0.5
	queue_redraw()

func _back() -> void:
	_play(0)
	get_tree().change_scene_to_file("res://prototypes/eod_miracles/miracle_lab.tscn")

func _box(bg: Color, edge: Color, radius: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = bg
	box.border_color = edge
	box.set_border_width_all(1)
	box.set_corner_radius_all(radius)
	return box

func _button(key: String, label: String, rect: Rect2, callback: Callable) -> void:
	var b := Button.new()
	b.text = label
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",_bold)
	b.add_theme_font_size_override("font_size",18 if rect.size.y > 50 else 17)
	b.pressed.connect(callback)
	buttons[key] = b
	add_child(b)

func _style(b: Button, bg: Color, ink: Color, edge: Color) -> void:
	for state: String in ["normal","hover","pressed","disabled"]:
		var tint := bg
		if state == "hover": tint = bg.lightened(0.11)
		if state == "pressed": tint = bg.darkened(0.1)
		if state == "disabled": tint = DEEP
		b.add_theme_stylebox_override(state,_box(tint,Color("305047") if state == "disabled" else edge,9))
		var prop := "font_color" if state == "normal" else "font_" + state + "_color"
		b.add_theme_color_override(prop,Color("91af9e") if state == "disabled" else ink)

func _sync() -> void:
	for key: String in ["spring","growth","harvest"]: buttons[key].visible = not notes and pending.is_empty()
	buttons.notes.text = "Close notes" if notes else "Field notes"
	buttons.notes.visible = pending.is_empty()
	buttons.cancel.visible = not pending.is_empty()
	buttons.confirm.visible = not pending.is_empty()
	if not pending.is_empty(): buttons.confirm.text = COST_TEXT[pending.action]
	for key: String in buttons:
		var b: Button = buttons[key]
		var active := (key == "pause" and speed == 0) or (key == "one" and speed == 1) or (key == "four" and speed == 4)
		var suggested := "spring" if not model.opened else "growth"
		if model.stage() == "Mature": suggested = "harvest"
		elif model.growth[0] == Grove.MATURITY-1: suggested = ""
		elif (model.soil[1] == 0 and model.opened) or model.boost or not model.loose.is_empty(): suggested = ""
		if model.tick == Grove.END and suggested != "harvest": suggested = "reset"
		if key in ["one","four","step"]: b.disabled = model.tick >= Grove.END
		if key == "confirm" or key == suggested:
			var tint := GOLD
			if key == "spring": tint = AQUA
			if key == "growth": tint = MINT
			_style(b,tint,INK,tint)
		else:
			_style(b,Color("315c50") if active else Color("21443e"),CREAM,GOLD if active else Color("527668"))
	queue_redraw()

func _cancel() -> void:
	notes = false
	_pointer = -1
	focus = 0
	pending = {}
	reason = ""
	model.cancel()
	_sync()

func _toggle_notes() -> void:
	notes = not notes
	speed = 0
	focus = 0
	reason = ""
	_sync()

func _reset() -> void:
	model = Grove.new()
	scenery.model = model
	scenery.bloom = 1
	scenery.clock = 0
	scenery.stream_phase = 0
	scenery.height_scale = 0
	speed = 0
	fraction = 0
	_cancel()
	scenery.queue_redraw()

func _aim(action: String, target: int) -> void:
	speed = 0
	notes = false
	focus = target
	var reply := model.quote(action,target)
	reason = reply.get("error","")
	pending = reply if reply.ok else {}
	_sync()

func _confirm() -> void:
	if pending.is_empty(): return
	var reply := model.commit(pending)
	_cancel()
	reason = reply.get("error","")
	scenery.queue_redraw()

func _play(rate: int) -> void:
	speed = 0 if model.tick >= Grove.END else rate
	_cancel()

func _step() -> void:
	_play(0)
	fraction = 0.0
	_tick()

func _tick() -> void:
	var prior := model.stage()
	model.advance()
	if model.stage() != prior: scenery.bloom = 0.0
	if model.tick == Grove.END:
		speed = 0
		fraction = 0.0
	_sync()

func _process(delta: float) -> void:
	fraction += delta * speed
	while fraction >= 1.0:
		fraction -= 1.0
		_tick()
	scenery.paint(delta,speed)

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		_play(0)

func _target_at(p: Vector2) -> int:
	for id: int in MARKS:
		if Rect2(MARKS[id] - Vector2(117,34),Vector2(234,68)).has_point(p): return id
	if Rect2(81,253,203,136).has_point(p): return Grove.SPRING
	var height := 120 if model.growth[0] < 7 or not model.loose.is_empty() else 245
	if Rect2(475,409-height,250,height).has_point(p): return Grove.WILLOW
	if Rect2(930,289,176,121).has_point(p): return Grove.CONTROL
	if Rect2(1150,140,237,224).has_point(p): return Grove.HOUSE
	return 0

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_cancel()
		return
	var touch := event is InputEventScreenTouch
	if not touch and not event is InputEventMouseButton: return
	if event.device == InputEvent.DEVICE_ID_EMULATION: return
	if not touch and event.button_index != MOUSE_BUTTON_LEFT: return
	var id: int = event.index if touch else -2
	var at := _target_at(to_local(event.position))
	if event.canceled:
		_cancel()
	elif event.pressed:
		if _pointer != -1:
			get_viewport().set_input_as_handled()
			_cancel()
		elif at:
			get_viewport().set_input_as_handled()
			_pointer = id
			_pointed = at
	elif _pointer == id:
		get_viewport().set_input_as_handled()
		_pointer = -1
		if _pointed != at: _cancel()
		elif at == Grove.SPRING: _aim("spring",at)
		elif at == Grove.WILLOW and model.stage() == "Mature": _aim("harvest",at)
		else: _aim("growth",at)

func _text(x: float, y: float, s: String, px: int, tint: Color = CREAM, face: Font = null, centered := false) -> void:
	if not face: face = _sans
	if centered: x -= face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*0.5
	draw_string(face,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint)

func _spark(p: Vector2, r: float, c: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(p + Vector2.UP.rotated(i*PI/4)*r*(1.0 if i%2 == 0 else 0.34))
	draw_colored_polygon(points,c)

func _marker(id: int, title: String, detail: String, accent: Color) -> void:
	var p: Vector2 = MARKS[id]
	var edge := GOLD if focus == id else Color("fff1b04c")
	if focus == id and reason: edge = ROSE
	draw_style_box(_box(Color("102a29f5"),edge,14),Rect2(p-Vector2(117,34),Vector2(234,68)))
	_text(p.x,p.y-6,title,19,accent,_bold,true)
	_text(p.x,p.y+18,detail,17,CREAM,_sans,true)
	if focus == id:
		var center: Vector2 = {701:Art.WELL,304:Art.ROOT,305:Art.DRY,501:Art.STORE}[id]
		draw_set_transform(center,0,Vector2(1,0.32))
		draw_arc(Vector2.ZERO,95,0,TAU,64,INK,9,true)
		draw_arc(Vector2.ZERO,95,0,TAU,64,edge,5,true)
		draw_set_transform(Vector2.ZERO)

func _draw() -> void:
	draw_rect(Rect2(-2000,-2000,5440,2080),INK)
	draw_rect(Rect2(-2000,600,5440,2210),DEEP)
	for x in [-2000,1440]: draw_rect(Rect2(x,80,2000,520),INK)
	draw_line(Vector2(0,80),Vector2(1440,80),Color("efcf87"),2)
	draw_line(Vector2(0,600),Vector2(1440,600),Color("dbb970"),2)
	draw_arc(Vector2(46,40),22,0,TAU,48,GOLD,1.6,true)
	_spark(Vector2(46,40),16,GOLD)
	_text(86,52,"Forest & Spring",32,CREAM,_serif)
	_text(559,47,"Reserve",18,SAGE,_bold)
	for i in Grove.Spell.POWER_RESERVE:
		_spark(Vector2(653+i*24,40),11,GOLD if i < model.reserve else Color("45665f"))
	_text(784,47,"Tick %02d / %d" % [model.tick,Grove.END],18,CREAM,_bold)
	var source := "Spring sealed"
	if model.opened: source = "Spring open" if model.spring_left else "Spring spent"
	_marker(Grove.SPRING,source,"%d L remaining" % model.spring_left,AQUA)
	var detail := "%d L soil   ·   %d / 12 growth" % [model.soil[1],model.growth[0]]
	if model.loose.size(): detail = "%d loose logs   ·   304" % model.loose.size()
	_marker(Grove.WILLOW,"Willow   ·   " + model.stage(),detail,MINT)
	_marker(Grove.CONTROL,"Dry control","%d L soil   ·   %d / 12 growth" % [model.soil[3],model.growth[1]],GOLD)
	_marker(Grove.HOUSE,"Household 101","%d logs in storage" % model.owned.size(),CREAM)
	if notes: _field_notes()
	else:
		_guide()
		_water()
	_text(36,790,"M2   /   Detached fixture    ·    Trial costs and simulated harvest",16,SAGE)

func _field_notes() -> void:
	_text(36,642,"What changed in the grove",28,CREAM,_serif)
	_text(36,676,"Visible stages only. No witness or belief is assumed.",18,SAGE)
	var stages := ["Sapling","Leafing","Young","Mature","Stump"]
	var times := {"Sapling":0}
	for e: Dictionary in model.events:
		if e.view.kind in ["stage","harvest"]: times[e.view.stage] = e.tick
	for i in stages.size():
		var stage: String = stages[i]
		var x := 36 + i*151
		_text(x,712,stage,18,MINT if times.has(stage) else SAGE,_bold)
		_text(x,739,"Tick %d" % times[stage] if times.has(stage) else "—",17)
	draw_line(Vector2(819,624),Vector2(819,786),Color("547168"),1)
	_text(852,641,"Watering trips",25,CREAM,_serif)
	var need := model.trips()
	_text(1085,641,"%d willow   ·   %d dry plot" % need,19,AQUA,_bold)
	for i in Grove.DEADLINES.size():
		var x := 977+i*74
		_text(x,674,"T%d" % Grove.DEADLINES[i],16,SAGE,_bold,true)
		for j in 2:
			var litres := "—"
			if i < model.readings.size(): litres = "%d L" % model.readings[i][j]
			_text(x,702+j*28,litres,17,AQUA if j == 0 else GOLD,_bold,true)
	_text(852,702,"Willow",17,AQUA)
	_text(852,730,"Dry plot",17,GOLD)
	_text(852,762,"One estimated trip per reading below 2 L.",17,SAGE)
	_text(852,786,"No water or labor is supplied by this estimate.",16,SAGE)

func _guide() -> void:
	var title := "Bring water to the willow"
	var line := "Select Spring to preview the flow, or run the dry season without casting."
	if reason:
		title = "Request refused"
		line = reason + "  Nothing spent."
	elif not pending.is_empty():
		match pending.action:
			"spring":
				title = "Spring   ·   2 reserve"
				line = "Release up to 4 L per tick toward the willow. The 47 L supply cannot refill."
			"growth":
				title = "Forest Growth   ·   1 reserve"
				line = "Double growth for up to 3 wet ticks, until maturity or season end."
			"harvest":
				title = "Simulate one harvest?"
				line = "Leave 3 loose logs at the stump. No reserve cost or delivery to the house."
	elif model.loose.size():
		title = "Three logs on the ground"
		line = "304-1, 304-2 and 304-3 are loose. The household still owns its original pair."
	elif model.stage() == "Mature":
		title = "A mature willow, still standing"
		line = "No timber has been collected. Try the harvest fixture to see the difference."
	elif model.tick >= Grove.END:
		title = "The dry season is over"
		line = "Restart to try another route, or open Field notes to compare watering trips."
	elif model.boost:
		title = "Forest Growth   ·   %d wet ticks left" % model.boost
		line = "Use 1× or Step to watch the crown fill out. Timber stays at zero until harvest."
	elif model.growth[0] == Grove.MATURITY-1:
		title = "One wet tick to maturity"
		line = "No cast is needed. Press Step to finish growing this willow."
	elif model.opened and model.soil[1]:
		title = "Water has reached the roots"
		line = "Wait for natural growth, or preview Forest Growth to speed it up."
	elif model.opened:
		title = "Follow the spring downstream"
		line = "Press 1× or Step to move water through the channel and into the root soil."
	if pending.is_empty():
		_text(36,642,title,29,ROSE if reason else CREAM,_serif)
		_text(36,677,line,18,SAGE)
	else:
		_text(36,665,title,26,CREAM,_serif)
		_text(36,726,line,18,SAGE)

func _water() -> void:
	draw_line(Vector2(819,624),Vector2(819,786),Color("547168"),1)
	_text(852,641,"Water balance",25,CREAM,_serif)
	_text(1228,641,"%d L total" % Grove.CAPACITY,20,AQUA,_bold)
	var stores := model.water()
	var labels := ["Source","Surface","In flow","Soil","Used","Outflow"]
	var colors := [AQUA,Color("69a7e9"),Color("5299a7"),MINT,GOLD,Color("e29a73")]
	var x := 852.0
	draw_rect(Rect2(852,660,544,11),INK)
	for i in labels.size():
		var amount: int = stores[["source","surface","flow","soil","used","out"][i]]
		var width := amount * 544.0/Grove.CAPACITY
		if width: draw_rect(Rect2(x,660,width,11),colors[i])
		x += width
		_text(892+i*92,704,labels[i],16,SAGE,_sans,true)
		_text(892+i*92,734,"%d L" % amount,20,colors[i],_bold,true)
	_text(852,780,"Last tick     %d L released    ·    %d L soaked in    ·    %d L spilled" % [
		model.released,model.absorbed,model.overflow],17,CREAM)
