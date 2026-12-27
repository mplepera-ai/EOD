# Pass A6.1 Implementation

## Defect

`_valid_latest_overlay()` checks the staged latest-cause map against the prefix map plus the transaction's expected updates. For actors already present in the prefix, A6 compared each value with a scalar Variant `!=` (A6 lines 201 and 203).

Confirmed on Godot 4.7.2 (`evidence/engine/equality_probe.txt`):

- `12.0 != 12` is `false`, so an integer-equivalent float event ID passed validation and was published.
- `true != 12` and `"12" != 12` raise a script error. The function aborts and returns null, so the candidate was rejected, but by a runtime error rather than by a check.
- `null != 12` is `true` (rejected correctly).

The new-actor branch (A6 line 206) compares whole Dictionaries. Godot's Dictionary equality is type-strict: `{k: 12}` differs from `{k: 12.0}`, `{k: true}`, `{k: "12"}` and `{k: null}`. That is why the tick-144 substitution was already rejected. The new tests confirm this branch on 4.7.2; it is unchanged apart from a comment.

## Correction

For every key of a touched existing actor (carried keys and updated keys), the staged value must now be an exact `int` before its value is compared with the expected event ID:

```gdscript
var value: Variant = actual_actor[key]
if not value is int or value != expected: return false
```

`is int` is false for floats, booleans, strings and null, so none of them reach the scalar comparison. The expected values come from the trusted prefix map or from `latest_updates`, which the validator builds from integer event IDs.

## Preserved properties

- Exact expected values: the comparison against the prefix or update value is unchanged.
- Copy-on-write sharing, prefix immutability, failed-commit atomicity and the A6 maintenance-source lifetime correction: untouched code. The new tests check each after every rejection.
- No rebuild or deep copy of the latest map: the change adds one type test per touched key.
- Adjacent comparisons inspected:
  - `_threshold_event()` uses Dictionary equality (type-strict).
  - The new-actor branch is type-strict.
  - `valid_no_event_maintenance()` uses identity.
  - Only the two scalar comparisons were affected.

## Observations outside scope (not changed)

- Dictionary keys `"hunger_bps"` and `&"hunger_bps"` (String and StringName) compare equal in Godot 4.7.2, both as keys and in Dictionary equality. Need keys are fixed Strings from `Human.NEEDS`, A5 behaved identically, and canonical encoding is the same, so this is not a regression.
- The generic eventful validator (`TickValidation.valid()`) does not validate the staged latest-cause map at all. This is pre-existing and outside this pass.
