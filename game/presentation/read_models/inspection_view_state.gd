extends RefCounted
var _card: Dictionary
func _init(card: Dictionary = {}) -> void:
	_card = card.duplicate(true)
func snapshot() -> Dictionary:
	return _card.duplicate(true)
