# 1D.1 verification and review record

[Repository assignment](https://github.com/mplepera-ai/EOD/blob/8a2a80968e7ab41c20e4f528de3791e9d663595c/notes/1b-gameplay-prompts/EOD_1D1_working_settlement_Codex_Prompt.md) · [PR #6](https://github.com/mplepera-ai/EOD/pull/6) · [Play route](README.md) · [Changed systems and assumptions](implementation.md)

The fetched parent branch, PR head and delivery record agreed on **ff23bfee00978b5fe47b4c15286cf9fdbbda2180**, game tree **762873babd5e2018c2dcc3c490a98ad286321722**. The parent includes the 1C.1 handoff. The rendered Stories Travel smoke route, restart checks and parent suites ran in isolation before development. The new worktree on `gameplay/1d1-working-settlement` descends from that exact parent. Main remained at `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`.

The final suite and captures used an archive of **f8c5fdf4746a3f3a2de9e91c4116ed9e15dd6c01**, game tree **02acc4d0ab16d30fc523a75e403c5a6bff25fe33**. The draft PR records the packaged commit including these notes and receipts.

## Expected and observed results

Godot **4.7.2.stable.official.ed1daf0bf**. [Parent statuses](evidence/parent/results.txt) · [Candidate statuses](evidence/candidate/results.txt) · [Settlement output](evidence/candidate/settlement.txt). Both directories contain the combined engine logs.

| Headless run | Parent | Candidate | Expected and observed exit |
|---|---:|---:|---|
| preview/test_miracle | 26 | 26 | 0 |
| tests/dry_spell | 115 | 115 | 0 |
| tests/decision_commit | 32 | 32 | 0 |
| tests/powers | 372 | 372 | 0 |
| tests/power_input | 9 | 9 | 0 |
| tests/witnesses | 149 | 149 | 0 |
| tests/stories | 91 | 91 | 0 |
| tests/settlement | — | 157 | 0 |
| tests/run, disposable gameplay | 5,171 | 5,173 | 0 across 56 groups |
| tests/run, committed benchmark | 5,171 | 5,173 | 1 with one known failure across 56 groups |

**Launcher exception.** [Parent](evidence/parent/android.txt) and [candidate](evidence/candidate/android.txt) fail only “production gameplay shell runnable from project”. At line 235, `game/tests/phase1a3.gd` expects `application/run/main_scene` to equal `res://app/gameplay/gameplay_shell.tscn`. The benchmark uses `res://performance/android_launcher.tscn`. The [disposable configuration](../../game/preview/README.md#reproduction) changes only that launcher and the project name in a copy. No committed setting or golden fixture changed. The two boundary scans each see one more simulation file, settlement_routine.gd. P1A2 moves from 30 to 31 checks and P1A3 from 57 to 58. The same scans account for the eight checks added between 1B.2 and PR #6.

**Development finding.** The first duplicate-arrival test exposed an erroneous interruption when progress ran twice on a seated actor. The executor now checks the previous event boundary before touching any trip. Tests repeat both arrival and completion and compare the complete world and ledger. The final run passed both.

## Seven review gates

| Gate | Evidence and limits |
|---|---|
| Logic | 157 settlement checks passed. A live decision, correct site, availability and sole occupancy are required. Tests inject supersession, cancellation, displaced walkers, invalid and missing targets, lost service, occupied seats, forged causes, repeated boundaries and invalid numeric types. |
| Compatibility | All 794 inherited focused checks passed. The [tick 144 prior and null cases](evidence/candidate/decision_commit.txt) rejected both drafts and matched controls at 156. Completed work, stale idle and signed tampering have separate coverage. The inherited launcher exception remains open. |
| Endurance | A late fault after staging relief preserved the previous world, ledger and index. Retry matched a clean run through tick 72. [Five process runs](evidence/restart/results.txt) matched the uninterrupted trace from each boundary. The tested horizon is one scenario. |
| Meaning | The no-command opening produces distinct outcomes and no invented claims. A moving heal used the current waypoint and reached 8, 9 and 10. The separate rain-only route produced two claims at tick 24 and three total. |
| Experience | [Desktop render](evidence/candidate/render.txt) and seven captures show planning, travel, a blocked place, both postures, relief and a heard report. Selection survived camera movement and pool reassignment. Simulated touch, pause, Fast, checkpoint restoration and Replay ran in the scene. Small-screen readability remains untested. |
| Scope | Only this opt-in scenario, shared connections, tests and handoff changed. No exports, device runs, profiling, optimization, phase acceptance or later checkpoint. |
| Explainability | The [walkthrough](README.md) links actors, decisions, sites, timestamps and deltas. The card separates current activity from historical evidence. Reviewers should check whether the short arrival interval is easy to notice. |

## Repeatability

At tick 8 the selected villager's 1× and Fast runs, including skipped visual frames, both yielded snapshot digest `6adeba3f17222bf7a9ceb8f72552307e7dcb3addae56994052c558e85767ea00`.

The [disk route](evidence/restart/write.txt) uses seed 910003 with an additional heal after the tick 3 save and rain at tick 20. The second fresh run and independent loads from [3](evidence/restart/transit.txt), [7](evidence/restart/before.txt) and [8](evidence/restart/after.txt) reproduce the corresponding trace suffixes byte for byte. These cover occupancy, one first meal, witnesses, ordered claims, full ledger and authority digests and RNG. Tick 72 has 458 events, 32 memories, next draw 2439769024 and authority digest `d14e0849f7c5feb501f906c3c2917d590d48aa8692019c781e2d5cad5f4bd09e`. The inherited 1C.1 and 1C.2 restart traces and rendered control logs also matched the parent byte for byte.

## Reproduction

Run from the repository root with Python 3 assertions enabled. The [suite runner](verify.py) invokes `godot --headless --path game --script res://<suite>.gd --quit-after 600` for each suite above, with the alternate path for the disposable copy. Each process gets isolated XDG directories, a 900-second timeout, exact final count and exit checks and rejection of unexpected failures, warnings, assertions and engine errors. The [restart runner](restart.py) uses independent processes and a 300-second timeout each.

```sh
set -e
godot --version
out=$(mktemp -d)
mkdir "$out/base" "$out/images"
git archive ff23bfee00978b5fe47b4c15286cf9fdbbda2180 game notes/1c1 notes/1c2 | tar -x -C "$out/base"
(cd "$out/base" && python3 notes/1c2/verify.py "$out/parent")
python3 notes/1d1/verify.py "$out/candidate"
for v in 1c1 1c2; do
  (cd "$out/base" && python3 "notes/$v/restart.py" "$out/base-$v")
  python3 "notes/$v/restart.py" "$out/control-$v"
done
python3 notes/1d1/restart.py "$out/disk"
```

The Game Render Studio target verification workflow used actual Godot Mobile scene captures on a Linux virtual display with software Vulkan llvmpipe at 1280×720. The harness injects screen touches for world selections and targeting, emits button signals and advances scene time at known boundaries. The capture logs must contain their final OK marker and no errors or assertions. These are desktop checks. Physical Android and iOS testing remains deferred.

```sh
render_scene() {
  timeout 260 godot --path game --audio-driver Dummy --rendering-method mobile --resolution 1280x720 "$@"
}
for src in "$out/base" "$PWD"; do
  (cd "$src"
   export XDG_DATA_HOME="$(mktemp -d)"
   render_scene res://preview/stories_travel.tscn --quit-after 6
   render_scene --script res://preview/story_capture.gd --quit-after 240 -- "$(mktemp -d)"
   render_scene --script res://preview/witness_capture.gd --quit-after 160 -- "$(mktemp -d)"
   render_scene --script "$PWD/notes/1c1/render_controls.gd" --quit-after 180)
done
export XDG_DATA_HOME="$out/render"
render_scene res://preview/working_settlement.tscn --quit-after 6
render_scene --script res://preview/settlement_capture.gd --quit-after 280 -- "$out/images"
```
