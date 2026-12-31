extends "../grove.gd"
## G2 hybrid. Preserve the G1 comparison as an independent, reproducible scene.
## The terrain, contact tint, foliage and water are from B. Only rebuild
## the static joinery batch using A's geometry and glazing.
func hybrid(surface: Material, stream: Material, wood: Material) -> void:
	build(surface,stream,true)
	get_node("Joinery").free()
	ground = Forms.new(wood,false)
	_bridge()
	for i in HUTS.size():
		var plot: Vector3 = HUTS[i]
		ground.frame = Transform3D(Basis(Vector3.UP,plot.y),Vector3(plot.x,0,plot.z))
		House.cottage(ground,i==0)
		ground.frame = Transform3D.IDENTITY
	House.cairn(ground,Vector3(5.3,0,-3))
	House.logs(ground)
	ground.finish(self,"Joinery")
