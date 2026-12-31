extends Node2D
## F6 only. Inputs can request a move. Rendering never publishes one.
const Hand = preload("res://prototypes/eod_miracles/hand_fixture.gd")
const Land = preload("res://prototypes/eod_miracles/clearing.gd")
const SIZE := Vector2(1440,810)
const INK := Color("102825")
const PANEL := Color("14332f")
const PAPER := Color("fff2ce")
const GOLD := Color("f6c86c")
const MUTED := Color("b2caba")
const LIME := Color("a7edb6")
const ROSE := Color("ffac92")
const NONE := Vector2i(-9999,-9999)
var h := Hand.new()
var land := Land.new()
var buttons := {}
var selected := false
var target := NONE
var pending := {}
var message := ""
var speed := 0
var elapsed := 0.0
var motion := 0.0
var walking := 0.0
var previous := Vector2i.ZERO
var pulse := 0.0
var pointer := -1
var _pressed := Vector2.ZERO
var _dragged := false
var _was_selected := false
var _face := SystemFont.new()
var _serif := SystemFont.new()
var _strong := SystemFont.new()

func _ready() -> void:
	_face.font_names = ["Segoe UI", "DejaVu Sans"]
	_strong.font_names = _face.font_names
	_strong.font_weight = 700
	_serif.font_names = ["Georgia", "DejaVu Serif"]
	land.fixture = h
	land.show_behind_parent = true
	add_child(land)
	_resize()
	get_viewport().size_changed.connect(_resize)
	_button("pause","Pause",Rect2(973,23,100,45),_play.bind(0))
	_button("one","1×",Rect2(1081,23,73,45),_play.bind(1))
	_button("four","4×",Rect2(1162,23,73,45),_play.bind(4))
	_button("reset","Restart",Rect2(1260,23,144,45),_reset)
	_button("action","Select timber",Rect2(1066,405,308,54),_action)
	_button("cancel","Cancel aim",Rect2(1066,468,308,44),_cancel)
	_button("rack","Receiving point    On",Rect2(772,748,229,45),_toggle)
	_button("grove","Forest & Spring",Rect2(315,23,151,45),_open_grove)
	_button("storm","Fire & Weather",Rect2(475,23,149,45),_open_storm)
	_sync()

func _open_storm() -> void:
	_play(0)
	get_tree().change_scene_to_file("res://prototypes/eod_miracles/storm/storm.tscn")

func _open_grove() -> void:
	_play(0)
	get_tree().change_scene_to_file("res://prototypes/eod_miracles/grove/grove.tscn")

func _resize() -> void:
	var window := get_viewport_rect().size
	scale = Vector2.ONE * minf(window.x / SIZE.x, window.y / SIZE.y)
	position = (window - SIZE * scale) * 0.5
	queue_redraw()

func _box(c: Color, border: Color, radius := 9) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = c
	style.border_color = border
	style.set_border_width_all(1)
	style.set_corner_radius_all(radius)
	return style

func _button(key: String, title: String, rect: Rect2, callback: Callable) -> void:
	var b := Button.new()
	b.text = title
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", _strong)
	b.add_theme_font_size_override("font_size", 20 if key == "action" else 17)
	b.pressed.connect(callback)
	add_child(b)
	buttons[key] = b

func _sync() -> void:
	var delivered := h.custody == "site"
	var available := h.custody == "loose" and not (h.ready > h.tick or h.reserve < Hand.COST)
	buttons.rack.text = "Receiving point    " + ("On" if h.handoff else "Off")
	buttons.rack.disabled = delivered
	buttons.cancel.disabled = not selected
	buttons.action.disabled = not available or motion > 0
	if delivered: buttons.action.text = "Delivered"
	elif h.custody == "cargo": buttons.action.text = "Carrier en route"
	elif h.ready > h.tick: buttons.action.text = "Cooling down"
	elif h.reserve < Hand.COST: buttons.action.text = "Reserve empty"
	elif not selected: buttons.action.text = "Select timber"
	elif pending.get("ok",false):
		buttons.action.text = "Confirm delivery" if target == Hand.DOCK else "Confirm placement"
	else:
		buttons.action.text = "Aim at rack" if h.handoff and h.accessible else "Aim at safe ground"
	for key: String in buttons:
		var b: Button = buttons[key]
		var active := (key == "pause" and speed == 0) or (key == "one" and speed == 1) or (key == "four" and speed == 4)
		var primary := key == "action"
		var bg := GOLD if primary else Color("315c50") if active else Color("1c3d37")
		var border := GOLD if primary or active else Color("416257")
		for state: String in ["normal","hover","pressed","disabled"]:
			var tint := bg
			if state == "hover": tint = bg.lightened(0.12)
			if state == "pressed": tint = bg.darkened(0.1)
			if state == "disabled": tint = Color("1a3732")
			b.add_theme_stylebox_override(state,_box(tint,Color("305047") if state == "disabled" else border))
			var prop := "font_color" if state == "normal" else "font_" + state + "_color"
			b.add_theme_color_override(prop,Color("91af9e") if state == "disabled" else INK if primary else PAPER)
	queue_redraw()

func _reset() -> void:
	h = Hand.new()
	land.fixture = h
	land.queue_redraw()
	speed = 0
	elapsed = 0
	motion = 0
	walking = 0
	_cancel()

func _cancel(reason := "") -> void:
	h.cancel()
	selected = false
	target = NONE
	pending = {}
	message = reason
	pointer = -1
	_sync()

func _play(rate: int) -> void:
	speed = rate
	if rate == 0: _cancel("Aim cancelled" if selected else "")
	else: _sync()

func _toggle() -> void:
	h.toggle_receiver()
	_cancel()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		speed = 0
		_cancel("Aim cancelled" if selected else "")

func _process(delta: float) -> void:
	pulse = fmod(pulse + delta, TAU)
	walking = maxf(0.0,walking - delta * speed)
	if motion > 0:
		motion = maxf(0.0, motion - delta)
		if motion == 0: _sync()
	elapsed += delta * speed
	while elapsed >= 1.0:
		elapsed -= 1.0
		previous = h.worker
		h.advance()
		if h.custody != "loose" and h.history.back().kind != "hand_delivery":
			motion = 0.0
		walking = 0.65 if h.worker != previous else 0.0
		if selected and (not pending.is_empty() or h.custody != "loose"):
			_cancel("Carrier collected the log" if h.custody == "cargo" else "World changed. Aim again")
		else:
			message = ""
			_sync()
	queue_redraw()

func _select() -> void:
	_cancel()
	message = h.source_error(Hand.PIECE)
	if message.is_empty() and h.ready > h.tick: message = "Wait for cooldown"
	if message.is_empty() and h.reserve < Hand.COST: message = "Not enough reserve"
	selected = message.is_empty()
	_sync()

func _aim(p: Vector2i) -> void:
	if p == target: return
	target = p
	pending = h.quote(Hand.PIECE,p)
	message = pending.get("error","")
	_sync()

func _action() -> void:
	if not selected:
		_select()
	elif not pending.get("ok",false):
		_aim(Hand.DOCK if h.handoff and h.accessible else h.fallback())
	else:
		var reply := h.confirm(pending)
		if reply.ok and not reply.replay:
			motion = h.effects.back().duration_ms / 1000.0
		_cancel(reply.get("error",""))

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_cancel("Aim cancelled")
		return
	var touch := event is InputEventScreenTouch or event is InputEventScreenDrag
	var mouse := event is InputEventMouseButton or event is InputEventMouseMotion
	if not touch and not mouse: return
	if event.device == InputEvent.DEVICE_ID_EMULATION: return
	if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT: return
	var id: int = event.index if touch else -2
	var p := to_local(event.position)
	# Keep a captured gesture out of the buttons, including an off-map release.
	if pointer != -1: get_viewport().set_input_as_handled()
	if event is InputEventScreenDrag or event is InputEventMouseMotion:
		if pointer == id and selected and p.distance_to(_pressed) > 8:
			_dragged = true
			if Land.MAP.has_point(p): _aim(Land.cell(p))
		return
	if event.canceled:
		_cancel("Aim cancelled")
	elif event.pressed:
		if pointer != -1:
			_cancel("Aim cancelled")
			return
		if not Land.MAP.has_point(p) or motion > 0: return
		get_viewport().set_input_as_handled()
		pointer = id
		_pressed = p
		_dragged = false
		_was_selected = selected
		if not selected:
			if Land.cell(p) == h.position or p.distance_to(Land.screen(h.position)) < 35:
				_select()
				pointer = id
			else:
				message = "Choose loose timber first"
				queue_redraw()
	elif pointer == id:
		pointer = -1
		if not Land.MAP.has_point(p):
			_cancel("Aim cancelled")
		elif selected and (_dragged or _was_selected):
			_aim(Land.cell(p))

func _text(x: float, y: float, content: String, size_px: int, color: Color = PAPER, font: Font = null, center := false) -> void:
	if not font: font = _face
	var width := font.get_string_size(content,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px).x
	draw_string(font,Vector2(x - width * 0.5 if center else x,y),content,HORIZONTAL_ALIGNMENT_LEFT,-1,size_px,color)

func _chip(p: Vector2, label: String, color: Color = PAPER) -> void:
	var w := _strong.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x + 30
	p.x = clampf(p.x, w * 0.5 + 10, 1022 - w * 0.5)
	p.y = clampf(p.y, 113, 708)
	draw_style_box(_box(Color("102825f5"), Color("ffffff22"),16),Rect2(p-Vector2(w/2,17),Vector2(w,34)))
	_text(p.x,p.y+6,label,17,color,_strong,true)

func _star(p: Vector2, size_px: float, tint: Color) -> void:
	var points := PackedVector2Array()
	for i in 8:
		points.append(p + Vector2.UP.rotated(i*PI/4) * size_px * (1.0 if i % 2 == 0 else 0.3))
	draw_colored_polygon(points,tint)

func _log(p: Vector2, a := -0.32, s := 1.0) -> void:
	draw_set_transform(p,a,Vector2(s,s))
	for i in 2:
		draw_circle(Vector2(22 * (1 if i else -1),0),15,Color("522f21"),true,-1,true)
	draw_rect(Rect2(-22,-15,44,30),Color("522f21"))
	draw_rect(Rect2(-23,-12,45,22), Color("a5552d"))
	draw_circle(Vector2(-22,0),12,Color("a5552d"),true,-1,true)
	draw_line(Vector2(-27,-8), Vector2(21,-8), Color("e9974d"),5,true)
	draw_line(Vector2(-31,1), Vector2(17,1), Color("723620"),3,true)
	draw_line(Vector2(-14,7), Vector2(19,7), Color("ce6d34"),2,true)
	for pair in [[15,"542f22"],[12,"ffcd7b"],[8,"c17838"],[6,"fbd58a"],[3,"b7602b"]]:
		draw_circle(Vector2(22,0),pair[0],Color(pair[1]),true,-1,true)
	draw_set_transform(Vector2.ZERO)

func _person(p: Vector2, robe: Color, carrier: bool) -> void:
	draw_set_transform(p,0,Vector2(1,0.35))
	draw_circle(Vector2(4,0),22,Color("20413469"))
	draw_set_transform(Vector2.ZERO)
	for sign_x in [-1,1]:
		var foot := p + Vector2(6*sign_x,1)
		draw_line(foot,foot-Vector2(0,17),Color("433226"),8,true)
		draw_line(foot-Vector2(-9*sign_x,19),foot-Vector2(-5*sign_x,31),Color("85482a"),7,true)
	draw_colored_polygon([p+Vector2(-14,-11),p+Vector2(-10,-38),p+Vector2(10,-38),p+Vector2(14,-11)],robe)
	draw_line(p-Vector2(13,18),p+Vector2(13,-18),Color("593e2a"),4,true)
	draw_circle(p-Vector2(0,46),16,Color("522d24"),true,-1,true)
	draw_circle(p-Vector2(-3,43),12,Color("e69960"),true,-1,true)
	for x in [2,10]: draw_circle(p+Vector2(x,-44),1.7,INK)
	if carrier:
		draw_circle(p-Vector2(2,54),14,Color("c26136"),true,-1,true)
		draw_line(p-Vector2(17,51),p+Vector2(15,-51),GOLD,6,true)
	else:
		draw_line(p-Vector2(20,52),p+Vector2(20,-52),Color("ffd476"),7,true)

func _ring(p: Vector2, radius: float, tint: Color) -> void:
	draw_arc(p,radius,0,TAU,64,Color("173328aa"),7,true)
	draw_arc(p,radius,0,TAU,64,tint,3.5,true)

func _draw() -> void:
	var source := Land.screen(h.position)
	var dock := Land.screen(Hand.DOCK)
	var actor := Land.screen(h.worker)
	if walking > 0: actor = actor.lerp(Land.screen(previous),smoothstep(0.0,0.65,walking))
	_person(Land.screen(h.forester),Color("44725f"),false)
	_person(actor,Color("24627a"),true)
	_chip(Land.screen(h.home),"Cottage  ·  501")
	if selected:
		for x in range(-1,14):
			for z in range(-1,7):
				draw_circle(Land.screen(Vector2i(x,z)*100),2.0, Color("fff7d0ae"))
	var glow := sin(pulse*3)
	if h.custody != "site":
		_ring(dock,34,LIME if h.handoff else ROSE)
		_chip(dock+Vector2(0,60),"Delivery rack" if h.handoff else "Rack closed",LIME if h.handoff else ROSE)
		if not h.handoff and h.custody == "loose":
			_ring(Land.screen(h.fallback()),26,LIME)
			_chip(Land.screen(h.fallback())-Vector2(0,53),"Safe ground",LIME)
	if target != NONE:
		var dst := Land.screen(target)
		var tint := LIME if pending.get("ok",false) else ROSE
		var d := source.direction_to(dst)
		if source.distance_to(dst) > 80:
			draw_dashed_line(source+d*44,dst-d*39,INK,6,12,true,true)
			draw_dashed_line(source+d*44,dst-d*39,tint,3,12,true,true)
		if Land.MAP.has_point(dst):
			_ring(dst,31,tint)
			if pending.get("ok",false):
				_star(dst,15,tint)
			else:
				for side in [-1,1]:
					var v := Vector2(14,14*side)
					draw_line(dst-v,dst+v,INK,9,true)
					draw_line(dst-v,dst+v,tint,5,true)
	if h.custody == "loose":
		_ring(source,41+glow*2,GOLD if not selected else PAPER)
		_star(source+Vector2(-30,-34),10+glow*2,GOLD)
	if motion > 0:
		var fx: Dictionary = h.effects.back()
		var t: float = 1 - motion * 1000.0/fx.duration_ms
		source = Land.screen(fx.from).lerp(Land.screen(fx.to),smoothstep(0,1,t)) - Vector2(0,86*sin(PI*t))
		_ring(source,40+sin(t*PI)*9,GOLD)
		for i in 6: _star(source+Vector2.RIGHT.rotated(t*2+i*TAU/6)*51,7,GOLD)
	elif h.custody == "cargo":
		source = actor - Vector2(0,24)
	_log(source, -0.32 if h.custody == "loose" else 0.0,0.7 if h.custody == "cargo" else 1.0)
	if motion <= 0:
		var label := {"loose":"Timber  300-1","cargo":"Carrying  300-1","site":"Delivered  300-1"}
		_chip(source+Vector2(0,64),label[h.custody],LIME if h.custody == "site" else GOLD)
	_hud()

func _hud() -> void:
	draw_rect(Rect2(-500,-500,2440,590),INK)
	draw_rect(Rect2(-500,730,2440,620),INK)
	draw_rect(Rect2(1032,90,922,720),PANEL)
	draw_rect(Rect2(-500,90,500,640),INK)
	draw_line(Vector2(0,90),Vector2(1440,90),Color("867448"),2)
	draw_line(Vector2(1032,90),Vector2(1032,730),Color("bb9b58"),2)
	draw_arc(Vector2(53,45),24,0,TAU,48,GOLD,1.5,true)
	_star(Vector2(53,45),19,GOLD)
	for i in 4: draw_circle(Vector2(53,45)+Vector2(14,14).rotated(i*PI/2),2,GOLD)
	_text(100,55,"Divine Hand",36,PAPER,_serif)
	_text(641,51,"Reserve",17,MUTED,_strong)
	for i in Hand.Spell.POWER_RESERVE:
		_star(Vector2(728+20*i,45),10,GOLD if i < h.reserve else Color("496259"))
	_text(826,52,str(h.reserve) + "/5",18,PAPER,_strong)
	_text(873,52,"Tick %02d" % h.tick,18,MUTED,_strong)
	_text(36,778,"M1    /    Detached transfer fixture",18,GOLD,_strong)
	_text(380,778,"Two standing trees   ·   Control 303 untouched",16,MUTED)
	_text(1066,137,"EARTH     /     MOVE",16,GOLD,_strong)
	var heading := "A log for the cottage"
	var lines := ["Drag the log to the rack or tap each", "in turn, then confirm. Press 1× to", "watch the carrier deliver it unaided."]
	var state := "Loose on the ground"
	var color := MUTED
	if h.custody == "site":
		heading = "Timber delivered"
		state = "At the rack  ·  300-1"
		color = LIME
		if h.history.back().kind == "hand_delivery":
			lines = ["Your hand moved log 300-1.", _sight(), "No belief or reward was granted."]
		else:
			lines = ["The carrier delivered log 300-1.", "The cottage still needs five logs", "and four units of work."]
	elif h.custody == "cargo":
		heading = "On the way"
		state = "Held by carrier 202"
		lines = ["The carrier has picked up 300-1.", "The Hand can move loose timber", "only. Let the carrier finish."]
		if not h.handoff: lines = ["The receiving point is closed.","Reopen it to let the carrier finish."]
	elif selected:
		heading = "Choose a landing"
		state = "Preview only  ·  300-1"
		lines = ["Tap the rack to deliver this log", "or choose clear ground. The log", "stays loose until you confirm."]
		if pending.get("ok",false):
			var dest := "the rack" if target == Hand.DOCK else "dry ground"
			lines = ["Move log 300-1 to %s?" % dest, "The carrier may get there first.", "Confirm or cancel this move."]
			state = "Eligible  ·  %.1f m away" % (Vector2(h.position).distance_to(Vector2(target))/100)
			color = LIME
		elif message:
			heading = "Move refused"
			lines = ["Choose clear ground or try the", "rack. Nothing moved and no", "reserve was spent."]
			if not h.handoff: lines = ["Try the marked dry ground.", "The log will stay loose until a", "carrier collects it."]
	elif h.transfers.size() > 0:
		heading = "On safe ground"
		lines = ["Log 300-1 is still loose.", _sight(), "Press 1× to let the carrier collect it."]
	elif not h.handoff:
		lines = ["The rack is closed. Move the log", "to the marked dry ground or turn", "the receiving point back on."]
	if message:
		state = message
		color = ROSE if message != "Aim cancelled" else MUTED
	_text(1066,187,heading,31,PAPER,_serif)
	for i in lines.size(): _text(1066,230+i*26,lines[i],18,MUTED)
	_text(1066,329,state,19,color,_strong)
	_text(1066,372,"Trial cost  %d     ·     Reach  %d m" % [Hand.COST, Hand.REACH/100],18,PAPER)
	draw_line(Vector2(1066,541),Vector2(1405,541),Color("406157"),1)
	_text(1066,583,"Cottage supplies",25,PAPER,_serif)
	var count := int(h.custody == "site")
	for i in int(h.example.home.required_timber):
		draw_style_box(_box(GOLD if i < count else Color("284940"),Color("4a6a5e"),4),Rect2(1066+i*53,607,46,14))
	_text(1066,658,"%d of 6 timber at the site" % count,18,PAPER,_strong)
	_text(1066,691,"Installation awaits the building system",17,MUTED)
	var detail := "No move committed"
	if h.charges.size() > 0:
		var spent: Dictionary = h.charges.back()
		detail = "Command #%d    ·    Reserve %d → %d" % [spent.command_id,spent.before,spent.after]
	elif count: detail = "Carrier delivery    ·    No cost"
	_text(1066,752,detail,18,GOLD,_strong)
	_text(1066,783,"Cooldown  %d ticks" % maxi(h.ready-h.tick,0),16,MUTED)

func _sight() -> String:
	var ids: Array = h.effects.back().possible_observers
	if ids.is_empty(): return "Nobody was within sight."
	return "In sight    " + ", ".join(ids.map(func(id: int): return str(id)))
