extends RefCounted
const Codec = preload("res://persistence/codecs/canonical_json.gd")

static func sign_envelope(envelope: Dictionary) -> Dictionary:
	var body: Dictionary = envelope.duplicate(true)
	body.erase("integrity")
	var codec := Codec.new()
	var payload: String = codec.encode(body)
	if not codec.error.is_empty():
		return {}
	body.integrity = {"algorithm": "sha256", "payload_hash": payload.sha256_text()}
	return body

static func verify(envelope: Dictionary) -> bool:
	var header: Variant = envelope.get("integrity")
	if not header is Dictionary or header.size() != 2 or header.get("algorithm") != "sha256" or not header.get("payload_hash") is String:
		return false
	var signed_body: Dictionary = sign_envelope(envelope)
	return not signed_body.is_empty() and signed_body.integrity == header
