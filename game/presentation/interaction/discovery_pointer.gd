extends RefCounted
## A contact belongs to the HUD or the world until every finger is up.
## A second contact can only steer the camera or suppress this sequence.
var contacts := {}
var owner := ""
var start := Vector2.ZERO
var dragged := false
var stone := 0
var turning := false

func reset(host: Node) -> void:
	contacts.clear()
	host.hud.pressed=""
	host.hud.queue_redraw()
	owner=""
	stone=0
	dragged=false
	turning=false
	host.camera_controller.cancel_gesture()

func feed(host: Node, e: InputEvent) -> void:
	if e.device==-1: return # Godot's emulated duplicate
	var touch := e is InputEventScreenTouch
	var mouse := e is InputEventMouseButton
	if not (touch or mouse or e is InputEventScreenDrag or e is InputEventMouseMotion): return
	var p: Vector2 = e.position
	var key: String = host.hud.hit(p)
	if host.modal!="" and key=="": key="block"
	if mouse and e.button_index!=MOUSE_BUTTON_LEFT:
		if not contacts.is_empty():
			reset(host)
			host.interrupt()
			return
		if e.button_index==MOUSE_BUTTON_RIGHT: turning=e.pressed and key==""
		if key=="" and e.pressed:
			host.interrupt()
			host.camera_controller.handle(e)
		if not turning: host.camera_controller.cancel_gesture()
		return
	if e is InputEventMouseMotion and turning:
		if key=="": host.camera_controller.handle(e)
		else: reset(host)
		return
	var id: int = e.index if touch or e is InputEventScreenDrag else -1
	if (touch or mouse) and e.canceled:
		reset(host)
		host.interrupt()
		return
	if (touch or mouse) and e.pressed:
		if turning:
			reset(host)
			return
		if contacts.has(id): return
		contacts[id]=p
		if contacts.size()>1:
			host.interrupt()
			stone=0
			if key!="" or owner!="" or contacts.has(-1) or contacts.size()>2:
				owner="block"
				host.camera_controller.cancel_gesture()
			else:
				owner="multi"
				host.camera_controller.handle(e)
			return
		owner=key
		host.hud.pressed=key
		if key: host.rebuild()
		start=p
		if key=="":
			host.camera_controller.handle(e)
			if host.power=="move" and not host.source: stone=host.nearest(p,"move")
		return
	if not contacts.has(id): return
	var release := touch or mouse
	if release: contacts.erase(id)
	if owner=="multi":
		if key=="": host.camera_controller.handle(e)
		else: owner="block"
	elif owner!="":
		if key!=owner or p.distance_to(start)>16: owner="block"
		if release and owner!="block": host.action(owner)
	elif key!="":
		owner="block"
		host.interrupt()
		host.camera_controller.cancel_gesture()
	elif stone!=0 and (dragged or p.distance_to(start)>10):
		dragged=true
		host.drag_stone(stone,p,release)
	else:
		var tap: Variant = host.camera_controller.handle(e)
		if not dragged and p.distance_to(start)>10:
			dragged=true
			host.interrupt()
		if tap!=null and not dragged: host.tap_world(tap)
	if contacts.is_empty():
		var redraw: bool=not host.hud.pressed.is_empty()
		reset(host)
		if redraw and host.is_inside_tree(): host.rebuild()
