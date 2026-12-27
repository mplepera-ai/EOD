extends SceneTree
func neq(a: Variant, b: Variant) -> Variant: return a != b
func _initialize() -> void:
	print("12.0 != 12 -> ", neq(12.0, 12))
	print("dict {k:12} == {k:12.0} -> ", {"k": 12} == {"k": 12.0})
	print("nested {1:{k:12}} == {1:{k:12.0}} -> ", {1: {"k": 12}} == {1: {"k": 12.0}})
	print("dict {k:1} == {k:true} -> ", {"k": 1} == {"k": true})
	print("dict {k:12} == {k:\"12\"} -> ", {"k": 12} == {"k": "12"})
	print("dict {k:12} == {k:null} -> ", {"k": 12} == {"k": null})
	var d: Dictionary = {12: "a"}
	print("int-key dict has(12.0) -> ", d.has(12.0))
	print("dict with keys 12 and 12.0 size -> ", {12: 1, 12.0: 2}.size())
	print("String key has(StringName) -> ", {"hunger_bps": 1}.has(&"hunger_bps"))
	print("dict String vs StringName key == -> ", {"hunger_bps": 1} == {&"hunger_bps": 1})
	quit()
extends SceneTree
func neq(a: Variant, b: Variant) -> Variant: return a != b
func _initialize() -> void:
	var r: Variant = neq(true, 12)
	print("after bool != int, returned: ", r, " type ", typeof(r))
	r = neq("12", 12)
	print("after String != int, returned: ", r, " type ", typeof(r))
	r = neq(null, 12)
	print("null != int -> ", r)
	quit()
