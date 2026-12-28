extends "res://preview/focus_capture.gd"
## Run against a clean archive of the pinned parent.
const Codec=preload("res://persistence/codecs/canonical_json.gd")

func digest(value: Variant) -> String:
	return Codec.new().encode(value).sha256_text()

func run() -> void:
	root.size=Vector2i(1280,720)
	for rain in [true,false]:
		game=Play.instantiate()
		root.add_child(game)
		current_scene=game
		game.set_process(false)
		game.play_clock=game.PlayClock.new(func(): return simulated_us)
		for t in ([20,24,32,56,60,68,108] if rain else [68,108,109,110,111]):
			game.time_controls.buttons.Fast.pressed.emit()
			for i in t:
				if game.fields.tick>=t: break
				var old: int=game.fields.tick
				simulated_us+=mini(4,t-old)*250000
				game._process(0.0)
				assert(game.fields.tick>old)
			game.time_controls.buttons.Pause.pressed.emit()
			assert(game.fields.tick==t)
			if t==20: use_power("rain",Vector3(-20,0.2,-10))
			var d: Dictionary=game.session.snapshot()
			print("ROUTE ",t," events=",d.ledger.events.size()," ledger=",digest(d.ledger),
				" rng=",digest(d.world.rng_streams)," spell=",digest(d.world.spell)," authority=",digest(d))
		game.free()
	print("REFERENCE_OK")
	quit()
