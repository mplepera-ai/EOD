extends RefCounted
## Bounded, non-authoritative development timing. No values enter snapshots.
const STAGES: Array = ["candidate_copy_restore", "maintenance_iteration", "villager_retrieval_copy",
	"mutable_after_creation", "need_drift_threshold", "context_provider_lookup", "context_validation",
	"utility_choose", "decision_materialize", "villager_replacement", "context_utility_evaluation",
	"decision_record_construction", "event_ledger_staging", "validation_after_materialization",
	"tick_validation", "ledger_finish_tick", "authoritative_publication", "validation_commit",
	"candidate_world_construction", "candidate_clock_creation", "candidate_rng_clone", "candidate_human_fork",
	"candidate_spatial_fork", "candidate_identity_duplicate", "candidate_shared_freeze", "candidate_villager_preparation",
	"ledger_fork", "latest_clone_cow_setup", "threshold_event_construction", "idle_context_fast_path", "other"]
var _capacity: int
var _rows: Array = []
var _active: Dictionary = {}
var _current: Dictionary = {}
var _tick: int = 0

func _init(capacity: int = 64) -> void: _capacity = clampi(capacity, 1, 256)
func begin_tick(tick: int) -> void:
	_tick = tick; _current = {"tick": tick, "stage_us": {}, "decision_events": 0, "no_decision": 0, "ledger_events": 0}
func begin(stage: String) -> void:
	if not _current.is_empty() and stage in STAGES: _active[stage] = Time.get_ticks_usec()
func end(stage: String) -> void:
	if not _active.has(stage): return
	_current.stage_us[stage] = _current.stage_us.get(stage, 0) + Time.get_ticks_usec() - _active[stage]
	_active.erase(stage)
func count(key: String, amount: int = 1) -> void:
	if not _current.is_empty(): _current[key] = _current.get(key, 0) + amount
func finish_tick() -> void:
	for stage: String in STAGES:
		if not _current.stage_us.has(stage): _current.stage_us[stage] = 0
	if _rows.size() < _capacity: _rows.append(_current.duplicate(true))
	_current = {}; _active.clear()
func rows() -> Array: return _rows.duplicate(true)
