extends "inspector.gd"
## Playback reads completed frames, so seeking can never trigger a second job.
const Run = preload("crew_run.gd")
const MapView = preload("crew_map.gd")
const SIZE := Vector2(1112,640)
var board := MapView.new()
var tabs := []
var slider := HSlider.new()
var play: Button
var speed: Button
var previous: Button
var next: Button
var data := {}
var marks := []
var cursor := 0
var playing := false
var rate := 1

func mount() -> void:
	mount_page(SIZE,_paint)
	for i in Run.KEYS.size():
		var b := _button(Run.TITLES[i],Rect2(26+i*153,76,142,40),select.bind(i),true)
		b.add_theme_stylebox_override("pressed",_style(GOLD))
		tabs.append(b)
	page.add_child(board)
	board.position = Vector2(26,134)
	board.size = Vector2(674,355)
	board.clip_contents = true
	board.face = bold
	play = _button("Pause",Rect2(26,574,99,42),toggle)
	speed = _button("1×",Rect2(135,574,64,42),cycle)
	previous = _button("‹   Event",Rect2(215,574,99,42),jump.bind(-1))
	next = _button("Event   ›",Rect2(322,574,99,42),jump.bind(1))
	page.add_child(slider)
	slider.position = Vector2(443,575)
	slider.size = Vector2(481,40)
	slider.step = 1
	slider.value_changed.connect(func(t): seek(int(t)))

func open() -> void:
	show()
	rate = 1
	select(0)

func select(i: int) -> void:
	var run := Run.new(Run.KEYS[i])
	board.home = run.home
	board.fixed = run.supplier.data
	board.key = run.scenario
	data = run.replay()
	for j in tabs.size(): tabs[j].set_pressed_no_signal(i==j)
	tabs[i].grab_focus()
	marks.clear()
	for event in data.events:
		if marks.is_empty() or marks.back()!=event.tick: marks.append(event.tick)
	slider.max_value = data.frames.size()-1
	cursor = 0
	playing = true
	_show_tick()

func seek(t: int) -> void:
	cursor = clampi(t,0,data.frames.size()-1)*1000000
	playing = false
	_show_tick()

func jump(direction: int) -> void:
	if direction>0:
		for mark in marks:
			if mark*1000000>cursor:
				seek(mark)
				return
		seek(data.frames.size()-1)
	else:
		for i in range(marks.size()-1,-1,-1):
			if marks[i]*1000000<cursor:
				seek(marks[i])
				return
		seek(0)

func toggle() -> void:
	if board.frame.done: cursor = 0
	playing = not playing
	_show_tick()

func cycle() -> void:
	rate = 4 if rate==1 else 1
	_show_tick()

func _process(delta: float) -> void:
	if not visible or not playing: return
	cursor = mini(cursor+roundi(delta*1000000)*rate,(data.frames.size()-1)*1000000)
	_show_tick()

func _show_tick() -> void:
	@warning_ignore("integer_division")
	var t: int = cursor/1000000
	board.frame = data.frames[t]
	board.upcoming = data.frames[mini(t+1,data.frames.size()-1)]
	board.alpha = (cursor%1000000)/1000000.0
	if board.frame.done: playing = false
	slider.set_value_no_signal(t)
	play.text = "Replay" if board.frame.done else ("Pause" if playing else "Play")
	speed.text = "%d×"%rate
	board.queue_redraw()
	page.queue_redraw()

func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_ESCAPE,KEY_K: close()
		KEY_SPACE: toggle()
		KEY_LEFT: jump(-1)
		KEY_RIGHT: jump(1)
		KEY_R: select(Run.KEYS.find(board.key))
		_: return
	get_viewport().set_input_as_handled()

func _person(w: Dictionary, i: int) -> void:
	var y := 134+i*184
	var color := MapView.FORESTER if i==0 else MapView.CARRIER
	_box(718,y,368,171,"1c403b",12)
	_box(739,y+17,49,26,color,8)
	_line(747,y+36,str(w.id),15,INK,true)
	_line(798,y+36,"Forester" if i==0 else "Carrier",17,color,true)
	var right := "Claim %s"%w.claim if w.claim else "No claim"
	_line(973,y+35,right,14,MUTED,false,105)
	_line(739,y+74,w.activity,22,PAPER,true,332)
	page.draw_multiline_string(font,Vector2(739,y+102),w.reason,HORIZONTAL_ALIGNMENT_LEFT,328,16,2,Color("daeadc"))
	var info := "Task %d"%w.task if w.task else "On standby"
	if w.stage=="away" or w.activity=="Leaving the shift": info = "Off duty"
	if w.stage=="ready": info = "No pickup rights"
	if w.care: info += "    ·    "+("Meal first" if w.care=="eat" else "Rest first")
	if w.loaded: info += "    ·    Load held"
	_line(739,y+154,info,14,color,true,334)

func _paint() -> void:
	if data.is_empty(): return
	var f: Dictionary = board.frame
	var s: Dictionary = f.supply
	var loose: int = s["301"].loose.size()+s["302"].loose.size()
	var cargo: int = s["301"].cargo.size()+s["302"].cargo.size()
	_box(0,0,1112,640,"102d2c",18)
	_line(26,51,"First home crew",28,PAPER,true)
	_line(285,49,"Rehearsal   ·   Fixed replies",16,MUTED)
	_line(576,49,"Loose  %d     Carried  %d"%[loose,cargo],16,MUTED,true)
	_line(784,49,"Plot  %d / 6"%f.delivered,18,GOLD,true)
	for i in 2: _person(f.actors[i],i)
	_box(26,505,1060,51,"254944",10)
	var e: Dictionary = data.events[f.last-1]
	for idx in range(f.last-1,-1,-1):
		var item: Dictionary = data.events[idx]
		if item.op in ["receipt","blocked","refused","interrupt","reopened"]:
			e = item
			break
	var tag: String = "Receipt %d"%e.record.id if e.has("record") else e.op.capitalize()
	_line(45,537,"T%d    ·    %s    ·    %d"%[e.tick,tag,e.actor],16,GOLD,true,302)
	_line(360,537,e.reason,17,PAPER,false,710)
	_line(946,601,"Tick %d / %d"%[f.tick,data.frames.size()-1],16,PAPER,true,145)
