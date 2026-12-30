extends Node2D
## Standalone F6 experiment. Only the confirm button requests a debit.
const Patch = preload("res://prototypes/eod_miracles/storm/fire_patch.gd")
const Art = preload("res://prototypes/eod_miracles/storm/patch_art.gd")
const Effects = preload("res://prototypes/eod_miracles/storm/effects.gd")
const SIZE := Vector2(1440,810)
const INK := Color("151e31")
const PANEL := Color("202b40")
const GOLD := Color("ffcf83")
const CREAM := Color("fff3d9")
const MUTED := Color("bac9d7")
const ROSE := Color("ffad8b")
const BLUE := Color("8ae2ea")
const NAMES := {"N":"North","E":"East","W":"West","S":"South"}
const TINT := {"spark":Color("ffae5e"),"extinguish":BLUE,"gust":Color("b3ebc9"),
	"lightning":Color("dfb7ff"),"rain":Color("99caff")}
var model := Patch.new()
var land := Art.new()
var effects := Effects.new()
var buttons := {}
var wet_start := false
var power := "spark"
var direction := "N"
var focus := Patch.START
var pending := {}
var reason := ""
var result := ""
var speed := 0
var fraction := 0.0
var _pointer := -1
var _pressed := -1
var _sans := SystemFont.new()
var _bold := SystemFont.new()
var _serif := SystemFont.new()

func _ready() -> void:
	_sans.font_names = ["Segoe UI","DejaVu Sans"]
	_bold.font_names = _sans.font_names
	_bold.font_weight = 700
	_serif.font_names = ["Georgia","DejaVu Serif"]
	for layer in [land,effects]:
		layer.g = model
		layer.show_behind_parent = true
		add_child(layer)
	_resize()
	get_viewport().size_changed.connect(_resize)
	_button("back","←  Divine Hand",Rect2(344,18,160,44),_back)
	_button("pause","Pause",Rect2(920,18,92,44),_play.bind(0))
	_button("one","1×",Rect2(1020,18,64,44),_play.bind(1))
	_button("four","4×",Rect2(1092,18,64,44),_play.bind(4))
	_button("step","Step",Rect2(1164,18,92,44),_step)
	_button("reset","Restart",Rect2(1276,18,132,44),_restart)
	_button("dry","Dry start",Rect2(1048,135,175,46),_reset.bind(false))
	_button("wet","Wet start",Rect2(1234,135,175,46),_reset.bind(true))
	for i in 4:
		var key: String = ["N","E","S","W"][i]
		_button(key,NAMES[key],Rect2(1048+92*i,443,84,43),_direction.bind(key))
	_button("cancel","Cancel",Rect2(1048,590,113,54),_cancel)
	_button("confirm","Confirm",Rect2(1172,590,237,54),_confirm)
	var index := 0
	for action: String in TINT:
		_button(action,action.capitalize(),Rect2(23+197*index,710,186,79),_aim.bind(action))
		index += 1
	_sync()

func _resize() -> void:
	var size := get_viewport_rect().size
	scale = Vector2.ONE * minf(size.x/SIZE.x,size.y/SIZE.y)
	position = (size-SIZE*scale)*0.5

func _button(key: String, title: String, rect: Rect2, callback: Callable) -> void:
	var b := Button.new()
	b.text = "" if key in TINT else title
	b.position = rect.position
	b.size = rect.size
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_override("font",_bold)
	b.add_theme_font_size_override("font_size",19 if key == "confirm" else 17)
	if key in TINT: b.draw.connect(_power_icon.bind(b,key))
	b.pressed.connect(callback)
	add_child(b)
	buttons[key] = b

func _style(bg: Color, line: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.set_corner_radius_all(9)
	style.set_border_width_all(1)
	style.bg_color = bg
	style.border_color = line
	return style

func _sync() -> void:
	var done := model.tick >= Patch.END
	buttons.confirm.text = "Cast "+power.capitalize() if pending else "Choose a target"
	buttons.confirm.disabled = pending.is_empty()
	buttons.cancel.disabled = pending.is_empty() and not reason
	var active := [power,"wet" if wet_start else "dry",direction,{0:"pause",1:"one",4:"four"}[speed]]
	for key: String in buttons:
		var b: Button = buttons[key]
		if key in NAMES: b.visible = power == "gust" and not done
		if key in ["one","four","step"] or key in TINT: b.disabled = done
		var base := Color("3b4558") if key in active else Color("26344c")
		var primary := key == "confirm"
		if primary: base = GOLD
		var line: Color = TINT.get(key,GOLD) if key in active or primary else Color("485875")
		for state: String in ["normal","pressed","hover","disabled"]:
			var fill := base
			if state == "pressed": fill = fill.darkened(0.1)
			if state == "hover": fill = fill.lightened(0.08)
			if state == "disabled": fill = Color("1a2437")
			var disabled := state == "disabled"
			b.add_theme_stylebox_override(state,_style(fill,Color("34415a") if disabled else line))
			var prop := "font_color" if state == "normal" else "font_"+state+"_color"
			b.add_theme_color_override(prop,Color("91a1bb") if disabled else INK if primary else CREAM)
	queue_redraw()

func _back() -> void:
	_play(0)
	get_tree().change_scene_to_file("res://prototypes/eod_miracles/miracle_lab.tscn")

func _restart() -> void:
	_reset(wet_start)

func _reset(wet: bool) -> void:
	wet_start = wet
	model = Patch.new(wet)
	land.g = model
	land.queue_redraw()
	effects.g = model
	effects.cast = {}
	effects.queue_redraw()
	focus = Patch.START
	direction = "N"
	fraction = 0
	power = "spark"
	_play(0)

func _cancel() -> void:
	model.cancel()
	pending = {}
	result = ""
	reason = ""
	_pointer = -1
	_sync()

func _direction(key: String) -> void:
	direction = key
	_aim("gust")

func _aim(key: String) -> void:
	speed = 0
	power = key
	_cancel()
	var q := model.quote(power,focus,direction)
	if q.ok: pending = q
	else: reason = q.error
	_sync()

func _confirm() -> void:
	if not pending: return
	var reply := model.commit(pending)
	if reply.ok:
		var r: Dictionary = reply.receipt
		if not reply.replay: effects.flash(pending)
		match power:
			"spark","lightning":
				result = "Ignited" if r.fires_changed else "Flash only. No ignition"
			"gust": result = "Wind turned "+NAMES[direction].to_lower()
			_: result = "1 fire put out" if r.fires_changed == 1 else "%d fires put out" % r.fires_changed
		result += "    ·    −%d reserve" % pending.cost
		land.queue_redraw()
	else:
		reason = reply.error
	pending = {}
	_sync()

func _play(rate: int) -> void:
	speed = rate
	_cancel()

func _step() -> void:
	_play(0)
	fraction = 0
	_advance()

func _advance() -> void:
	model.advance()
	effects.queue_redraw()
	if model.tick == Patch.END:
		speed = 0
		fraction = 0
	land.queue_redraw()
	_sync()

func _process(delta: float) -> void:
	effects.animate(delta)
	fraction += delta*speed
	while fraction >= 1.0-0.0000001 and speed:
		fraction = maxf(0.0,fraction-1)
		_advance()

func _notification(what: int) -> void:
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		_play(0)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		_play(0)
		return
	if event.device == InputEvent.DEVICE_ID_EMULATION or model.tick == Patch.END: return
	if not (event is InputEventScreenTouch or event is InputEventMouseButton): return
	if event is InputEventMouseButton and event.button_index != MOUSE_BUTTON_LEFT: return
	var id: int = event.index if event is InputEventScreenTouch else -2
	var i := Art.target(to_local(event.position))
	if event.pressed:
		if i < 0 or _pointer != -1: return
		_play(0)
		_pressed = i
		_pointer = id
	elif _pointer == id:
		_pointer = -1
		if i == _pressed:
			focus = i
			_aim(power)
	else: return
	get_viewport().set_input_as_handled()

func _text(x: float,y: float,s: String,size := 18,ink := CREAM,font: Font = _sans) -> void:
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,ink)

func _draw() -> void:
	draw_rect(Rect2(0,0,1440,80),INK)
	draw_rect(Rect2(1020,80,420,730),PANEL)
	draw_rect(Rect2(0,690,1020,120),INK)
	_text(32,51,"Fire & Weather",36,CREAM,_serif)
	_text(542,46,"Reserve",17,MUTED,_bold)
	for i in 5:
		var p := Vector2(632+i*23,40)
		draw_colored_polygon([p+Vector2(0,-10),p+Vector2(7,0),p+Vector2(0,10),p+Vector2(-7,0)],
			GOLD if i < model.reserve else Color("465574"))
	_text(781,46,"Tick  %02d / %d" % [model.tick,Patch.END],18,CREAM,_bold)
	_map()
	_panel()

func _map() -> void:
	for i in 9:
		var x := Art.center(i).x
		draw_circle(Vector2(x,174),12,Color("182033da"))
		_text(x-5,179,String.chr(65+i),14,CREAM,_bold)
	for i in 5:
		var y := Art.center(i*9).y
		draw_circle(Vector2(42,y),12,Color("182033da"))
		_text(38,y+5,str(1+i),14,CREAM,_bold)
	var tint: Color = ROSE if reason else TINT[power]
	if pending:
		for i: int in pending.area:
			var rect := Rect2(Art.center(i)-Art.TILE/2+Vector2.ONE,Art.TILE-Vector2(2,2))
			draw_rect(rect,Color(tint,0.18))
			if power != "gust": draw_rect(rect,tint,false,2)
		if power == "gust":
			draw_rect(Art.BOUNDS,tint,false,3)
			for row in [1,2,3]:
				var p := Art.center(row*9+row*2)
				_arrow(p,Vector2(Patch.DIRECTIONS[direction]),tint)
		elif power in ["spark","lightning"]:
			var targets := model.fan(focus,model.wind)
			for target: int in targets:
				var d := (Art.center(target)-Art.center(focus)).normalized()
				var p := Art.center(focus)+d*64
				_arrow(p,d,CREAM if targets[target] >= 50 else Color("ffe8c4a6"))
	if power != "gust" and model.tick < Patch.END:
		var p := Art.center(focus)
		draw_arc(p,31,0,TAU,48,Color("482735a7"),5,true)
		draw_arc(p,31,0,TAU,48,tint,2.6,true)
		for k in 4:
			var d := Vector2.RIGHT.rotated(k*PI/2)
			draw_line(p+d*26,p+d*38,tint,3,true)
	draw_rect(Rect2(0,646,1020,44),Color("141e31dc"))
	for i in 4:
		draw_circle(Vector2(41+126*i,668),6,[GOLD,Color("aacc76"),BLUE,Color("bb99b9")][i])
		_text(57+i*126,674,["Dry","Damp","Wet","Rock"][i],17,CREAM,_bold)
	var guide := "Tap a tile to aim. Confirm to cast."
	if model.tick == Patch.END: guide = "Restart to run another trial."
	elif model.heat: guide = "Cottage exposure    %d / 3" % model.heat
	elif pending and power == "gust": guide = "Choose a direction, then cast."
	elif model.fire.count(0) < Patch.COUNT: guide = "Fire spreads with the wind."
	_text(628,674,guide,18,CREAM,_bold)

func _arrow(p: Vector2,d: Vector2,c: Color) -> void:
	for width in [6,3]:
		var ink := Color("28243880") if width == 6 else c
		draw_line(p-d*13,p+d*12,ink,width,true)
		draw_polyline([p+d*3-d.orthogonal()*8,p+d*12,p+d*3+d.orthogonal()*8],ink,width,true)

func _rule(y: int) -> void:
	draw_line(Vector2(1048,y),Vector2(1409,y),Color("415069"),1)

func _forecast() -> String:
	var f := model.fan(focus,model.wind)
	var d: Vector2i = Patch.DIRECTIONS[model.wind]
	var at := Patch.xy(focus) + d
	var side := Vector2i(-d.y,d.x)
	return "If lit    ·    Ahead %d%%    Sides %d%% / %d%%" % [f.get(Patch.cell(at),0),
		f.get(Patch.cell(at-side),0),f.get(Patch.cell(at+side),0)]

func _panel() -> void:
	_text(1048,115,"START A NEW TRIAL",16,GOLD,_bold)
	_text(1048,221,"Wind toward",16,MUTED,_bold)
	_text(1237,221,"Burning",16,MUTED,_bold)
	var timer := "  ·  %dt" % model.gust_left if model.gust_left else ""
	_text(1048,254,NAMES[model.wind]+timer,24,CREAM,_bold)
	var burning := Patch.COUNT-model.fire.count(0)
	_text(1237,254,"1 tile" if burning == 1 else "%d tiles" % burning,24,CREAM,_bold)
	_rule(278)
	var done := model.tick == Patch.END
	var color: Color = TINT[power]
	_text(1048,324,"Trial finished" if done else power.capitalize(),34,CREAM,_serif)
	if not done: _text(1317,321,"Cost   %d" % Patch.COST[power],18,color,_bold)
	var wet := model.moisture[focus]
	var tile := "%s%d" % [String.chr(65+focus%9),Patch.xy(focus).y+1]
	var cells := model.area(power,focus)
	var caption := "%s    ·    %d tiles" % [tile,cells.size()] if cells.size() > 1 else tile+"    ·    1 tile"
	if power == "gust": caption = "All 45 tiles    ·    3 ticks"
	_text(1048,361,"Restart to try another route." if done else caption,19,color,_bold)
	if power != "gust":
		_text(1048,393,"Fuel    %d / 3        Moisture    %d%%" % [model.fuel[focus],wet],18,MUTED)
	if not done:
		var title := ""
		var hint := ""
		var risk := ""
		match power:
			"spark","lightning":
				title = "Ignition   %d%%" % model.chance(focus)
				if pending: _text(1048,468,_forecast(),17,MUTED)
				hint = "A miss still costs reserve." if model.chance(focus) == 50 else "Arrows show possible spread."
				risk = "Wind can carry fire to the cottage."
				if model.fan(focus,model.wind).is_empty(): risk = "No open path in this wind."
				if Patch.xy(focus)-Patch.xy(Patch.HOUSE) in Patch.CROSS:
					risk = "Next to the cottage. Heat risk now."
			"gust":
				title = "Choose where the wind blows"
				hint = "Fire can turn toward the cottage."
				risk = "East wind returns after 3 ticks."
			"extinguish","rain":
				var count := cells.filter(func(i: int) -> bool: return model.fire[i] > 0).size()
				title = "Puts out 1 burning tile" if count == 1 else "Puts out %d burning tiles" % count
				hint = "Soaks the highlighted ground."
				risk = "Fire can still spread outside it."
		if reason:
			title = reason
			hint = "No reserve spent. Try another aim."
			risk = ""
		elif result:
			title = result
			hint = "Step or play to follow the trial."
			risk = ""
			if power in ["extinguish","rain"] and burning:
				risk = "Fire remains outside the area."
		elif not pending:
			title = "Choose a tile or power"
			hint = "Aim pauses the trial."
			risk = "Keep flames away from the cottage."
		_text(1048,431,title,19,ROSE if reason else CREAM,_bold)
		_text(1048,520,hint,18,MUTED)
		_text(1048,550,risk,18,ROSE)
	else:
		_text(1048,442,"Casts    %d        Reserve left    %d" % [model.commands.size(),model.reserve],18,CREAM,_bold)
		_text(1048,486,"The patch is frozen at tick 16.",18,MUTED)
	_rule(672)
	_text(1048,712,"Cottage exposure",21,CREAM,_bold)
	for j in 3:
		draw_rect(Rect2(1288+42*j,697,34,14),ROSE if j < model.heat else Color("45546c"))
	_text(1048,745,"+1 per tick next to fire. Capped at 3.",17,MUTED)
	_text(1048,785,"M3    /    Mock fire & cottage    ·    Trial costs",16,GOLD,_bold)

func _power_icon(b: Button,key: String) -> void:
	var c: Color = TINT[key]
	var p := Vector2(33,39)
	b.draw_circle(p,23,Color(INK,0.6))
	match key:
		"spark":
			for j in 8:
				var d := Vector2.RIGHT.rotated(j*PI/4)
				b.draw_line(p+d*5,p+d*(17 if j%2 == 0 else 10),c,2.6,true)
			b.draw_circle(p,3,c)
		"lightning":
			b.draw_colored_polygon([p+Vector2(3,-16),p+Vector2(-11,2),p+Vector2(-2,2),
				p+Vector2(-7,16),p+Vector2(12,-4),p+Vector2(3,-4),p+Vector2(9,-16)],c)
		"gust":
			for j in 3:
				var q := p+Vector2(6 if j != 1 else 12,-6+j*7)
				b.draw_line(q-Vector2(19,0),q,c,2,true)
				b.draw_arc(q-Vector2(0,3),3,-PI/2,PI/2,14,c,2,true)
		"rain":
			for j in 3:
				b.draw_circle(p+Vector2(-8+j*8,-5-4*int(j == 1)),6,c)
				var q := p+Vector2(-6+j*8,5)
				b.draw_line(q,q+Vector2(-3,7),c,2.5,true)
		"extinguish":
			b.draw_colored_polygon([p+Vector2(0,-16),p+Vector2(9,2),p+Vector2(-9,2)],c)
			b.draw_circle(p+Vector2(0,4),9,c)
			b.draw_arc(p+Vector2(0,4),6,PI*0.5,PI,10,INK,2,true)
	b.draw_string(_bold,Vector2(64,35),key.capitalize(),HORIZONTAL_ALIGNMENT_LEFT,-1,18,CREAM)
	var left: int = model.ready[key]-model.tick
	var hint := "Ready in %dt" % left if left > 0 else "%d reserve" % Patch.COST[key]
	b.draw_string(_sans,Vector2(64,58),hint,HORIZONTAL_ALIGNMENT_LEFT,-1,16,c)
