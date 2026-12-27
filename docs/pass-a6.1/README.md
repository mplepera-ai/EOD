# Echoes of Divinity · Phase 1A.4.2a · Pass A6.1

The [independent pinned-engine review](../../audit/mobile/README.md) found a separate ownership defect. This working branch proposes a correction. The original instructions below describe commit `eab0d9f` and its original manifest. Use the [updated commands](../../audit/mobile/REPRODUCE.md) for the corrected tree.

**Review only. Not accepted. Keep Phase 1A.4 open; Phase 1B stays locked.** This branch adds Pass A6.1 on top of `review/pass-a6`. A6.1 was built by Claude, which has also been the project's independent auditor, so it needs a reviewer other than its builder.

## What changed

- `game/app/bootstrap/incremental_tick_validation.gd`: latest-cause values for actors already in the map must be an exact `int` before their value is compared. This closes the tick-192 float publication. It also stops boolean and numeric-string substitutions from being rejected only by a script error.
- Added `game/tests/phase1a42a_passa61.gd` (387 adversarial checks).
- Added three diagnostics under `game/performance/`: `pass_a61_semantic_capture.gd`, `pass_a61_smoke.gd` and `pass_a61_overlay_bench.gd`.

## Identity

The candidate source manifest is `CANDIDATE_SOURCE_MANIFEST.sha256`, SHA-256 `12dfc6425e0380010f0f39d630233665ce46a37dd1a6511495e2635dfd91323a`, covering 93 files under `game/`. All 93 files match on this branch, including `export_presets.cfg`, whose bytes the original A6.1 lean package did not have.

## Reproduce from the repository root (pinned Godot 4.7.2 stable)

```sh
(cd game && sha256sum -c ../docs/pass-a6.1/CANDIDATE_SOURCE_MANIFEST.sha256)
for suite in phase1a42a phase1a42a_passa4 phase1a42a_passa5 phase1a42a_passa6 phase1a42a_passa61
do
  godot --headless --path game --script "res://tests/$suite.gd" || exit 1
done
godot --headless --path game --script res://performance/pass_a6_semantic_capture.gd -- /tmp/a61-156.json A6.1
godot --headless --path game --script res://performance/pass_a61_semantic_capture.gd -- /tmp/a61-192.json A6.1 192
```

Expected results:

- Suites: 1,601, 47, 57, 49 and 387 checks, 0 failures.
- 156-tick semantic SHA-256: `18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304`.
- 192-tick capture: equal across A5, A6 and A6.1.

`tests/run.gd` reports one expected failure on this branch ("production gameplay shell runnable from project"). The candidate settings start the Android benchmark launcher rather than the gameplay shell. With the 1A.4.1 production `project.godot` it passes 5,159 checks with 0 failures. Reconcile this before merging, as the Pass A6 notes say.

The full lean package, with raw logs and timing data, was delivered as `Echoes_of_Divinity_Phase1A4_2a_PassA6_1_Lean_Candidate.zip`.
