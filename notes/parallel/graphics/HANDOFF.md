# Session 2 · Graphics and animation

**G1–G5 visual revision · Ready for Matthew’s review.** [People](Revision/people.png) · [Film](Revision/riverbank.mp4) · [Lighting](Revision/light.png) · [Matched views](Revision/comparison.png) · [Interactive gallery](Revision/gallery.html) · [Play and budget](Revision/README.md)

Matthew prefers the separate temple and asked for a second pass across the studies, especially villagers, grass, buildings, wood, moving water, shadows, twilight and night on modest graphics hardware. Keep the original cairn outdoors and the open hall to its side. The two artistic treatments, previous shrine proposal and original evidence remain available. The new scene opens with the empty hall when entering **S**. The temple preference is recorded. Adoption in the game remains a separate decision.

## Source and recovery

| Item | Record |
| --- | --- |
| Worktree | `mplepera-ai/EOD`, `/workspace/EOD-graphics`, `prototype/visual-upgrade` tracking `origin/prototype/visual-upgrade`. |
| Instructions | [Roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/02-graphics.md), agreement and handoff from `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21`. Develop remains `7156d5c8ac0216bc169156a94a5b321b247c61db`. |
| Start | [G5 handoff](https://github.com/mplepera-ai/EOD/blob/e0d7508311bc78bd5355b531b4031f0163cf8ea6/notes/parallel/graphics/HANDOFF.md) at `e0d7508311bc78bd5355b531b4031f0163cf8ea6`. Verified ancestor `c94b19e77f8964db429e3b71cf68b7a4e91d3d42`, both previous trees and 59 G5 manifest entries. |
| Tested code | `0794958f06a615293008110e5837a96c6fb299c3`, game tree `402f0d247cf4e78d6c73323fbbe8b9a004eb45d4`, prototype tree `6cc47cf869afa87732ce1f4f904d1ba383a8913d`. |
| Evidence | Separate notes-only successor. [Reproduction](Revision/validation.md), [console results](Revision/observations.txt), [manifest](Revision/SHA256SUMS). The opt-in [review launcher](Revision/compact.gd) is part of the notes. No uncommitted edits required. |
| Tools | Debian 13, Godot `4.7.2.stable.official.ed1daf0bf`, Mobile renderer on Vulkan, Mesa lavapipe and isolated Xorg dummy. Original procedural art and Game Render Studio guidance. No plugin changes or new project dependencies. |
| Inputs | Unchanged V1 [motion](G2/validation.md) and V2 [quiet paths](G4/README.md) from `prototype/living-village-ai`, including the ordered replay from `78acea6970698661c3a3b020ad3d356456bd2454`, `notes/parallel/villagers/v1/quiet.csv.gz`. The common `notes/1b-gameplay-prompts/parallel/first-home.json` remains the G3 stand-in. |
| Sacred site | Unchanged [G5 inputs](G5/README.md) from `design/divine-economy` at `d42823504fb9f0737d4942b4e7d57dc3818b40cd`, `notes/parallel/belief/R3/B-G.md`, `R4/B-G-V.md` and `R4/layout.py`. The open hall, stock markers and six visitors are display examples. No new supplier outputs or game receipts were adopted. |
| Offered for review | At the tested code SHA, `game/prototypes/eod_visual/atelier/river.tscn`, `labor/worker.gd`, `village/crowd.gd` and `sanctuary/architecture.gd`. B and V can still inspect the original `sanctuary/anchors.json`. Full cargo and route validation remain outside the visual study. |

## Review gates

| Gate | Result and boundaries |
| --- | --- |
| Logic | All six suites passed in a clean archive, 140,489 checks. G1 1,164, G2 76,085, G3 24,955, G4 26,114, G5 7,486 and new checks 4,685. The first development render exposed an unresolved type in the head builder. A later lily-pad triangle lacked its normal argument. Both were corrected before the final captures. |
| Compatibility | Startup transcript and production Village Life control image matched the originals. Painted shade is the default across the studies. The optional live comparison remains confined to G3. |
| Endurance | 2,400 post-draw intervals across previous, revised and reduced-scale runs. Every pair of traversals repeated its draw, primitive and material counts. All 19 daylight restores, six tree compaction comparisons and the 75% scale restore matched. 816 motion samples encoded and decoded successfully. |
| Meaning | The old stone remains selectable. No inferred worship, beliefs, workforce changes, stock movement or placement authority. The new portraits are four staged examples independent of replay identity. |
| Experience | 93 gallery images with a comparison slider. The first portraits were obscured by foreground trees, corrected with the close camera. The final wide village submits 21.9% fewer primitives. Native close views cost more time in software. The optional 75% mode retains the UI and lowers measured medians. Physical GPU, sustained thermal performance and user readability remain untested. |
| Scope | Only `game/prototypes/eod_visual/` and `notes/parallel/graphics/`. No merge, production launch change, sibling edits, save migration or integration. |
| Explainability | The matched cameras and pre-compression checks separate art, time and resolution changes. The source displays retain the history of the stone, construction stages, plan, public actions and selection labels. |

## Resume for review

```bash
git status --short --branch
git merge-base --is-ancestor 0794958f06a615293008110e5837a96c6fb299c3 HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
(cd notes/parallel/graphics/Revision && sha256sum --check --quiet SHA256SUMS)
godot --headless --path game --script res://prototypes/eod_visual/atelier/check.gd
godot --path game --rendering-method mobile --resolution 1280x720 --script "$PWD/notes/parallel/graphics/Revision/compact.gd"
```

Use **J** for 3D scale and **K** for daylight, twilight and night. Press **Tab**, then **M** for people or **S** for the separate temple. In the people study use **1–4** and **C**.

## Next eligible work

G5 remains the final assigned graphics milestone. The next step is owner review of the revised people, lighting and play-scale readability. No G6 or integration has been dispatched.

> Resume Session 2 on prototype/visual-upgrade at the G1–G5 revision handoff. Check the source trees, manifest and latest instructions. Keep the separate temple, combined miniature and watercolour style and default painted shadows. Review villagers and the village at both render scales. Implement only the revisions I request. Keep production integration separate.
