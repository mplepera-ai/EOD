extends SceneTree
const Island = preload("res://app/gameplay/starting_island.gd")
const Codec = preload("res://persistence/codecs/canonical_json.gd")
const Fields = preload("res://preview/fields.gd")
const SCENES := {"plain":"","rain":"first_miracle","powers":"divine_powers",
	"witnesses":"local_witnesses","stories":"stories_travel","settlement":"working_settlement",
	"drought":"drought_silence","focus":"sacred_focus"}

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	assert(OS.is_debug_build())
	for key: String in SCENES:
		var s: RefCounted
		if key=="plain":
			s=Island.create()
		else:
			var host=load("res://preview/"+SCENES[key]+".tscn").instantiate()
			root.add_child(host)
			s=host.session
			host.free()
		assert(s!=null)
		var d: Dictionary = s.snapshot()
		var spatial: Dictionary = d.world.spatial
		var expected: int = {"focus":18,"drought":17,"settlement":12}.get(key,4)
		assert(spatial.island!=null and spatial.sites.size()==expected and d.world.villagers.size()==40)
		assert(spatial.presences.size()==43 and spatial.objects.size()==3)
		assert(key=="plain" or d.world.spell.profile==key)
		assert(s.advance_time(1))
		print("START ",key," 40/",expected,"/43/3 identities=",Codec.new().encode(d.world.identities).sha256_text(),
			" initial=",Codec.new().encode(d).sha256_text()," next=",Codec.new().encode(s.snapshot()).sha256_text())
	var fallback := Fields.new()
	assert(fallback.profile=="rain" and fallback.cells.size()==27)
	print("STARTUP_OK profiles=8 fallback=1")
	quit()
