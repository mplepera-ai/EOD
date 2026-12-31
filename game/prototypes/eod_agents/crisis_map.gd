extends "day_map.gd"
## Overlay only information known at the cursor, beneath the moving people.
const Trial = preload("crisis_yard.gd")

func _warning(p: Vector2, mark: String) -> void:
	dot(p,14,"ffedc0")
	dot(p,12,"a43e2c")
	draw_string(face,p+Vector2(-5,6),mark,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color.WHITE)

func _house() -> void:
	var y: RefCounted = run.yard
	if y.bridge>=0 and y.bridge<=time and time<y.bridge+Trial.REOPEN:
		var ford := at(Trial.VIA)
		for end in [at(y.home.trees[0].pos),at(y.home.home.pos)]:
			line(end,ford,"745335",8)
			line(end,ford,"f4d892",5)
		_warning(at(Trial.GATE),"×")
	super()
	if y.stopped>=0 and y.stopped<=time and time<y.stopped+Trial.REPAIR:
		_warning(at(y.home.home.pos),"×")
	if y.first_loss>=0 and time>=y.first_loss and (y.scenario=="shortage" or time<y.first_loss+Trial.CLEARANCE):
		_warning(at(y.home.trees[1].pos),"×")
	for a: Dictionary in y.alarms:
		if a.start<=time and time<a.finish:
			_warning(at([-240,359])," !")
			break
	if not y.proposal or time<65+y.ward*346: return
	var plot := at(Trial.STAGING)
	var stage := 0
	var loose := 0
	for row: Array in y.shrine:
		if row[0]>time: break
		stage = row[3]
		loose = row[1]-row[2]
	for i in 8: dot(plot+Vector2.from_angle(i*PI/4)*17,4,"6e7166")
	if loose: timber(plot+Vector2(0,12),loose)
	if stage>=1:
		for x in [-13,13]: line(plot+Vector2(x,-19),plot+Vector2(x,12),"814f30",5)
	if stage>=2:
		for x in [-19,19]: line(plot+Vector2(0,-27),plot+Vector2(x,-14),"8c4130",8)
