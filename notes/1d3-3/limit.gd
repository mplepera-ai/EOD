extends SceneTree
const Island=preload("res://app/gameplay/starting_island.gd")
const Save=preload("res://persistence/save_service.gd")
const Codec=preload("res://persistence/codecs/canonical_json.gd")
const Same=preload("res://persistence/snapshots/meaning_validation.gd")

func _initialize() -> void:
	var disk:=Save.new()
	var codec:=Codec.new()
	var path:=disk.slot_path("boundary")
	if OS.get_cmdline_user_args()[0]=="read":
		var saved:=disk.load_slot("boundary",false)
		var r:=Island.Session.new()
		assert(saved.ok and r.restore_candidate(saved.snapshot) and r.advance_time(13))
		print("CONTINUATION ",codec.encode(r.snapshot()).sha256_text())
		print("LIMIT_READ_OK ",saved.snapshot.world.tick)
		quit()
		return
	var s:=Island.create(true,true,true,true,true)
	assert(s.awaken("focus") and s.advance_time(20) and s.cast_power(s.preview_power("rain",0)).ok)
	assert(s.advance_time(4180))
	var last:Dictionary={}
	var found:=false
	for t in range(4200,4401):
		var data:Dictionary=s.snapshot()
		var size:=codec.encode(disk.make_envelope(data)).to_utf8_buffer().size()
		assert(data.world.tick==t)
		print("SIZE ",t," ",size)
		if size>Save.Storage.MAX_DECODED:
			assert(last.world.tick==t-1)
			var good:=disk.save_snapshot("boundary",last)
			assert(good.ok and good.raw_bytes<=Save.Storage.MAX_DECODED)
			var bytes:=FileAccess.get_file_as_bytes(path)
			print("LAST ",t-1," ",good.raw_bytes," ",bytes.size())
			var fail:=disk.save_snapshot("boundary",data)
			assert(not fail.ok and "decoded safety limit" in fail.error)
			assert(bytes==FileAccess.get_file_as_bytes(path) and Same.same_data(s.snapshot(),data))
			print("REFUSED ",t," ",fail.error)
			assert(s.advance_time(12))
			print("CONTINUATION ",codec.encode(s.snapshot()).sha256_text())
			found=true
			break
		last=data
		assert(s.advance_time(1))
	assert(found)
	print("LIMIT_OK")
	quit()
