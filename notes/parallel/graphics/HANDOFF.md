# Session 2 · Graphics and animation

**G3 · Ready for Matthew's review.** [Progression clip](G3/first-home.mp4) · [Five matched stages](G3/stages.png) · [Restored comparison](G3/restore.png) · [Access plan](G3/access.png) · [Lighting comparison](G3/compare.html) · [Scene guide](G3/README.md)

Matthew dispatched G3 with the G1 hybrid and asked for graphics suitable for smaller GPUs. The default uses painted contact shade and 2× MSAA. Press F for live shadows and 4× MSAA. I recommend retaining the painted default for the next study and using the live profile to inspect close views. Acceptance and production quality settings remain Matthew's decisions.

## Checkpoint

| Item | Recorded value |
| --- | --- |
| Brief | [Graphics roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/02-graphics.md) and parallel agreement. `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` |
| Worktree | `/workspace/EOD-graphics`, `prototype/visual-upgrade`, upstream `origin/prototype/visual-upgrade` in `mplepera-ai/EOD` |
| Starting parent | [G2 handoff](https://github.com/mplepera-ai/EOD/blob/d6c8b2f783c3c28e9cd2c8088137c0b4bac3bdf4/notes/parallel/graphics/HANDOFF.md) at `d6c8b2f783c3c28e9cd2c8088137c0b4bac3bdf4`. Pinned develop remains `7156d5c8ac0216bc169156a94a5b321b247c61db`. |
| Tested source | `24e7a59bfeaf91a028aac42b5c5196647ad72498`, game tree `8f89bfe364e5317b86caf2bff8b41e6bce1100c5`, `game/prototypes/eod_visual` tree `b1c4ffc3b1bd7ba48a0b450e1043452e375cc12f` |
| Evidence | Separate notes-only successor. [Commands and limits](G3/validation.md), [receipts](G3/observations.txt), [hashes](G3/SHA256SUMS). No outstanding local edits. |
| Runtime | Debian 13, assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf`, Vulkan Forward Mobile on Mesa lavapipe with Xorg dummy. Disposable test homes. |
| Input | `prototype/resources-construction` at `cb8ef98247f4fae7c9b9b0da69986e96a2addb0f`, `notes/parallel/building/HANDOFF.md`, B1 only. G3 uses the docs pin's `notes/1b-gameplay-prompts/parallel/first-home.json`. SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff` matches the local copy. |
| Available for review | At the tested revision, `game/prototypes/eod_visual/construction.tscn` and `construction/{sequence,cottage,yard}.gd`. [Access dimensions](G3/README.md#access-diagram) and [detached display example](G3/paused.json) are offered to B and V as review material. No integration API. |

## Review gates

| Gate | Evidence and open limits |
| --- | --- |
| Logic | 24,953 G3 checks passed twice and from a clean archive. Verified all 35 progress combinations, control tree, bundle presentation, seek and pause. |
| Compatibility | 1,164 G1 and 76,085 G2 checks passed. Unchanged default startup output and fixed-rate Village Life control. Production save and migration checks outside G3. |
| Endurance | Complete 43 s capture, tests at 30/60/144 updates per second, 22 small images reproduced byte for byte. No sustained performance or device testing. |
| Meaning | Appearing materials and work follow staged display samples. The third arrival shows two uninstalled timbers beside the walls. The final unit of work changes the house without additional timber. No actual resources move. |
| Experience | Five matched views at 640 × 360 and 1280 × 720. Occupied view submits 21 draws with painted shade and 40 with live shadows. Precision beneath the eaves and moving shadows differ. Human readability remains open. |
| Scope | Only graphics prototype and notes paths changed. No production writes, shared settings, simulation rules, branch merges or new dependencies. |
| Explainability | Progress, numbered loads and exposure of structural parts are documented. Access limits are visual proposals. No private motivations or worker selection decisions are inferred. |

The first render hid the porter behind a pine. The corrected planting, wider log spacing and gable fixes are documented in [validation](G3/validation.md#findings-and-limits). The fresh-scene restore matched the paused frame exactly. Only Matthew accepts this checkpoint.

## Resume

Verify the branch, ancestry, pinned trees and manifest first. From the worktree root, run the following commands. Press **B** in the showcase, use **1–5** to inspect stages, **A** for access and **Tab** to return.

```sh
git status --short --branch
git merge-base --is-ancestor 24e7a59bfeaf91a028aac42b5c5196647ad72498 HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
(cd notes/parallel/graphics/G3 && sha256sum --check SHA256SUMS)
godot --headless --path game --script res://prototypes/eod_visual/construction/check.gd
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
```

## Next eligible assignment

**G4 · Upgrade one playable village view.** Wait for dispatch.

> Continue EOD Session 2 on prototype/visual-upgrade. Verify the G3 handoff and roadmap. Execute G4 only, keeping the hybrid look and lighter graphics as the default. Build one cohesive village view with daytime and dusk, worn paths, vegetation, water, crops, houses, restrained smoke, wind and readable Rain. Inspect crowding, selection, occlusion and path boundaries with a read-only 40-actor replay. Capture matched before and after views and repeat both zoom traversals. Report desktop frame distributions, material counts and a keep/rework list. Update the handoff and return the next prompt. No hardware claims or merge.
