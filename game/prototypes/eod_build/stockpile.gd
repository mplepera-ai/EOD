extends Node3D
## A low, open-front timber store. Its rack remains visible when damaged.
var posts := Node3D.new()
var canopy := Node3D.new()
var signboard := Node3D.new()
var caution := Node3D.new()

func build(parts: Node3D, center: Vector3) -> void:
	position = center
	for group: Node3D in [posts, canopy, signboard, caution]: add_child(group)
	for i: int in 7:
		parts.box(posts, Vector3(1.95, 0.10, 0.21), Vector3(0, 0.17, -0.65 + i * 0.22), "bd824f" if i % 2 else "c99154")
	for side: int in [-1, 1]:
		for z: int in [-1, 1]:
			var foot := Vector3(0.92 * side, 0, 0.66 * z)
			parts.box(posts, Vector3(0.12, 1.65, 0.12), foot + Vector3.UP * 0.88, "835035")
			parts.box(posts, Vector3(0.16, 0.20, 0.16), foot + Vector3.UP * 0.19, "593a29")
			parts.box(posts, Vector3(0.10, 0.50, 0.10), foot + Vector3(-0.17 * side, 1.44, 0), "c38747").rotation.z = -0.8 * side
		for y: float in [0.37, 0.76, 1.15]:
			parts.box(posts, Vector3(0.09, 0.14, 1.25), Vector3(side * 0.91, y, 0), "9e653e")
			parts.box(posts, Vector3(1.76, 0.14, 0.09), Vector3(0, y, -0.67), "ad7446")
		parts.box(posts, Vector3(2.04, 0.12, 0.14), Vector3(0, 1.68, side * 0.67), "5a3b2d")
		for i: int in 6:
			var x := (i * 0.19 + 0.1) * side
			parts.box(canopy, Vector3(0.245, 0.095, 1.89), Vector3(x, 2.31 - 0.57 * absf(x), 0),
				["28665e", "347c70", "419380"][i % 3]).rotation.z = -0.5 * side
		for z: int in [-1, 1]:
			parts.box(canopy, Vector3(1.35, 0.105, 0.10), Vector3(0.565 * side, 1.93, 0.94 * z),
				"754830").rotation.z = -0.5 * side
		parts.box(caution, Vector3(0.10, 1.06, 0.10), Vector3(0, 0.78, 0.92), "cc4728").rotation.z = side * 0.83
	for z: float in [-0.41, 0.51]:
		parts.box(posts, Vector3(1.73, 0.085, 0.115), Vector3(0, 0.26, z), "805337")
		for slot: int in range(-3, 4, 2):
			parts.box(posts, Vector3(0.054, 0.17, 0.09), Vector3(slot * 0.265, 0.35, z), "624433")
	parts.box(canopy, Vector3(0.17, 0.12, 2.00), Vector3(0, 2.33, 0), "eab367")
	for i: int in 5:
		parts.box(canopy, Vector3(1.62 - 0.30 * i, 0.11, 0.07), Vector3(0, 1.75 + 0.11 * i, 0.67), "ce9258")
	parts.box(signboard, Vector3(0.74, 0.46, 0.09), Vector3(0, 1.81, 0.99), "244e48")
	for point: Vector2 in [Vector2(0, 1.90), Vector2(-0.12, 1.72), Vector2(0.12, 1.72)]:
		parts.round_part(signboard, Vector3(point.x, point.y, 1.053), 0.096, 0.096, 0.05, "ffd382").rotation.x = PI / 2

func present(card: Dictionary, fraction: float, growing: bool) -> void:
	visible = not card.is_empty() and card.labor > 0 and card.stage != "cancelled"
	if not visible: return
	posts.visible = true
	canopy.visible = card.stage in ["canopy", "open"] and not card.damaged
	signboard.visible = card.units > 0
	caution.visible = card.damaged
	for group: Node3D in [posts, canopy]:
		var active: bool = (group == posts and card.stage == "posts") or (group == canopy and card.stage == "canopy")
		group.scale.y = lerpf(0.08, 1, smoothstep(0, 1, fraction)) if growing and active else 1.0
