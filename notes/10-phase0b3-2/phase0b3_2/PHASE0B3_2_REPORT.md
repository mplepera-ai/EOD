# Phase 0B.3.2 correction report

Document 51 only, starting from exact corrected candidate `18456e460b79b653c5b5cbfb2e02334a039042ba` (parent `a0e1df4afa851f163303dc6a465a48a3a43558ec`), on `fix/phase0b3-2-unanchored-belief-noop`. Final candidate and package hashes are in the external delivery receipt.

## Correction

`simulation/humans/human_meaning.gd`: before the publication guard, initialize `meaning_anchored` to false. For an existing record, resolve its current anchor through `ledger.event()` and require all four specified fields: source `human.meaning`, type `human.belief_updated`, actors exactly `[owner]`, and matching subject. The guard now publishes when that anchor is absent or the computed vector changes. The existing publication/replacement block is unchanged.

This preserves first formation and material changes, gives stored unanchored beliefs one meaning event even for a numeric no-op, and continues suppressing no-ops once meaning provenance exists. No stored field is added.

`persistence/snapshots/meaning_validation.gd` is byte-identical to the starting candidate. Its prior-chain and ledger-order omission requirements needed no correction or relaxation. The complete source patch is `source-diff.patch`.

## Tests and evidence

`tests/phase0b3.gd` adds one call and one regression function to the existing independent-beliefs group; all prior source and assertions are retained exactly. The two production-path fixtures start with all six numeric dimensions at 3,500 and either anchor zero or an existing non-meaning objective event. Both initial snapshots pass authoritative restore and signed-envelope validation. Thus the non-meaning event case is valid under the current schema and is exercised directly.

For each fixture the tests prove successful first anchoring, all four provenance fields, exact numeric preservation, five new events (objective source plus four meaning events), retained memory, WHY anchored to the new update, exact save/load and WHY preservation, subsequent no-op suppression with full observation/memory publication, and deterministic material/no-op continuation. Fifty-four assertions are added. All Phase 0B.3.1 regressions remain unchanged, including clamp saturation, first formation, material updates, explicit forged no-op rejection and temporal/future-state rejection.

Complete Godot 4.7.2 headless normal and fresh-clean-export runs each pass 37 groups / 2,848 assertions / zero failures, with no warnings/errors. Full group counts and measurements are in `normal-test-output.txt` and `clean-export-test-output.txt`. The clean export starts without editor cache and uses fresh user data. `clean-export-integrity.txt` records its source tree; `final-verification.txt` verifies final executable equivalence and all prior group counts (36 unchanged; the independent-beliefs group gains 54).

Standard remains 485 events / 368,780 save bytes, digest `8a69a628e30f55636ea9ff905aff5003103b48d2c21151ee9cccc67d7c92812b`. Stress remains 1,211 events / 928,296 bytes, digest `505f282ab18e023eda29be7682abebadcafbdd313ef190e8b2dbae5887e30bd5`. Both runs agree; no size limits or retention rules changed. Host timings are diagnostic and are retained in full logs.

## Scope and governance

Only the producer and Phase 0B.3 tests change outside this evidence folder. `changed-files.txt` and `repository-tree.txt` enumerate the scope and complete repository. `integrity-and-scope.txt` records dispatch/design-manifest verification, protected raw-byte hashes, preservation of prior assertions and Git-normalized integrity of all other prior files. Frozen architecture and M.1 utility/cadence sources remain byte-identical. An old log's pre-existing working-tree line-ending difference is preserved. Original dispatch is retained in `dispatch.zip`.

No optional cleanup, Low finding, rules, confidence scaling, tie-breaking, cadence, deferred-item record or later-phase feature is changed. No validator source change is needed. No acceptance or Code Baseline 0.2 tag is created. Stop for chief-developer review; Document 52 is not executed and no acceptance is claimed.
