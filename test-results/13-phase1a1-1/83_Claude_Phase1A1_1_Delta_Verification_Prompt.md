# Echoes of Divinity — Claude Phase 1A.1.1 Delta Verification Prompt

## Scope

Perform a **narrow delta verification only** of the Phase 1A.1.1 corrected candidate against:

- reviewed Phase 1A.1 candidate `a45eba9434c894a0a1cba152de89b326fc3d4d43`;
- Claude Phase 1A.1 audit M.1;
- Document 81 correction authorization; and
- Document 82 Codex correction prompt.

Do not conduct a broad redesign audit unless the delta exposes a new Critical/High issue. Do not write code.

## Required checks

1. **Provenance:** corrected HEAD is a direct child of `a45eba9434c894a0a1cba152de89b326fc3d4d43`; all accepted historical tags/ancestry remain intact; working tree clean; ZIP/bundle hashes and tracked-file identity verify.
2. **Scope:** production delta is confined to `domain/spatial/spatial_schema.gd`; test changes are additive in `tests/phase1a1.gd` (plus evidence only). No Phase 1A.2 or unrelated cleanup.
3. **Identity rule:** `SpatialSchema.validate()` includes every currently referenced `world.villagers[*].beliefs[*].subject_id` in the incompatible typed/reserved identity set before validating island/site/world-object IDs.
4. **No overreach:** no new reserved-ID registry, DivineState, allocator behavior, schema version, migration or record-shape change was introduced.
5. **Negative coverage:** independently confirm the tests reject belief-subject aliasing for all three spatial typed identities: island, site, and world object, with atomic restore rejection and signed-save rejection.
6. **Positive control:** a valid state containing a belief subject remains valid when no spatial identity aliases that subject.
7. **Regression preservation:** all prior 43 groups / 3,267 checks are retained; final normal and clean-export runs contain more than 3,267 checks, zero failures, and no warnings/errors. Code Baseline 0.2's 37 / 2,848 floor remains intact.
8. **Prior behavior:** schema-2→3 migration, deterministic queries, spatial registration, save/load continuation, and prior digests/budgets are not weakened or silently changed.
9. **Forward items remain forward:** Low L.1 historical schema-2 dependency risk, Low L.2 grid-density constraint, and the zero-current-BeliefRecord reserved-subject case are tracked but not opportunistically implemented.
10. **Checkpoint boundary:** no presentation/read-model/UI/renderer or later Phase 1 work entered the delta.

## Required verdict

Return one of:

- **READY TO ACCEPT CHECKPOINT**
- **READY WITH CHANGES**
- **NOT READY**

If clean, explicitly state that Claude M.1 is closed and Phase 1A.1 may be accepted by the chief-developer thread.
