extends Node3D
## Cosmetic, stateless pose evaluator. Local +Z faces travel, +Y is up.
## Caller supplies the root transform and metres travelled on a straight leg.
const Wardrobe = preload("wardrobe.gd")
const ACTIONS := [&"idle", &"walk", &"loaded_walk", &"chop", &"lift", &"carry", &"lower", &"hammer", &"eat", &"rest"]
const X := Vector3.RIGHT
const Y := Vector3.UP
const Z := Vector3.BACK
const GROUND := Vector3(0,0.24,1.04)
const HELD := Vector3(0,1.385,0.99)
const AXE_GRIP := 0.186
const LOG_GRIP := Vector3(0.546,-0.118,-0.325)
const ANKLE := 0.15
const MAX_STEP := 0.48
const LOADED_STEP := 0.41

var torso: MeshInstance3D
var head: MeshInstance3D
var eyes: MeshInstance3D
var style: int
var thighs: Array[MeshInstance3D] = []
var shins: Array[MeshInstance3D] = []
var boots: Array[MeshInstance3D] = []
var sleeves: Array[MeshInstance3D] = []
var forearms: Array[MeshInstance3D] = []
var hands: Array[MeshInstance3D] = []
var tools: Array[MeshInstance3D] = []
var bundle: MeshInstance3D
var bowl: MeshInstance3D
var planted := [true,true]
var action: StringName
var gripping := false
var reach_error := 0.0

func build(material: Material, straw := false, variant := -1) -> void:
	style = variant if variant>=0 else int(straw)
	Wardrobe.new().dress(self,material,style)

# Two rigid links and a pole vector. Clamp the cosine at full extension.
static func _hinge(a: Vector3, b: Vector3, pole: Vector3, l1: float, l2: float) -> Vector3:
	var span := b-a
	var axis := span.normalized()
	var along := clampf((span.length_squared()+l1*l1-l2*l2)/(2.0*maxf(0.001,span.length())), -l1,l1)
	var bend := (pole-axis*pole.dot(axis)).normalized()
	return a + axis*along + bend*sqrt(maxf(0.0,l1*l1-along*along))

static func _point(link: Node3D, a: Vector3, b: Vector3) -> void:
	link.transform = Transform3D(Basis(Quaternion(Y,(b-a).normalized())),a)

func _arm(i: int, target: Vector3, forward := false) -> void:
	var side := 2*i-1
	var socket := torso.transform * Vector3(side*0.435,0.661,0)
	var pole := Vector3(side*0.59,-0.72,0.8 if forward else -0.64)
	var elbow := _hinge(socket,target,pole,0.54,0.57)
	_point(sleeves[i],socket,elbow)
	_point(forearms[i],elbow,target)
	hands[i].position = target
	reach_error = maxf(reach_error,absf(elbow.distance_to(target)-0.57))

func _leg(i: int, toe: Vector3, lift: float) -> void:
	var side := 2*i-1
	var hip := torso.position + X*side*0.219
	var ankle := toe+Y*ANKLE
	var knee := _hinge(hip,ankle,Vector3(0.17*side,0,1),0.495,0.505)
	_point(thighs[i],hip,knee)
	_point(shins[i],knee,ankle)
	boots[i].position = toe
	boots[i].rotation.x = lift*0.73
	planted[i] = lift < 0.00001
	reach_error = maxf(reach_error,absf(knee.distance_to(ankle)-0.505))

# The support foot is anchored in track space. Across the first and last
# intervals the support station coincides with the end of the route.
static func _anchor(k: int, steps: int) -> float:
	if k<=0:
		return 0.0
	if k>=steps-1:
		return float(steps)
	return k+0.5

func _stride(station: float, steps: int, length: float, loaded: bool) -> void:
	var k := mini(floori(station),steps-1)
	var t := station-k
	for i in 2:
		var at := _anchor(k,steps)
		var lift := 0.0
		if i==k%2:
			at = lerpf(_anchor(k-1,steps),_anchor(k+1,steps),smoothstep(0,1,t))
			lift = (0.128 if loaded else 0.171)*pow(sin(PI*t),2)
		_leg(i,Vector3((2*i-1)*0.235,lift,(at-station)*length/steps),lift)

func _work(phase: float, chopping: bool) -> void:
	# Gather, fall, brief compression, rebound. Impact at phase 0.62.
	var swing := smoothstep(0.02,0.34,phase) - smoothstep(0.37,0.62,phase)
	var impact := smoothstep(0.37,0.62,phase)-smoothstep(0.66,1.0,phase)
	var angle := (0.58+0.72*swing)*(1-impact)
	var tool := tools[0 if chopping else 1]
	tool.visible = true
	tool.rotation.x = -angle
	tool.position = Vector3(0 if chopping else 0.33,1.53+0.45*swing-0.27*impact,0.74-0.04*swing)
	_arm(1,tool.transform * (Z*AXE_GRIP if chopping else Vector3.ZERO))
	if chopping:
		_arm(0,tool.transform * (-Z*AXE_GRIP))
	else:
		_arm(0,Vector3(-0.54,0.91,0.33))

func pose(request: StringName, phase: float, distance := 0.0, length := 0.0, has_load := false) -> void:
	action = request if request in ACTIONS else (&"carry" if has_load else &"idle")
	if action in [&"walk",&"loaded_walk"] and length <= 0:
		action = &"carry" if action==&"loaded_walk" else &"idle"
	var walking := action in [&"walk",&"loaded_walk"]
	var loaded := action in [&"carry",&"loaded_walk"]
	var transfer := action in [&"lift",&"lower"]
	var work := action in [&"chop",&"hammer"]
	var p := clampf(phase,0,1)
	var take := 1.0-p if action==&"lower" else p
	var bend := (smoothstep(0,0.38,take)-smoothstep(0.46,1,take)) if transfer else 0.0
	var height := smoothstep(0.44,1.0,take) if transfer else (1.0 if loaded else 0.0)
	var grasp := smoothstep(0.14,0.41,take) if transfer else height
	var strike := (smoothstep(0.37,0.62,p)-smoothstep(0.66,1,p)) if work else 0.0
	var breath := sin(TAU*p) if action in [&"idle",&"rest",&"eat",&"carry"] else 0.0
	var relax := 1.0 if action==&"rest" else 0.0
	tools[0].visible = false
	tools[1].visible = false
	bowl.visible = action==&"eat"
	bundle.visible = loaded or transfer
	gripping = grasp >= 0.99999
	reach_error = 0
	var steps := maxi(2,ceili(length/(LOADED_STEP if loaded else MAX_STEP)))
	var station := clampf(distance/maxf(length,0.0001),0,1)*steps if walking else 0.0
	var sway := sin(PI*station)
	var bounce := sway*sway
	var incline := 0.59*bend + 0.22*strike + 0.18*relax - 0.082*height
	torso.position = Vector3(0.042*sway,1.01-0.436*bend-0.105*strike-0.074*relax+0.017*breath-0.028*bounce,-0.101*bend)
	torso.rotation = Vector3(incline,0.088*sway,-0.038*sway-0.068*relax)
	head.position = torso.transform*Vector3(0,1.139,0)
	head.rotation = Vector3(incline*0.74+0.29*bend+0.16*relax+breath*0.045,-0.05*sway,0.046*breath)
	var blink := absf(fposmod(p+style*0.153,1.0)-0.63)
	eyes.scale.y = 0.071+0.929*smoothstep(0.008,0.068,blink)
	if action==&"rest":
		eyes.scale.y = 0.081
	if walking:
		_stride(station,steps,length,loaded)
	else:
		for i in 2:
			_leg(i,X*(2*i-1)*0.235,0)
	bundle.position = GROUND.lerp(HELD,height)+Y*(0.026*bounce+(0.014*breath if loaded else 0.0))
	bundle.rotation.z = 0.039*sway
	if work:
		_work(p,action==&"chop")
		return
	var bite := smoothstep(0.06,0.4,p)-smoothstep(0.56,0.93,p)
	bowl.position = Vector3(0,1.29+0.52*bite,0.823-0.144*bite)
	bowl.rotation.x = -0.29*bite
	for i in 2:
		var side := 2*i-1
		var hand := Vector3(side*0.593,0.835+0.014*breath,0.169+side*0.36*sway)
		if transfer or loaded:
			hand = hand.lerp(bundle.transform * (LOG_GRIP*Vector3(side,1,1)),grasp)
		elif action==&"eat":
			hand = bowl.transform * (X*side*0.26)
		elif action==&"rest":
			hand = Vector3(side*0.434,1.11,0.16)
		_arm(i,hand,action==&"rest")
