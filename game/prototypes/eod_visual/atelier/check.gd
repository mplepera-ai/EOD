extends "compare.gd"
## Additional invariants for all time presets and the optional riverside lens.
var checks := 0
var failures := 0

func expect(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures<8:
			push_error(label)

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	stage._unhandled_input(event)

func cycle() -> void:
	var eye: Transform3D = stage.camera.global_transform
	expect(stage.hour==0 and root.msaa_3d==Viewport.MSAA_2X,"day, painted preset")
	for j in 3:
		key(KEY_K)
		expect(stage.hour==(j+1)%3,"lighting key")
		for paint: ShaderMaterial in stage.paints:
			expect(paint.get_shader_parameter("dusk")==float(stage.hour>0),"sunset")
			expect(paint.get_shader_parameter("night")==float(stage.hour==2),"night")
		for sun in stage.find_children("*","Light3D",true,false):
			expect(not sun.shadow_enabled,"no shadow map")
		expect(eye==stage.camera.global_transform,"camera held for comparison")

func performers() -> void:
	var faces := {}
	for j in 4:
		key(KEY_1+j)
		var actor: Node3D = stage.performer
		expect(actor.style==j and actor.eyes.get_parent()==actor.head,"eye rig")
		faces[hash(actor.head.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX])] = true
		var size := stage.get_child_count()
		for k in 3:
			expect(stage.shot==k and size==stage.get_child_count(),"stable set")
			var open := 0.0
			var shut := 1.0
			for i in 181:
				stage.pose(i/30.0)
				expect(actor.reach_error<0.001 and actor.planted.has(true),"hands and planted foot")
				expect(actor.action==(&"idle" if k!=2 else stage.ACTIONS[j]),"action")
				open = maxf(open,actor.eyes.scale.y)
				shut = minf(shut,actor.eyes.scale.y)
			expect(open>0.99 and shut<0.16,"blink range")
			stage.pose(1.019)
			var image := [actor.head.transform,actor.eyes.transform,actor.hands[1].transform]
			stage.pose(7.12)
			stage.pose(1.019)
			expect(image==[actor.head.transform,actor.eyes.transform,actor.hands[1].transform],"reverse seek")
			key(KEY_C)
	expect(faces.size()==4,"four heads")
	expect(stage.people.visible==false,"outside replay")
	key(KEY_SPACE)
	var t: float = stage.clock
	stage._process(0.1)
	expect(stage.clock==t,"pause")

func run() -> void:
	for label: String in ["showcase","labor","construction","village","sanctuary","atelier/river"]:
		swap(label)
		cycle()
		match label:
			"showcase":
				key(KEY_2)
				stage.home(25.6)
				stage.pose(0.92)
				var n := 0
				for mm: MultiMesh in stage.looks[1].plots:
					n += mm.visible_instance_count
				expect(n>0 and n<296,"near wood compaction")
			"labor":
				stage.sample(8.54)
				expect(stage.path.get_shader_parameter("load_lift")>1.0,"raised timber")
				stage.sample(20)
				expect(stage.path.get_shader_parameter("load_lift")<0.01,"grounded timber")
			"construction":
				stage.sample(41)
				expect(stage.terrain.get_shader_parameter("occupied")==1.0,"finished house light")
				stage.sample(19)
				expect(stage.terrain.get_shader_parameter("occupied")==0.0,"unoccupied frame")
			"village":
				var people: MultiMesh = stage.people.multimesh
				expect(people.visible_instance_count==40 and stage.land.grass.visible_instance_count==0,"wide")
				var p: PackedVector3Array = stage.people.positions.duplicate()
				stage.view(p[2],19.2)
				expect(people.visible_instance_count in range(1,40),"compact near crowd")
				expect(stage.land.grass.visible_instance_count>0,"near tufts")
				stage.set_hour(2)
				key(KEY_R)
				key(KEY_2)
				expect(stage.hour==2 and stage.wet and p==stage.people.positions,"rain and camera preserve replay")
				key(KEY_HOME)
				expect(people.visible_instance_count==40,"restore crowd")
			"sanctuary":
				expect(stage.stage==11 and stage.site.sections.Cairn.visible,"separate temple")
				for j in 16:
					stage.present(j)
					expect(stage.paints[0].get_shader_parameter("eaves")==float(stage.site.sections.Joinery.visible),"eave lights")
					key(KEY_X)
					expect(stage.paints[0].get_shader_parameter("eaves")==0.0,"remove lights on roof cut")
					key(KEY_X)
			"atelier/river": performers()
	print("Revision checks=",checks," failures=",failures)
	quit(int(failures!=0))
