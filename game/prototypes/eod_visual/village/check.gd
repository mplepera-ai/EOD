extends SceneTree
## G4 detached view checks. Run with assertions enabled.
const Show = preload("../showcase.tscn")
const Crowd = preload("crowd.gd")
const Trace = preload("quiet.json")
var scene: Node3D
var checks := 0
var failures := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures<=6:
			push_error(label)

func key(code: Key) -> void:
	var input := InputEventKey.new()
	input.keycode = code
	input.pressed = true
	current_scene._unhandled_input(input)

func click(pixel: Vector2) -> void:
	for pressed: bool in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = pixel
		event.pressed = pressed
		scene._unhandled_input(event)

func inspect_layout() -> void:
	check(scene.paints.size()==6 and root.msaa_3d==Viewport.MSAA_2X,"painted default")
	check(scene.find_children("*","Light3D",true,false).is_empty(),"no shadow light")
	var ids := {}
	for part in scene.find_children("*","GeometryInstance3D",true,false):
		check(part.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no casters")
		var mesh: Mesh = part.mesh if part is MeshInstance3D else part.multimesh.mesh
		check(mesh.get_surface_count()==1,"single surface")
		ids[mesh.surface_get_material(0).get_instance_id()] = true
	check(ids.size()==6,"material sharing")
	check(scene.layout.sites.size()==21 and scene.layout.homes.size()==8,"all sites")
	for i in scene.layout.sites.size():
		check(scene.layout.pick(scene.layout.sites[i].p)==i,"site centre")
	for i in 3:
		var p: Vector3 = scene.layout.plots[i]
		for axis: Vector3 in [Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD]:
			check(scene.layout.pick(p+axis*7.499)==i and scene.layout.pick(p+axis*7.501)!=i,"real field edge")
	for i in scene.land.trees.size():
		check(scene.layout.clear_for_tree(scene.land.trees[i],scene.land.sizes[i]*2.1),"lane clearance")
	check(scene.land.trim(scene.camera,true)==scene.land.trees.size(),"whole wood")
	var wide: int = scene.land.trim(scene.camera)
	key(KEY_C)
	check(scene.people.precise and scene.people.multimesh.mesh==scene.people.close,"close LOD")
	var n := 0
	for group in scene.land.batches:
		n += group.visible_instance_count
	check(n>0 and n<wide and scene.land.trim(scene.camera)==-1,"camera-dependent compaction")
	key(KEY_C)
	check(not scene.people.precise and scene.people.multimesh.mesh==scene.people.wide,"wide LOD")
	print("G4 layout sites=",scene.layout.sites.size()," paths=",scene.layout.routes.size(),
		" trees=",scene.land.trees.size()," materials=",ids.size())

func inspect_replay() -> void:
	var bends := 0
	var loads := 0
	var overlaps := 0
	var maximum := 1
	var highest_tick := 0
	var highest_actor := 0
	var max_error := 0.0
	for t in Crowd.LAST+1:
		scene.sample(t)
		for i in Crowd.COUNT:
			var row: Array = Trace.data.frames[t][i]
			var p := Vector3(row[-2]*0.01,0.032,row[-1]*0.01)
			var err := p.distance_to(scene.people.positions[i])
			max_error = maxf(max_error,err)
			check(err<0.0002,"recorded position")
			check(scene.people.caption(i).contains("Loaded")==bool(row[2]),"load caption")
			check(scene.people.caption(i).contains(Trace.data.actions[row[0]].capitalize()),"recorded action")
			loads += int(row[2])
			var nearby: Array = scene.candidates(scene.actor_pixel(i))
			check(i in nearby,"every actor reachable")
			if nearby.size()>1:
				overlaps += 1
			if nearby.size()>maximum:
				maximum = nearby.size()
				highest_tick = t
				highest_actor = i
		for i in Crowd.COUNT:
			var row: Array = Trace.data.frames[t][i]
			if row.size()<9:
				continue
			var along := 0.0
			var total := 0.0
			for j in range(5,row.size(),2):
				total += Crowd.point(row,j).distance_to(Crowd.point(row,j-2))
			for j in range(5,row.size()-2,2):
				along += Crowd.point(row,j).distance_to(Crowd.point(row,j-2))
				if total>0:
					scene.sample(t-1+along/total)
					var err := Crowd.point(row,j).distance_to(scene.people.positions[i])
					max_error = maxf(max_error,err)
					check(err<0.0002,"follow path bend")
					bends += 1
	check(bends>0 and loads==73 and maximum>1,"nontrivial replay")
	scene.sample(highest_tick)
	var pixel: Vector2 = scene.actor_pixel(highest_actor)
	var targets: Array = scene.candidates(pixel)
	for i in maximum+1:
		scene.tap(pixel)
		check(scene.selected==targets[i%maximum],"overlap cycle")
	print("G4 samples=6280 loads=",loads," bends=",bends," max_error_m=",max_error,
		" ambiguous=",overlaps," max_group=",maximum," tick=",highest_tick," index=",highest_actor," size=",root.size)

func inspect_controls() -> void:
	key(KEY_HOME)
	scene.sample(0)
	scene.view(Vector3(-24.5,0,-23.4),23.6,0.0)
	var pixel: Vector2 = scene.actor_pixel(2)
	# The sight line to the torso intersects the ridge from behind.
	var p: Vector3 = scene.people.positions[2]+Vector3.UP*1.36
	var q: Vector3 = p+scene.camera.global_basis.z*((5.22-p.y)/scene.camera.global_basis.z.y)
	check(absf(q.x+25)<0.05 and absf(q.z+23)<2.78,"roof above torso")
	click(pixel)
	check(scene.selected==2 and scene.people.caption(2).begins_with("Villager 8 "),"through-roof pick")
	key(KEY_N)
	check(scene.selected==3,"advance selection")
	key(KEY_ESCAPE)
	click(scene.ui.button(2).get_center())
	check(scene.evening and scene.selected==-1,"dusk button")
	click(scene.ui.button(3).get_center())
	check(scene.wet and scene.village.drops.visible,"rain button")
	for i in 3:
		key(KEY_1+i)
		var p0: Vector3 = scene.layout.plots[i]
		check(scene.field==i and scene.place==i and scene.village.drops.position==p0,"retarget")
		check(scene.ground(scene.camera.unproject_position(p0)).distance_to(p0)<0.001,"ground pick")
		key(KEY_ESCAPE)
		click(scene.camera.unproject_position(p0))
		check(scene.place==i,"field tap")
	key(KEY_P)
	check(scene.inspect,"plan")
	key(KEY_R)
	key(KEY_D)
	key(KEY_P)
	check(not scene.evening and not scene.wet and not scene.village.drops.visible,"clear")
	key(KEY_HOME)
	scene.sample(52)
	key(KEY_SPACE)
	var before: PackedVector3Array = scene.people.positions.duplicate()
	scene._process(1.0)
	check(scene.clock==52 and scene.frozen,"pause")
	key(KEY_RIGHT)
	check(scene.clock==52.25,"step")
	key(KEY_LEFT)
	check(scene.people.positions==before,"absolute seek")
	for hz: int in [24,60]:
		scene.sample(0)
		key(KEY_SPACE)
		for j in Crowd.LAST*hz+1:
			scene._process(1.0/hz)
		check(scene.clock==156 and scene.frozen,"hold final frame")
		scene._process(0.5)
		check(scene.clock==156,"stable end")
	key(KEY_SPACE)
	check(scene.clock==0 and not scene.frozen,"replay")

func run() -> void:
	check(OS.is_debug_build(),"assertions")
	var source := JSON.stringify(Trace.data)
	root.size = Vector2i(640,360)
	check(change_scene_to_packed(Show)==OK,"G1 launcher")
	await scene_changed
	key(KEY_V)
	await scene_changed
	scene = current_scene
	scene.set_process(false)
	check(scene.people.multimesh.instance_count==40,"one crowd of forty")
	inspect_layout()
	inspect_replay()
	inspect_controls()
	check(source==JSON.stringify(Trace.data),"read-only fixture")
	key(KEY_TAB)
	await scene_changed
	check(current_scene.scene_file_path==Show.resource_path,"back to G1")
	print("G4 checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
