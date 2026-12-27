# Phase 0B.3.1 correction report

Document 47 only. This candidate corrects the existing-belief no-op Explainability defect. It starts directly from reviewed candidate `a0e1df4afa851f163303dc6a465a48a3a43558ec`, whose parent is accepted Phase 0B.2 `16e3a38e8c6fc0ae968e0434229c09a1627b08a9`, on `fix/phase0b3-1-belief-noop`. The delivery receipt supplies the final commit and archive hashes.

## Changed source and tests

- `simulation/humans/human_meaning.gd`, publication block after `Rules.belief_change`: one conditional now encloses the existing event emission and belief replacement. First formation always enters; existing beliefs enter only when the full computed vector differs. The enclosed statements are unchanged apart from indentation. A no-op leaves the initialized result event ID at zero and preserves every belief field and its WHY anchor. Observation, interpretation and memory publication already occurred and remain unchanged.
- `persistence/snapshots/meaning_validation.gd`, ledger validation: the new `omission_allowed` map records eligibility at each validated memory event. Eligibility requires a prior owner/subject update and an exactly unchanged recomputed vector. An additional condition rejects an explicit no-op after prior history. The final chain condition continues rejecting belief events for unattributed chains and allows an attributed omitted update only with recorded eligibility. Future state cannot justify an earlier omission. Existing validation, including `same_data()`, remains intact.
- `tests/phase0b3.gd`: one invocation extends the existing independent-beliefs group. Three appended helpers implement production-path reaffirmation checks, event/edge removal for negative fixtures, and the regression scenarios. Every original assertion and condition remains unchanged.

The complete line-by-line source delta is in `source-diff.patch`; `changed-files.txt` lists the exact delivery scope. All other additions are evidence in this folder. No fixture or test-runner changes were needed.

## Regression coverage

The added 66 assertions cover zero confidence, explicit zero effects, absent effects, upper and lower clamp saturation across all six dimensions; unchanged entire belief and WHY, zero returned belief event, continued observation/interpretation/memory publication and reciprocal memory storage; first zero-delta formation and material updates; atomic rejection of a crafted explicit no-op with valid IDs, edges, formula and final anchor; signed-envelope rejection; rejection of missing first and material updates; exact disk roundtrip and deterministic normal/load continuation; and rejection of an earlier omitted material update that only a future saturated state could justify.

## Verification and integrity

Both required complete Godot 4.7.2 headless runs are recorded in `normal-test-output.txt` and `clean-export-test-output.txt`: 37 groups, 2,794 checks, zero failures (previous total 2,728). The clean run uses a fresh Git export, fresh user data and no editor cache. Export provenance and final executable-source equivalence are recorded separately. The runner enforces absence of warnings/errors as well as a successful summary.

The standard fixture remains 485 events / 368,780 save bytes, digest `8a69a628e30f55636ea9ff905aff5003103b48d2c21151ee9cccc67d7c92812b`; stress remains 1,211 events / 928,296 bytes, digest `505f282ab18e023eda29be7682abebadcafbdd313ef190e8b2dbae5887e30bd5`. Full timing and size output is retained in both logs. No budgets were raised and no evidence was pruned.

`integrity-and-scope.txt` records dispatch and architecture manifest verification, protected raw-byte hashes, preserved prior tests, and unchanged prior files under Git normalization. An old log has a pre-existing working-tree line-ending difference; it was not edited. Frozen architecture and M.1-protected utility/cadence files are checked byte-for-byte. Rules, interpretation math/ties, accepted Low findings, old reports and deferred items are unchanged. The original correction dispatch is retained as `dispatch.zip`.

## Review boundary

This is a correction candidate for chief-developer and Claude review, not an accepted checkpoint. No acceptance or Code Baseline 0.2 tag is created. First Miracle and later phases remain unstarted. Document 48 is not executed. No new deferred item is introduced; existing deferred-item records remain unchanged.
