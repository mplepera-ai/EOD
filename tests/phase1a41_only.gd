extends SceneTree
var failures: int = 0
var checks: int = 0
func check(ok: bool, label: String) -> void:
	checks += 1
	if not ok: failures += 1; print("FAIL ", label)
func _initialize() -> void: call_deferred("run")
func run() -> void:
	var tests := preload("res://tests/phase1a41.gd").new(self)
	tests.test_atomicity(); tests.test_immutability(); tests.test_equivalence()
	print("CORRECTION_CHECKS=", checks, " failures=", failures)
	quit(0 if failures == 0 else 1)
