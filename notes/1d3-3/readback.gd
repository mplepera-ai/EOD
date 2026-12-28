extends SceneTree
const Island=preload("res://app/gameplay/starting_island.gd")
const Save=preload("res://persistence/save_service.gd")
const Job=preload("res://app/gameplay/checkpoint_job.gd")
class Fault extends Save:
	var change:=""
	var source:Dictionary
	var alternate:PackedByteArray
	func make_envelope(snapshot:Dictionary,created:String="") -> Dictionary:
		if change=="mutate": source.world.tick+=1
		var data:=super.make_envelope(snapshot,created)
		if change=="foreign":
			data.world_id+=1
			return Integrity.sign_envelope(data)
		if change=="lie":
			data.snapshot.world.spell.divine.reserve+=1
			return Integrity.sign_envelope(data)
		return data
	func _readback(path:String,expected:PackedByteArray) -> bool:
		if change=="backup": assert(_write_buffer(path,alternate))
		return super._readback(path,expected)

func _initialize() -> void:
	var s:=Island.create(true,true,true,true,true)
	assert(s.awaken("focus") and s.advance_time(20))
	var disk:=Fault.new("development")
	var first:Dictionary=s.snapshot()
	assert(disk.save_snapshot("focus",first).ok)
	var path:=disk.slot_path("focus")
	var old:=FileAccess.get_file_as_bytes(path)
	assert(s.cast_power(s.preview_power("rain",0)).ok)
	var fresh:Dictionary=s.snapshot()
	disk.alternate=Save.Storage.pack(Save.Codec.new().encode(disk.make_envelope(fresh)).to_utf8_buffer())
	for kind in ["foreign","lie","backup"]:
		disk.change=kind
		var failed:=disk.save_snapshot("focus",fresh)
		assert(not failed.ok and old==FileAccess.get_file_as_bytes(path))
		assert(Job.read("focus").session.snapshot()==first)
		print("REJECT ",kind," ",failed.error)
	disk.change="mutate"
	disk.source=fresh.duplicate(true)
	assert(disk.save_snapshot("focus",disk.source).ok)
	assert(disk.source.world.tick==21 and Job.read("focus").session.snapshot()==fresh)
	assert(FileAccess.get_file_as_bytes(path+".bak")==old)
	disk.change=""
	var forged:Dictionary=fresh.duplicate(true)
	forged.world.spell.divine.reserve+=1
	var bad:=Save.Storage.pack(Save.Codec.new().encode(disk.make_envelope(forged)).to_utf8_buffer())
	assert(disk._write_buffer(path,bad))
	var fallback:=Job.read("focus")
	assert(fallback.ok and fallback.recovered and fallback.session.snapshot()==first)
	assert(disk._write_buffer(path+".bak",bad) and not Job.read("focus").ok)
	assert(disk.save_snapshot("focus",fresh).ok and Job.read("focus").session.snapshot()==fresh)
	print("READBACK_OK")
	quit()
