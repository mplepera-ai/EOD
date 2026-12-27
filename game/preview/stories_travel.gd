extends "res://preview/local_witnesses.gd"
## Presentation consumes only completed events. Gold means sight, teal means speech.
var exchanges := []

func start_session() -> bool:
	session = StartingIsland.create(true,true)
	return session != null and session.awaken("stories")

func _ready() -> void:
	super._ready()
	if session == null: return
	_title.text = "STORIES TRAVEL"

func _update_fields() -> void:
	super._update_fields()
	if not ended and power=="" and selected<0 and notice=="":
		condition.text = "Gold marks a witness. Follow a speech bubble, then tap either villager."

func _sync() -> void:
	var previous := consumed
	super._sync()
	if loading or not effects:
		exchanges.clear()
		attention.queue_redraw()
		return
	for e: Dictionary in coordinator.completed_snapshot().ledger.events:
		if e.event_id<=previous or e.event_type!="human.claim_shared": continue
		exchanges.append({"from_id":e.actors[0],"to_id":e.targets[0],"age":0.0})

func animate_attention(delta: float) -> void:
	super.animate_attention(delta)
	if exchanges.is_empty(): return
	for exchange: Dictionary in exchanges: exchange.age += delta
	exchanges = exchanges.filter(func(x): return x.age<3.2)
	attention.queue_redraw()

func _draw_attention() -> void:
	super._draw_attention()
	for exchange: Dictionary in exchanges:
		var start: Vector2 = camera.unproject_position(world.pool().visual_position(exchange.from_id)+Vector3.UP*2.2)
		var end: Vector2 = camera.unproject_position(world.pool().visual_position(exchange.to_id)+Vector3.UP*2.2)
		var age: float = exchange.age
		var alpha := minf(1.0,minf(age*6.0,(3.2-age)*2.0))
		var travel := smoothstep(0.45,2.45,age)
		var center := start.lerp(end,travel)-Vector2(0,13+sin(travel*PI)*7)
		var dark := Color("103639")
		var light := Color("89f3de")
		dark.a = alpha
		light.a = alpha
		for i in 7:
			var p := start.lerp(end,(i+1)/8.0)
			attention.draw_circle(p,2.5,dark)
			attention.draw_circle(p,1.5,light)
		for offset in [-5,5]:
			attention.draw_circle(center+Vector2(offset,0),10,dark)
		attention.draw_rect(Rect2(center-Vector2(5,10),Vector2(10,20)),dark)
		attention.draw_colored_polygon(PackedVector2Array([center+Vector2(-5,6),center+Vector2(4,6),center+Vector2(-3,14)]),light)
		for offset in [-5,5]:
			attention.draw_circle(center+Vector2(offset,0),8,light)
		attention.draw_rect(Rect2(center-Vector2(5,8),Vector2(10,16)),light)
		for i in [-1,0,1]: attention.draw_circle(center+Vector2(i*5,0),1.7,dark)
