
# Diagnostic-only adapter. One successful callback consumes one unit of the
# runner budget. Keep the complete frame interval and any terminal backlog.
var diagnostic_error := ""

func begin_diagnostic() -> void:
	host.session.enable_cadence_diagnostics(TARGET / 12)
	host.coordinator.runner = Runner.new(_timed_advance)

func diagnostic_frame(frame_ms: float) -> bool:
	if _done: return false
	_frames.record(frame_ms)
	var steps: int = host.step(frame_ms / 1000.0)
	var runner = host.coordinator.runner
	if runner._last_error != "":
		diagnostic_error = runner._last_error
	elif host.coordinator.last_error != "":
		diagnostic_error = host.coordinator.last_error
	elif host.coordinator.tick() != TARGET - runner.remaining or _ticks._count != host.coordinator.tick():
		diagnostic_error = "Inconsistent tick, presentation or sample count"
	elif _frames.dropped or _ticks.dropped:
		diagnostic_error = "Diagnostic capacity exceeded"
	if diagnostic_error != "":
		_done = true
		return false
	if steps > 0: spike.refresh_shadow_policy(host)
	_done = runner.remaining == 0
	return _done
