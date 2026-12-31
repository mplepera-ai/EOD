extends Node3D
## A single reversible presentation timeline. Time is in seconds.
const Worker = preload("worker.gd")
const Track = preload("track.gd")
const Block = preload("block.gd")
const PICKUP := Vector3(-8.65,0.008,2.32)
const FORWARD := Vector3(0.993227,0,-0.11619)
const LIFT := 4.0
const CARRY := 6.2
const DEPART := 7.0
const UNLOAD := 17.0
const RELEASE := 19.2
const END := 21.0
var empty := Track.new(false)
var loaded := Track.new(true)
var porter := Worker.new()
var forester := Worker.new()
var block := Block.new()

func build(fabric: Material, wood: Material) -> void:
	add_child(porter)
	add_child(forester)
	add_child(block)
	porter.build(fabric)
	forester.build(fabric,true)
	block.build(wood,false)
	porter.rotation.y = atan2(FORWARD.x,FORWARD.z)
	forester.position = Vector3(-11.24,0.008,-1.44)
	forester.rotation.y = 0.98
	block.transform = forester.transform
	sample(0)

func sample(seconds: float) -> void:
	var t := clampf(seconds,0,END)
	var swing := fposmod(t/1.6,1.0)
	forester.pose(&"chop",swing)
	block.strike(swing)
	var walk := empty.at(t)
	var haul := loaded.at(t-DEPART)
	porter.position = PICKUP + FORWARD*(walk-empty.length+haul)
	if t<LIFT:
		porter.pose(&"walk",t/LIFT,walk,empty.length)
		# The same mesh stays on the pickup spot until its grip is closed.
		porter.bundle.visible = true
		porter.bundle.position = Worker.GROUND + Vector3.BACK*(empty.length-walk)
	elif t<CARRY:
		porter.pose(&"lift",(t-LIFT)/(CARRY-LIFT))
	elif t<DEPART:
		porter.pose(&"carry",(t-CARRY)/(DEPART-CARRY))
	elif t<UNLOAD:
		porter.pose(&"loaded_walk",(t-DEPART)/(UNLOAD-DEPART),haul,loaded.length)
	elif t<RELEASE:
		porter.pose(&"lower",(t-UNLOAD)/(RELEASE-UNLOAD))
	else:
		porter.pose(&"idle",(t-RELEASE)/(END-RELEASE))
		porter.bundle.visible = true
