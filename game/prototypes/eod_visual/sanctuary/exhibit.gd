extends RefCounted
## Two *alternatives*. R4 starts from the cairn, never an R3 roof.
## Public paper snapshots only. No inventory, belief, clock or save authority.
const DATA = preload("anchors.json")
const STAGES := [
	["The three stones", "Village Life  ·  Original cairn 104", 0,0,0,0],
	["Shrine frame", "Two braced posts  ·  Open sky", 2,1,0,0],
	["Timber shrine", "Open sides  ·  A roof for the stones", 3,2,0,0],
	["Under the eaves", "Visit 1899 position  ·  Canopy study", 3,2,0,1],
	["A separate hall", "Footprint only  ·  Stones stay outdoors", 0,0,840,0],
	["Sills", "Level entry  ·  No doorstep", 2,1,888,0],
	["Two loads", "Four loose timber  ·  Work paused", 2,1,936,0],
	["Open frame", "Eight uprights  ·  Through aisle", 6,3,984,0],
	["Tied rafters", "Open to the sky", 10,5,1080,0],
	["Roof laid", "Unsecured  ·  Keep out", 12,6,1128,0],
	["Inspection hold", "Roof secured  ·  Both entries closed", 12,7,1152,0],
	["Quiet temple", "Inspection complete  ·  Empty hall", 12,8,1176,0],
	["Gathering", "Six sample positions  ·  Aisle clear", 12,8,0,6],
	["Service due", "Repair notice  ·  Hosting paused", 12,8,0,0],
	["Closed temple", "Both exits barred  ·  Cairn accessible", 12,8,0,0],
	["Weathered hall", "Abandoned  ·  History retained", 12,8,0,0]
]
const QUIET := 11
const GROUP := 12

static func pos(pair: Array) -> Vector3:
	return Vector3(pair[0],0,pair[1])*0.01

static func middle(rect: Array) -> Vector3:
	return (pos(rect)+pos(rect.slice(2)))*0.5

static func layers(i: int) -> Array[String]:
	var names: Array[String] = ["Cairn"]
	if i==0:
		return names
	var work: int = STAGES[i][3]
	if i<4:
		names.append("Shelter")
		if work==2:
			names.append("Canopy")
		return names
	if work==0:
		names.append("Stakes")
	if work>=1:
		names.append("Sills")
	if i==6:
		names.append_array(["LoadWest","LoadEast"])
	if work>=3:
		names.append("Posts")
	if work>=5:
		names.append("Trusses")
	if work>=6:
		names.append("OldBoards" if i==15 else "Boards")
	if work>=7:
		names.append("Pins")
	if work==8:
		names.append("Joinery")
	if work<8 or i>=14:
		names.append("Barriers")
	if i==13:
		names.append("Notice")
	return names
