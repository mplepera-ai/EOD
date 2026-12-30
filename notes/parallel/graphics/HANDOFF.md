# Session 2 · Graphics and animation

**G1 · Ready for Matthew's review.** [Review the two looks](G1/README.md) · [Sheet](G1/comparison.png) · [Orbit](G1/orbit.mp4) · [Reference](G1/village-life.png)

Matthew dispatched the graphics comparison only. No art adoption, large asset run, G2 work, integration, merge or release has been undertaken. **Decision needed** — choose the handcrafted miniature, the painted landscape, or a feature to retain from each.

## Pins and scope

| Item | Value |
| --- | --- |
| Source brief | [02-graphics.md](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/02-graphics.md) and the parallel working agreement |
| Documentation | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` |
| Worktree | `/workspace/EOD-graphics` on `prototype/visual-upgrade` in `mplepera-ai/EOD` |
| Starting parent | `7156d5c8ac0216bc169156a94a5b321b247c61db` on develop, game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54` |
| Tested source | `d801d96d9f1699660b4b422008a8c040b3d37798`, game tree `94faeeed6fd664a8c1655c8317b10f834bf15b84` |
| Prototype subtree | `game/prototypes/eod_visual/` at tree `304e8a87107dc7f58d3405b39883ab7700473696` |
| Handoff | Separate notes-only successor under `notes/parallel/graphics/`. No other pending local edits. |
| Runtime | Debian 13, Godot `4.7.2.stable.official.ed1daf0bf`, assertions, Vulkan Forward Mobile, Mesa lavapipe on Xorg dummy, disposable test homes |
| Evidence | [Commands, expected results and recovery](G1/validation.md), [observations](G1/observations.txt), [SHA-256 manifest](G1/SHA256SUMS) |

Both versions use the same blockout, scripted clock, motion and sun. The small reference case is `eod.first-home.v1` from the docs pin, path `notes/1b-gameplay-prompts/parallel/first-home.json`, SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff`. Only roles and load size inform this study. Coordinates are staged for visibility. No V or B branch was consumed. The only runtime reuse outside the prototype is the existing camera controller. Other sessions may review `showcase.tscn` at the tested SHA. There is no integration API.

## Review gates

| Gate | G1 evidence and limits |
| --- | --- |
| Logic | Headless fixture passed 1,164 checks twice. All 384 paired poses agreed. |
| Compatibility | Direct scene and unchanged default startup exited 0. The fixed-rate Village Life image matched the parent. Broader regression, persistence and migration are outside G1. |
| Endurance | Two complete 384-frame renders for comparison. No long-session or hardware testing. |
| Meaning | A walker and a two-timber porter pass a partial roof. No delivery, private intent or accepted building stage is implied. Human interpretation remains open. |
| Experience | Reviewed two native play sizes and close views. Fine tool and load counts remain hard to read at 360p. Owner judgement pending. |
| Scope | Only the two Session 2 paths changed. No production writes, dependencies or startup changes. Independent review remains open. |
| Explainability | Scripted pose and renderer settings are documented. There is no production behaviour or Why claim to validate. |

The initial driver fallback and script parse errors were corrected before capture. Five differing reference pixels around a rotating windmill were resolved with a fixed frame rate. No output from the failed probes was used in the sheet. See the validation record for details.

## Resume

Verify the active branch, upstream, unchanged game tree and manifest first. These commands run from the repository root.

```sh
git status --short --branch
git merge-base --is-ancestor d801d96d9f1699660b4b422008a8c040b3d37798 HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_visual
(cd notes/parallel/graphics/G1 && sha256sum --check SHA256SUMS)
godot --headless --path game --script res://prototypes/eod_visual/check.gd
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
```

The next eligible assignment is **G2 · Give labor a visible form**. Wait for dispatch. Keep the rig interchangeable and use graybox props if the art choice is pending.

> Continue EOD Session 2 on prototype/visual-upgrade. Verify the latest graphics handoff and pinned roadmap, then execute G2 only. Respect my G1 art decision, or use an interchangeable rig with graybox props if it is pending. Use a verified V1 path if published, otherwise label the fixture. Test both zooms, save the cycle comparison and delivery clip, update the graphics handoff and return the next prompt. No merge.
