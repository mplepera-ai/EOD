# Echoes of Divinity

Deterministic god-game simulation built in **Godot 4.7.2** (Mobile renderer).

## Repository layout

| Folder | What it holds |
|---|---|
| [`game/`](game/) | The Godot project. Open `game/project.godot` in Godot 4.7.2. Tests are in `game/tests/`. |
| [`docs/`](docs/) | Design documents: the Master Game Design Document, the Phase 0, 0B and 1 design baselines, the Phase 1A governance records and the phase plan. |
| [`notes/`](notes/) | Development notes, one folder per checkpoint: delivery receipts, implementation reports, chief developer reviews, prompts, Claude audits and change patches. |
| [`test-results/`](test-results/) | Test results, one folder per checkpoint: test-suite logs, integrity checks, benchmarks, screenshots and Pixel 11 phone data. |

[`notes/README.md`](notes/README.md) has the full checkpoint timeline, from the concept review to Pass A6.1.

## Branches

| Branch | What it is |
|---|---|
| `main` | The accepted game: **Phase 1A.4.1** (lineage commit `85797512`), with its regression suite and golden fixtures, plus the documents, notes and results above. |
| `review/pass-a6` | Phase 1A.4.2a Pass A6 candidate. Not accepted. Hold for correction (tick-192 invalid publication). |
| `review/pass-a6.1` | Pass A6.1 fix on top of A6, built by Claude. Not accepted; needs a reviewer other than its builder. |

Candidates stay on `review/` branches until they are accepted; `main` only moves forward to accepted checkpoints.

## Current state of `game/` on main

- Phase 1A.4.1, the accepted fixed-tick performance correction.
- Android benchmark export variant: the main scene is `res://performance/android_launcher.tscn`, used for the Pixel 11 run. With this `project.godot`, `tests/run.gd` reports one expected failure ("production gameplay shell runnable from project") because the main scene is the benchmark launcher.
- Pixel 11 device gate: **STOP / OPTIMIZE MOBILE CADENCE**. Phase 1A.4.2 (cadence work) is in progress on the review branches. **Phase 1B remains locked.**
- Two editor add-ons are installed (`antialiased_line2d`, `curved_lines_2d`); no game code uses them yet.

## Running the tests

```
godot --headless --path game --script res://tests/run.gd
```

## Not committed

Godot's `.godot/` cache, APK/AAB builds, keystores, package ZIPs and Git bundles, and the `curved_lines_2d` tutorial screenshots stay out of the repo. The original delivery ZIPs remain the archive copies.
