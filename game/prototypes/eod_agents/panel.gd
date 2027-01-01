extends CanvasLayer
## The scene owns all time. The panel only switches how to inspect it.
const Playback = preload("playback.gd")
const Book = preload("res://presentation/read_models/village_book.gd")
var choices := preload("choice_panel.gd").new()
var open_button: Button
var crew := preload("crew_panel.gd").new()
var crew_button: Button
var days := preload("day_panel.gd").new()
var days_button: Button
var trials := preload("crisis_panel.gd").new()
var trials_button: Button
var scene: Node3D
var pause: Button
var speed: Button
var compare: Button
var weather: Button
var follow: Button
var timer: Label
var nameplate: Label
var details: Label
var estimate: Label
var moving: Label
var previous := 1
var top: HBoxContainer
var bottom: HBoxContainer
var timeline: ProgressBar

func style(tint: String, pad: int) -> StyleBoxFlat:
	var box := StyleBoxFlat.new()
	box.bg_color = Color(tint)
	box.set_corner_radius_all(8)
	box.content_margin_left = pad
	box.content_margin_right = pad
	box.content_margin_top = 7
	box.content_margin_bottom = 7
	return box

func bar() -> HBoxContainer:
	var panel := PanelContainer.new()
	add_child(panel)
	panel.add_theme_stylebox_override("panel", style("142b2aef", 10))
	var row := HBoxContainer.new()
	panel.add_child(row)
	row.add_theme_constant_override("separation", 7)
	return row

func label(parent: Control, width: int, size: int, color := "fff6dc") -> Label:
	var l := Label.new()
	parent.add_child(l)
	l.custom_minimum_size.x = width
	l.add_theme_color_override("font_color", Color(color))
	l.add_theme_font_size_override("font_size", size)
	return l

func button(parent: Control, caption: String, width: int, call: Callable) -> Button:
	var b := Button.new()
	parent.add_child(b)
	b.text = caption
	b.focus_mode = Control.FOCUS_NONE
	b.custom_minimum_size = Vector2(width, 39)
	b.add_theme_stylebox_override("normal", style("31504a", 10))
	b.add_theme_stylebox_override("hover", style("46716a", 10))
	b.add_theme_stylebox_override("pressed", style("855738", 10))
	b.add_theme_font_size_override("font_size", 16)
	b.pressed.connect(call)
	return b

func mount(host: Node3D) -> void:
	scene = host
	top = bar()
	open_button = button(top, "Choices  ·  C", 126, open_choices)
	open_button.add_theme_color_override("font_color", Color("ffda88"))
	timer = label(top, 57, 18)
	pause = button(top, "Pause", 76, toggle_pause)
	speed = button(top, "1×", 50, cycle_speed)
	compare = button(top, "", 133, swap_view)
	compare.tooltip_text = "Switch paths at the same time (Tab)"
	weather = button(top, "", 116, func(): scene.reset(not scene.rain))
	weather.tooltip_text = "Restart on the other route. Rain falls at 20 seconds."
	button(top, "Restart", 78, func(): scene.reset(scene.rain))
	moving = label(top, 115, 15, "bcdfc9")
	trials_button = button(top,"Trials  ·  S",104,open_trials)
	trials_button.add_theme_color_override("font_color",Color("8ae2c0"))
	bottom = bar()
	button(bottom, "‹", 40, next_person.bind(-1))
	var card := VBoxContainer.new()
	bottom.add_child(card)
	nameplate = label(card, 338, 19, "ffda88")
	details = label(card, 338, 15)
	button(bottom, "›", 40, next_person.bind(1))
	follow = button(bottom, "", 103, func(): scene.follow = not scene.follow)
	crew_button = button(bottom,"Crew  ·  K",108,open_crew)
	crew_button.add_theme_color_override("font_color",Color("ffda88"))
	days_button = button(bottom,"Days  ·  D",104,open_days)
	days_button.add_theme_color_override("font_color",Color("8ae2c0"))
	estimate = label(bottom, 166, 15, "bcdfc9")
	var inset := style("203f3a", 9)
	inset.content_margin_top = 3
	inset.content_margin_bottom = 3
	estimate.add_theme_stylebox_override("normal", inset)
	estimate.mouse_filter = Control.MOUSE_FILTER_STOP
	estimate.tooltip_text = "Projected arrival against the original time limit. Only the original simulation records task outcomes."
	# Reclaim the space when switching back to Original or an idle actor.
	var dock: Control = bottom.get_parent()
	dock.minimum_size_changed.connect(dock.reset_size)
	timeline = ProgressBar.new()
	add_child(timeline)
	timeline.max_value = Playback.Journeys.WINDOW
	timeline.show_percentage = false
	timeline.add_theme_stylebox_override("fill", style("ffda88", 0))
	timeline.add_theme_stylebox_override("background", style("29413799", 0))
	timeline.mouse_filter = Control.MOUSE_FILTER_IGNORE

	scene.add_child(choices)
	choices.mount()
	choices.closed.connect(show)
	scene.add_child(crew)
	crew.mount()
	crew.closed.connect(show)
	scene.add_child(days)
	days.mount()
	days.closed.connect(show)
	scene.add_child(trials)
	trials.mount()
	trials.closed.connect(show)

func open_trials() -> void:
	trials.open(scene.play.source,scene.selected)
	hide()

func open_days() -> void:
	days.open(scene.play.source,scene.selected,scene.rain)
	hide()

func open_crew() -> void:
	crew.open()
	hide()

func open_choices() -> void:
	choices.open(scene.review, scene.play.source.names, scene.selected, scene.play.current.tick)
	hide()

func toggle_pause() -> void:
	if scene.play.current.tick == Playback.Journeys.WINDOW:
		scene.reset(scene.rain)
	elif scene.play.rate > 0:
		previous = scene.play.rate
		scene.play.rate = 0
	else:
		scene.play.rate = previous

func cycle_speed() -> void:
	var rate: int = scene.play.rate
	if rate == 0:
		previous = 1 if previous == 4 else 4
	else:
		scene.play.rate = 1 if rate == 4 else 4

func swap_view() -> void:
	scene.mode = "walking" if scene.mode == "original" else "original"

func next_person(step: int) -> void:
	var ids: Array = scene.actors.keys()
	scene.selected = ids[posmod(ids.find(scene.selected) + step, ids.size())]

# The walking study borrows a time limit, never a live claim. Judge the
# outward arrival once, even if the return walk continues past that limit.
func _walking_estimate(sample: Dictionary, tick: int) -> String:
	if sample.end < 0 or not sample.decision:
		return ""
	# Lookahead may already have replaced the walker's job or computed
	# next tick's arrival. Match the displayed decision and clock.
	var trips: Array = scene.play.source.trips
	for i in range(trips.size() - 1, -1, -1):
		var trip: Dictionary = trips[i]
		if trip.decision != sample.decision or trip.actor != scene.selected: continue
		var arrival: int = trip.arrival
		if arrival >= 0 and arrival <= tick:
			if arrival < sample.end: return "On time · %d s" % arrival
			if arrival == sample.end: return "At expiry · %d s" % arrival
			return "Late arrival · %d s" % arrival
		if trip.interrupt >= 0 and trip.interrupt <= tick: return "Interrupted"
		if tick >= sample.end: return "Late · limit %d s" % sample.end
		return "Limit at %d s" % sample.end
	return ""

func refresh() -> void:
	var play: RefCounted = scene.play
	var done: bool = play.current.tick == Playback.Journeys.WINDOW
	var samples: Dictionary = play.upcoming[scene.mode]
	var s: Dictionary = samples[scene.selected]
	var meters := Playback.distance(s.path) / 100.0
	var count := 0
	for item in samples.values():
		if item.path.size() > 1:
			count += 1
	moving.text = "  %d walking" % (0 if done else count)
	timer.text = "%03d s" % play.current.tick
	pause.text = "Replay" if done else ("Pause" if play.rate else "Play")
	speed.text = "%d×" % (play.rate if play.rate else previous)
	compare.text = "Original  ⇄" if scene.mode == "original" else "Walking  ⇄"
	weather.text = "Rain • 20 s" if scene.rain else "Quiet"
	timeline.value = play.seconds()
	follow.text = "Overview" if scene.follow else "Follow"
	nameplate.text = "%s   /   %s" % [play.source.names[scene.selected], Book.TASK.get(s.action, s.action)]
	var state: String = s.phase.capitalize()
	if scene.mode == "original" and meters > 0.0:
		state = "In transit"
	if s.loaded:
		state = "Carrying water"
	elif s.reason:
		state = s.reason
	details.text = "End of sample" if done else "%.2f m/s    ·    %s" % [meters, state]
	var timing := _walking_estimate(s, play.current.tick) if scene.mode == "walking" and not done else ""
	estimate.text = "Walking estimate\n" + timing if timing else ""
	estimate.visible = not timing.is_empty()
	var size := get_viewport().get_visible_rect().size
	var k := minf(1.0, minf((size.x-20) / 982.0, size.y / 630.0))
	transform = Transform2D().scaled(Vector2(k,k))
	top.get_parent().position = Vector2(14,14)
	bottom.get_parent().position = Vector2(14,size.y/k-92)
	timeline.position = Vector2(0,size.y/k-6)
	timeline.size = Vector2(size.x/k,6)
