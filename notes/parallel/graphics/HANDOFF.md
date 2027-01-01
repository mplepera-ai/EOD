# Session 2 · G5a selection review

**Ready for independent review of G-SEL-01 only.** The wide view now selects **38 → 36 → 39 → 37 → 38** and displays **4 nearby** on all five taps. This passed at 640×360, 1280×720 and 2400×1080 with both 75% and 100% 3D scale.

[Rendered captions](G5a/taps.png) · [Results and reproduction](G5a/README.md) · [Manifest](G5a/SHA256SUMS) · [Prior handoff](https://github.com/mplepera-ai/EOD/blob/a6b572268b086b66fc91b65cf66ed0f44bd17e63/notes/parallel/graphics/HANDOFF.md) · [Original visual review](Revision/README.md)

## Source and recovery

| Item | Record |
| --- | --- |
| Repository | `mplepera-ai/EOD`, `/workspace/EOD-graphics`, `prototype/visual-upgrade` tracking the same branch on `origin`. |
| [Audit](https://github.com/mplepera-ai/EOD/tree/6c11be6833adac03f60130ecb3b6d6d1881c86c5/notes/1b-gameplay-prompts/parallel/audit-2026-12-30) | `audit/parallel-2026-12-30` at `6c11be6833adac03f60130ecb3b6d6d1881c86c5`. [All nine references, six common ancestors and game trees, and five fixture copies matched before editing](G5a/logs/pins.txt). The checker records the historical matrix. Publication advances the graphics reference. |
| Planning | [G5a dispatch](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/post-audit-actions.md) on `docs/1b-gameplay-prompts` at `1527d5742a5d2b94761619826c233612c98bac5c`. |
| Develop ancestor | `7156d5c8ac0216bc169156a94a5b321b247c61db`, game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54`. |
| Unchanged fixture | `notes/1b-gameplay-prompts/parallel/first-home.json` and `game/prototypes/eod_visual/construction/first-home.json` share SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff`. |
| Verified start | Local and remote `a6b572268b086b66fc91b65cf66ed0f44bd17e63`, prior code `0794958f06a615293008110e5837a96c6fb299c3`, game tree `402f0d247cf4e78d6c73323fbbe8b9a004eb45d4`. |
| Tested correction | `1d7590e78f6c741045ac554a90b42e0bb97c3a5c`, game tree `2bdcc71a94c0833950ee19162123c64d1aa068ba`, prototype tree `e905e3d0f4e79ad7bd62bc00f4dd5bfced3da2b9`. |
| Delivery | The direct notes-only successor of the correction. Record the full SHA returned by `git rev-parse HEAD` and compare it with the published review pin. The manifest covers the corrected sources, this handoff and the G5a evidence. |
| Tools | Assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf`, Mobile on Vulkan via Mesa lavapipe, disposable Xorg display and user profiles. No project dependencies added. |

### Reference change during validation

The [unmodified audit checker](G5a/logs/pins-prepublication.txt) exited 1 before publication. Only `fix/1e2a-villager-explanations` had moved, from `36ddb053698e93b224ce7e014f23e75e3357449f` to `340fc72723a1998ed83f7101782ff086976d102b`. The graphics head still matched `a6b5722`. Publication paused for a [comparison of the two Foundation commits and current references](G5a/logs/reconciled.txt). The change affected `game/presentation/read_models/village_book.gd` and eight files in `notes/1e-2a/`. Its code and evidence game trees match, the develop ancestor and all fixture hashes are unchanged, and no G5a inputs overlap. This review applies only to the isolated graphics branch. The shared audit remains at its original pins. No combined validation or approval is implied.

## Review gates

| Gate | Evidence and limits |
| --- | --- |
| Logic | The unmodified audit probe reproduced the two large-view failures and passed after the correction. The six existing suites passed 140,489 checks and the new suite passed 307 more, also repeated rendered. |
| Compatibility | Startup transcripts matched. The production Village Life reference, scale restore and compact launch passed. Source changes are confined to `village/director.gd`, `village/overlay.gd` and the new `village/selection_check.gd` inside `game/prototypes/eod_visual/`. |
| Endurance | Repeated taps, motion, canceled gestures, pan and resize passed. Revision repeated the six tree comparisons, 19 daylight restores, 816 motion samples and five 480-interval traversals. See [validation](G5a/README.md#revision-validation) for results. |
| Meaning | The count refers to the ordered group under the original tap. The selected badge follows the villager. Existing G4 replay positions and IDs remain read-only examples from the V2 quiet path. No decisions, custody or simulation events changed. |
| Experience | All 30 corrected X11 clicks matched the expected ID and footer pixels. The half reference pixel added for rounded input increased ambiguous G4 samples from 1,393 to 1,487 of 6,280, still at most four per sample. Review the ring and target overlap visually. Touch was simulated. Device performance was outside scope. |
| Scope | Only the three prototype files above and `notes/parallel/graphics/`. Painted shadows, the separate hall and outdoor cairn, art, scale defaults, archived evidence and production game remain unchanged. |
| Explainability | [Side-by-side player-visible captions](G5a/taps.png) document every click. The audit probe’s `recentered_query` is the old diagnostic query. The displayed count now comes from the stored group. |

## Independent review

Verify the delivery pin before running the [reproduction commands](G5a/README.md#reproduce-the-selection-checks). The earlier Revision manifest belongs to its own source archive at `a6b5722`. The new manifest checks the current files.

```bash
git status --short --branch
git rev-parse HEAD HEAD^ HEAD:game HEAD:game/prototypes/eod_visual
git ls-remote origin refs/heads/prototype/visual-upgrade
test "$(git rev-parse HEAD^)" = 1d7590e78f6c741045ac554a90b42e0bb97c3a5c
git diff --exit-code HEAD^ HEAD -- game
git diff --name-only a6b572268b086b66fc91b65cf66ed0f44bd17e63 HEAD -- game
(cd notes/parallel/graphics/G5a && sha256sum --check --quiet SHA256SUMS)
```

> Independently review G5a on the published graphics head. Recheck the three resolutions and both scales at wide sample 28, inspect the actual caption after each tap, and verify the control cases and scope. Report any drift or failure. Leave integration, acceptance and any further milestone pending.
