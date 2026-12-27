# Phase 1A.1.1 correction report

Document 82 only. Corrective delta for audit finding M.1, starting at exact reviewed Phase 1A.1 candidate `a45eba9434c894a0a1cba152de89b326fc3d4d43`, with accepted Code Baseline 0.2 ancestor `5084386c9e1e5c02bc7295e2c8778926c26b8e78`. Branch: `fix/phase1a1-1-belief-subject-collision`. The delivery receipt supplies the final candidate commit and package hashes.

## Production correction

Only `domain/spatial/spatial_schema.gd` changes in production. Its existing villager-index loop is expanded to also add each current `belief.subject_id` to the existing `typed` identity incompatibility set. This occurs before the unchanged island/site/object collision checks. Human snapshots have already passed the authoritative human validator; the correction does not duplicate that validation.

Existing settlement, household, villager and memory collisions remain rejected. Presence identities remain references to villagers or objects, not a new collision category. No identity allocation, registration/query API, record shape, schema version, migration or save behavior changes.

## Additive regression tests

`tests/phase1a1.gd` adds one call at the end of the existing adversarial-validation test and appends `test_belief_subject_collisions()`. Every prior line and assertion is otherwise unchanged.

The existing production fixture supplies a spatial world. The real meaning pipeline creates two BeliefRecords on the second villager, exercising both traversal levels and subject IDs on either side of existing spatial IDs. The valid, non-aliasing state passes exact restore and signed-save validation.

For each subject, tests independently alias the island ID, a site ID and the world-object ID. Site membership references and object presence references are updated consistently, and affected arrays are sorted, preserving the other spatial invariants. Each malformed state also passes the frozen schema-2 validator after removing only the spatial field, proving historical human/meaning state remains valid. The existing rejection helper then requires both atomic WorldSession restore rejection and signed-save validation rejection. There are six alias fixtures and 23 additive assertions.

Both complete Godot 4.7.2 headless runs passed 43 groups / 3,290 checks / zero failures, warnings or errors, retaining all prior groups and the original 37-group / 2,848-check baseline floor. Final normal/clean totals and group-by-group comparisons are recorded in `regression-count-comparison.md`; full logs are retained. `clean-export-integrity.txt` and final verification establish that final source matches the clean exported source tested with fresh user data and no editor cache.

## Integrity and scope

`source-diff.patch` is the exact two-file source/test delta. `changed-files.txt` lists those files and this new evidence folder only. `integrity-and-lineage.txt` verifies the reviewed candidate ZIP/bundle hashes, exact starting lineage, correction/design/architecture manifests, accepted tags, prior test-source preservation, and raw-byte SHA-256 equality for every non-authorized production/fixture file. Other historical evidence remains Git-identical. Original correction dispatch is retained as `dispatch.zip`.

WorldSession, spatial registration/store/query implementations, HumanSchema, schema envelopes, migration, SaveService, protected utility/meaning/cadence code, and prior tests outside the one additive file are byte-identical. The Low L.1 historical schema-2 dependency issue and Low L.2 future grid-density issue are deliberately unchanged.

The incompatibility set covers current BeliefRecord subjects only. A subject with zero current BeliefRecords has no new reserved registry here; explicit future DivineState binding remains a later governance item. No presentation, read model, renderer, movement, environment, miracle, DivineState, Resume or Phase 1A.2 feature is introduced.

Stop after delivery for chief-developer review. No acceptance tag is created, no acceptance is claimed, and Document 83 is not executed.
