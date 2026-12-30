extends RefCounted
## One fixture parcel at site 501. Integer cells are relative to its center,
## with the cottage door facing +Z. The household approaches from the east.
const CELL_CM := 50
const BOUNDS := Rect2i(-6, -6, 13, 13)
const DOOR := Vector2i(0, 3)
const ACCESS := Vector2i(5, 0)
const DIRECTIONS := [Vector2i.DOWN, Vector2i.LEFT, Vector2i.UP, Vector2i.RIGHT]

static func parcel() -> Dictionary:
	var lane := []
	for z: int in range(-6, 7): lane.append(Vector2i(5, z))
	return {"service": lane, "occupied": [Vector2i(-5, -3)], "reserved": {}}

static func footprint() -> Array:
	var cells := []
	for z: int in range(-2, 3):
		for x: int in range(-2, 3): cells.append(Vector2i(x, z))
	return cells

static func _path(map: Dictionary, cells: Array) -> Array:
	var blocked := {}
	for point: Vector2i in map.occupied + cells + map.reserved.keys(): blocked[point] = true
	if blocked.has(ACCESS) or blocked.has(DOOR): return []
	var queue := [ACCESS]
	var previous := {ACCESS: ACCESS}
	var index := 0
	while index < queue.size():
		var here: Vector2i = queue[index]
		index += 1
		if here == DOOR:
			var route := [here]
			while here != ACCESS:
				here = previous[here]
				route.push_front(here)
			return route
		for offset: Vector2i in DIRECTIONS:
			var next := here + offset
			if not BOUNDS.has_point(next) or blocked.has(next) or previous.has(next): continue
			previous[next] = here
			queue.append(next)
	return []

static func survey(map: Dictionary, site: int, check_existing := false) -> Dictionary:
	var cells := footprint()
	for cell: Vector2i in cells:
		if cell in map.service: return {"reason": "service_route"}
		if cell in map.occupied: return {"reason": "occupied_cell"}
		if check_existing:
			if map.reserved.get(cell) != site: return {"reason": "reservation_lost"}
		elif map.reserved.has(cell):
			return {"reason": "reserved_cell"}
	if DOOR in map.occupied or map.reserved.has(DOOR): return {"reason": "entrance_blocked"}
	var path := _path(map, cells)
	if path.is_empty(): return {"reason": "no_access"}
	return {"reason": "", "cells": cells, "path": path}

static func reserve(map: Dictionary, site: int) -> Dictionary:
	var result := survey(map, site)
	if result.reason.is_empty():
		for cell: Vector2i in result.cells: map.reserved[cell] = site
	return result

static func coordinates(points: Array, center: Vector2i) -> Array:
	var pairs := []
	for cell: Vector2i in points:
		var world := center + cell * CELL_CM
		pairs.append([world.x, world.y])
	return pairs
