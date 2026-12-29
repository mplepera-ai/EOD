extends SceneTree
const Island=preload("res://app/gameplay/starting_island.gd")
const Codec=preload("res://persistence/codecs/canonical_json.gd")

func _initialize() -> void:
	var s:=Island.create(true,true,true,true,true,true)
	assert(OS.is_debug_build() and s.awaken("village"))
	for pair in [[29,0],[42,2]]:
		assert(s.advance_time(pair[0]-s.display_state().world.tick))
		assert(s.cast_power(s.preview_power("rain",pair[1])).ok)
	assert(s.advance_time(14))
	var view: Dictionary=s.snapshot()
	var found:=false
	for m in view.world.memories:
		if m.owner_id==7 and m.encoded_facts.get("sight")=="shower":
			var reading: Dictionary=s.event(m.interpretation_event_id)
			print("BASIS ",m.id," ",reading.facts.selected_key)
			found=found or reading.facts.selected_key=="passing_cloud"
	assert(found and not view.world.spell.sacred.object)
	assert(s.advance_time(1744))
	var final: Dictionary=s.snapshot()
	assert(final.world.tick==1800 and not final.world.spell.sacred.object)
	for e in final.ledger.events: assert(e.event_type!="human.focus_built")
	print("DOUBLE_OK 1800 ",Codec.new().encode(final).sha256_text())
	quit()
