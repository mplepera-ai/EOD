# Echoes of Divinity · Claude independent audit · Open PRs #1–9

You are the independent technical auditor for [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD). Audit all nine pinned draft PRs, their immediate deltas and the complete gameplay candidate through 1D.3. Give the owner a defensible decision for each PR and a separate recommendation on starting 1E.1. Treat every author's report, including the preliminary review, as a claim to test.

**Read-only review.** No source fixes, branch updates, PR comments, approvals, merges, retargeting, closing, tagging, release or Phase 1E development. You may run tests and create isolated scratch copies, local probes and a local audit package. Do not upload private files elsewhere. No hardware tests, Android/iOS builds, signing, profiling or optimization. Preserve the formal 1A.4 gate. The owner prioritizes isolated gameplay development. Pending physical qualification does not by itself block a software handoff.

## 1. Freeze the review set

Fetch current refs and compare with this list. Record the full base, merge base, head and game tree for each. If a head moved, audit the pinned object first if available and show the new delta separately. Never apply a verdict for one SHA to another without reconciliation. Identify additional PRs or missing objects explicitly.

| PR | Review scope | Destination | Source | Pinned head |
| --- | --- | --- | --- | --- |
| [#1](https://github.com/mplepera-ai/EOD/pull/1) | A6 recovery | `main` | `review/pass-a6` | `f255459194de00e6c5dd6d790260f7b2878906ee` |
| [#2](https://github.com/mplepera-ai/EOD/pull/2) | A6.2 mobile | `review/pass-a6.1` | `verify/pass-a6.1-mobile` | `77c52aabf42df69ce5c3ab7b88910ecd8d42c697` |
| [#3](https://github.com/mplepera-ai/EOD/pull/3) | 1B.1 rain | `preview/first-miracle` | `gameplay/1b1-drought-rain` | `6ea7be0aadc851f4d06e2be9144eeac5c71719e9` |
| [#4](https://github.com/mplepera-ai/EOD/pull/4) | 1B.2 powers | `gameplay/1b1-drought-rain` | `gameplay/1b2-divine-powers` | `d44d8624b1fe76add592626ef09b6f63d56211e0` |
| [#5](https://github.com/mplepera-ai/EOD/pull/5) | 1C.1 witnesses | `gameplay/1b2-divine-powers` | `gameplay/1c1-local-witnesses` | `cd8483be31ca42bf9776d75f91d5280c351c20ff` |
| [#6](https://github.com/mplepera-ai/EOD/pull/6) | 1C.2 claims | `gameplay/1c1-local-witnesses` | `gameplay/1c2-stories-travel` | `ff23bfee00978b5fe47b4c15286cf9fdbbda2180` |
| [#7](https://github.com/mplepera-ai/EOD/pull/7) | 1D.1 settlement | `gameplay/1c2-stories-travel` | `gameplay/1d1-working-settlement` | `4123de1aaafd260b320aa798cf31a6a4a50eb83c` |
| [#8](https://github.com/mplepera-ai/EOD/pull/8) | 1D.2 drought | `gameplay/1d1-working-settlement` | `gameplay/1d2-drought-silence` | `52c4d6c293b245b042431f1f51802f232ed473c6` |
| [#9](https://github.com/mplepera-ai/EOD/pull/9) | 1D.3 focus | `gameplay/1d2-drought-silence` | `gameplay/1d3-sacred-focus` | `71b7832bd48e8c072a1bbeeb8b7012a705fe6078` |

Anchor refs at preparation time

- Live main was `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3`. The #1 PR metadata reported `aa576ab8d5b6104e5c439547563bc9c84858d57c` for its base. Verify both the live target and the historical diff. GitHub reported #1 unmergeable. Confirm the actual conflict rather than guessing its cause.
- The mobile sequence includes review/pass-a6.1 at `eab0d9f5008b768fe358dbdcc4d7e0b49c627ce9` between #1 and #2. That bridge needs its own review. #2 targets the review branch. It does not integrate the gameplay line.
- The gameplay foundation is preview/first-miracle at `a0451fe34285a5d84412b768321250e283d5be8e`. Review its delta from live main as well. Each #4–9 base is the preceding gameplay head at preparation time. Confirm the entire chain with Git ancestry and use local name-status and tree comparisons to avoid capped web results.
- The dispatch instructions live on docs/1b-gameplay-prompts at `8a2a80968e7ab41c20e4f528de3791e9d663595c` under notes/1b-gameplay-prompts. Read the exact matching assignments for 1B.1 through 1D.3. Read applicable AGENTS.md, docs/README.md, Phase 1 Rev A Documents 61–75, relevant 0B and architecture contracts, earlier dispositions, notes/1c1 through notes/1d3, game/preview/README.md and POWERS.md. Use main for records missing on review branches. Do not require future onboarding, full WHY panels or Resume to already exist in 1D.3.
- Compare the full #9 root with #8. Inspect the temporary incorrect root commit and its repair. Verify that no parent assets, tests or documents were lost, no settings escaped and the final game tree matches the reported tested tree `5cc74501b5bc2b7e8d3f7808aff70bad317a6a89` at `f3441fbe2e6dc9a34e21ce31126c6de0ad17238d`. Inspect [the four-job run](https://github.com/mplepera-ai/EOD/actions/runs/52160439269) if available. Identify any workflow removed after testing. Compare the actual test drivers as well as runtime bytes.

## 2. Reproduce before deciding

Use Godot `4.7.2.stable.official.ed1daf0bf` and the Mobile renderer. Record executable version, digest, OS, test configuration and isolation. Use a clean detached worktree per relevant revision with fresh user data, config and cache. Read scripts before executing. If this engine is unavailable, continue static and independently reproducible checks and label alternate-engine results provisional. Do not edit the version check, design budgets or golden data.

Run targeted suites on their introduction commits and again at #9. Run the historical suite on the gameplay parent and final candidate, and at any suspect change. Test the committed Android launcher configuration headlessly and the disposable gameplay configuration from the preview README separately. Only the documented gameplay-launcher assertion is expected in the benchmark configuration. Check the exact failing name and exit status. Do not count it as a passing run. Require a real terminal summary, clean stderr, timeout enforcement and complete failure accounting.

The reported #9 floor is 1,367 targeted checks across eleven suites and 5,177 historical gameplay checks in 56 groups. Reconcile count changes against the immediate parents. Run notes/1d3/verify.py, restart.py and inherited restart checks as documented. Confirm clean-source reproduction. Compare seeded runs, event order, stable integer IDs, RNG, canonical state and fresh-process continuation. Keep ordinary save compatibility and real disk persistence distinct from in-memory round trips.

## 3. Examine each change

| PR | Minimum independent challenge |
| --- | --- |
| #1 | Verify the restored regression inventory and 89-file manifest against committed bytes. Run docs/pass-a6/numeric_types.gd at 144 and 192. Verify failure leaves the prior world and nested references untouched. Determine what is superseded, what is unique and whether main still needs any recovery files. |
| #2 | Compare A6.1 and A6.2. Challenge exact numeric types, aliases, deep immutability, ordered ownership, prior versus most recent decision, null intent, later mutation and retry. Inspect the 155 + 2.1 runner boundary, retained time and preflight false positives. Use software-only negative controls. Distinguish existing faults from new regressions. |
| #3 | Confirm field state, reserve and event causes are authoritative. Compare silence, early, repeated and late rain. Verify prior snapshots and the 72-tick comparison remain intact. |
| #4 | Exercise all five powers, canceled, stale and invalid quotes, reserve and cooldown ordering, stone placement, healing, expired signs and rain migration. Verify the decision fix here independently of #2. |
| #5 | Vary inaccessible facts at fixed perception. Compare the full candidate catalog, scores and attribution. Check spatial boundaries, moving witnesses, zero quality and duplicate delivery. |
| #6 | Require a real conversation, evidence owned by the speaker, a distinct claim, listener-only knowledge, bounded spread, cooldowns and distortion replay. A witness who later hears a claim must retain both sources. |
| #7 | Check decision-to-execution ownership, occupied places, interrupted travel, cancellation, exactly-once relief, site membership and absence of duplicate social delivery. |
| #8 | Prove conservation of both water loads under contention, rain mid-trip, interrupted work and save/restart. Reproduce silence, rain at tick 20 and rain at 42 at the 66-tick harvest. Report actual surviving beds against the claimed 6, 12 and 8. Verify continued activity and actions after the old 72-tick endpoint. |
| #9 | Reproduce the worked fixture and a natural playthrough. Check individual recognition and devotion, public hypothesis versus hidden attribution, unrelated rumors, duplicate people, missing listener, exact thresholds, blocked site, interrupted attendance and retry. Verify the one-object rule, evidence, slow capped reserve grants and valid no-focus route. |

Render the integrated scene where possible using `godot --path game res://preview/sacred_focus.tscn`. Run seed 910003, rain on West Ridge at tick 20, and silence separately. Trace villager 7 telling 6 and verify whether the three distinct participants 6, 12 and 13 create object 105 at tick 56 through event 486. Inspect corroborating causes rather than accepting numeric coincidence. Check selection and explanation before and after reload. Test whether removing one actual condition prevents construction. Separate rendered, injected-touch and owner evidence.

## 4. Independently challenge the preliminary findings

Design your own counterexamples first, then consult [the preliminary evidence and runnable probes](EOD_PRs_1-9_Review_Probes.md) in this same documentation commit. For each finding state confirmed, disproved, qualified or unverified with a concrete reason.

1. **Release initialization.** Audit all side effects inside assertions in production paths. Compare debug startup and assertion-suppressed startup on disposable copies. If matching desktop release templates are already available, an isolated local desktop smoke is permitted. Do not build for a phone. A debug run with simulated removal is a proxy only. Establish first introduction and which later PRs compound the issue.
2. **Continuous saves.** Compare real saved file sizes at 56, 108, 300, 600, 1080 and 1800 ticks where supported. Check both #8 and #9 and at least one silence control. Compare the canonical written envelope with the 2 MB warning and 5 MB hard budget. Investigate whether time, events or retained frames drive the excess. Use a real reload, continuation and last-good-slot test. Treat batched simulated ticks separately from device time. Do not change retention policy, raise limits or optimize.
3. **Allocation boundary.** Call the exposed allocator on an awakened session. Prove whether one accepted call can make a valid session unsaveable or unable to advance. Establish caller reachability, legacy behavior and the narrowest safe contract. Do not describe fault injection as a player action.
4. **Mobile decision mismatch.** At tick 132 give actor 6 only the food opportunity. At the next decision stage retain the eating event but substitute the prior idle intent or null. Compare the clean case, validation, publication, previous-world identity, next event ID and state through tick 156. Check the bridge, #2 and the separately corrected gameplay implementation with appropriate harnesses.

Find further issues outside these hypotheses. Check cross-profile migration, malformed data, partial publication, renderer independence and long-lived state. Record any new or weakened tests and unsubstantiated acceptance claims. Do not treat suggested tuning as frozen rules.

## 5. Return an actionable audit

Start with blockers in player-impact order. For each include severity, affected commits, first bad revision if known, exact file and line, a short reproducible test, expected and observed results, confidence, narrow correction and acceptance retest. Distinguish existing defects, new defects and deferred work.

- Return a nine-row PR disposition table with current SHA, actual target, observed tests, unresolved risk and recommendation. Use HOLD, CORRECT, SUPERSEDED CANDIDATE or READY FOR REVIEW. Do not equate a clean diff with approval.
- Give a separate integration recommendation for the two branch families, including unique changes that must be preserved, the preview-to-main gap and a safe order for later review. Account for stacked bases when comparing squash or rebase options. Do not execute any integration.
- Score Logic, Compatibility, Endurance, Meaning, Experience, Scope and Explainability as PASS, FAIL or PENDING with evidence. Identify owner and hardware evidence still needed. Give separate decisions on starting 1E.1, accepting 1D, integrating gameplay into main and closing 1A.4.
- Return an audit Markdown report, minimal reproduction scripts, exact commands, compact logs, SHA inventory and any rendered evidence. Include one bounded Codex correction prompt for each confirmed blocker. Record all unavailable evidence and stop. Do not repair the implementation or start another checkpoint.
