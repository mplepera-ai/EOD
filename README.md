# Echoes of Divinity

Deterministic god-game simulation built in **Godot 4.7.2** (Mobile renderer).

## Repository layout

| Folder | What it holds |
|---|---|
| `game/` | The Godot project. Open `game/project.godot` in Godot 4.7.2. |
| `docs/architecture-baseline-0.1/` | Frozen Architecture Baseline 0.1 documents. `MANIFEST_SHA256.txt` verifies them. |
| `docs/Echoes_of_Divinity_Development_Phase_Plan_and_Deliverables.pdf` | Phase plan and deliverables. |

## Phase 1A.4.2a · Pass A6.1 review

[Read the A6.1 notes and reproduction commands](docs/pass-a6.1/README.md).

This branch adds Pass A6.1 on top of the Pass A6 review: latest-cause event IDs must now be exact integers, which closes the tick-192 publication. **Review only, not accepted.** A6.1 was built by Claude, so it needs a reviewer other than its builder. Phase 1A.4 stays open and Phase 1B stays locked.

## Phase 1A.4.2a · Pass A6 review

[Read the recovery notes, validation commands and A6.1 task](docs/pass-a6/README.md).

This branch restores the historical regression suite and the A6 benchmark candidate. **Hold for correction.** The independent numeric type probe reproduces invalid state publication at tick 192. The Android benchmark launcher is active. Both installed editor add-ons are disabled in the candidate settings.

## Original main checkpoint at aa576ab

- Source is the **Phase 1A.4.1** checkpoint (commit `85797512` in the development lineage): the accepted fixed-tick performance correction.
- This copy is the **Android benchmark export** variant: its main scene is `res://performance/android_launcher.tscn`, used for the Pixel 11 device-gate run. The automated test suite (`tests/`) is not included in this copy.
- Pixel 11 device-gate audit result: **STOP / OPTIMIZE MOBILE CADENCE**. Next step is Phase 1A.4.2 (cadence-boundary tick cost and per-tick presentation refresh). **Phase 1B remains locked.**
- Two editor add-ons are installed and enabled (`antialiased_line2d`, `curved_lines_2d`); no game code uses them yet.

## Not committed

Godot's `.godot/` cache, APK/AAB builds, keystores and the `curved_lines_2d` tutorial screenshots are excluded by `.gitignore`.
