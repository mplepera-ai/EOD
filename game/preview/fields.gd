extends RefCounted
## Session-only preview. Time is supplied by the existing gameplay coordinator.
const NAMES := ["West ridge", "Mill field", "East meadow"]
const CENTRES := [Vector2i(-4, -2), Vector2i(0, 2), Vector2i(4, -2)]
const CELL := 5
const DURATION := 72
const CHARGES := 2
const RAIN := 5200
const COOLDOWN := 6
const DRY := 100
const STRESS := 3500
const DAMAGE := 1400
const RECOVERY_TICKS := 5

var tick := 0
var reserve := CHARGES
var ready_at := 0
var cells: Array[Dictionary] = []
var history: Array[Dictionary] = []

func _init() -> void:
	for plot in range(CENTRES.size()):
		for z in range(-1, 2):
			for x in range(-1, 2):
				cells.append({"xy": CENTRES[plot] + Vector2i(x,z), "plot": plot,
					"water": 4800 + plot * 1050 + x * 210 + z * 140,
					"state": "healthy", "dry": 0, "severe": 0, "recovery": 0})

func plot_at(pos: Vector3) -> int:
	var grid := Vector2i(floori(pos.x / CELL + 0.5), floori(pos.z / CELL + 0.5))
	for cell in cells:
		if cell.xy == grid: return cell.plot
	return -1

func _transition(cell: Dictionary, state: String) -> void:
	if state == cell.state: return
	history.append({"tick":tick, "kind":"crop", "xy":cell.xy, "from":cell.state, "to":state})
	cell.state = state

func advance_to(target: int) -> void:
	while tick < mini(target, DURATION):
		tick += 1
		for cell in cells:
			cell.water = maxi(0, cell.water - DRY)
			if cell.state == "damaged": continue
			cell.dry = cell.dry + 1 if cell.water < STRESS else 0
			cell.severe = cell.severe + 1 if cell.water < DAMAGE else 0
			if cell.severe >= 7:
				_transition(cell, "damaged")
			elif cell.dry >= 3:
				_transition(cell, "stressed")
			elif cell.state == "recovering":
				cell.recovery -= 1
				if cell.recovery <= 0: _transition(cell, "healthy")

func blocked(plot: int) -> String:
	if tick >= DURATION: return "Dry spell ended"
	if plot < 0 or plot >= CENTRES.size(): return "Select a field"
	if reserve == 0: return "Rain spent"
	if ready_at > tick: return "Clouds gathering · %ds" % (ready_at - tick)
	for c in cells:
		if c.plot == plot and c.water < 10000: return ""
	return "Soil saturated"

func rain(plot: int) -> bool:
	if blocked(plot) != "": return false
	var changes: Array = []
	for c in cells:
		if c.plot != plot or c.water == 10000: continue
		var before: int = c.water
		c.water = mini(10000, before + RAIN)
		changes.append([c.xy, before, c.water])
		c.dry = 0
		c.severe = 0
	reserve -= 1
	ready_at = tick + COOLDOWN
	history.append({"tick":tick, "kind":"rain", "plot":plot, "cells":changes})
	for c in cells:
		if c.plot == plot and c.state == "stressed":
			c.recovery = RECOVERY_TICKS
			_transition(c, "recovering")
	return true

func summary(plot: int = -1) -> Dictionary:
	var s := {"healthy":0, "stressed":0, "recovering":0, "damaged":0, "water":0, "total":0}
	for c in cells:
		if plot != -1 and c.plot != plot: continue
		s[c.state] += 1
		s.water += c.water
		s.total += 1
	s.water = roundi(float(s.water) / max(1,s.total) / 100.0)
	return s
