# 1D.2 verification and review

[Assignment](https://github.com/mplepera-ai/EOD/blob/8a2a80968e7ab41c20e4f528de3791e9d663595c/notes/1b-gameplay-prompts/EOD_1D2_drought_silence_Codex_Prompt.md) · [Parent PR #7](https://github.com/mplepera-ai/EOD/pull/7) · [Timing and camera comparison](README.md) · [Rules and changed paths](implementation.md)

The fetched parent branch, PR head and recorded delivery agreed on `4123de1aaafd260b320aa798cf31a6a4a50eb83c`, game tree `02acc4d0ab16d30fc523a75e403c5a6bff25fe33`. Its ancestry includes 1C.2. The parent smoke route reached the table, restored the walk, inspected the listener and the source of the report, and replayed. Development used a separate worktree on `gameplay/1d2-drought-silence`. Main stayed at `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`.

The complete headless suites and disk tests use an archive of `9fc44f2c29130d0ed5fff6b17d4826b7e3ec7e3d`, game tree `2331e52853ba49c1410bf71741dca11ae0102296`. The only subsequent game change edits five interface strings to handle singular counts and shorten a prompt. The final rendered route uses `186255c6f9f51c82876dd6bbae0c4ef8945422c8`, game tree `a47f897f7b41a1ce3e4124de9261c4126d2254b5`. The PR pins the packaged commit containing these receipts. All results below are desktop results for Godot **4.7.2.stable.official.ed1daf0bf**.

## Expected and observed results

[Parent statuses](evidence/parent/results.txt) · [Candidate statuses](evidence/candidate/results.txt) · [Eight routes](evidence/candidate/drought.txt) · [Boundaries and faults](evidence/candidate/drought_boundaries.txt)

| Headless script | PR #7 | 1D.2 | Expected and observed exit |
|---|---:|---:|---|
| preview/test_miracle | 26 | 26 | 0 |
| tests/dry_spell | 115 | 115 | 0 |
| tests/decision_commit | 32 | 32 | 0 |
| tests/powers | 372 | 372 | 0 |
| tests/power_input | 9 | 9 | 0 |
| tests/witnesses | 149 | 149 | 0 |
| tests/stories | 91 | 91 | 0 |
| tests/settlement | 157 | 157 | 0 |
| tests/drought | — | 160 | 0 |
| tests/drought_boundaries | — | 134 | 0 |
| tests/run, disposable gameplay | 5,173 | 5,175 | 0 in 56 groups |
| tests/run, committed benchmark | 5,173 | 5,175 | 1 in 56 groups, one known failure |

**Known condition.** At line 235 of `game/tests/phase1a3.gd`, “production gameplay shell runnable from project” requires `application/run/main_scene` to point to `res://app/gameplay/gameplay_shell.tscn`. The [parent](evidence/parent/android.txt) and [candidate](evidence/candidate/android.txt) launch `res://performance/android_launcher.tscn` in their committed configurations. The disposable copy substitutes the gameplay shell and the name Echoes of Divinity Phase 0A per [the reproduction instructions](../../game/preview/README.md#reproduction). The boundary scans count the new field_response.gd once each. P1A2 rises from 31 to 32 and P1A3 from 58 to 59. Those scans also explain the parent's ten checks above 1B.2. No committed project settings or golden data changed.

## Findings during development

- The first water trip ended a tick too soon for anyone to tend a still-recovering plant at the next service window. Moving delivery from D+9 to D+10 enabled real tending at 38 and 50. Thresholds and weather arithmetic stayed the same.
- In the first harvest capture, a short stressed row blended into the damaged soil. The new scene gives lost beds darker earth and stressed grain brighter heads and a slightly taller silhouette. The images use the same camera and physical states.
- A capture assertion incorrectly expected an incomplete replay to clear the last comparison. The corrected control checks that the previous completed harvest remains available and the new world starts clean.
- The first continuous service schedule admitted a new meal and rest round at the old settlement horizon. The 157 historical checks alone missed the extra 20 events. Cross-version comparison caught the mismatch. Only the drought profile now opts into continued service. A dedicated test checks empty jobs at the old endpoint. Earlier runs were superseded and the full suite was restarted on the corrected tree.

## Replay evidence

The [uninterrupted trace](evidence/restart/write.txt) records the first load [in transit](evidence/restart/transit.txt) at 29, the [material transition](evidence/restart/transition.txt) at 34, contention at 36, harvest at 66, an [aftermath save](evidence/restart/after.txt) at 76 and continuation to 96. Sign is cast at 76 after the save. The three loads and second fresh process must match their corresponding trace suffixes byte for byte. The final state has 645 events and 39 memories. The next probe draw is 2439769024. The authority digest is `792e335f7808fae9d9509b159e2dd6a72cdd3c9c0d84e845b6726f8c5cfff732`.

A further [after-harvest control](aftermath.gd) starts without commands, casts rain at 144, saves, restores and compares both worlds at 180. The tick 144 save was 1,193,830 bytes. Both runs completed 13 further meals or rests with the same original harvest and three reserve points remaining.

## Independent review gates

| Gate | Evidence and limits |
|---|---|
| Logic | Two loads are conserved through contention, pickup, canceled travel and failed publication. The clean retry matches the full world and ledger. Duplicate delivery fails. Rain at 24 or 29 releases the first unit by 35. At 34 the delivery commits first. Rain at 37 rescues bed 4 and rain at 38 cannot. |
| Compatibility | 951 inherited focused checks, the gameplay suite and the expected launcher comparison. The previous scenario's rendered controls and all 1C.1, 1C.2 and 1D.1 restart traces are compared against the parent. Old tick 144 stale and null intents remain rejected through 156. |
| Endurance | Two seeded runs and three independent disk loads check cells, trips, positions, RNG, claims and ordered history. An [additional run](evidence/candidate/aftermath.txt) reaches tick 180 after a tick 144 save. The horizon is finite for verification. No claim of indefinite save growth or hardware performance. |
| Meaning | In silence, standing wilt produces five distinct listeners by harvest and no belief update. No water delivery carries a divine command or a miracle observation. A speaker shares only encoded observations. |
| Experience | [Rendered route](evidence/candidate/render.txt) uses simulated touch in the real scene. Inspect a moving carrier, load in transit, compare the three harvests and use Sign after the comparison. Product-owner feel and device readability remain pending. |
| Scope | Handcrafted island, bounded field tasks and five existing powers. No focus, prayer, trade, inventory, generic jobs, pathfinding, exports or optimization. No merge, phase freeze or release. |
| Explainability | Inspect 15 at tick 29 and compare memory and activity with the delivery chain. The signed harvest records visible consequences. Only local replay metadata carries the prior summary. |

## Reproduction

Use a fresh output directory and Python 3 with assertions enabled. The [runner](verify.py) launches `godot --headless --path game --script res://<suite>.gd --quit-after 600` per script, substituting the copy path for the disposable run. Each process has isolated XDG data, config and cache, combined logs, a 900-second timeout, required terminal counts and exit status. Assertions, warnings, engine and script errors or missing summaries fail the run. Restart processes have 300-second limits.

```sh
set -e
godot --version
out=$(mktemp -d)
mkdir "$out/base"
git archive 4123de1aaafd260b320aa798cf31a6a4a50eb83c game notes/1c1 notes/1c2 notes/1d1 | tar -x -C "$out/base"
(cd "$out/base" && python3 notes/1d1/verify.py "$out/parent")
python3 notes/1d2/verify.py "$out/candidate"
for version in 1c1 1c2 1d1; do
  (cd "$out/base" && python3 "notes/$version/restart.py" "$out/base-$version")
  python3 "notes/$version/restart.py" "$out/control-$version"
  for path in "$out/base-$version"/*.txt; do
    cmp "$path" "$out/control-$version/$(basename "$path")"
  done
done
python3 notes/1d2/restart.py "$out/disk"
XDG_DATA_HOME="$out/long" timeout 330 godot --headless --path game --script "$PWD/notes/1d2/aftermath.gd" --quit-after 600
```

For the standalone [replay](replay.py), omit `--render` for a headless matrix only. Game Render Studio target verification used Godot's Mobile renderer at 1280×720 on a Linux virtual display with software Vulkan llvmpipe. These are native scene images. The harness injects screen touches, emits button signals and advances the scene clock. It checks actions, compares new worlds after replay and writes PNGs at matched boundaries. A display with Vulkan support is needed for this part.

```sh
render_scene() {
  timeout 720 godot --path game --audio-driver Dummy --rendering-method mobile --resolution 1280x720 "$@"
}
for src in "$out/base" "$PWD"; do
  (cd "$src"
   export XDG_DATA_HOME="$(mktemp -d)"
   render_scene res://preview/working_settlement.tscn --quit-after 6
   render_scene --script res://preview/settlement_capture.gd --quit-after 280 -- "$(mktemp -d)")
done
export XDG_DATA_HOME="$out/render"
render_scene res://preview/drought_silence.tscn --quit-after 6
python3 notes/1d2/replay.py "$out/replay" --render
```

Require SETTLEMENT_CAPTURE_OK, DROUGHT_CAPTURE_OK and AFTERMATH_OK on the respective routes with zero exit and no errors. Physical mobile tests and profiling are deferred.
