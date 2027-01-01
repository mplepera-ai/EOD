extends "inspector.gd"
## Read-only replay. A single household run drives the map, work ledger and
## decisions. Case changes leave the cursor at the same time for comparison.
const Crisis = preload("crisis_run.gd")
const Yard = Crisis.TestYard
const Map = preload("crisis_map.gd")
const Days = preload("day_panel.gd")
const SIZE := Vector2(1192,674)
const LABEL := {"wilt":"Crop alert","water":"Delivery","tended":"Row safe","return":"Visit cut short",
	"request":"Shrine requested","defer":"Shrine on hold","spare":"Shrine approved","volunteer":"Shrine duty",
	"respond":"Field duty","bridge":"Bridge closed","reopen":"Bridge open","lost":"Timber held",
	"permit":"Timber cleared","stop":"Site closed","safe":"Site clear","cover":"Relief crew",
	"home":"Home","shrine":"Shrine"}
const ALERTS := ["wilt","bridge","lost","stop","defer","return"]
var source: RefCounted
var run: RefCounted
var board := Map.new()
var tabs := []
var wards := []
var strip := Control.new()
var play: Button
var speed: Button
var previous: Button
var next: Button
var left: Button
var right: Button
var playhead := 0
var rate := 4
var playing := false
var selected := 0
var ward := 0
var scenario := Yard.CASES.find("combined")

func mount() -> void:
	mount_page(SIZE,_paint)
	for i in Yard.CASES.size():
		tabs.append(_button(Yard.LABELS[i],Rect2(194+98*i,22,92,40),change_case.bind(i),true))
	for i in 4:
		wards.append(_button(Yard.NAMES[i],Rect2(24+140*i,86,134,37),choose.bind(i),true))
	page.add_child(board)
	board.position = Vector2(24,132)
	board.size = Vector2(554,365)
	board.face = bold
	board.clip_contents = true
	board.picked.connect(pick)
	left = _button("‹",Rect2(24,508,42,51),neighbor.bind(-1))
	right = _button("›",Rect2(536,508,42,51),neighbor.bind(1))
	page.add_child(strip)
	strip.position = Vector2(25,570)
	strip.size = Vector2(1141,28)
	strip.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	strip.gui_input.connect(_scrub)
	play = _button("Play",Rect2(24,608,95,42),toggle)
	speed = _button("4×",Rect2(127,608,70,42),cycle)
	previous = _button("‹  Previous event",Rect2(213,608,168,42),jump.bind(-1))
	next = _button("Next event  ›",Rect2(390,608,151,42),jump.bind(1))

func open(src: RefCounted, who: int) -> void:
	if source!=src: run = null
	source = src
	selected = who
	scenario = Yard.CASES.find("combined")
	playhead = 39000000
	playing = true
	rate = 4
	for h in 4:
		if who in src.initial.households[h].member_ids:
			choose(h)
			show()
			return

func change_case(i: int) -> void:
	scenario = i
	choose(ward)

func choose(h: int) -> void:
	ward = h
	var key: String = Yard.CASES[scenario]
	if not run or run.yard.ward!=ward or run.yard.scenario!=key:
		run = Crisis.new(source,ward,key)
		run.simulate()
	board.run = run
	for i in tabs.size(): tabs[i].set_pressed_no_signal(i==scenario)
	for i in wards.size(): wards[i].set_pressed_no_signal(i==ward)
	pick(selected if run.people.has(selected) else run.people.keys()[0])

func pick(id: int) -> void:
	selected = id
	board.chosen = id
	_refresh()

func neighbor(direction: int) -> void:
	var slot: int = posmod(run.people[selected].slot+direction,10)
	pick(run.people.keys()[slot])

func _input(event: InputEvent) -> void:
	if not visible or not event is InputEventKey or not event.pressed or event.echo: return
	match event.keycode:
		KEY_S,KEY_ESCAPE: close()
		KEY_SPACE: toggle()
		KEY_R: seek(0)
		KEY_RIGHT: jump(1)
		KEY_LEFT: jump(-1)
		KEY_UP: neighbor(-1)
		KEY_DOWN: neighbor(1)
		_: return
	get_viewport().set_input_as_handled()

func _scrub(e: InputEvent) -> void:
	if (e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT) or \
			(e is InputEventMouseMotion and e.button_mask&MOUSE_BUTTON_MASK_LEFT):
		seek(roundi(e.position.x/strip.size.x*Crisis.LENGTH))

func seek(t: int) -> void:
	playing = false
	playhead = clampi(t,0,Crisis.LENGTH)*1000000
	_refresh()

func jump(direction: int) -> void:
	var target := Crisis.LENGTH if direction>0 else 0
	for n: Dictionary in run.yard.journal:
		if direction>0 and n.tick>int(board.time):
			target = n.tick
			break
		if direction<0 and n.tick<int(board.time): target = n.tick
	seek(target)
	for n: Dictionary in run.yard.journal:
		if n.tick==target and n.worker: pick(n.worker)

func toggle() -> void:
	if playhead>=Crisis.LENGTH*1000000: playhead = 0
	playing = not playing
	_refresh()

func cycle() -> void:
	rate = {1:4,4:16,16:1}[rate]
	_refresh()

func _process(delta: float) -> void:
	if not visible or not playing: return
	playhead = mini(playhead+roundi(delta*1000000)*rate,Crisis.LENGTH*1000000)
	_refresh()

func _refresh() -> void:
	if playhead>=Crisis.LENGTH*1000000: playing = false
	board.time = playhead/1000000.0
	play.text = "Replay" if board.time>=Crisis.LENGTH else ("Pause" if playing else "Play")
	speed.text = "%d×"%rate
	board.queue_redraw()
	page.queue_redraw()

func _follow(t: int) -> void:
	var w: Dictionary = run.people[selected]
	var e := Crisis.event_at(w,t)
	var phase: String = Crisis.phase_at(e,t)[0]
	var activity: String = Days.LABELS.get(e.key,Yard.JOBS.get(e.key,{}).get("label",""))
	if e.partner: activity = "Visit "+run.people[e.partner].name
	if e.order:
		var o: Dictionary = run.yard.offers[e.order-1]
		if o.has("roof"): activity = "Haul spare logs" if e.key=="haul" else "Build shrine"
		if phase=="carry" and e.key=="haul": activity = "Timber  ×  %d"%o.units
	if t==Crisis.LENGTH: activity = "End of sample"
	var label: String = Days.PHASE[phase] if t<Crisis.LENGTH else "Paused"
	_line(82,528,"%s    /    %s    ·    %s"%[w.name,activity,label],17,PAPER,true,450)
	_line(82,551,e.reason if t<Crisis.LENGTH else "Replay to follow another villager",15,MUTED,false,450)

func _ledger(t: int) -> void:
	var y: RefCounted = run.yard
	var home: Array = y.stages[0]
	for r: Array in y.stages:
		if r[0]<=t: home = r
	var stage: String = ["Plot","Frame","Walls","Roof","Fitted"][home[3]]
	if y.stopped>=0 and y.stopped<=t and t<y.stopped+Yard.REPAIR: stage = "Repair"
	if y.first_loss>=0 and y.first_loss<=t and (y.scenario=="shortage" or t<y.first_loss+Yard.CLEARANCE):
		stage = "No timber"
	var crop := 0
	var done := 0
	for a: Dictionary in y.alarms:
		if a.start<=t: crop += 1
		if a.finish<=t: done += 1
	var shrine := "No request"
	if y.proposal and t>=65+ward*346:
		shrine = "Wait for home" if home[3]<4 else ("Wait for crops" if crop>done else "No surplus")
	for r: Array in y.shrine:
		if r[0]<=t: shrine = ["Hauling","Posts","Roofed"][r[3]]
	_box(600,86,566,104,PAPER,12)
	for i in 3:
		var x := 618+i*182
		if i: _box(x-12,101,2,74,"dbcfae",1)
		_line(x,111,["HOME","CROP ALERTS","SHRINE"][i],13,"536d62",true)
		_line(x,143,[stage,"%d open"%(crop-done),shrine][i],19,INK,true,168)
		var spare: int = y.reserve if y.proposal and t>=65+ward*346 else 0
		_line(x,171,["%d / 6 logs delivered"%home[1],"%d resolved"%done,"%d logs offered"%spare][i],15,"365349")

func _log(t: int) -> void:
	_line(602,223,"Crew decisions",21,PAPER,true)
	_line(988,222,"AUTONOMOUS RUN",14,MINT,true)
	var events: Array = run.yard.journal.filter(func(n: Dictionary) -> bool: return n.tick<=t)
	if events.is_empty():
		_box(600,243,566,91,"204840")
		_line(621,277,"The household is on its regular schedule.",18,PAPER,true)
		_line(621,307,"Use Next event to see the next decision.",16,MUTED)
		return
	for i in mini(4,events.size()):
		var n: Dictionary = events[-1-i]
		var y := 238+i*82
		var tint := GOLD if n.kind in ALERTS else MINT
		_box(600,y,566,76,"255248" if i==0 else "1b403a")
		_box(600,y+8,4,60,tint,2)
		var by := ""
		if n.worker: by = "    /    "+str(run.people[n.worker].name)
		if n.partner: by += "  +  "+str(run.people[n.partner].name)
		_line(618,y+24,"T%d     %s%s"%[n.tick,LABEL[n.kind],by],16,tint,true,530)
		page.draw_multiline_string(font,Vector2(618,y+46),n.reason,HORIZONTAL_ALIGNMENT_LEFT,526,15,2,Color(PAPER))

func _paint() -> void:
	if not run: return
	var t := int(board.time)
	_box(0,0,SIZE.x,int(SIZE.y),"122e2b",18)
	_line(24,49,"Village trials",25,PAPER,true)
	_follow(t)
	_ledger(t)
	_log(t)
	_box(25,581,strip.size.x,6,"375e55",3)
	var scale_x := strip.size.x/Crisis.LENGTH
	_box(25,581,board.time*scale_x,6,MINT,3)
	for n: Dictionary in run.yard.journal:
		var p := Vector2(25+n.tick*scale_x,584)
		page.draw_circle(p,4,Color(GOLD if n.kind in ALERTS else "81bfad"))
	page.draw_circle(Vector2(25+board.time*scale_x,584),8,Color(PAPER))
	_line(568,635,"Tick  %d  /  1800"%t,17,PAPER,true)
	_line(805,635,"Sandbox    ·    Fixed requests and replies",16,MUTED)
