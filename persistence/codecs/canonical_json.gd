extends RefCounted
## JSON codec with tagged decimal int64 values, avoiding JSON double precision loss.
const Validation = preload("res://persistence/snapshots/validation.gd")
var error: String = ""

func encode(value: Variant) -> String:
	error = ""
	if not Validation.data_only(value):
		error = "Unsupported value or reserved key"
		return ""
	return JSON.stringify(_pack(value), "", true)

func _pack(value: Variant) -> Variant:
	if value is int:
		return {"$i": str(value)}
	if value is Array:
		var result: Array = []
		for item: Variant in value:
			result.append(_pack(item))
		return result
	if value is Dictionary:
		var result: Dictionary = {}
		for key: String in value:
			result[key] = _pack(value[key])
		return result
	return value

func decode(text: String) -> Variant:
	error = ""
	var json := JSON.new()
	if json.parse(text) != OK:
		error = "Malformed JSON"
		return null
	return _unpack(json.data, 0)

func _unpack(value: Variant, depth: int) -> Variant:
	if depth > 32:
		error = "Maximum nesting exceeded"
		return null
	if value is Dictionary:
		if value.has("$i"):
			if value.size() != 1 or not value["$i"] is String:
				error = "Invalid int64 tag"
				return null
			var decimal: String = value["$i"]
			if not decimal.is_valid_int() or str(decimal.to_int()) != decimal:
				error = "Invalid or overflowing int64"
				return null
			return decimal.to_int()
		var result: Dictionary = {}
		for key: String in value:
			if key.begins_with("$"):
				error = "Unknown reserved tag"
				return null
			result[key] = _unpack(value[key], depth + 1)
		return result
	if value is Array:
		var result: Array = []
		for item: Variant in value:
			result.append(_unpack(item, depth + 1))
		return result
	if value is float:
		error = "Untagged JSON numbers are forbidden in schema 1"
		return null
	return value
