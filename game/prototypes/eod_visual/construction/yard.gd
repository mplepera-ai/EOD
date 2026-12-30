extends Node3D
## Two reusable G2 workers and one instance of each of three physical bundles.
## All poses are addressable directly, even mid-swing and mid-transfer.
const Worker = preload("../labor/worker.gd")
const Block = preload("../labor/block.gd")
const Bend = preload("bend.gd")
const Sequence = preload("sequence.gd")
const FLOOR := 0.016
const LANDING := Vector3(-5.26,FLOOR,4.842)
const EAST := Vector3.RIGHT
const UP := Vector3.UP
const FAR := Vector2(-100,-100)
var porter := Worker.new()
var joiner := Worker.new()
var bench := Block.new()
var bundles: Array[MeshInstance3D] = []
var actor: Worker
var load_center := FAR

func build(wood: Material, cloth: Material) -> void:
	add_child(porter)
	porter.build(cloth)
	porter.rotation.y = PI/2
	add_child(joiner)
	joiner.build(cloth,true)
	add_child(bench)
	bench.build(wood,true)
	for i in 3:
		var pair := MeshInstance3D.new()
		pair.mesh = porter.bundle.mesh
		add_child(pair)
		bundles.append(pair)

static func source(i: int) -> Vector3:
	return Vector3(-12.42-2.16*i,FLOOR,LANDING.z)

func _transfer(index: int, p: float) -> void:
	var origin := source(index)
	var length := LANDING.x-origin.x
	var offset := EAST*Worker.GROUND.z
	var w := clampf((p-0.221)/0.558,0,1)
	porter.position = origin-offset+EAST*length*w
	if p<0.221:
		porter.pose(&"lift",p/0.221)
	elif p<0.779:
		porter.pose(&"loaded_walk",w,w*length,length)
	else:
		porter.pose(&"lower",(p-0.779)/0.221)
	actor = porter
	porter.bundle.visible = false
	bundles[index].transform = porter.transform*porter.bundle.transform

func apply(s: Dictionary, bend: Bend) -> void:
	actor = null
	load_center = FAR
	bench.visible = s.shot=="site"
	joiner.visible = bench.visible or s.shot=="fell"
	porter.visible = s.shot=="haul"
	for i in bend.trunks.size():
		var t: float = s.trees[i]
		var stem := bend.trunks[i]
		stem.visible = t<1
		# Rotate the trunk and crown together about the cut face, with a
		# small impact rebound. The next shot cuts to the bucked logs.
		var a := minf(t/0.82,1.0)
		var fall := 1.367*pow(a,2.12)
		if t>0.82:
			fall -= sin((t-0.82)/0.18*PI)*0.044
		stem.rotation.z = fall
	if s.shot=="fell":
		var tree: Vector3 = Bend.TREES[s.cut-1]
		joiner.rotation.y = -1.226
		joiner.position = tree-joiner.basis.z*2.238
		joiner.pose(&"chop",minf(1,s.progress*0.62/0.444))
		actor = joiner
	elif bench.visible:
		joiner.rotation.y = -1.83
		joiner.position = Vector3(-1.958,0.021,5.635)
		bench.transform = joiner.transform
		joiner.pose(&"hammer",s.progress)
		actor = joiner
	for i in bundles.size():
		var pair := bundles[i]
		var loc: String = s.pairs[i]
		pair.visible = loc in ["pile","moving","site"]
		if not pair.visible:
			continue
		if loc=="moving":
			_transfer(i,s.progress)
		else:
			var center := LANDING if loc=="site" else source(i)
			pair.transform = Transform3D(Basis(UP,PI/2),center+UP*Worker.GROUND.y)
		if loc in ["moving","site"]:
			load_center = Vector2(pair.position.x,pair.position.z)
