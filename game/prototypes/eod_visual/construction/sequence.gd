extends RefCounted
## A shot list of detached display samples, not a job system. The stage comes
## exclusively from the two cumulative columns of the shared fixture.
const Example = preload("first-home.json")
const END := 43.0
const CUTS := [0.0,2.0,4.8,7.6,10.0,16.0,17.6,19.6,25.6,27.2,29.2,35.2,36.8,39.3]
const SHOTS := ["plot","fell","fell","pile","haul","site","plot","haul","site","plot","haul","site","plot","plot"]
const INSTALLED := [0,0,0,0,0,0,2,2,2,4,4,4,6,6]
const WORK :=      [0,0,0,0,0,0,1,1,1,2,2,2,3,4]
const TITLES := ["Mark the footprint","Fell the first tree","Fell the second tree","Six cut timbers",
	"First delivery","Fit the sill","Raise the frame","Second delivery","Set the wall panels",
	"Enclose the walls","Final delivery","Fit the ridge tiles","Finish the roof","Move in"]
const PORTRAITS := [0.5,19.25,28.92,38.83,41.0]
const HIDDEN := "installed"

static func stage(s: Dictionary) -> int:
	var index := -1
	var rows: Array = Example.data.home.stages
	for i in rows.size():
		if s.installed>=rows[i][1] and s.work>=rows[i][2]:
			index = i
	return index

static func at(seconds: float) -> Dictionary:
	var t := clampf(seconds,0,END)
	var i := CUTS.bsearch(t,false)-1
	var span: float = (CUTS[i+1] if i+1<CUTS.size() else END)-CUTS[i]
	var p: float = (t-CUTS[i])/span
	var mode: String = SHOTS[i]
	var trees := [0.0,0.0,0.0]
	# 0 = upright, 1 = stump after a cut. Keep the control tree upright.
	for n in 2:
		if i>n+1:
			trees[n] = 1.0
		elif i==n+1:
			trees[n] = clampf((p-0.444)/0.55,0,0.999)
	# The optional course field records a short build reveal. A plain
	# snapshot without this field shows all completed work immediately.
	var reveal := 3
	if mode=="plot" and i>0:
		reveal = 1+int(t-CUTS[i]>=0.365)+int(t-CUTS[i]>=0.751)
	var pairs := []
	for n in 3:
		var transport := 4+n*3
		var location := "pile" if i>=3 else "offscreen"
		if i==transport:
			location = "moving"
		elif i==transport+1:
			location = "site"
		elif i>transport+1:
			location = HIDDEN
		pairs.append(location)
	return {"installed":INSTALLED[i],"work":WORK[i],"shot":mode,"progress":p,
		"course":reveal,"title":TITLES[i],"trees":trees,"pairs":pairs,"cut":i}

static func portrait(index: int) -> Dictionary:
	return at(PORTRAITS[index])
