# Echoes of Divinity | 1E.2a | Accurate and consistent villager explanations

Proposed assignment for owner review. Activate only when Matthew dispatches this prompt to Codex. Its presence in the documentation branch does not authorize implementation.

## Assignment for Codex

Make a narrow correction to the Village Life notebook. Fix X-01, the misleading hunger description, and X-02, the person card that changes when the player goes back. Deliver one draft PR against develop. Include a separate, read-only persistence design note for the owner's next decision. Stop before implementing persistence changes or any subsequent gameplay phase.

The test of success is that a player can open a villager's card, inspect the reason, and return to the same facts. At no point should the game invent an explanation for a household allocation.

## Baseline and boundaries

- Repository https://github.com/mplepera-ai/EOD
- Base develop at 7156d5c8ac0216bc169156a94a5b321b247c61db
- Game tree ece162075f7c2b0af82dd29674770b2ef3a06f54
- Village Life reference 76e07b073d5c47e57dbcc759085ce8253df879a3
- New branch fix/1e2a-villager-explanations
- Godot 4.7.2.stable.official.ed1daf0bf with assertions enabled and Vulkan Mobile for rendered runs
- Launch res://preview/village_life.tscn directly or with F6. F5 is the separate benchmark.

Fetch full history. Record main and develop heads, verify the pin, tree and ancestry. If develop has moved, identify the diff and run baseline probes at the supplied pin. Do not publish against a materially different base without reconciling it. Use clean disposable worktrees, new output directories and isolated user data. Never touch owner saves.

Read the project instructions, notes/1e-2/README.md, PLAY.md, trace.md, Claude_Audit.md, and the applicable Village Life and checkpoint architecture decisions. Treat references to open PRs #14–16 as historical. Check main for the project design documents. The audit evidence ZIP is supplemental. Recreate probes from the descriptions below if it is unavailable.

Limit production changes to game/presentation/read_models/village_book.gd. New tests, reports and evidence belong under notes/1e-2a/. Make the minimum needed changes to the active 1E.2 test code and current wording guidance. Preserve all historical evidence, manifests, golden simulation results and earlier suites. Do not change allocation, eligibility, needs, thresholds, clocks, pathing, powers, reserves, persistence, simulation, input or layout. No new gameplay. No device testing, export, merge or changes to main or develop.

## 1. Reproduce both failures on the parent first

Write failing probes against production systems before changing production code. Save logs and screenshots with engine, commit, actor, decision, tick and viewpoint. Commit the corrections separately from each other where practical.

### X-01 | A need value is being mistaken for a reason

Inspect village_book.gd around _reason, _choice and page, daily_life.gd around the meal condition, and the current card cue builder. The current reason uses hunger_bps > 0. The meal need threshold is 1,000. The display band stays low until 3,500 and becomes urgent at 7,500. Meeting a need threshold alone does not establish a meal offer, a denial or its cause.

Reproduce decision 219 at tick 24 on the quiet route. Villager 26 has hunger 540 and no job offer. Reproduce Alder at decision 46 with hunger 1,300 and only the table-setting task. The latter shows why merely replacing > 0 with >= 1000 would still be misleading.

At decision time, independently enumerate all Why pages to tick 1800. Count by decision ID on each route, once per ID, using the original decision snapshot. Expect the following baseline counts.

| Route | Decisions | Hungry below 1000 | Hungry beside Hunger then low | Two genuine non-idle candidates |
|---|---:|---:|---:|---:|
| Quiet | 5,464 | 811 | 1,306 | 0 |
| West Ridge Rain at tick 20 | 5,510 | 834 | 1,307 | 1 |

The two hunger columns overlap. Historical pages revisited later may display fewer lines. Keep them separate from the first-view measurements.

Use neutral facts in the reason and the existing need bands for intensity. Do not use the standalone adjective Hungry in the affected offer explanations. Suggested language where the recorded evidence supports it follows.

- No offer and no retained explanation — “No task was offered. No recorded cause.”
- Only table setting, no meal candidate — “A place to set was offered. No meal was offered.” Avoid redundant phrases if the page already identifies the task.
- An offer existed but no task was accepted — retain the distinction between no offer and no acceptance.
- A missing or truncated trace — keep the explicit evidence gap. Never reinterpret missing evidence as an empty offer list.

Keep recorded hunger visible where already supported. Label historical need using its original decision value. Keep current cues current. Do not infer that somebody chose chores over a meal, all seats were occupied or another person deserved priority. Do not suppress valid records of meal completion, relief, offers, or denials. Avoid replacing the bug with an assertion about household intent.

Check values 0, 1, 540, 999, 1000, 1300, 3499, 3500, 7499 and 7500 in detached read fixtures with coherent supporting records. Verify missing, malformed and stale data fail safely. Check both person cards and Why pages, at the original tick, later and after a fresh-process restore. Require zero misleading labels and preservation of valid explanations.

### X-02 | The same card changes with navigation order

Pause the quiet route at tick 24. Select villager 15 directly in a fresh view. Capture all card fields. Open Why, then Back, and capture the same fields without advancing time. The first card currently omits the West Ridge observation that appears on return.

Investigate page(), index_links(), _reason() and the evidence lookup used for the person's memory. Ensure the first view has the same verified supporting facts as subsequent views at an identical revision and viewpoint. Preserve the observation when supported. Making both pages equally incomplete is a failure.

Exercise direct opening, Why then Back, Beliefs then Back, viewing another person first, repeated navigation, advancing a revision, restarting, and same-tick F8 replacement with a different world. Test absent, foreign, malformed and unrelated memory links. Compare title, text, chapter, links and accessible text. No cross-person or cross-revision leakage. Do not cache mutable authority or rescan full history on every frame. Measure cold and repeat card-open cost at ticks 24, 600 and 1800 against the parent.

## 2. Preserve earlier evidence and challenge the tests

The old wording is explicitly asserted in notes/1e-2/offers.gd, logic.gd and verify.py. Locate every affected assertion, including indirect rendered checks. Run the original verifier against the original retained evidence in the pinned parent checkout. Keep historical records reproducible there. For the corrected build require precise new positive and negative assertions. Do not remove assertions or accept old and new wording interchangeably. Document every changed expectation and the reason. Leave the old evidence directories untouched.

Include negative controls in disposable copies. Reintroduce false hunger at 540, contradictory text at 1,300, a fabricated priority reason, loss of the valid table-setting outcome, a missing directly supported observation, a foreign memory and an order-dependent card. Each must fail the relevant checker. A missing row, duplicate decision ID, skipped route or absent completion marker must fail explicitly.

Regression fixtures include the following.

- Decision 46, place ready at 7 s, Holly uses it at 20 s. Check 46 → 86 → 184 and diner decision 117.
- At tick 12 check villagers 6, 23, 39, 42, 43 and 51. At 24 preserve their earlier decision IDs and reasons. No historical priority inferred from later usage.
- Rain decision 751 at 96. Fern's two real options are prayer 18 and conversation with Gale 20 after sociability raised it from 18. Do not count idle as a competing task.
- Village Life event 511, object 104, builders 6/11/14. Keep legacy Focus event 486, object 105, builders 6/12/13 separate.
- Verify private beliefs, direct observation, testimony, attribution, navigation and load recovery.

## 3. Verification and delivery

Use a clean checkout of the candidate with full history and a new external output directory. Inspect run.sh first. Do not let stale output certify the candidate.

```bash
set -euo pipefail
out="$(mktemp -d)"
bash notes/1e-2/run.sh "$out/fresh"
python3 notes/1e-2/verify.py "$out/fresh"
```

Run the supplied negative controls with the appropriate evidence path after checking their interface. If they require the historical evidence location, use a disposable test copy pointing at fresh candidate evidence. Preserve and explain any version-specific differences. Run the additional probes independently. Do not substitute recorded results for tests you did not run.

Meet or exceed the existing regression coverage. Reconcile the 127 inspection, 447,077 layout, 9,153 navigation, 258 Village Life, 1,367 focused and 5,179 historical gameplay checks. Report any count changes. The separate benchmark has exactly one known launcher failure. Require the 112 deterministic comparisons, 26 save/load pairs, D1 and V1 controls, and a clean 30-minute normal-speed run. Compare canonical world, RNG, event order, IDs, jobs, needs and continued play against the pinned integrated parent. Allow only explained presentation changes. Check the three existing save boundaries and continuation digests. No checkpoint format changes.

Capture before and after at 640×360, 832×468 and 1280×720, both text sizes. Check layout, truncation, hit targets and any evidence revealed on first opening. Record any unexecuted checks as pending. Keep a resumable progress manifest with exact commands, source and output hashes, start/end times, exit statuses, raw logs and failed attempts. Do not restart successful long runs unless inputs changed.

## 4. Separate design note only | Before autosave

Write notes/1e-2a/save-options.md as a proposal. Read notes/1d3-3/archive-proposal.md, governing Architecture 04 section 7, current save code, codecs and later decisions. Verify which decisions are binding. Do not silently discard or summarize historical evidence. No production persistence code or schema change in this PR.

- Reconcile the current 16 MiB per-decode ceiling, 2 MB warning and 5 MB hard storage budget. Use actual encoded and decoded sizes. Distinguish a single checkpoint from aggregate storage including older generations and segments.
- Confirm 2123/2124 quiet, 2063/2064 Rain and 4223/4224 Focus are fixture-specific last saves and first refusals. Identify time spent validating the candidate, reading the previous generation, packing, writing, verifying and restoring. Use existing timings or clearly label estimates.
- Compare lossless typed encoding, immutable segmented history with verified checkpoints, and a hybrid. Evaluate exact reproduction of historical Why pages, receipt chains, speaker identities and reconstruction from untrusted saves. Treat lossy summaries as requiring a separate owner decision and an explicit replacement retention contract.
- Explain how to avoid full-history replay at each autosave without weakening validation. Address compatibility, interrupted migration, wrong scenario, stale completion, recovery, disk-full behavior, Windows replacement, generation ordering and the last verified backup. Consider an early safe refusal separately from extending save capacity.
- Propose measurable session length and save/restore targets for review. Include 30, 60 and 120 minutes at 1× and their Fast equivalents as comparison scenarios, not approved budgets. Describe what breaks first and what can be proven with a disposable prototype. Do not promise unlimited play.

## 5. Stop and report

Push only the named feature branch and open a draft PR against develop if repository write access is available. Otherwise provide the patch and exact local commit. Do not merge, change unrelated branches, publish external messages, or approve acceptance.

Return the draft PR, parent and head, game tree, changed-file list, before/after defect counts, first divergence if any, exact test results, screenshots, evidence bundle with checksums, persistence design note, a short desktop owner play guide and a separate independent verification assignment. Score Logic, Compatibility, Endurance, Meaning, Experience, Scope and Explainability separately. Human comprehension and device testing remain pending.

Stop for review. Keep 1E.3 autosave, reserve renewal, walking changes, household choices and all other later features out of the implementation.
