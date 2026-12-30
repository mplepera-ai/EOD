# Session 2 · Graphics and animation

**G5 · Ready for Matthew’s review.** [Review sheet](G5/review.png) · [Skyline](G5/skyline.png) · [Film](G5/clearing.mp4) · [Reversible gallery](G5/gallery.html) · [Controls, budget and anchors](G5/README.md)

Matthew requested G5 with painted shadows and a modest graphics workload. The study preserves the historical cairn through separate shrine and hall proposals. It opens on the empty hall. The owner decision is whether to carry the forked ridge and open sides forward for production art. I recommend retaining them and checking the smaller canopy’s visibility at playing distance. Neither building has been adopted in the simulation.

## Source and recovery

| Item | Record |
| --- | --- |
| Instructions | [Roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/02-graphics.md), agreement and handoff at `docs/1b-gameplay-prompts` revision `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21`. No change at dispatch. |
| Repository | `mplepera-ai/EOD`, `/workspace/EOD-graphics`, `prototype/visual-upgrade`, tracking `origin/prototype/visual-upgrade`. |
| Start | [G4 handoff](https://github.com/mplepera-ai/EOD/blob/ea118a7c109fda62554bcd23fefa8853e549fa7b/notes/parallel/graphics/HANDOFF.md) at `ea118a7c109fda62554bcd23fefa8853e549fa7b`. Its tested ancestor, both game trees and all 43 manifest entries verified. Pinned develop remained `7156d5c8ac0216bc169156a94a5b321b247c61db`. |
| Tested code | `c94b19e77f8964db429e3b71cf68b7a4e91d3d42`, game tree `45b1a5c1d23f6cd06a7eea25025fd5d76ebac700`, prototype tree `52abe7ccd46d3a19627c993cdd5e1b3754d539fe`. |
| Handoff | Separate notes-only successor. [Reproduction](G5/validation.md), [results and input hashes](G5/observations.txt), [manifest](G5/SHA256SUMS). No outstanding local edits. |
| Environment | Debian 13, assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf`, Mobile renderer on Vulkan Mesa lavapipe and disposable Xorg dummy. |
| Input | `design/divine-economy` at `d42823504fb9f0737d4942b4e7d57dc3818b40cd`, `notes/parallel/belief/R3/B-G.md`, `R4/B-G-V.md`, `R4/layout.py`. Matched R4-tested `8ddbc62402cf01f0e6f322d950ffea6d9a0c711c`. The independent R3 and R4 checks passed with the exact shared home example. |
| Stand-ins | B2 handoff `34ef94982f449b53dccd06015328d0449b51a3fc` on `prototype/resources-construction`. B5 receipts are absent. G5 uses the supplied paper sequence, hypothetical attendance and the pinned G4 background, with no new game authority. |
| Offered to B and V | At the tested code revision, [anchors.json](../../../game/prototypes/eod_visual/sanctuary/anchors.json), `exhibit.gd`, `architecture.gd` and `sanctuary.tscn` under `game/prototypes/eod_visual/`. [Access notes](G5/README.md#for-construction-and-movement-review) and [plan](G5/plan.png) accompany them. The small delivery markers require separate full-size cargo and route review. |

## Review gates

| Gate | Result and boundaries |
| --- | --- |
| Logic | 7,486 checks pass in place and in a clean archive. Both detail levels fit the supplied roof envelopes. The original stone stays selectable. The first post test found 144 outlying vertex samples. Facet-aligned trim and inset beam cuts resolved the post and roof issues. |
| Compatibility | G1 1,164, G2 76,085, G3 24,953 and G4 26,114 checks passed. Default startup, the G1 Village Life reference and all 15 small G4 control frames matched. |
| Endurance | Two camera passes at each scale, 384 rendered intervals. All 16 backward shots and two fresh restores matched at both sizes. All 46 small images repeated in a clean archive. No hardware endurance or thermal claims. |
| Meaning | The R3 shelter and R4 hall are distinct proposals. A roof inspection changes barriers. Opening produces no visitors. The six people illustrate capacity. No private motivation, worship reward or automatic miracle. |
| Experience | Fixed wide and near views, approach, cutaway, 22-second film and owner sheet. The wide hall adds 2,052 primitives over the cairn-only frame. The wide software-rendered sweep remains expensive. Readability and production choices are open to Matthew. |
| Scope | Graphics code and notes only. No worker, stock, belief, access validation, save, startup, dependencies or production settings changed. No merge or release. |
| Explainability | Builders, object, access, public proposal, objections and discrete study states are visible. The current production site check still prevents extra presences in the clearing. A visual clearance check cannot authorize placement. |

## Resume for review

Verify the latest instruction, branch, pins and manifest. From the worktree root, run these checks, then press **S**. Use **1–5** or the arrow keys for stages, **C** for camera, **P** for plan, **I** for the stones and **Tab** to return.

```bash
git status --short --branch
git merge-base --is-ancestor c94b19e77f8964db429e3b71cf68b7a4e91d3d42 HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
(cd notes/parallel/graphics/G5 && sha256sum --check --quiet SHA256SUMS)
godot --headless --path game --script res://prototypes/eod_visual/sanctuary/check.gd
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
```

## Next eligible work

G5 is the final graphics milestone in the pinned roadmap. All five studies have been delivered for review. There is no assigned G6. Temple integration has its own prerequisites and needs explicit dispatch.

> Reopen EOD Session 2 on prototype/visual-upgrade for G5 owner review. Verify the handoff, branch, trees and manifest. Compare the thin shrine, tied rafters and forked hall from the same wide camera. Inspect the original stones, both exits and the delivery markers. Record my review decisions and only implement the specific revisions I request. Keep painted shadows and the read-only boundary. No merge or integration.
