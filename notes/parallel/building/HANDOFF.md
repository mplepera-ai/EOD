# Session 4 · Resources and construction

**B1 · First timber delivery · Ready for review**

[Watch the run](B1/first-timber.mp4) · [Review the balances and receipts](B1/README.md) · [See the tested source](https://github.com/mplepera-ai/EOD/tree/eb9922404d0e0e3322c24c9f7540d7a30d6c6cf7/game/prototypes/eod_build)

Matthew dispatched Session 4. The [session map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md), [agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) and [building brief](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/04-building.md) assign B1 only. No owner acceptance, merge or integration has occurred.

## Pins and scope

| Item | Revision or location |
| --- | --- |
| Documentation | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` |
| Isolated worktree | `../building` on `prototype/resources-construction`, tracking the same branch on `origin` |
| Starting parent | `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db`, game tree `ece162075f7c2b0af82dd29674770b2ef3a06f54` |
| Tested code | `eb9922404d0e0e3322c24c9f7540d7a30d6c6cf7`, game tree `7d410b7083da217cbdffc9a75e4d70c2344489b9` |
| Tested directory | `game/prototypes/eod_build/` at tree `72cea7d3be028667e4ca7e94a1e9ec8c4d8dc3f9` |
| Input | `notes/1b-gameplay-prompts/parallel/first-home.json` at the documentation pin, copied byte for byte to the tested directory. Both Git blobs are `c6b5fac2f6244de9f786d2651a8c64f264b23a4f`. |
| Evidence | `notes/parallel/building/B1/` in the separate notes commit. [Checksums](B1/checksums.sha256) include the eight tested files. |
| Uncommitted work | None required to reproduce the checkpoint. No inherited edits or older building handoff were present. |

## Reproduce

Use Godot `4.7.2.stable.official.ed1daf0bf` with assertions, from the repository root. Validation ran on Debian 13 x86-64. Each test home was disposable. For the scene, use a desktop display. F6 in the editor also runs the open worksite. F5 still runs the benchmark launcher.

```sh
git merge-base --is-ancestor eb9922404d0e0e3322c24c9f7540d7a30d6c6cf7 HEAD
git rev-parse HEAD:game HEAD:game/prototypes/eod_build
sha256sum -c notes/parallel/building/B1/checksums.sha256
export XDG_DATA_HOME="$(mktemp -d)" XDG_CONFIG_HOME="$(mktemp -d)" XDG_CACHE_HOME="$(mktemp -d)"
godot --headless --path game --script res://prototypes/eod_build/test_timber.gd
godot --path game --rendering-method mobile res://prototypes/eod_build/worksite.tscn
```

The run starts automatically. Space pauses and resumes. R starts a fresh fixture. At tick 33, the plot has logs `301-1` and `301-2`, the stump has `301-3`, and the carrier and reservation are empty. The scene holds that result. It never issues a player work order or writes a checkpoint.

## Implementation and limits

- `timber_run.gd` uses the project clock, event ledger, event-shape checks and integer-distance helper. Each accepted command publishes a checked state once. A matching retry returns its prior result. Travel between arrivals changes position without generating extra receipts. A changed command for an old revision fails. One linear chain is sufficient for this single active task.
- `scripted_workers.gd` supplies both workers and a clear test route. The three felling strokes, access offsets, movement steps, two ticks per second and log bands are prototype choices. The fixture specifies the three-log yield and two-log carrying limit. Its four units of cottage labor are untouched.
- `worksite.tscn`, `worksite.gd`, `clearing.gd` and `receipt_strip.gd` show the detached state using the existing Valley shape helpers. The tree falls and the same three marked meshes change location. The workers and art are stand-ins. Production choices, identities, saves and construction stages are untouched.
- `test_timber.gd` exercises transactions and scene playback with the same adapter. Two runs at seed 104 compare ordered decisions, steps, poses, receipts and final state. The route consumes no random draws. The cancellation controls cover six points from travel to the tree through arrival at the plot. A cancelled haul retains actual cargo and stops. Expiry, reassignment and restoration are B2 work.
- For V, G and F review, the [focused transcript](B1/test-timber.txt) in this notes commit contains the two scripted decisions, their offers and claims, plus the full receipt chain from the tested revision. Each decision uses its reservation receipt ID. An expiry of zero means no deadline in this example. These are fixture samples only.

## Verification record

The two game inputs came from `git archive <revision> game` in separate clean directories. The focused runner exited 0 twice with **427 checks and zero failures**. The two stdout/stderr transcripts compared byte for byte with SHA-256 `55f97df754ac87df05af9aaed6daedb83950aef75127ff6abbebd58e9412e1ea`. The standalone headless launch also exited 0. The commands below use the same options as the checks.

```sh
godot --headless --path game --fixed-fps 20 --quit-after 380 res://prototypes/eod_build/worksite.tscn
godot --headless --path game --verbose --fixed-fps 30 --quit-after 5
godot --headless --path game --verbose --fixed-fps 30 --quit-after 5 res://preview/village_life.tscn
godot --headless --path game --script res://tests/run.gd
```

The default and Village Life launches each exited 0 on both revisions. Each pair of [verbose logs](B1/startup.txt) matched byte for byte. Neither path loaded the worksite.

**Inherited failure.** The [parent](B1/parent-suite.txt) and [B1](B1/prototype-suite.txt) each exited 1 with 5,179 checks across 56 groups and one failure. The first failure was `production gameplay shell runnable from project`. The assertion in `game/tests/phase1a3.gd` expects the gameplay shell. The unchanged `game/project.godot` selects the Android benchmark launcher. Removing only microsecond timing values made the two full transcripts identical. No inherited test was skipped or changed.

For the capture, a private Xvfb display ran the Vulkan Mobile renderer on Mesa llvmpipe. From a clean checkout on a desktop display, use the following commands. Movie Maker uses the project viewport of 1152 × 648. This clip is silent and contains the scene frames in order.

```sh
out="$(mktemp -d)"
godot --path game --display-driver x11 --rendering-method mobile --rendering-driver vulkan \
  --audio-driver Dummy --resolution 1280x720 --fixed-fps 20 --disable-vsync --quit-after 380 \
  --write-movie "$out/first.png" res://prototypes/eod_build/worksite.tscn
ffmpeg -framerate 20 -i "$out/first%08d.png" -frames:v 380 -c:v libx264 -crf 19 \
  -preset slow -pix_fmt yuv420p -movflags +faststart -an "$out/first-timber.mp4"
```

The [capture log](B1/capture.txt) records 380 frames at 20 fps, exit 0. FFmpeg 7.1.6 encoded and decoded all 19 seconds successfully. The [still](B1/carrying.png) is unmodified frame 280. The software renderer ran offline. This was a functional review. Capture and the inherited regression run were sequential. Short development checks shared the host during the parent run. No timing comparison is claimed.

**Findings during setup and review**

- The installed engine was 4.8. The test used the official 4.7.2 binary after matching the release SHA-512. The first display attempt could not use local Unix sockets. A private Xvfb display over loopback worked. Xvfb logged two interface enumeration warnings. The Mobile renderer initialized and the frames were inspected.
- An early render cropped the tree label, hid the plot label and obscured the axe swing. Camera framing, marker placement, canopy clearance and the forester access point were corrected before the tested commit. The final run shows the trunk, load and receipt strip together.
- A probe before FFmpeg finished could not read the unfinished container. All reported video checks use the completed file. No interrupted run counts as evidence.

## Review gates

| Gate | B1 disposition |
| --- | --- |
| Logic | Checked the three exact log IDs, stock partition, worker ownership, access, delays, stale commands, repeat completions, wrong plot, stump and cancellation. |
| Compatibility | Checked the two startup paths and inherited suite against the pinned parent. No changes to persistence, production scenes, benchmarks or other sessions. |
| Endurance | Repeated short runs and retries only. No endurance, device or performance claim. |
| Meaning | The reservation stays inside loose stock. Picking up and unloading move existing IDs. No installation, loss or shelter credit. |
| Experience | Rendered review available. Matthew's comprehension and acceptance are pending. |
| Scope | The code and evidence are confined to the two building directories. Independent review is pending. |
| Explainability | The final receipt links to arrival, pickup, the claim and the three strokes. Reasons describe recorded events, with no inferred villager motives. |

## Next operation

Matthew can review the clip and the balances. There is no unresolved implementation decision for B1. No further milestone has been dispatched. When authorized, verify the branch and both tree hashes above, then run the focused test before adding the second source. If a live branch has advanced, inspect the new handoff and diff first.

**Next eligible milestone · B2 · Supply a site under contention**

> Continue EOD Session 4 on `prototype/resources-construction` for B2 only. Read `notes/parallel/building/HANDOFF.md` and the pinned roadmap, verify the B1 checkpoint and rerun its tests. Supply the site under contention, prove the detached mid-haul restart, publish task and receipt samples to V and F, and update the handoff. Do not merge.
