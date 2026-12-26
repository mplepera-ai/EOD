# Echoes of Divinity

Deterministic god-game simulation built in **Godot 4.7.2** (Mobile renderer).

## Repository layout

| Folder | What it holds |
|---|---|
| `game/` | The Godot project. Open `game/project.godot` in Godot 4.7.2. |
| `docs/architecture-baseline-0.1/` | Frozen Architecture Baseline 0.1 documents. `MANIFEST_SHA256.txt` verifies them. |
| `docs/Echoes_of_Divinity_Development_Phase_Plan_and_Deliverables.pdf` | Phase plan and deliverables. |

## Current state of `game/`

- Source is the **Phase 1A.4.1** checkpoint (commit `85797512` in the development lineage): the accepted fixed-tick performance correction.
- This copy is the **Android benchmark export** variant: its main scene is `res://performance/android_launcher.tscn`, used for the Pixel 11 device-gate run. The automated test suite (`tests/`) is not included in this copy.
- Pixel 11 device-gate audit result: **STOP / OPTIMIZE MOBILE CADENCE**. Next step is Phase 1A.4.2 (cadence-boundary tick cost and per-tick presentation refresh). **Phase 1B remains locked.**
- Two editor add-ons are installed and enabled (`antialiased_line2d`, `curved_lines_2d`); no game code uses them yet.

## Not committed

Godot's `.godot/` cache, APK/AAB builds, keystores and the `curved_lines_2d` tutorial screenshots are excluded by `.gitignore`.
