# Independent verification · 1C.1

The assignment is pinned to [8a2a809](https://github.com/mplepera-ai/EOD/blob/8a2a80968e7ab41c20e4f528de3791e9d663595c/notes/1b-gameplay-prompts/EOD_1C1_local_witnesses_Codex_Prompt.md). [PR #4](https://github.com/mplepera-ai/EOD/pull/4) head `gameplay/1b2-divine-powers` was **d44d8624b1fe76add592626ef09b6f63d56211e0**. Its history contains main c2b8cde, preview a0451fe and 1B.1 6ea7be0 in order. The parent scene and [touch smoke route](evidence/parent/render.txt) ran before editing.

The isolated branch is `gameplay/1c1-local-witnesses`. Tested gameplay commit **3da165c827d3fb20394221a7cdee8c4f839de35d**, Git tree `HEAD:game` **08e8ba5a2025cd919dc147638625492845870dae**. The draft PR records the exact handoff HEAD including these notes. No edits to the launcher, fixture data, main or earlier PRs.

## Test receipts

Godot **4.7.2.stable.official.ed1daf0bf**. See [parent statuses](evidence/parent/results.txt), [candidate statuses](evidence/candidate/results.txt) and complete per-process logs alongside each summary. Counts include the expected assertion where applicable.

| Suite | Parent | Candidate | Expected |
|---|---:|---:|---|
| preview/test_miracle | 26 | 26 | exit 0 |
| tests/dry_spell | 115 | 115 | exit 0 |
| tests/decision_commit | 32 | 32 | exit 0 |
| tests/powers | 372 | 372 | exit 0 |
| tests/power_input | 9 | 9 | exit 0 |
| tests/witnesses | — | 149 | exit 0 |
| tests/run, disposable gameplay | 5,163 | 5,169 | 56 groups, exit 0 |
| tests/run, committed benchmark | 5,163 | 5,169 | 56 groups, one expected failure, exit 1 |

The committed configuration selects `res://performance/android_launcher.tscn`. Line 235 of `game/tests/phase1a3.gd` checks for `res://app/gameplay/gameplay_shell.tscn`. The only failing assertion on both is **production gameplay shell runnable from project**. Compare [parent](evidence/parent/android.txt) and [candidate](evidence/candidate/android.txt). The three new simulation scripts add three dependency checks in each of phase1a2 and phase1a3, increasing those groups from 26 to 29 and 53 to 56 respectively. The disposable copy changes only the launcher and application name per the [parent procedure](../../game/preview/README.md#reproduction).

An initial parent run scanned a changing directory and was discarded. Final scans used separate Git archives. A development touch test missed villager 25 in the default headless viewport. Both test and render now use the explicit 1280×720 comparison layout. Other device sizes remain unverified.

## Reproduce

Run from the repository root with Python 3 assertions enabled. Each suite has isolated XDG directories and a 900-second independent timeout. The runner checks exact terminal summaries and exit codes, warnings, assertions and engine errors. It rejects failure lines outside the two exact lines for the known assertion and its group.

```sh
godot --version
review=$(mktemp -d)
mkdir "$review/base" "$review/shots" "$review/parent-shots"
git archive d44d8624b1fe76add592626ef09b6f63d56211e0 game | tar -x -C "$review/base"
runner="$PWD/notes/1c1/verify.py"
(cd "$review/base" && python3 "$runner" "$review/parent")
python3 "$runner" "$review/candidate"
python3 notes/1c1/restart.py "$review/restart"
```

Each headless command takes the form below. The two historical runs use different project paths.

```sh
XDG_DATA_HOME="$review/one" timeout 900 godot --headless --path game --script res://tests/witnesses.gd --quit-after 600
```

On a desktop display with Vulkan, use the following commands. Require exit 0, no script or engine errors and completion markers POWERS_CAPTURE_OK, WITNESS_CAPTURE_OK and WITNESS_CONTROLS_OK for the three scripts.

```sh
export XDG_DATA_HOME="$review/render"
(cd "$review/base" && godot --path game res://preview/divine_powers.tscn --audio-driver Dummy --quit-after 6)
(cd "$review/base" && timeout 150 godot --path game --audio-driver Dummy --rendering-method mobile --resolution 1280x720 --script res://preview/power_capture.gd --quit-after 160 -- "$review/parent-shots")
godot --path game res://preview/local_witnesses.tscn --audio-driver Dummy --quit-after 6
timeout 150 godot --path game --audio-driver Dummy --rendering-method mobile --resolution 1280x720 --script res://preview/witness_capture.gd --quit-after 160 -- "$review/shots"
timeout 150 godot --path game --audio-driver Dummy --rendering-method mobile --resolution 1280x720 --script "$PWD/notes/1c1/render_controls.gd" --quit-after 180
```

[Launch](evidence/candidate/launch.txt) · [cards](evidence/candidate/render.txt) · [all five powers, save, load and replay](evidence/candidate/controls.txt). Game Render Studio's target verification workflow used the existing Godot island, desktop Xvfb and software Vulkan Mobile. These scripts inject Godot touch events for world targets and emit button signals. The separate inherited input suite also pushes viewport events. No mobile hardware or export was used.

## Seven gates for review

| Gate | Evidence and limit |
|---|---|
| Logic | Boundary ±1 cm, unawareness, interior, two-endpoint visibility, expiry, duplicate delivery, stale/ill-typed commands and rollback passed. Walking and arrival are validated presence fixtures. The scene adds no walking executor. |
| Compatibility | Both controls and historical fixtures retained. Expected launcher failure reproduced above. Real legacy migration and re-signing remain in the parent suites. |
| Endurance | [Four processes](evidence/restart/results.txt) produced identical output including [ordered ledger, owner anchors, RNG and authority digests](evidence/restart/write.txt) at ticks 20 and 72. Two fresh runs and two independent disk loads, immediately before and after rain. Continue with growth and healing then 52 ticks, ending at 260 events, 31 memories and next probe draw 2439769024. Longer sessions and physical devices remain open. |
| Meaning | [Tests](evidence/candidate/witnesses.txt) compare every normalized candidate, contribution and outcome under changed hidden data. Matching digests, an actual second-shower change for 11, no cross-owner evidence, rejection of forged attribution and separate late recovery all passed. |
| Experience | [Illustrated comparison](README.md) and all five rendered actions passed on software Vulkan. Glint readability and content balance need owner review. |
| Scope | Direct observation only. No sharing, commands to villagers, shrine, automatic reward, broad belief UI, benchmark edits, optimization or exports. |
| Explainability | See [event 104 through belief 136](README.md#what-one-shower-did) and [publication order](implementation.md). Full WHY navigation remains deferred. |

The injected checkpoint runs after physical records exist inside the transaction. It writes only the restored prior state on failure or the complete new state on success. Repeated view refreshes and F8 do not produce a new pulse. Save files include timestamps, so the comparison uses the canonical authoritative snapshot rather than file metadata.
