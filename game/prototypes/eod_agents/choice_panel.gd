extends CanvasLayer
## Modal inspector for the direct prototype. Clock and camera stay put.
signal closed
const Cases = preload("choice_cases.gd")
const Model = preload("choice_model.gd")
const SIZE := Vector2(990,596)
const PAPER := "fff3d8"
const GOLD := "ffce7e"
const MINT := "8ae2c0"
const MUTED := "b3cfc5"
const INK := "163733"
const TABS := ["Forester","Carrier","Fern","Village records"]
const OFFERS := [["Meal available","Path to tree open"],["Mat available","Timber ready"],["Gale available","Cairn open"]]
var page := Control.new()
var veil := ColorRect.new()
var tabs := []
var switches := []
var nav := []
var slider := HSlider.new()
var reset: Button
var back: Button
var font: Font
var bold := FontVariation.new()
var current := 0
var templates := {}
var model := {}
var result := {}
var records := {}
var names := {}
var person := 0
var tick := 0

func _style(color: String, radius := 9) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(color)
	box.set_corner_radius_all(radius)
	return box

func _button(caption: String, rect: Rect2, callback: Callable, toggle := false) -> Button:
	var b := Button.new()
	page.add_child(b)
	b.text = caption
	b.toggle_mode = toggle
	b.position = rect.position
	b.size = rect.size
	b.add_theme_font_size_override("font_size",16)
	b.add_theme_font_override("font",bold)
	b.add_theme_color_override("font_color",Color(PAPER))
	b.add_theme_color_override("font_hover_color",Color.WHITE)
	b.add_theme_color_override("font_pressed_color",Color(INK))
	b.add_theme_color_override("font_hover_pressed_color",Color(INK))
	b.add_theme_stylebox_override("normal",_style("30564e"))
	b.add_theme_stylebox_override("hover",_style("407568"))
	b.add_theme_stylebox_override("pressed",_style(MINT))
	b.add_theme_stylebox_override("hover_pressed",_style("a1f2d4"))
	b.pressed.connect(callback)
	return b

func mount() -> void:
	hide()
	for key in Cases.KEYS: templates[key] = Cases.make(key)
	templates["initial"] = Cases.make("carrier",false)
	layer = 5
	font = ThemeDB.fallback_font
	bold.base_font = font
	bold.variation_embolden = 0.7
	add_child(veil)
	veil.color = Color("091e20ad")
	add_child(page)
	page.size = SIZE
	page.draw.connect(_paint)
	back = _button("Back to village    ×",Rect2(780,22,178,40),close)
	for i in TABS.size():
		tabs.append(_button(TABS[i],Rect2(32+i*234,81,224,42),select.bind(i),true))
	page.add_child(slider)
	slider.position = Vector2(57,323)
	slider.size = Vector2(344,34)
	slider.max_value = 10000
	slider.step = 1
	for item in ["slider","grabber_area","grabber_area_highlight"]:
		var rail := _style("adc2a9" if item=="slider" else "257260",5)
		rail.content_margin_top = 5
		rail.content_margin_bottom = 5
		slider.add_theme_stylebox_override(item,rail)
	slider.self_modulate = Color("d0e7d6")
	slider.value_changed.connect(func(_value): _recalculate())
	for i in 2:
		switches.append(_button("",Rect2(56,373+i*49,346,40),_recalculate,true))
	switches.append(_button("Withdraw after scoring",Rect2(706,508,226,42),_recalculate,true))
	switches[2].tooltip_text = "Remove capacity after the choice. The preference stays recorded."
	reset = _button("Reset inputs",Rect2(56,499,346,42),select.bind(-1))
	nav.append(_button("‹   Previous",Rect2(56,488,164,42),_step.bind(-1)))
	nav.append(_button("Next   ›",Rect2(238,488,164,42),_step.bind(1)))
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var size := get_viewport().get_visible_rect().size
	veil.size = size
	var k := minf(1.0,minf((size.x-24)/SIZE.x,(size.y-24)/SIZE.y))
	page.scale = Vector2.ONE*k
	page.position = ((size-SIZE*k)/2).round()

func open(rows: Dictionary, roster: Dictionary, selected: int, time: int) -> void:
	records = rows
	names = roster
	tick = time
	person = selected if records.has(selected) else (records.keys().front() if records else 0)
	tabs[3].disabled = records.is_empty()
	tabs[3].text = "Meals and rests"
	show()
	select(0)

func close() -> void:
	hide()
	closed.emit()

func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo: return
	if event.keycode in [KEY_ESCAPE,KEY_C]:
		get_viewport().set_input_as_handled()
		close()

func _step(delta: int) -> void:
	var ids: Array = records.keys()
	person = ids[posmod(ids.find(person)+delta,ids.size())]
	page.queue_redraw()

func select(index: int) -> void:
	if index>=0:
		current = index
		tabs[index].grab_focus()
	for i in tabs.size():
		tabs[i].set_pressed_no_signal(i==current)
		tabs[i].add_theme_stylebox_override("pressed",_style(GOLD))
	var village := current==3
	for b in switches+[reset,slider]: b.visible = not village
	for b in nav: b.visible = village
	if village:
		page.queue_redraw()
		return
	for i in switches.size(): switches[i].set_pressed_no_signal(i!=2)
	slider.set_value_no_signal([3000,1600,7854][current])
	_recalculate()

func _recalculate() -> void:
	var a: bool = switches[0].button_pressed
	var b: bool = switches[1].button_pressed
	for i in 2:
		switches[i].text = OFFERS[current][i]+("    ·    Yes" if switches[i].button_pressed else "    ·    No")
	var hold: bool = switches[2].button_pressed
	switches[2].text = "Undo withdrawal" if hold else "Withdraw after scoring"
	model = templates["initial" if current==1 and not b else Cases.KEYS[current]].duplicate(true)
	match current:
		0:
			model.person.needs.hunger_bps = int(slider.value)
			if not a: model.fixture.meal.portions = 0
			model.tasks[1].reachable = b
		1:
			model.person.needs.energy_bps = int(slider.value)
			model.mat = a
		2:
			model.person.traits.sociability = int(slider.value)
			if not a: model.context.social_partner_id = 0
			if not b: model.context.erase("field")
	result = Model.evaluate(model,hold)
	page.queue_redraw()

func _box(x: int, y: int, w: float, h: int, color: String, radius := 10) -> void:
	page.draw_style_box(_style(color,radius),Rect2(x,y,w,h))

func _line(x: int, baseline: int, text: String, pixels: int, tint: String, strong := false, limit := 0) -> void:
	var face: Font = bold if strong else font
	if limit: assert(face.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels).x<=limit,text)
	page.draw_string(face,Vector2(x,baseline),text,HORIZONTAL_ALIGNMENT_LEFT,-1,pixels,Color(tint))

func _paint() -> void:
	_box(0,0,990,596,"102d2c",20)
	_line(32,51,"Villager choices",29,PAPER,true)
	_line(318,48,"Preview only    ·    Paused at tick %d"%tick,16,MUTED)
	_box(32,145,394,421,PAPER,14)
	_box(444,145,514,421,"1c3e3b",14)
	if current==3:
		_record()
		return
	var key: String = result.preference.action
	_line(56,181,["FIRST HOME    /    201","FIRST HOME    /    202","BASED ON RAIN    /    #751"][current],14,"337663",true)
	_line(56,220,["Timber or a meal?","One more trip?","Company or prayer?"][current],24,INK,true)
	var copy: Array = [
		["One shelter place is missing.","A marked tree stands 9 m away."],
		["Later example · 3 loose units." if model.get("loose",0) else "At the start · no loose timber.",
			"Each trip carries up to 2 units."],
		["Fern remembers the rain.","At tick 96, Fern chose Gale."]][current]
	for i in 2: _line(56,250+i*23,copy[i],17,INK,false,348)
	_line(56,315,["Hunger","Fatigue","Sociability"][current],18,INK,true)
	_line(302,315,"%.2f%%"%(slider.value/100.0),18,"246653",true)
	_outcome(key,result.preference.reason,result.tie_break)
	var order := [model.tasks[0].kind,model.tasks[1].kind,"idle"]
	for i in order.size():
		var action: String = order[i]
		var reason := ""
		for exclusion in result.excluded:
			if exclusion.kind==action: reason = exclusion.reason
		_bar(i,action,result.scores,reason,"Gale",key)
	_line(470,506,"HOUSEHOLD",13,MUTED,true)
	_line(470,536,result.household.status,16,GOLD,true,232)
	switches[2].visible = key!="idle"

func _record() -> void:
	var r: Dictionary = records[person]
	var selected: String = r.original.selected_action
	var actor: String = names[person]
	_line(56,181,"RECORDED    /    %d s    /    #%d"%[r.tick,r.event],14,"337663",true)
	_line(56,222,actor,29,INK,true)
	_line(56,255,"Original choice",16,"337663")
	_line(56,284,Model.title(selected),22,INK,true)
	_line(56,340,"Possible visit",16,"337663")
	var neighbor: String = names.get(r.partner,"a neighbor")
	if r.partner:
		_line(56,371,neighbor+" was 5 m away.",18,INK,true)
		var reply: Dictionary = records[r.partner].proposal
		_line(56,402,neighbor+" prefers",16,INK)
		_line(56,429,Model.title(reply.selected_action,actor),19,INK,true)
	else:
		_line(56,371,r.excluded,18,INK,true)
	_line(56,471,"Meals and rests    ·    %d of %d"%[records.keys().find(person)+1,records.size()],15,"337663")
	var f: Dictionary = r.proposal if r.partner else r.original
	_outcome(f.selected_action,"If the visit were offered" if r.partner else "Original offers only",f.tie_break,neighbor)
	for i in 3:
		_bar(i,[selected,"socialize","idle"][i],f.candidates,r.excluded,neighbor,f.selected_action)
	_line(470,506,"HOUSEHOLD    /    PREVIEW ONLY",13,MUTED,true)
	var message := "No additional visit offered."
	if r.partner: message = "Both prefer a visit." if r.mutual else "No mutual choice to visit."
	_line(470,536,message+" The original job stays.",16,GOLD,true,465)

func _outcome(key: String, reason: String, tie: Dictionary, neighbor := "Gale") -> void:
	_line(470,181,"PREFERENCE",14,MINT,true)
	_line(470,217,Model.title(key,neighbor),26,PAPER,true,456)
	if tie: reason = "Equal scores    ·    Seeded pick %d of %d"%[tie.selected_index+1,tie.action_keys.size()]
	_line(470,244,reason,16,MUTED)

func _bar(i: int, action: String, rows: Array, why: String, neighbor: String, winner: String) -> void:
	var y := 280+i*75
	var color := GOLD if action==winner else MINT
	_line(470,y,Model.title(action,neighbor),17,(color if why.is_empty() else MUTED),true)
	if why:
		_line(470,y+24,"Excluded    ·    "+why,15,"ffc0a4",false,450)
		return
	var row: Dictionary = rows.filter(func(r):return r.action_key==action).front()
	var score: int = row.final_score
	var limit := 100
	for candidate in rows: limit = maxi(limit,candidate.final_score)
	_line(894,y,str(score),18,color,true)
	_box(470,y+9,458,6,"32544f",3)
	if score>0: _box(470,y+9,458.0*score/limit,6,color,3)
	var detail := "Always available"
	if row.has("legs"):
		detail = "%d of %d units    ·    %d base × %.2f for %d s walking"%[
			row.units,row.required,row.base_desire,row.modifiers[0].bps/10000.0,row.walking_ticks]
	elif action!="idle":
		var need: String = {"eat":"Hunger","rest":"Fatigue","socialize":"Social need","pray":"Social need"}[action]
		detail = "%s %d    ·    Trait factor × %.4f"%[need,row.base_desire,row.modifiers[0].bps/10000.0]
	if row.continuation_component: detail += "    + 5 continuing"
	_line(470,y+36,detail,15,MUTED,false,460)
