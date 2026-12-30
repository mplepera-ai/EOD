# Session 2 · Graphics and animation

**G2 · Ready for Matthew's review.** [21-second delivery](G2/delivery.mp4) · [Moving comparison](G2/actions.mp4) · [Motion and rig guide](G2/README.md) · [Camera sheet](G2/scales.png) · [Validation](G2/validation.md) · [Checksums](G2/SHA256SUMS)

Matthew preferred a combination of G1's two looks and dispatched the next milestone. G2 uses A's joinery and saturated costume accents against B's painted landscape. This is a prototype interpretation. Formal production art adoption remains open. G3 has not been dispatched.

## Checkpoint

| Item | Value |
| --- | --- |
| Instructions | [Session roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/02-graphics.md) and working agreement on `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` |
| Worktree | `/workspace/EOD-graphics` on `prototype/visual-upgrade`, upstream `origin/prototype/visual-upgrade` in `mplepera-ai/EOD` |
| Parent | [G1 handoff](https://github.com/mplepera-ai/EOD/blob/2093d94fd96f08cc076ec676a6c8bd6d7ed5b5bc/notes/parallel/graphics/HANDOFF.md) at `2093d94fd96f08cc076ec676a6c8bd6d7ed5b5bc`. Pinned develop remains `7156d5c8ac0216bc169156a94a5b321b247c61db`. |
| Tested source | `ed00d57a7190078d33b0044b066f104aae66d37f`, game tree `d8e77320ec063a7f6f76f6e5bfbb99605d91f472`, `game/prototypes/eod_visual` tree `36e9ae1257a6067d1f2b6b960e8bbb3c0bf3089a` |
| Handoff | Separate notes-only successor. No outstanding local edits. [Command record](G2/validation.md) and [outputs](G2/observations.txt). |
| Environment | Debian 13, assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf`, Vulkan Forward Mobile on Mesa lavapipe, dummy Xorg and disposable test homes |
| Read-only input | `prototype/living-village-ai` code `d4a869569ff9b829e7b3600c3c8ee82c15d8cde2`, evidence `7b96eb8b3472c5b00e53ca0d7a4bf6a14c26632e` under `notes/parallel/villagers/v1/quiet.{csv,json}.gz`. Both match independent replay. |
| Example | `notes/1b-gameplay-prompts/parallel/first-home.json` at the docs pin, SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff`. Only the roles and two-timber limit inform G2. |
| Available for review | `game/prototypes/eod_visual/labor.tscn` and `labor/worker.gd` at the tested SHA. Other sessions may inspect the [rig contract](G2/README.md#reuse-the-rig). No integrated API or gameplay changes. |

## Review gates

| Gate | G2 evidence and limits |
| --- | --- |
| Logic | 76,085 checks passed on repeated runs, including a clean archive. Tested grips, support contacts, timeline, fallback states and controls. |
| Compatibility | G1 passed all 1,164 checks. Startup output and fixed-rate Village Life PNG matched. No migration, persistence or broader regression testing. |
| Endurance | Completed the full 504-frame delivery and 960 action captures. Reproduced all 20 small camera shots byte for byte. No long-session tests or device claims. |
| Meaning | V1 supplies two walking excerpts from a water trip. Timber, chopping, pickup, destination and release are staged. No job, stock or construction receipt results from a pose. |
| Experience | Tested 25.6 m close and 66 m play cameras at 360p and 720p, plus tracking and profile views. Individual pieces of timber are difficult to count at 360p. Human comprehension remains for review. |
| Scope | Only the two Session 2 paths changed. No engine settings, dependencies, startup edits, sibling imports, production writes or merges. |
| Explainability | Pose time, distances, pivots and grip offsets are documented. No private intent, selection or Why claims. |

The opening camera initially obscured the approach. A draft direction constant failed to parse, and exact loop equality caught tiny floating-point differences. [Recovery details](G2/validation.md#recovery-record) record the fixes. Only Matthew accepts the checkpoint. The remaining art judgement is whether the combined treatment and wide-view silhouettes work for him.

## Resume

From the worktree root, verify the upstream and expected trees above, then run the following checks. Press **L** from the showcase. Use **C** to compare zoom levels and **Tab** to return.

```sh
git status --short --branch
git merge-base --is-ancestor ed00d57a7190078d33b0044b066f104aae66d37f HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
(cd notes/parallel/graphics/G2 && sha256sum --check SHA256SUMS)
godot --headless --path game --script res://prototypes/eod_visual/labor/check.gd
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
```

## Next eligible assignment

**G3 · Let the player see a home rise.** Wait for dispatch.

> Continue EOD Session 2 on prototype/visual-upgrade. Verify the G2 handoff and pinned roadmap, then execute G3 only. Keep the hybrid look. Use verified B3 receipts if published, otherwise the shared first-home JSON. Show the tree, felling, stump, numbered timber and deliveries, then the five cottage stages from data. Provide matched views, a progression clip, a restored mid-build comparison and visual access clearances. Update the handoff and return the next prompt. No stock deduction, scheduling or merge.
