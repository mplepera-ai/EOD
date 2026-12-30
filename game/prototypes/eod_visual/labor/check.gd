extends SceneTree
## G2 fixture. Exercise the actual launcher, rigs, delivery and camera controls.
const Show = preload("../showcase.tscn")
const Worker = preload("worker.gd")
const Delivery = preload("delivery.gd")
const EPS := 0.00002
var scene: Node3D
var checks := 0
var failures := 0
var reach := 0.0
var slip := 0.0
var grip_gap := 0.0
var seam := 0.0
var boundary_gap := 0.0
var support_pairs := 0

func _initialize() -> void:
	call_deferred("run")

func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failures += 1
		if failures <= 6:
			push_error(label)

func key(code: Key) -> void:
	var event := InputEventKey.new()
	event.keycode = code
	event.pressed = true
	current_scene._unhandled_input(event)

func points(w: Worker) -> PackedVector3Array:
	var result := PackedVector3Array()
	for part in w.get_children():
		if part.visible:
			result.append(part.global_position)
			result.append(part.global_transform*Vector3.UP)
	return result

func contacts(w: Worker) -> void:
	reach = maxf(reach,w.reach_error)
	check(w.reach_error<EPS,"unreachable limb in "+w.action)
	check(w.planted.has(true),"both feet off ground")
	for i in 2:
		var hand := w.hands[i].position
		var target := hand
		var side := 2*i-1
		if w.gripping:
			target = w.bundle.transform*Vector3(side*0.546,-0.118,-0.325)
		elif w.action==&"chop":
			target = w.tools[0].transform*Vector3(0,0,side*0.186)
		elif w.action==&"hammer" and i==1:
			target = w.tools[1].position
		elif w.action==&"eat":
			target = w.bowl.transform*Vector3(side*0.26,0,0)
		grip_gap = maxf(grip_gap,target.distance_to(hand))
		check(target.distance_to(hand)<EPS,"missing hand contact")
		check(absf(w.boots[i].position.y)<EPS or not w.planted[i],"raised support foot")
	if w.bundle.visible:
		check(w.bundle.position.y>=0.24-EPS,"buried timber")
		check(w.bundle.position.y<=0.24+EPS or w.gripping,"floating timber")

func actions() -> void:
	var w: Worker = scene.model
	for i in Worker.ACTIONS.size():
		key(KEY_0+((i+1)%10))
		check(scene.selected==i and w.action==Worker.ACTIONS[i],"action key")
		var start := points(w)
		for j in 501:
			scene.sample(j*scene.DURATION[i]/500.0)
			contacts(w)
			if j==310 and i in [3,7]:
				var axe := i==3
				var face := Vector3(0,-0.44,1.0) if axe else Vector3(0,-0.315,0.72)
				var point := Vector3(0,0.82,1.74) if axe else Vector3(0.33,0.945,1.46)
				check((w.tools[0 if axe else 1].transform*face).is_equal_approx(point),"impact")
		if i in [0,3,5,7,8,9]:
			var finish := points(w)
			check(start.size()==finish.size(),"prop changed at seam")
			for j in mini(start.size(),finish.size()):
				seam = maxf(seam,start[j].distance_to(finish[j]))
			check(seam<EPS,"loop seam in "+w.action)
		else:
			var stop := points(w)
			scene._process(1.0/24)
			check(scene.frozen and stop==points(w),"one-shot must hold")
		key(KEY_C)
		key(KEY_C)
		check(scene.view==2,"front view")
	w.pose(&"unknown",0)
	check(w.action==&"idle" and not w.bundle.visible,"unknown fallback")
	w.pose(&"unknown",0,0,0,true)
	check(w.action==&"carry" and w.gripping,"unknown with load")
	w.pose(&"walk",1)
	check(w.action==&"idle","no route")
	w.pose(&"loaded_walk",1)
	check(w.action==&"carry","no route with load")

func sequence() -> void:
	key(KEY_D)
	var d: Delivery = scene.delivery
	var w := d.porter
	check(is_equal_approx(d.empty.length,4.28) and is_equal_approx(d.loaded.length,8.0),"V1 metres")
	check(d.empty.offsets.size()==5 and d.loaded.offsets.size()==11,"V1 durations")
	check(Delivery.FORWARD.is_normalized(),"direction")
	for k in 101:
		var p := k/100.0
		check(absf(d.empty.at(p*4)-p*4.28)<EPS,"empty V1 speed")
		check(absf(d.loaded.at(p*10)-p*8)<EPS,"loaded V1 speed")
	var pickup := w.bundle.global_position
	scene.sample(Delivery.END)
	var drop := w.bundle.global_position
	check((drop-pickup).is_equal_approx(Delivery.FORWARD*8),"displacement")
	var previous: Array = [null,null]
	for j in int(Delivery.END*120)+1:
		var t := j/120.0
		scene.sample(t)
		contacts(w)
		contacts(d.forester)
		check(w.bundle.visible,"lost timber")
		if t<=Delivery.LIFT+0.44*2.2 or t>=Delivery.RELEASE-0.44*2.2:
			var ground := pickup if t<Delivery.CARRY else drop
			check(w.bundle.global_position.distance_to(ground)<EPS,"timber drift")
			check(absf(ground.y-0.248)<EPS,"timber ground contact")
		for i in 2:
			var here := w.boots[i].global_position
			if w.planted[i] and previous[i]!=null:
				slip = maxf(slip,here.distance_to(previous[i]))
				support_pairs += 1
			previous[i] = here if w.planted[i] else null
	check(slip<EPS and support_pairs>2500,"support foot slid")
	for t: float in [Delivery.LIFT,Delivery.CARRY,Delivery.DEPART,Delivery.UNLOAD,Delivery.RELEASE]:
		scene.sample(t-0.00001)
		var before := points(w)
		scene.sample(t+0.00001)
		var after := points(w)
		check(before.size()==after.size(),"prop popped")
		for i in mini(before.size(),after.size()):
			boundary_gap = maxf(boundary_gap,before[i].distance_to(after[i]))
	check(boundary_gap<0.001,"pose jump")
	for rate: int in [30,60,144]:
		key(KEY_R)
		for second in 21:
			for frame in rate:
				scene._process(1.0/rate)
			var pose := points(w)
			scene.sample(second+1)
			var exact := points(w)
			for i in pose.size():
				check(pose[i].distance_to(exact[i])<EPS,"playback rate")
		scene._process(0.1)
		check(scene.frozen and scene.clock==21.0,"delivery end")
	key(KEY_R)
	key(KEY_SPACE)
	scene._process(1.0)
	check(scene.clock==0 and scene.frozen,"pause")
	key(KEY_RIGHT)
	check(is_equal_approx(scene.clock,1.0/24),"step")
	key(KEY_LEFT)
	check(scene.clock==0 and pickup.is_equal_approx(w.bundle.global_position),"reverse")
	for size: float in [25.6,66.0]:
		key(KEY_C)
		check(is_equal_approx(scene.camera.size,size),"camera height")
		for t in [4.95,11.1,18.32]:
			scene.sample(t)
			var pose := points(w)
			scene.sample(20.0)
			scene.sample(t)
			check(points(w)==pose,"seek history")
			for p in pose:
				check(scene.camera.is_position_in_frustum(p),"actor outside camera")

func run() -> void:
	check(OS.is_debug_build(),"assertions required")
	check(change_scene_to_packed(Show)==OK,"launch")
	await scene_changed
	key(KEY_L)
	await scene_changed
	scene = current_scene
	scene.set_process(false)
	actions()
	sequence()
	key(KEY_TAB)
	await scene_changed
	check(current_scene.scene_file_path==Show.resource_path,"return to G1")
	print("G2 actions=10 samples/action=501 sequence_hz=120 planted_pairs=",support_pairs)
	print("Max metres reach=",reach," grip=",grip_gap," support=",slip," boundary=",boundary_gap)
	print("Loop seam under 1e-12 m=",seam<1e-12)
	print("G2 checks=",checks," failures=",failures)
	quit(0 if failures==0 else 1)
