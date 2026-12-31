extends "inspector.gd"
## Daybook replay is lazy per ward. Only a real scheduling run produces the
## ribbon and live relationships. Moving the cursor cannot award a service.
const Run = preload("day_run.gd")
const Yard = Run.Yard
const Board = preload("day_map.gd")
const SIZE := Vector2(1192,674)
const COLORS := {"Travel":"8acde7","Work":"ffbf69","Meal":"e68265","Rest":"b3a0e8",
	"Visit":"69d4ac","Wait":"627f77"}
const LABELS := {"eat":"Eat a meal","rest":"Take a rest","sleep":"Sleep at home","idle":"Waiting"}
const PHASE := {"walk":"Walking","carry":"Carrying","load":"Loading","visit":"Together",
	"meet":"Meeting up","service":"At the station","work":"Working","reply":"Request sent",
	"wait":"Waiting","sleep":"Sleeping"}
var source: RefCounted
var cache := {}
var run: RefCounted
var board := Board.new()
var people_buttons := []
var tabs := []
var weather: Button
var meet: Button
var play: Button
var speed: Button
var next: Button
var previous: Button
var later: Button
var earlier: Button
var strip := Control.new()
var cursor := 0
var rate := 4
var playing := false
var wet := false
var ward := 0
var selected := 0
var day := 0

func mount() -> void:
	mount_page(SIZE,_paint)
	for h in 4:
		tabs.append(_button(Yard.NAMES[h],Rect2(218+151*h,22,143,40),choose.bind(h,0),true))
	weather = _button("Quiet",Rect2(838,22,127,40),switch_weather)
	for slot in 10:
		var b := _button("",Rect2(22,91+slot*41,212,36),pick_slot.bind(slot),true)
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.add_theme_font_size_override("font_size",15)
		var label := Label.new()
		b.add_child(label)
		label.position = Vector2(95,6)
		label.size = Vector2(105,24)
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_size_override("font_size",14)
		label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		people_buttons.append(b)
	page.add_child(board)
	board.position = Vector2(250,91)
	board.size = Vector2(554,365)
	board.face = bold
	board.clip_contents = true
	board.picked.connect(pick)
	meet = _button("Find next visit   ›",Rect2(839,446,308,36),next_visit)
	page.add_child(strip)
	strip.position = Vector2(25,550)
	strip.size = Vector2(1141,31)
	strip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	strip.gui_input.connect(_scrub)
	play = _button("Play",Rect2(24,606,95,44),toggle)
	speed = _button("4×",Rect2(127,606,70,44),cycle)
	previous = _button("‹  Activity",Rect2(214,606,117,44),jump.bind(-1))
	next = _button("Activity  ›",Rect2(339,606,117,44),jump.bind(1))
	earlier = _button("‹  Day",Rect2(800,606,93,44),change_day.bind(-1))
	later = _button("Day  ›",Rect2(1073,606,93,44),change_day.bind(1))

func open(src: RefCounted, who: int, rain: bool) -> void:
	if source!=src:
		cache.clear()
		source = src
	wet = rain
	cursor = 0
	rate = 4
	playing = true
	show()
	for h in 4:
		if who in src.initial.households[h].member_ids:
			choose(h,who)
			return

func choose(h: int, who: int) -> void:
	ward = h
	var key := h+4*int(wet)
	if not cache.has(key):
		var projection := Run.new(source,h,wet)
		projection.simulate()
		cache[key] = projection
	run = cache[key]
	board.run = run
	for i in tabs.size(): tabs[i].set_pressed_no_signal(i==h)
	weather.text = "Rain  ⇄" if wet else "Quiet  ⇄"
	pick(who if who else run.people.keys()[0])

func switch_weather() -> void:
	wet = not wet
	choose(ward,selected)

func pick_slot(index: int) -> void:
	pick(run.people.keys()[posmod(index,10)])

func pick(id: int) -> void:
	selected = id
	board.chosen = id
	for w: Dictionary in run.people.values():
		var b: Button = people_buttons[w.slot]
		b.text = "   "+w.name
		b.set_pressed_no_signal(id==w.id)
		var label := b.get_child(0) as Label
		label.text = Yard.ROLES[w.role]
		label.add_theme_color_override("font_color",Color(INK if id==w.id else Board.COLORS[w.role]))
	_refresh()

func seek(t: int) -> void:
	cursor = clampi(t,0,Run.LENGTH)*1000000
	playing = false
	_refresh()

func _scrub(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT) or \
			(e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT):
		seek(day*Yard.DAY+roundi(clampf(e.position.x/strip.size.x,0,1)*_span()))

func next_visit() -> void:
	var first := -1
	for e: Dictionary in run.people[selected].events:
		if e.key!="socialize" or e.end>Run.LENGTH: continue
		var when: int = e.legs.back()[1]
		if first<0: first = when
		if when*1000000>cursor:
			seek(when)
			return
	if first>=0: seek(first)

func change_day(direction: int) -> void:
	seek((day+direction)*Yard.DAY)

func jump(direction: int) -> void:
	var events: Array = run.people[selected].events
	if direction>0:
		for e: Dictionary in events:
			if e.start*1000000>cursor:
				seek(e.start)
				return
		seek(Run.LENGTH)
	else:
		for i in range(events.size()-1,-1,-1):
			if events[i].start*1000000<cursor:
				seek(events[i].start)
				return
		seek(0)

func toggle() -> void:
	if cursor==Run.LENGTH*1000000: cursor = 0
	playing = not playing
	_refresh()

func cycle() -> void:
	rate = {1:4,4:16,16:1}[rate]
	_refresh()

func _process(delta: float) -> void:
	if not visible or not playing: return
	cursor = mini(cursor+roundi(delta*1000000)*rate,Run.LENGTH*1000000)
	_refresh()

func _refresh() -> void:
	if cursor>=Run.LENGTH*1000000: playing = false
	board.time = cursor/1000000.0
	@warning_ignore("integer_division")
	day = cursor/(Yard.DAY*1000000)
	play.text = "Replay" if cursor>=Run.LENGTH*1000000 else ("Pause" if playing else "Play")
	speed.text = "%d×"%rate
	earlier.disabled = day==0
	later.disabled = (day+1)*Yard.DAY>=Run.LENGTH
	board.queue_redraw()
	page.queue_redraw()

func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_D,KEY_ESCAPE: close()
		KEY_SPACE: toggle()
		KEY_R: seek(0)
		KEY_RIGHT: jump(1)
		KEY_LEFT: jump(-1)
		KEY_UP: pick_slot(run.people[selected].slot-1)
		KEY_DOWN: pick_slot(run.people[selected].slot+1)
		KEY_V: next_visit()
		_: return
	get_viewport().set_input_as_handled()

func _span() -> int:
	return mini(Yard.DAY,Run.LENGTH-day*Yard.DAY)

static func _group(key: String, phase: String) -> String:
	match phase:
		"walk","carry": return "Travel"
		"load","work": return "Work"
		"sleep","service": return "Meal" if key=="eat" else "Rest"
		"visit": return "Visit"
	return "Wait"

func _timeline(w: Dictionary) -> void:
	var first := day*Yard.DAY
	var last := first+_span()
	var ribbon_scale := strip.size.x/_span()
	_line(25,534,"%s   /   Day %d"%[w.name,day+1],18,PAPER,true)
	var watch := Run.bedtime(w,first)<Yard.DAY/2
	_line(275,533,"Evening watch" if watch else "Day shift",15,MUTED,true)
	var x := 504
	for group in COLORS:
		_box(x,521,13,13,COLORS[group],3)
		_line(x+21,533,group,15,PAPER)
		x += 111
	_box(21,546,1149,39,"0a2422",7)
	for e: Dictionary in w.events:
		if e.start>=last: break
		if e.end<=first: continue
		for phase: Array in e.legs:
			var a := maxi(first,phase[1])
			var b := mini(last,phase[2])
			if b<=a: continue
			var tint: String = COLORS[_group(e.key,phase[0])]
			page.draw_rect(Rect2(25+(a-first)*ribbon_scale,550,maxf(1,(b-a)*ribbon_scale-1),31),Color(tint))
	var here: float = 25+(board.time-first)*ribbon_scale
	page.draw_line(Vector2(here,544),Vector2(here,587),Color(PAPER),3)
	page.draw_circle(Vector2(here,545),5,Color(PAPER))

func _card(w: Dictionary, t: int) -> void:
	var e := Run.event_at(w,t)
	var phase: String = Run.phase_at(e,t)[0]
	var color: String = COLORS[_group(e.key,phase)]
	var status: String = PHASE[phase].to_upper()
	if phase=="service": status = "EATING" if e.key=="eat" else "RESTING"
	if e.key=="sleep" and phase=="walk": status = "HEADING HOME"
	if t==Run.LENGTH: status = "END OF SAMPLE"
	var activity: String = LABELS.get(e.key,Yard.JOBS.get(e.key,{}).get("label",""))
	if phase=="service": activity = "Meal at the table" if e.key=="eat" else "Break on the mat"
	if e.partner: activity = "Visit "+run.people[e.partner].name
	_box(820,91,346,405,PAPER,13)
	_line(839,126,w.name,26,INK,true)
	_line(839,152,Yard.ROLES[w.role]+"   ·   Backup "+Yard.ROLES[w.second].to_lower(),16,"38594e",true)
	_line(839,178,"Duty    "+Yard.JOBS[w.duty].label,16,INK)
	_box(834,193,318,115,"21433c",10)
	_line(849,217,status+"    ·    T%d"%t,14,color if phase!="wait" else MUTED,true)
	_line(849,244,activity,20,PAPER,true,287)
	page.draw_multiline_string(font,Vector2(849,269),e.reason,HORIZONTAL_ALIGNMENT_LEFT,285,15,2,Color("d6e7de"))
	var visits := {}
	var work := 0
	var food := 0
	var rest := 0
	var sleep := 0
	var walk := 0
	var latest := 0
	for job: Dictionary in w.events:
		if job.start>t: break
		for leg: Array in job.legs:
			var length := maxi(0,mini(t,leg[2])-leg[1])
			if leg[0] in ["walk","carry"]: walk += length
			if leg[0] in ["load","work"]: work += length
		if job.end>t: continue
		if job.key=="eat": food += 1
		if job.key=="rest": rest += 1
		if job.key=="sleep": sleep += 1
		if job.partner:
			latest = job.partner
			visits[latest] = visits.get(latest,0)+1
	_line(839,334,"Meals  %d   ·   Rest  %d   ·   Sleep  %d"%[food,rest,sleep],15,INK,true,310)
	_line(839,358,"Ticks    %d walking   ·   %d working"%[walk,work],15,"416355",false,310)
	var neighbor: int = e.partner if e.partner else (latest if latest else w.friend)
	var tag := "Meeting" if e.partner else ("Last visit" if latest else "Neighbor")
	_line(839,392,"%s    %s"%[tag,run.people[neighbor].name],17,INK,true)
	var relation := [0,0]
	for row: Array in run.social.history:
		if row[0]>t: break
		if (row[1]==w.id and row[2]==neighbor) or (row[2]==w.id and row[1]==neighbor):
			relation = [row[4],row[5]]
	_line(839,418,"Prior visits  %d    ·    Shared tasks  %d"%relation,15,"416355",false,310)

func _paint() -> void:
	if not run: return
	var t := int(board.time)
	var w: Dictionary = run.people[selected]
	_box(0,0,SIZE.x,int(SIZE.y),"122e2b",18)
	_line(24,49,"Village days",26,PAPER,true)
	_line(26,78,"HOUSEHOLD     /     %02d"%[ward+1],13,MUTED,true)
	_line(250,78,"DAILY ROUTINES     /     SANDBOX",13,MUTED,true)
	_line(822,78,"FOLLOWING    /    TOTALS SO FAR",13,MUTED,true)
	_box(250,462,554,34,"234741",8)
	var state: Array = run.yard.stages[0]
	for row: Array in run.yard.stages:
		if row[0]>t: break
		state = row
	var stage: String = ["Plot","Frame","Walls","Roof","Fitted"][state[3]]
	var water := 0
	for x in run.yard.deliveries:
		if x>t: break
		water += 1
	_line(263,485,"Home    %s    ·    %d / 6 delivered"%[stage,state[1]],16,PAPER,true)
	_line(650,485,"Water trips   %d"%water,15,"a5e3f1",true)
	_card(w,t)
	_timeline(w)
	_line(492,634,"Tick  %d  /  %d"%[t,Run.LENGTH],17,MUTED,true)
	_line(922,634,"Day  %d  /  7"%[day+1],18,PAPER,true)
