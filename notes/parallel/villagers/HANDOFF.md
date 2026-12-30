# Session 3 / V2 · Offer genuine alternatives

**Ready for Matthew’s review.** The instruction was to continue with V2. [Results and interactive examples](v2/README.md) · [Evidence manifest](v2/SHA256SUMS) · [V1 handoff](https://github.com/mplepera-ai/EOD/blob/7b96eb8b3472c5b00e53ca0d7a4bf6a14c26632e/notes/parallel/villagers/HANDOFF.md) · [Draft PR 17](https://github.com/mplepera-ai/EOD/pull/17)

The direct walking scene now has a **Choices** button and **C** shortcut. Compare the forester, carrier and Fern, or inspect actual meals and rests alongside possible neighborhood visits. No production action, stock, path, save format, launch setting, household allocation or other session changed. V3–V5 await dispatch.

## Source and recovery

| Item | Verified revision |
|---|---|
| Worktree and tracked branch | Isolated `villagers` worktree, `prototype/living-village-ai` on origin. No local changes needed after the notes commit. |
| [Roadmap](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/03-villagers.md) and [agreement](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/contracts.md) | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21`, unchanged at dispatch |
| Original base and develop at start | `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| V2 starting parent | `7b96eb8b3472c5b00e53ca0d7a4bf6a14c26632e`, game tree `f6854b9fb493ac4f3f588b5e876deafefd8a9f1d` matches V1 code `d4a869569ff9b829e7b3600c3c8ee82c15d8cde2` |
| Tested code | [613243767f8acfd64781f83dea277159b660cc7c](https://github.com/mplepera-ai/EOD/commit/613243767f8acfd64781f83dea277159b660cc7c) |
| Game tree | `72bb472baf57ea480f4e2212447523deb3c25cc1` |
| Prototype subtree | `b40d142218e7e494535924ccb5ab2d06de921ad6` |
| Tested notes subtree before evidence | `1e3416114e1b5995444aaa803e018e584f87628b` |
| [Shared fixture](../../../game/prototypes/eod_agents/first-home.json) | Copied from the docs pin at `notes/1b-gameplay-prompts/parallel/first-home.json`. SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff`. |

Linux x86-64, official Godot `4.7.2.stable.official.ed1daf0bf` with assertions, executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`, Python 3.12.16. Vulkan Mobile used Mesa llvmpipe on an authenticated disposable X display. Some functional jobs shared the host, including the inherited suite and rendering. No performance comparison, hardware measurement or release build.

## Verification

| Check | Expected and observed |
|---|---|
| [Reference](v2/legacy.txt) | Quiet 5,464 decisions, no pairs. Rain 5,510 decisions, one pair. All 10,974 production traces validated. Both complete state hashes match the inherited 1E.2 evidence. [Before-V2 control and order hashes](v2/legacy-before.sha256) match the new run. |
| [Scenario tests](v2/choices.txt) | 40 recorded cases, including three relevant flips, three curiosity controls and late losses of capacity. 30,003 points swept. Only one switch per input. Assertions for malformed offer lists, no mutation and stable order passed. |
| [Repeated village comparison](v2/replay.txt) | Exit 0. Both routes through 1,800 twice in fresh processes. All raw comparisons, traces and sensitivity outputs identical. 766 and 708 additional individual comparisons respectively. The original Fern pair is separate. The replay never applies a proposed selection. |
| [Controls](v2/controls.txt) and [Mobile captures](v2/capture.txt) | Exit 0. No leak of tick 12 at 11.5 seconds. Clock, rate, source snapshot and selection controls verified. Eight captures. A supplemental [pointer smoke check](v2/pointer.txt) clicked Choices, slider, all tabs, availability switches and Back in the running scene at 1280×720 and 832×468. |
| [V1 rerun](v2/movement.txt) | Exit 0 before and after V2. Both startup paths, V1 controls, all 1,108 trip records and 480 interval groups passed. The raw motion and job files match [their pre-V2 hashes](v2/motion-before.sha256). Original timing and expiry findings still apply. |
| [Inherited logic](v2/village-logic.txt) and [book markers](v2/book-markers.txt) | Exit 0. All 258 Village Life and 127 Village Book checks passed. The separate write and read processes at 12, 24 and 96 also passed. F retains the active explanation correction. |
| [Full inherited suite](v2/suite.txt) | Exit 1. 5,178 of 5,179 checks passed. The [starting project](v1/suite-parent.txt) and [V1](v1/suite-prototype.txt) have the same sole failure. The test expects a gameplay shell while the project uses the benchmark launcher. |

[First failed attempts and fixes](v2/attempts.txt) record a panel parse error, an invalid carrier field on Fern’s screen and an invisible slider rail. All were corrected before the tested commit. The launcher mismatch remains open.

## Reproduce

First verify the current instructions, upstream, ancestry and documentation delta. Use a clean worktree on the assigned branch. The notes checkpoint follows the tested commit. Run from the repository root with the pinned Godot on PATH.

```bash
set -eu
git status --short --branch
git worktree list
git fetch origin prototype/living-village-ai develop docs/1b-gameplay-prompts
git merge-base --is-ancestor 613243767f8acfd64781f83dea277159b660cc7c HEAD
git diff --exit-code 613243767f8acfd64781f83dea277159b660cc7c HEAD -- game 'notes/parallel/villagers/*.gd' 'notes/parallel/villagers/*.py' 'notes/parallel/villagers/*.sh'
git diff --exit-code 7156d5c8ac0216bc169156a94a5b321b247c61db HEAD -- . ':!game/prototypes/eod_agents/' ':!notes/parallel/villagers/'
here="$PWD/notes/parallel/villagers"
(cd "$here/v1" && sha256sum -c SHA256SUMS)
(cd "$here/v2" && sha256sum -c SHA256SUMS)
work=$(mktemp -d)
bash "$here/run-v2.sh" "$work/v2-check"
(cd "$work/v2-check/v2" && sha256sum -c "$here/v2/legacy-before.sha256")
for file in comparison.csv drivers.csv sensitivity.csv scenarios.jsonl quiet-visits.csv rain-visits.csv; do
  cmp "$here/v2/$file" "$work/v2-check/v2/$file"
done
bash "$here/run.sh" "$work/walk"
(cd "$work/walk/raw" && sha256sum -c "$here/v2/motion-before.sha256")
```

For visual and inherited checks use disposable profiles. The Mobile command needs a display. Use the same fresh profile only for the two halves of an individual write and read pair.

```bash
fresh_profile() {
  HOME=$(mktemp -d "$work/profile.XXXXXX")
  export HOME XDG_DATA_HOME="$HOME/data" XDG_CACHE_HOME="$HOME/cache" XDG_CONFIG_HOME="$HOME/config"
}
fresh_profile
mkdir "$work/screens"
godot --path game --rendering-method mobile --resolution 1280x720 --audio-driver Dummy -s "$here/choice_controls.gd" -- "$work/screens"
for logic in 1e-1b 1e-2; do
  fresh_profile
  godot --headless --path game -s "$PWD/notes/$logic/logic.gd"
done
for tick in 12 24 96; do
  fresh_profile
  for op in write read; do
    godot --headless --path game -s "$PWD/notes/1e-2/offers.gd" -- "$tick" "$op"
  done
done
fresh_profile
godot --headless --path game -s res://tests/run.gd
```

## Review and boundaries

| Gate | Disposition |
|---|---|
| Logic | Scores, single/no offer, idle over feasible work, seeded ties, expiry, mutual interest, matched controls and exclusions passed. |
| Compatibility | Exact original snapshots, ordered events and V1 motion retained. One inherited launcher assertion open. |
| Endurance | Bounded through 1,800. No longer-run welfare or load conclusions. |
| Meaning | Preferences, unavailability, mutual interest and confirmation kept separate. Unknown historical causes stay unknown. |
| Experience | [Interactive walkthrough](v2/README.md) and rendered checks ready. Owner play and comprehension pending. |
| Scope | Only the villager prototype and this lane’s notes. No sibling code imported, approvals or merge. |
| Explainability | Each new choice has reason, input, exclusions or eligibility, score breakdown and tie data. Historical decisions remain accessible separately. |

**For B.** [Scenario records](v2/scenarios.jsonl) at this notes checkpoint and [the tested preference model](https://github.com/mplepera-ai/EOD/blob/613243767f8acfd64781f83dea277159b660cc7c/game/prototypes/eod_agents/choice_model.gd) show the selection boundary. All material offers, the later supply observation, the mat and the downstream capacity toggle are test inputs. There are no claims or receipts here. V1’s [expired arrivals](v1/expiry.csv) remain relevant.

**For G and F.** V1’s motion files are unchanged. Every alternative is a separate comparison, never a replacement for an event or reason in the Village Book. No persistent schema is proposed.

**Owner decision for later integration.** Should meals and rest retain priority over an optional visit when both neighbors want company? The existing scores favored visits in 1,421 of 1,474 new comparisons. Keep existing reservations intact pending review.

## Next eligible operation

On a V3 dispatch verify this checkpoint and rerun the checks above. Inspect only an approved B handoff for the reservation contract. Without one, use fixed, identified acceptance and refusal records. No work may occur before arrival.

> Continue EOD Session 3 on prototype/living-village-ai with V3 only. Verify the V2 handoff and pinned roadmap. Coordinate a small first-home crew using B’s reviewed responses or fixed acceptance and refusal records. Test contention, a meal break, exhaustion, blockage and an interruption. Show the worker timeline, arrival gates and receipts or refusals, prove zero stock creation, update evidence and draft PR 17, and do not merge.
