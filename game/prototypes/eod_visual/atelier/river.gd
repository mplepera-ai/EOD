extends "../sanctuary/director.gd"
## A single high-detail performer on the G5 set, independent of the trace.
const Lighting = preload("light.gd")
const Worker = preload("../labor/worker.gd")
const Block = preload("../labor/block.gd")
const NAMES := ["Porter","Forester","Joiner","Cook"]
const ACTIONS := [&"carry",&"chop",&"hammer",&"eat"]
const PERIOD := [3.1,1.6,1.2,2.7]
const MARK := Vector3(-16.45,0.016,15.78)
var performer: Worker
var tool: Block
var costume: ShaderMaterial
var who := 0
var shot := 0

func _ready() -> void:
	super._ready()
	hud.hide()
	people.hide()
	camera.near = 382.6 # crop foreground trees and eaves outside the stage
	controller._minimum = 1.6
	costume = paints[1].duplicate()
	costume.set_shader_parameter("layer",6)
	paints.append(costume)
	for paint in paints:
		paint.set_shader_parameter("portrait",1.0)
		paint.set_shader_parameter("sitter",MARK)
	choose(0)

func choose(person: int) -> void:
	who = posmod(person,4)
	if performer:
		performer.free()
		tool.free()
	performer = Worker.new()
	add_child(performer)
	performer.build(costume,false,who)
	tool = Block.new()
	add_child(tool)
	tool.build(costume,who==2)
	frame(shot)
	get_window().title = "Willow Bend   ·   %s     1–4  Villager    C  Portrait / Full / Work    K  Light    Space  Pause    Tab  Back" % NAMES[who]

func frame(index: int) -> void:
	shot = index%3
	performer.position = MARK
	performer.rotation.y = [-0.095,0.267,-0.185,0.15][who]
	tool.transform = performer.transform
	tool.visible = shot==2 and who in [1,2]
	if shot==0:
		view(MARK+Vector3(0,2.062,0.0),2.178,0.10,0.221)
	elif shot==1:
		view(MARK+Vector3(0,1.472,0.0),3.71,0.135,0.344)
	else:
		view(MARK+Vector3(0,1.36,0.565),4.258,-0.357,0.38)
	pose(clock)

func pose(time: float) -> void:
	super.pose(time)
	if not performer:
		return
	if shot==2:
		var phase := fposmod(time/PERIOD[who],1.0)
		performer.pose(ACTIONS[who],phase)
		if who==1:
			tool.strike(phase)
	else:
		var breath := fposmod(time/(3.62+who*0.16),1.0)
		performer.pose(&"idle",breath)
		performer.head.rotation.y += 0.225*sin(time*1.32+who)
		performer.head.rotation.x += -0.088+0.048*sin(time*2.1)

	Lighting.props(paints[0],performer,tool,tool if who==2 else null)

func command(code: Key) -> void:
	match code:
		KEY_1,KEY_2,KEY_3,KEY_4: choose(code-KEY_1)
		KEY_LEFT: choose(who-1)
		KEY_RIGHT: choose(who+1)
		KEY_C: frame(shot+1)
		KEY_K,KEY_SPACE,KEY_TAB: super.command(code)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		command(event.keycode)
