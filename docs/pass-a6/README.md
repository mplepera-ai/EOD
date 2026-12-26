# Echoes of Divinity · Phase 1A.4.2a · Pass A6

**Review only. Keep Phase 1A.4 open.** The accepted 1A.4.1 Android benchmark remains on main. Do not advance to Pass B, Phase 1B or another device gate on the strength of this candidate.

## What was recovered

- The 1A.4.1 lean archive supplies the historical regression runner, fixtures and deferred-items register. The first recovery commit retains its original fault fixture. A6 changes that fixture to accept the before-world object.
- The A6 lean candidate supplies 89 files under game, including four targeted suites and the performance diagnostics. The source manifest covers those files only. The remaining historical tests, documentation and installed add-ons are outside its scope.
- The candidate uses the Android benchmark launcher. Its project settings leave the two installed editor plugins disabled and the preset retains an older benchmark-passa3.apk filename. Reconcile these settings before merging. Do not infer the build identity from that filename.
- IMPLEMENTATION.md, VERIFICATION.md and PERFORMANCE.md are historical candidate reports. Their timing evidence paths refer to the original lean archive. CHIEF_PASSA5_PIXEL_STAGE_REVIEW.md records the prior physical device result. A6 desktop timing does not establish Pixel acceptance.

## Reproduce from the repository root

Use the pinned Godot 4.7.2 stable debug executable. The numeric probe uses debug assertions. Run on a fresh checkout before opening the project in an editor.

```sh
(cd game && sha256sum -c ../docs/pass-a6/CANDIDATE_SOURCE_MANIFEST.sha256)
godot --headless --path game --script res://tests/run.gd
for suite in phase1a42a phase1a42a_passa4 phase1a42a_passa5 phase1a42a_passa6
do
  godot --headless --path game --script "res://tests/$suite.gd" || exit 1
done
godot --headless --path game --script "$PWD/docs/pass-a6/numeric_types.gd"
```

## Next build · A6.1

On Godot 4.8 the four targeted suites passed 1,754 checks. The independent probe reproduced a missed corruption at tick 192. Replacing an existing latest-cause integer ID with the numerically equal float lets the maintenance commit publish the invalid candidate. Both the rejection and unchanged-authority checks fail. Tick 144 and the float event tick controls are included to distinguish the failing path. Normal semantic comparison through tick 156 cannot exclude this failure.

Enforce exact integer types in the latest-cause overlay validation, including replacement of an existing key. Check each change before publication. Preserve copy-on-write isolation, untouched entries, event order, RNG use and save compatibility. Add this case to the maintained regression suite. Verify rejected transactions preserve world, ledger and snapshot and allow a clean retry. Recheck the 157 original samples and extend the comparison through at least tick 192. Run the full regression suite, targeted tests and probe on the pinned engine before reviewing timing again.
