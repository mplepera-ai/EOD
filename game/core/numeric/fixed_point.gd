extends RefCounted
## ADR-022. Errors are explicit results, never silent overflow or float coercion.
const SCALE: int = 10000
const MAX: int = 9223372036854775807
const MIN: int = -9223372036854775807 - 1

static func in_range(value: Variant, low: int = 0, high: int = SCALE) -> bool:
	return value is int and value >= low and value <= high

static func clamp_bps(value: Variant) -> Dictionary:
	if not value is int:
		return {"ok": false}
	return {"ok": true, "value": clampi(value, 0, SCALE)}

static func multiply(a: Variant, b: Variant) -> Dictionary:
	return multiply_divide(a, b, SCALE)

static func multiply_nonnegative(a: Variant, b: Variant) -> Dictionary:
	if not in_range(a, 0, MAX) or not in_range(b, 0, MAX):
		return {"ok": false}
	return multiply(a, b)

static func divide(a: Variant, b: Variant) -> Dictionary:
	return multiply_divide(a, SCALE, b)

static func multiply_divide(a: Variant, b: Variant, divisor: Variant) -> Dictionary:
	if not a is int or not b is int or not divisor is int or divisor == 0:
		return {"ok": false}
	# abs(INT64_MIN) cannot be represented. Reject before any arithmetic.
	if a == MIN or b == MIN or divisor == MIN:
		return {"ok": false}
	var x: int = absi(a)
	var y: int = absi(b)
	var d: int = absi(divisor)
	@warning_ignore("integer_division")
	var limit: int = MAX / maxi(1, y)
	if y != 0 and x > limit:
		return {"ok": false}
	var product: int = x * y
	@warning_ignore("integer_division")
	var result: int = product / d
	# Quotient/remainder is equivalent to half-up without overflow in +d/2.
	@warning_ignore("integer_division")
	var half: int = d / 2 + d % 2
	if product % d >= half:
		if result == MAX:
			return {"ok": false}
		result += 1
	if (a < 0) != (b < 0) != (divisor < 0):
		result = -result
	return {"ok": true, "value": result}

static func age_ticks(now: Variant, birth: Variant) -> Dictionary:
	if not in_range(now, 0, MAX) or not birth is int or birth > now:
		return {"ok": false}
	if birth < 0 and now > MAX + birth:
		return {"ok": false}
	return {"ok": true, "value": now - birth}
