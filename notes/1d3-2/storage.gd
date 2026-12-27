extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Save = preload("res://persistence/save_service.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Storage = Save.Storage

class Broken extends Save:
	var fault := ""
	var other := PackedByteArray()
	func _write_buffer(path: String, bytes: PackedByteArray) -> bool:
		if fault=="substitute": return super._write_buffer(path,other)
		if fault=="partial":
			super._write_buffer(path,bytes.slice(0,33))
			return false
		return super._write_buffer(path,bytes)
	func _replace(source: String, destination: String) -> bool:
		if fault=="backup" and destination.ends_with(".bak"): return false
		if fault=="primary" and not destination.ends_with(".bak"): return false
		return super._replace(source,destination)

var disk := Broken.new()
var path := disk.slot_path("mixed")
func write(bytes: PackedByteArray) -> void:
	var f := FileAccess.open(path,FileAccess.WRITE)
	assert(f and f.store_buffer(bytes))
	f.close()

func _initialize() -> void:
	var mode := OS.get_cmdline_user_args()[0]
	var s := Island.create(true,true,true,true,true)
	assert(s.awaken("focus") and s.advance_time(20))
	var old: Dictionary = s.snapshot()
	assert(s.cast_power(s.preview_power("rain",0)).ok and s.advance_time(4))
	var fresh: Dictionary = s.snapshot()
	if mode=="read":
		var load1 := disk.load_slot("mixed")
		assert(load1.ok and load1.recovered and not load1.compressed and load1.snapshot==old)
		var r := Island.Session.new()
		assert(r.restore_candidate(load1.snapshot))
		assert(r.cast_power(r.preview_power("rain",0)).ok and r.advance_time(4) and r.snapshot()==fresh)
		assert(disk.save_snapshot("mixed",fresh).ok)
		assert(disk.load_slot("mixed",false).snapshot==fresh)
		assert(s.advance_time(12) and disk.save_snapshot("mixed",s.snapshot()).ok)
		write("EODZ".to_ascii_buffer())
		var load2 := disk.load_slot("mixed")
		assert(load2.ok and load2.recovered and load2.compressed and load2.snapshot==fresh)
		assert(r.restore_candidate(load2.snapshot) and r.advance_time(12) and r.snapshot()==s.snapshot())
		print("RECOVERY_OK plain and compressed, continuation 36 ",Codec.new().encode(r.snapshot()).sha256_text())
		quit()
		return
	assert(DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))==OK)
	var plain := Codec.new().encode(disk.make_envelope(old)).to_utf8_buffer()
	write(plain)
	assert(disk.load_slot("mixed",false).snapshot==old)
	disk.other = Storage.pack(plain)
	for fault in ["partial","substitute","backup","primary"]:
		disk.fault=fault
		assert(not disk.save_snapshot("mixed",fresh).ok)
		assert(FileAccess.get_file_as_bytes(path)==plain)
		print("PRESERVED ",fault)
	disk.fault=""
	var saved := disk.save_snapshot("mixed",fresh)
	assert(saved.ok and saved.compressed and saved.bytes<saved.raw_bytes)
	var bytes := FileAccess.get_file_as_bytes(path)
	assert(FileAccess.get_file_as_bytes(path+".bak")==plain)
	assert(disk.load_slot("mixed",false).snapshot==fresh)
	var raw := Storage.unpack(bytes)
	var cases := {}
	for n in [0,4,6,8,12,16,48,80,bytes.size()-1]:
		var b := bytes.duplicate()
		b[n]=b[n]^1
		cases["byte "+str(n)]=b
	for n in [0,Storage.MAX_DECODED+1,4294967295]:
		var b := bytes.duplicate()
		b.encode_u32(8,n)
		cases["length "+str(n)]=b
	cases.short=bytes.slice(0,78)
	cases.truncated=bytes.slice(0,-1)
	cases.trailing=bytes+PackedByteArray([0])
	var joined := bytes+bytes.slice(Storage.HEADER)
	joined.encode_u32(12,joined.size()-Storage.HEADER)
	var digest := Storage.digest(joined.slice(Storage.HEADER))
	for i in digest.size(): joined[48+i]=digest[i]
	cases.joined=joined
	cases.invalid=Storage.pack("{bad".to_ascii_buffer())
	var env: Dictionary = Codec.new().decode(raw.get_string_from_utf8())
	env.snapshot.world.spell.divine.reserve+=1
	cases.integrity=Storage.pack(Codec.new().encode(env).to_utf8_buffer())
	cases.semantic=Storage.pack(Codec.new().encode(disk.make_envelope(env.snapshot)).to_utf8_buffer())
	var huge := PackedByteArray()
	huge.resize(Save.MAX_BYTES+1)
	cases.oversize=huge
	for name in cases:
		write(cases[name])
		var loaded := disk.load_slot("mixed",false)
		assert(not loaded.ok)
		print("REJECT ",name," ",loaded.error)
	write(bytes)
	assert(disk.load_slot("mixed",false).snapshot==fresh)
	write(cases.joined)
	print("STORAGE_OK malformed=",cases.size()," failures=4 retry=1")
	quit()
