# Session 2 · Graphics and animation

**G4 · Ready for Matthew’s review.** [Film](G4/village.mp4) · [Matched village views](G4/village.png) · [Interaction sheet](G4/inspection.png) · [Offline slider](G4/compare.html) · [Playable scene and review](G4/README.md)

Matthew dispatched G4 with the hybrid art direction, painted shadows by default and an emphasis on smaller GPUs. G4 keeps painted shade throughout, uses six shared 3D materials and draws 40 recorded villagers in one batch. The prototype has an independent V shortcut. Human readability and any adoption in the game remain Matthew’s decisions.

## Record

| Item | Pin or evidence |
| --- | --- |
| Instructions | [Roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/02-graphics.md), agreement and handoff at `docs/1b-gameplay-prompts` revision `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` |
| Repository | `mplepera-ai/EOD`, `/workspace/EOD-graphics`, branch `prototype/visual-upgrade`, upstream `origin/prototype/visual-upgrade` |
| Starting point | [G3 handoff](https://github.com/mplepera-ai/EOD/blob/5615dfacdaad4c170c464e4545a421ce120f3a1c/notes/parallel/graphics/HANDOFF.md) at `5615dfacdaad4c170c464e4545a421ce120f3a1c`. Pinned develop remained `7156d5c8ac0216bc169156a94a5b321b247c61db` at dispatch. |
| Tested code | `97130f0057352f47ebb8bf6ab61485330bebbc62`, game tree `8c1798259cd16aeaf1b8f87533cadd828aebb6b4`, `game/prototypes/eod_visual` tree `e591d99e8588d7740c0fdcb1c5e4e6d332a79a9d` |
| Handoff | Separate notes-only successor with [checksums](G4/SHA256SUMS), [commands](G4/validation.md), [results](G4/observations.txt) and [keep/rework list](G4/README.md#keep-and-rework). No outstanding local edits. |
| Environment | Debian 13, assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf`, Vulkan Forward Mobile on software Mesa lavapipe with Xorg dummy. Disposable test homes. |
| Supplier | `prototype/living-village-ai` revision `78acea6970698661c3a3b020ad3d356456bd2454`, `notes/parallel/villagers/v1/quiet.csv.gz`. SHA-256 of the expanded walk source matched their V2 motion manifest and a fresh isolated probe at `613243767f8acfd64781f83dea277159b660cc7c`. [Extraction](G4/extract.py) stores drawing inputs only. |
| Offered for review | At the tested code revision, `game/prototypes/eod_visual/village.tscn` and `village/{commons,crowd,land,settlement}.gd` show field and service markers, visual clearance, water, buildings and lightweight replay. [Crowd inspection](G4/inspection.png) is available to V and B. No integration API or route authority. |

## Review gates

| Gate | What the evidence supports |
| --- | --- |
| Logic | 26,114 G4 checks passed in place and from the tested archive. All 6,280 completed-tick actor samples, 572 intermediate bends and 73 loaded samples were checked. |
| Compatibility | 1,164 G1, 76,085 G2 and 24,953 G3 checks passed. Normal startup output, the G3 check log and the fixed-rate G1 Village Life control image matched. Save migration and integration outside scope. |
| Endurance | Two complete playbacks at 24 and 60 steps per second. Two traversal passes at each of two zooms and two resolutions. All 15 small renders repeated byte for byte from the clean archive. No device soak. |
| Meaning | Public action and loaded state come from the walk trace. Rain, paths, occupied houses, crop rows and bridges are presentation studies. Rain does not alter a need, route or resource. |
| Experience | Wide and close, day and dusk, localized Rain and two taps in a crowd. A number remains above the selected villager behind a roof. Wide shots are the heaviest. Occlusion, tiny cargo and interpretation still need human review. |
| Scope | Only the two graphics directories changed. No new dependencies, production writes, startup changes, sibling code imports, merges or hardware claims. |
| Explainability | Matched environment comparison uses identical proxies and camera. Source and limits are documented. No inferred motivations, choices or hidden belief. |

The first close draft submitted nearly 147,000 primitives. Simplified stalks and view-based tree compaction reduced the final close still to 85,052. Early traversal repeats differed by a draw on the first 11 close frames. Fixed tree-group bounds removed the repeat discrepancy in both final runs. The six trimmed and untrimmed pairs stayed pixel-identical. Frame intervals varied across passes. See [run details](G4/validation.md) for the controlled comparison.

## Resume

Verify ancestry, the game and prototype trees, the manifest and current documentation before making new edits. Start at the worktree root. Press **V** for G4, **C** for zoom, **D** for dusk, **R** for Rain, **P** for the plan and **Tab** to return.

```bash
git status --short --branch
git merge-base --is-ancestor 97130f0057352f47ebb8bf6ab61485330bebbc62 HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
(cd notes/parallel/graphics/G4 && sha256sum --check --quiet SHA256SUMS)
godot --headless --path game --script res://prototypes/eod_visual/village/check.gd
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
```

## Next eligible assignment

**G5 · Make a sacred site recognizable.** Wait for dispatch.

> Continue EOD Session 2 on prototype/visual-upgrade. Verify the G4 handoff and roadmap. Execute G5 only. Keep the hybrid look, painted shadows and modest rendering cost. Use R3/R4 layouts if available or label an example. Build a related cairn, timber shrine, temple under construction and completed temple around the same founding stone. Show the entrance, gathering space and an empty version without revealing private belief. Supply a reversible gallery, skyline views, construction anchors for B, an owner review sheet and a prioritized asset budget. Update the handoff. No merge or device claims.
