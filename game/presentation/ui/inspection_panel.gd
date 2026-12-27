extends PanelContainer
signal clear_requested
var _data: Dictionary = {}
var _title: Label
var _body: Label
var _clear: Button
var _evidence := Label.new()
var _activity := Label.new()

func _ready() -> void:
	var margin := MarginContainer.new()
	for side: String in ["left", "right", "top", "bottom"]: margin.add_theme_constant_override("margin_" + side, 16)
	add_child(margin)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 8)
	margin.add_child(box)
	_title = Label.new()
	_title.add_theme_font_size_override("font_size", 21)
	box.add_child(_title)
	_activity.add_theme_color_override("font_color",Color("92ead8"))
	_activity.add_theme_font_size_override("font_size",16)
	_activity.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_activity.hide()
	box.add_child(_activity)
	_evidence.add_theme_color_override("font_color",Color("f5d896"))
	_evidence.add_theme_font_size_override("font_size",15)
	_evidence.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_evidence.max_lines_visible = 3
	_evidence.hide()
	box.add_child(_evidence)
	_body = Label.new()
	_body.add_theme_font_size_override("font_size", 15)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_body)
	_clear = Button.new()
	_clear.text = "Clear selection"
	_clear.custom_minimum_size.y = 48
	_clear.pressed.connect(func() -> void: clear_requested.emit())
	box.add_child(_clear)
	hide()

func apply_card(view: RefCounted) -> void:
	_data = view.snapshot()
	visible = not _data.is_empty()
	if not visible: return
	_title.text = str(_data.label)
	_activity.visible = _data.has("activity")
	_activity.text = _data.get("activity","")
	_evidence.visible = _data.has("evidence")
	if _evidence.visible:
		_evidence.text = _data.evidence.title + "\n" + _data.evidence.line
	var lines: PackedStringArray = ["SELECTED  /  ID " + str(_data.entity_id)]
	if _data.has("history"):
		lines.append(_data.history)
	elif _data.has("judgment"):
		lines.append(_data.judgment)
		lines.append("Health · "+_data.health)
	elif _data.kind == "villager":
		lines.append("Household %s  ·  Settlement %s" % [_data.household_id, _data.settlement_id])
		lines.append("%s  ·  Health: %s" % ["Alive" if _data.alive else "Not alive", _data.health])
		lines.append("Intent: " + str(_data.action))
		for cue: Dictionary in _data.cues: lines.append(str(cue.label) + ": " + str(cue.cue))
	else:
		lines.append("Type: " + str(_data.object_type))
	if _data.has("activity") and _data.site_id==0:
		lines.append("Between sites")
	else:
		lines.append("Site %s  ·  %s" % [_data.site_id, _data.state])
	_body.text = "\n".join(lines)

func card() -> Dictionary:
	return _data.duplicate(true)
