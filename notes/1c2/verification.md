# Verification · Stories Travel

[Assignment](https://github.com/mplepera-ai/EOD/blob/8a2a80968e7ab41c20e4f528de3791e9d663595c/notes/1b-gameplay-prompts/EOD_1C2_stories_travel_Codex_Prompt.md) · [Parent PR #5](https://github.com/mplepera-ai/EOD/pull/5) · [Illustrated route](README.md) · [Review note](review.md)

The parent delivery record, fetched branch and PR head matched **cd8483be31ca42bf9776d75f91d5280c351c20ff**. Its game tree was 08e8ba5a2025cd919dc147638625492845870dae. The verified ancestry includes main c2b8cde, preview a0451fe, 1B.1 6ea7be0 and 1B.2 d44d862. The parent scene, rendered touch route and restart checks ran before feature edits. Work used an isolated worktree on `gameplay/1c2-stories-travel`.

Production and inherited test runs used **199434b4e65c08dc79033d38a54758e3f5faf01c**. The focused tests and runners are in **234a47b5e82b4cdfeb6fd3ca2a993b913de80e31**, game tree **762873babd5e2018c2dcc3c490a98ad286321722**. Only tests were added to the game after the production freeze. The draft PR pins the exact packaged HEAD including this evidence.

## Observed results

Godot **4.7.2.stable.official.ed1daf0bf**. [Parent statuses](evidence/parent/results.txt) · [Candidate inherited statuses](evidence/candidate/results.txt) · [Focused output](evidence/candidate/stories.txt). Each folder includes the full combined engine logs.

| Headless suite | PR #5 | 1C.2 | Expected and observed status |
|---|---:|---:|---|
| preview/test_miracle | 26 | 26 | 0 |
| tests/dry_spell | 115 | 115 | 0 |
| tests/decision_commit | 32 | 32 | 0 |
| tests/powers | 372 | 372 | 0 |
| tests/power_input | 9 | 9 | 0 |
| tests/witnesses | 149 | 149 | 0 |
| tests/stories | — | 91 | 0 |
| tests/run, disposable gameplay | 5,169 | 5,171 | 56 groups, 0 |
| tests/run, committed benchmark | 5,169 | 5,171 | 56 groups, 1 with one known failure |

**Known failure.** The [parent](evidence/parent/android.txt) and [candidate](evidence/candidate/android.txt) both fail only “production gameplay shell runnable from project”. Line 235 in `game/tests/phase1a3.gd` expects the gameplay shell. The committed project launches the Android benchmark. The isolated gameplay copy changes just the launcher and project name per the [existing instructions](../../game/preview/README.md#reproduction). The new simulation script is scanned once each in phase1a2 and phase1a3, taking their boundary groups from 29 to 30 and 56 to 57. No golden fixture or project setting changed.

**Development finding.** The first range fixture put 6 at 599 or 600 cm while 8 remained 500 cm away. The scheduler chose 8. The final suite explicitly verifies that result, then makes 8 unavailable to isolate the listener at 599, 600 and 601 cm. The first two heard the story, the third did not. No production radius change.

## Reproduce

Run at the checkout root with Python 3 assertions enabled. The verification runner uses isolated XDG directories, a 900-second timeout per process, exact exit codes and terminal counts. It rejects unexpected failures, missing summaries, warnings, assertions and engine errors. The restart scripts use a 300-second timeout per process. All log destinations must be fresh.

```sh
godot --version
out=$(mktemp -d)
mkdir "$out/base" "$out/parent-images" "$out/images"
git archive cd8483be31ca42bf9776d75f91d5280c351c20ff game notes/1c1 | tar -x -C "$out/base"
(cd "$out/base" && python3 notes/1c1/verify.py "$out/parent" && python3 notes/1c1/restart.py "$out/old")
python3 notes/1c2/verify.py "$out/candidate"
python3 notes/1c1/restart.py "$out/control"
python3 notes/1c2/restart.py "$out/restart"
XDG_DATA_HOME="$out/isolated" timeout 400 godot --headless --path game --script res://tests/stories.gd --quit-after 600
```

Desktop render commands use a Vulkan-capable display. [Parent](evidence/parent/render.txt) and [candidate control](evidence/candidate/controls.txt) both completed WITNESS_CAPTURE_OK and WITNESS_CONTROLS_OK. [Stories](evidence/candidate/render.txt) completed STORY_CAPTURE_OK. All exited 0. Game Render Studio target verification used the native Godot project with Xvfb and llvmpipe software Vulkan Mobile at 1280×720. These are engine screenshots. World taps are simulated screen touches, controls emit button signals, and the inherited input suite separately exercises viewport events.

```sh
export XDG_DATA_HOME="$out/render"
render_game() {
  timeout 220 godot --path game --audio-driver Dummy --rendering-method mobile --resolution 1280x720 "$@"
}
(
  cd "$out/base"
  render_game res://preview/local_witnesses.tscn --quit-after 6
  render_game --script res://preview/witness_capture.gd --quit-after 160 -- "$out/parent-images"
  render_game --script "$PWD/notes/1c1/render_controls.gd" --quit-after 180
)
render_game res://preview/stories_travel.tscn --quit-after 6
render_game --script res://preview/story_capture.gd --quit-after 240 -- "$out/images"
```

## Seven gates for independent review

| Gate | Evidence and remaining limits |
|---|---|
| Logic | Verified reciprocal choices, closest neighbor, reversed insertion order, availability, radius, missing/wrong-owner memory, cycles, parent swaps, invalid numeric types, duplicate rejection, exact cooldown expiry and rollback after a staged draw. |
| Compatibility | Inherited suites and historical migration fixtures passed in gameplay configuration. The original witness restart [parent](evidence/parent/witness-restart/write.txt) and [candidate](evidence/candidate/witness-restart/write.txt) traces are byte-identical. Known benchmark assertion above. |
| Endurance | [Five processes](evidence/restart/results.txt) match through tick 72. Two fresh runs plus independent disk loads at ticks 23, 24 and 47. This route adds a second shower at 26. [Digests and pairs](evidence/restart/write.txt) include eligible pairs, claim order, distortion draws, beliefs, ledger, full authority, RNG and next probe draw 2439769024. Final state has 300 events and 36 memories. The dense 40-person fixture reached 2 conversations each at 24, 36 and 48, 3 per origin, 1 recipient per claim and depth 1. Longer endurance and phones remain pending. |
| Meaning | Compared full scored catalogs under different physical histories. Verified independent disagreement, legitimate wording change, quiet rounds with no draws, and coexistence of personal and reported evidence. |
| Experience | Paired cards, unaware control, changed account, silent load, replay and two conversations about an expired sign with zero lights passed on desktop. Timing, accessibility and device layouts need human review. |
| Scope | One schedule owner. No new movement, relationship graph, sacred focus, worship, optimization, mobile export, merge or acceptance decision. |
| Explainability | [Direct and reported chains](README.md#where-the-knowledge-came-from) use real IDs and separate source labels. Candidate scoring and causality remain reviewer diagnostics. |

This evidence supports a checkpoint review only. Acceptance, hardware testing and profiling remain deferred.
