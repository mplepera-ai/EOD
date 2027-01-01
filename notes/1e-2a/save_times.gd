extends SceneTree
## Timing only. Delegate all operations to the unchanged production methods.
const Job = preload("res://app/gameplay/checkpoint_job.gd")
const Island = preload("res://app/gameplay/starting_island.gd")

class Timed extends Job.Continuous:
	var phases:={}
	var last:=0
	func lap(label: String) -> void:
		var now:=Time.get_ticks_usec()
		phases[label]=now-last
		last=now
	func _read_generation(path: String, slot: String) -> Dictionary:
		lap("copy_validate_setup")
		var r:=super._read_generation(path,slot)
		assert(r.ok)
		lap("previous")
		return r
	func make_envelope(snapshot: Dictionary, created: String="") -> Dictionary:
		var result:=super.make_envelope(snapshot,created)
		lap("copy_envelope_sign")
		return result
	func _write_buffer(path: String, bytes: PackedByteArray) -> bool:
		lap("encode_pack")
		var ok:=super._write_buffer(path,bytes)
		lap("write")
		return ok
	func _verified_copy(path: String, bytes: PackedByteArray, envelope: Dictionary, original: Dictionary) -> bool:
		var ok:=super._verified_copy(path,bytes,envelope,original)
		lap("verify_copy")
		return ok

func _initialize() -> void:
	var route:=OS.get_cmdline_user_args()[0]
	var s:=Island.create(true,true,true,true,true,true)
	assert(OS.is_debug_build() and s.awaken("village"))
	assert(s.advance_time(20))
	if route=="rain": assert(s.cast_power(s.preview_power("rain",0)).ok)
	assert(s.advance_time(1780))
	var start:=Time.get_ticks_usec()
	var data: Dictionary=s.snapshot()
	var snapshot_us:=Time.get_ticks_usec()-start
	var first:=Job.write("village",data)
	assert(first.ok)
	var timed:=Timed.new("development")
	timed.last=Time.get_ticks_usec()
	start=timed.last
	var second:=timed.save_snapshot("village",data)
	var end:=Time.get_ticks_usec()
	timed.lap("backup_publish_return")
	assert(second.ok and second.raw_bytes==first.raw_bytes)
	var result:=Job.read("village")
	var elapsed:=Time.get_ticks_usec()-end
	assert(result.ok and not result.recovered and result.session.snapshot()==data)
	print("MEASURE ",route," ",JSON.stringify({"snapshot_us":snapshot_us,"total_save_us":end-start,
		"phases_us":timed.phases,"load_us":elapsed,"decoded":second.raw_bytes,
		"primary":second.bytes,"backup":first.bytes}))
	print("TIMES_OK ",route)
	quit()
