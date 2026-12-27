extends SceneTree
func _initialize() -> void:
	call_deferred("run")
func run() -> void:
	var driver = load("res://performance/benchmark.tscn").instantiate()
	var host = load("res://app/gameplay/gameplay_shell.tscn").instantiate()
	host.automatic = false
	root.add_child(host)
	driver.host = host
	driver._ticks = driver.Metrics.new(2000)
	host.coordinator.runner = driver.Runner.new(driver._timed_advance)
	host.set_speed("1x")
	assert(host.session.advance_time(155) and host.refresh())
	var count: int = host.step(2.1)
	print("original start=155 elapsed=2.1 processed=", count, " final=", host.coordinator.tick())
	host.free()
	driver.free()
	quit()
