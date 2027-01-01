extends SceneTree
## Isolated geometry, snapshot, view and control checks. No saved game required.
const Show = preload("../showcase.tscn")
const Plan = preload("exhibit.gd")
var s: Node3D
var failures := 0
var checks := 0
var receipt: Dictionary = Plan.DATA.data

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures<=6:
			push_error(label)

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	current_scene._unhandled_input(event)

func tap(p: Vector2) -> void:
	for state: bool in [true,false]:
		var event := InputEventMouseButton.new()
		event.button_index = MOUSE_BUTTON_LEFT
		event.position = p
		event.pressed = state
		s._unhandled_input(event)

func within(p: Vector3, box: Array, radius: float) -> bool:
	return p.x>=box[0]*0.01+radius-0.001 and p.x<=box[2]*0.01-radius+0.001 and p.z>=box[1]*0.01+radius-0.001 and p.z<=box[3]*0.01-radius+0.001

func geometry() -> void:
	var h: Dictionary = receipt.hall
	var r: Dictionary = receipt.shrine
	var c: Dictionary = receipt.origin
	check(c.profile=="village" and c.site==65 and c.built==511 and c.object==104 and c.arrival==504 and c.agreement==491,"history")
	check(Vector3(c.builders[0],c.builders[1],c.builders[2])==Vector3(6,11,14),"original builders")
	check(s.site.stone.is_equal_approx(Vector3(-34,0,-6)),"stable anchor")
	check(h.posts.size()==8 and h.places.size()==6 and r.posts.size()==2 and r.places.size()==3,"supply counts")
	for kit in [h,r]:
		for pair in kit.posts:
			var p := Plan.pos(pair)
			check(within(p,kit.roof,kit.post_radius*0.01),"post under roof")
			check(p.distance_to(s.site.stone)>2.15,"stone clear")
			for place in kit.places:
				check(p.distance_to(Plan.pos(place))>0.60,"post to place")
		for i in kit.places.size():
			var v := Plan.pos(kit.places[i])
			check(within(v,kit.roof,0.45)==(kit==h or i!=1),"sheltered sides, front under sky")
			for j in i:
				check(v.distance_to(Plan.pos(kit.places[j]))>0.9,"no overlapping visitors")
			if kit==h:
				check(not within(v,h.aisle,-0.45),"places outside aisle")
	check(within(Plan.pos(h.turn),h.aisle,0.8),"turn circle")
	check(h.roof[1]-c.center[1]-c.radius==120,"120 cm margin")
	for j in 761:
		var x := -37.80+0.01*j
		check(s.land.stream(x)-s.land.radius(x)-0.642>4.0,"bank behind hall")
	for key_name in ["LoadWest","LoadEast"]:
		var box: AABB = s.site.sections[key_name].get_aabb()
		check(within(box.position,h.delivery,0) and within(box.end,h.delivery,0),"stock inside bay")
	check(not s.site.sections.LoadWest.get_aabb().intersects(s.site.sections.LoadEast.get_aabb()),"two separated loads")
	for lens in [0,1]:
		s.preset(lens)
		for label in ["Canopy","Trusses","Boards","OldBoards","Pins","Joinery"]:
			var part: MeshInstance3D = s.site.sections[label]
			var anchors: Dictionary = r if label=="Canopy" else h
			var box := part.get_aabb()
			check(box.position.y>=3.0,label+" overhead clearance")
			check(within(box.position,anchors.roof,0) and within(box.end,anchors.roof,0),label+" envelope")
		for label in ["Shelter","Posts"]:
			var part: MeshInstance3D = s.site.sections[label]
			var kit: Dictionary = r if label=="Shelter" else h
			for v: Vector3 in part.mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]:
				if v.y>=3:
					continue
				var on_axis := false
				for pair in kit.posts:
					if (v-Vector3.UP*v.y).distance_to(Plan.pos(pair))<0.15001:
						on_axis = true
						break
				check(on_axis,"below 3m only posts")
	s.preset(0)
	var total := 0
	for label in s.site.sections:
		var mesh: Mesh = s.site.sections[label].mesh
		check(mesh.get_surface_count()==1,"one surface per part")
		total += mesh.surface_get_array_len(0)/3
	print("G5 components=",s.site.sections.size()," near_triangles_all_variants=",total,
		" distant_substitutions=",s.site.distant.size()," trees=",s.land.trees.size())

func signature() -> Array:
	var result := [s.stage,s.site.visitors.visible,s.site.visitors.multimesh.visible_instance_count]
	for n in s.site.find_children("*","MeshInstance3D",true,false):
		if n.visible:
			result.append([n.name,n.mesh.get_instance_id(),n.global_transform])
	return result

func gallery() -> void:
	var cairn: MeshInstance3D = s.site.sections.Cairn
	var fixed := cairn.get_instance_id()
	var mesh_id := cairn.mesh.get_instance_id()
	var states := []
	for i in 16:
		s.present(i)
		var parts: Dictionary = s.site.sections
		check(cairn.visible and fixed==parts.Cairn.get_instance_id() and mesh_id==cairn.mesh.get_instance_id(),"same stone")
		check(parts.Canopy.visible==(i in [2,3]),"canopy independent")
		check(parts.Shelter.visible==(i in [1,2,3]),"shrine only")
		check(parts.Stakes.visible==(i==4),"stakes only")
		check(parts.Sills.visible==(i>=5) and parts.Posts.visible==(i>=7) and parts.Trusses.visible==(i>=8),"installation")
		check(parts.Boards.visible==(i>=9 and i!=15) and parts.OldBoards.visible==(i==15),"boarding")
		check(parts.Pins.visible==(i>=10) and parts.Joinery.visible==(i>=11),"secured then inspected")
		check(parts.LoadWest.visible==(i==6) and parts.LoadEast.visible==(i==6),"no duplicate stock")
		check(parts.Barriers.visible==((i>=4 and i<=10) or i>=14),"closed entry")
		check(parts.Notice.visible==(i==13),"service")
		check(s.site.visitors.visible==(i in [3,12]),"no inferred attendance")
		check(s.site.visitors.multimesh.visible_instance_count==(6 if i==12 else 1 if i==3 else 0),"place count")
		var ref := signature()
		states.append(ref)
		s._process(42.0)
		s.present(i)
		check(signature()==ref,"time and repeated packets")
		key(KEY_X)
		check(not parts.Boards.visible and not parts.Canopy.visible and not parts.Trusses.visible,"cut")
		key(KEY_X)
		key(KEY_D)
		key(KEY_D)
		check(signature()==ref,"reversible toggles")
	for i in range(15,-1,-1):
		check(signature()==states[i],"back through states")
		key(KEY_LEFT)
	for i in 16:
		check(signature()==states[i],"forward through states")
		key(KEY_RIGHT)
	for i in [11,2,15,4,0,3,6,14,8,5,10,1,12,9,7,13]:
		s.present(i)
		check(signature()==states[i],"seek unrelated snapshot")

func controls() -> void:
	key(KEY_2)
	var stone: Vector2 = s.camera.unproject_position(s.site.stone+Vector3.UP*1.18)
	tap(stone)
	check(s.history and not s.site.sections.Canopy.visible,"pick through canopy")
	tap(stone)
	check(not s.history and s.site.sections.Canopy.visible,"restore canopy")
	tap(s.hud.marker(12).get_center())
	check(s.stage==12,"timeline")
	tap(s.hud.button(0).get_center())
	check(s.site.reduced and s.camera.size==66,"wide")
	key(KEY_C)
	check(not s.site.reduced and s.lens==2,"approach")
	key(KEY_P)
	check(not s.site.sections.Boards.visible and s.lens==3,"plan")
	key(KEY_HOME)
	key(KEY_O)
	key(KEY_SPACE)
	var camera: Transform3D = s.camera.transform
	s._process(10)
	check(camera==s.camera.transform,"pause")
	key(KEY_SPACE)
	s._process(1)
	check(camera!=s.camera.transform and s.stage==12,"orbit")
	key(KEY_HOME)
	for code in [KEY_1,KEY_2,KEY_3,KEY_4,KEY_5]:
		key(code)
		check(s.stage==[0,2,8,11,12][code-KEY_1],"shortcut")

func run() -> void:
	var before := JSON.stringify(receipt)
	root.size = Vector2i(640,360)
	check(OS.is_debug_build() and change_scene_to_packed(Show)==OK,"showcase")
	await scene_changed
	key(KEY_S)
	await scene_changed
	s = current_scene
	s.set_process(false)
	check(root.msaa_3d==Viewport.MSAA_2X and s.find_children("*","Light3D",true,false).is_empty(),"painted default")
	for part in s.find_children("*","GeometryInstance3D",true,false):
		check(part.cast_shadow==GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,"no casters")
	geometry()
	gallery()
	controls()
	check(before==JSON.stringify(receipt),"fixture intact")
	key(KEY_TAB)
	await scene_changed
	check(current_scene.scene_file_path==Show.resource_path,"back")
	print("G5 checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
