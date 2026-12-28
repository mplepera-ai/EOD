extends "res://preview/first_miracle.gd"
const Spell = preload("res://simulation/environment/dry_spell.gd")
const Targets = Spell.Targets
const FX = preload("res://preview/power_fx.gd")
const LABELS := {"rain":"Rain","growth":"Grow","heal":"Heal","move":"Move","sign":"Sign"}
const GLYPHS := {
	"rain":"M12 1 Q20 11 20 15 A8 8 0 1 1 4 15 Q4 11 12 1",
	"growth":"M11 23V14Q0 14 1 4Q12 4 12 12Q12 2 23 1Q23 14 14 14V23Z",
	"heal":"M9 2H15V9H22V15H15V22H9V15H2V9H9Z",
	"move":"M1 12L7 5V10H17V5L23 12L17 19V14H7V19Z",
	"sign":"M12 0L15 9L24 12L15 15L12 24L9 15L0 12L9 9Z"}
var bar := HBoxContainer.new()
var buttons := {}
var power := ""
var target: Variant
var source := 0
var fx := FX.new()
var recent := Label.new()
var place := Vector3.ZERO

func start_session() -> bool:
	session = StartingIsland.create(true)
	return session != null and session.awaken("powers")

func _ready() -> void:
	super._ready()
	if session == null: return
	_title.text = "DIVINE POWERS"
	add_child(fx)
	fx.setup(valley)
	_hud.add_child(bar)
	for key: String in LABELS:
		var b := Button.new()
		b.toggle_mode = true
		b.custom_minimum_size = Vector2(98,56)
		b.add_theme_font_size_override("font_size",14)
		var img := Image.new()
		img.load_svg_from_string('<svg xmlns="http://www.w3.org/2000/svg" width="24" height="24"><path fill="#ffe4a0" d="'+GLYPHS[key]+'"/></svg>')
		b.icon = ImageTexture.create_from_image(img)
		b.pressed.connect(arm.bind(key))
		buttons[key] = b
		bar.add_child(b)
	_hud.add_child(recent)
	recent.mouse_filter = Control.MOUSE_FILTER_IGNORE
	recent.add_theme_font_size_override("font_size",14)
	recent.add_theme_constant_override("outline_size",5)
	recent.add_theme_color_override("font_outline_color",Color("172d35"))
	_update_fields()

func _layout() -> void:
	super._layout()
	if not bar.is_inside_tree(): return
	var size := get_viewport().get_visible_rect().size
	bar.size = bar.get_combined_minimum_size()
	bar.position = Vector2(size.x-bar.size.x-16,16 if size.x>830 else 98)
	recent.position = Vector2(bar.position.x,bar.position.y+bar.size.y+7)
	_hint.text = "%d reserve   ·   %d s of drought left" % [fields.reserve,Spell.DURATION-fields.tick]
	if ended: _hint.text = "Harvest   ·   %d reserve left" % fields.reserve

func blocks_world(p: Vector2) -> bool:
	return super.blocks_world(p) or (bar.visible and bar.get_global_rect().has_point(p))

func arm(key: String) -> void:
	if checkpoint_worker: return
	var old := power
	cancel_target()
	clear_selection()
	power = "" if old == key else key
	_update_fields()

func cancel_target() -> void:
	power = ""
	target = null
	source = 0
	super.cancel_target()

func set_speed(speed: String) -> void:
	if not power.is_empty(): cancel_target()
	super.set_speed(speed)

func checkpoint(load_saved: bool) -> void:
	if checkpoint_worker: return
	fx.reset()
	for b: Button in buttons.values(): b.disabled=true
	await super.checkpoint(load_saved)
	if checkpoint_closing: return
	for b: Button in buttons.values(): b.disabled=false

func pick(tap: Vector2, hit: Variant) -> void:
	if power == "":
		super.pick(tap,hit)
		return
	target = null
	selected = -1
	if hit != null:
		place = hit
		var pos := {"x_cm":floori(hit.x*100),"z_cm":floori(hit.z*100)}
		match power:
			"rain","growth":
				selected = fields.plot_at(hit)
				if selected >= 0: target = selected
			"heal","move":
				if power == "move" and source != 0:
					pos.entity_id = source
					target = pos
				else:
					var id: int = selection.select_at(tap,world.pool(),camera)
					if power == "heal":
						target = id
					else:
						var stone: Dictionary = session.read_spatial("objects",id)
						if stone.get("movable",false): source = id
						else: notice = "Choose a movable stone"
					selection.clear()
			"sign": target = pos
	_update_fields()

func confirm() -> void:
	if checkpoint_worker: return
	if pending.is_empty(): return
	var request := pending
	pending = {}
	var result: Dictionary = session.cast_power(request)
	if not result.ok:
		target = null
		notice = result.error
		_update_fields()
		return
	var e: Dictionary = result.event
	power = ""
	source = 0
	target = null
	valley.focus(-1)
	if not refresh():
		set_speed("Pause")
		notice = "Committed. Refresh failed."
		return
	_sync()
	if effects: fx.play(e,world.pool(),fields.cells)

func markers() -> void:
	fx.clear(fx.aim)
	valley.focus(selected if power != "growth" else -1)
	if power == "heal":
		for v in coordinator.display().world.villagers:
			if v.health.acute_urgency_bps > 0 and not session.preview_power(power,v.id).has("error"):
				fx.cross_mark(fx.aim,world.pool().visual_position(v.id)+Vector3.UP*4)
	if power == "move":
		if source == 0:
			for obj in coordinator.display().world.spatial.objects:
				if obj.movable: fx.ring(fx.aim,FX.point(obj),1.7,"ffe4a0")
		else:
			var start: Vector3 = world.pool().visual_position(source)
			fx.ring(fx.aim,start,1.8,"ffe4a0")
			fx.ring(fx.aim,start,Targets.RANGE_CM/100.0,"ffe4a0")
	if power == "growth" and not pending.is_empty():
		for id in pending.beds: fx.ring(fx.aim,FX.point(fields.cells[id-1])+Vector3.UP*1.6,2.1,"7effbe")
	if target != null and power in ["move","sign","heal"]:
		var pos: Vector3 = place if pending.is_empty() else FX.point(pending.location)
		fx.ring(fx.aim,pos,1.5,"ff8866" if pending.is_empty() else "7effbe")

func _update_fields() -> void:
	super._update_fields()
	if not bar.is_inside_tree(): return
	bar.visible = not ended
	for key: String in buttons:
		var wait := maxi(0,fields.divine.ready[key]-fields.tick)
		var fee: int = Spell.COST[key]
		var status := "%d s" % wait if wait else ("Low" if fields.reserve < fee else "Ready")
		buttons[key].text = "%s · %d\n%s" % [LABELS[key],fee,status]
		buttons[key].set_pressed_no_signal(key == power)
	var sign := {}
	recent.text = ""
	for e: Dictionary in fields.history:
		if e.kind == "sign": sign = e
		if e.kind not in LABELS: continue
		var detail := ""
		match e.kind:
			"rain","growth": detail = "%s · %d beds" % [Fields.NAMES[e.command.target],e.cells.size()]
			"heal": detail = "Villager %d · condition %d%% → %d%%" % [e.command.target,e.delta.before.condition_bps/100,e.delta.after.condition_bps/100]
			"move","sign": detail = "(%.1f, %.1f) m" % [e.location.x_cm/100.0,e.location.z_cm/100.0]
		recent.text = "%s   ·   %s   ·   %d s ago" % [LABELS[e.kind],detail,fields.tick-e.tick]
	fx.sign_at(sign if effects else {},fields.tick)
	pending = {}
	cast.visible = not power.is_empty() and not ended
	cancel.visible = cast.visible or selected >= 0
	if not ended and power == "":
		if selected < 0:
			field_name.text = "The valley   ·   %d reserve" % fields.reserve
			condition.text = "Choose a power above or tap a villager, stone or field to inspect."
		if notice: condition.text = notice
	elif not ended:
		var prompt: String = {"rain":"Choose a field","growth":"Choose a recovering field","heal":"Tap the green cross above a villager",
			"move":"Tap a marked stone" if source==0 else "Tap a clear spot inside the gold circle","sign":"Tap land to place a light"}[power]
		var quote: Dictionary = session.preview_power(power,target)
		if target != null and not quote.has("error"): pending = quote
		if selected < 0:
			field_name.text = LABELS[power]+"   ·   "+str(Spell.COST[power])+" reserve"
			condition.text = prompt
		if target != null and quote.has("error"): condition.text = quote.error
		if not pending.is_empty():
			match power:
				"growth": condition.text = "Lift %d recovering beds by up to %d ticks" % [pending.beds.size(),Spell.GROWTH]
				"move": condition.text = "Move stone %d to the green ring" % source
				"heal": condition.text = "Treat villager %d's minor injury" % target
				"sign": condition.text = "Create a light here for %d seconds" % Targets.SIGN_TICKS
		if notice: condition.text = notice
		cast.disabled = pending.is_empty()
		cast.text = "Confirm %s  ·  %d" % [LABELS[power],Spell.COST[power]]
	markers()
	_layout()
