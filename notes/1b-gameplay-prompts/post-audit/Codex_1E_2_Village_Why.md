# Echoes of Divinity · 1E.2 · Why Villagers Act and Believe

## Player outcome

Build a playable, read-only investigation feature on Village Life. A player taps a villager and can answer three questions in their own words.

- What is this person doing, and why did they choose it?
- What did they see or hear, and why might they doubt a miracle?
- Who else was affected by this person's choice?

Start with a mundane consequence. Let the player follow a prepared place at the table to the neighbor who used it. Then let the same interaction reveal how a report of rain becomes one person's tentative belief. Preserve surprises and uncertainty. No omniscient answers or prewritten conclusions.

## 1. Baseline, scope and branch

Work in mplepera-ai/EOD. Fetch origin, read applicable AGENTS.md instructions, check status and use a clean isolated worktree with separate user data. This assignment supersedes the starting point in the [old 1E.2 outline](../EOD_1E2_why_history_Codex_Prompt.md). The held #10 prototype and the original Touch and Discovery scene lack the Village Life rules.

| Item | Pin or instruction |
|---|---|
| Village Life | [Draft #15](https://github.com/mplepera-ai/EOD/pull/15) · `gameplay/1e1b-village-life` at `76e07b073d5c47e57dbcc759085ce8253df879a3` |
| Reported game tree | `7ebca052deb3835f34657608954c08f0b967d248` |
| Ancestor | #14 `e9fa6552f42b059f3483ce630908e9f852abb69b` |
| Branch | `gameplay/1e2-why-history` from the reviewed Village Life candidate |
| Scene | Extend `res://preview/village_life.tscn` with the existing village scenario and development slot |
| Engine | Official `4.7.2.stable.official.ed1daf0bf` with assertions and Mobile renderer |
| Delivery | `notes/1e-2/` and one separate draft PR |

Read [the review handoff](Review_1E_1b.md), [owner observations](Owner_Observations_1E_1.md) and any subsequent #15 audit or owner notes. The assignment can be prepared alongside review. Before dispatch, review any reported blockers. A confirmed simulation, evidence, or save-integrity fault affecting this work requires a verified correction before relying on it. Keep any correction on its own branch. If #15 advances, inspect the delta and verify a corrected or integrated successor. Record the exact chosen parent and rationale. Preserve unrelated local work and never fall back to an older branch.

Read Village Life rules, changes, verification, reproduction and the existing 1E.1a and D1 checks. Consult the Phase 1 Rev A baseline in docs/design on main, particularly 61–63, 65, 67–70 and 72–75, the applicable Phase 0/0B contracts and continuous-play ADRs. Respect current utility, story, observation, checkpoint and save contracts.

## 2. Trace the existing evidence before building

Inspect `game/presentation/read_models/inspection_view_builder.gd`, `game/preview/{village_life,touch_discovery}.gd`, the discovery HUD and pointer, existing coordinator snapshots, daily life, field response, utility decisions, local readings, story exchange and sacred focus. Trace one table-setting job, one interrupted water trip, one eyewitness, one listener and one uninformed person from record to displayed card. Document which links are actually accessible before writing UI.

Permit the smallest changes to detached read models, read-only session queries, presentation, input, tests and evidence. No new simulation, clock, RNG, authoritative fields, action scoring, belief formulas, dialogue generation, save format, slot, archive, retained event or background service. Keep the original gameplay fixtures, harnesses, scene launcher and supporting logs intact. If evidence is unavailable, say what is unknown. Document any truly necessary future data change separately.

## 3. Build one coherent inspection interaction

**Opening card.** Keep the island visible. Retain the existing selection indicator and recognizable person. Show the current activity, a concise reason where supported and a small number of actions. Offer **Why?** for a decision and **Beliefs** for the villager's understanding. Keep household, condition and current need cues accessible. Use the existing palette, fonts, spacing, short text and icon language. Prevent the panel from covering the selected person or primary controls. Keep Next for crowds, More for pagination and Close.

**Why this action?** Show the decision-time reason, then the progress and consequence. Distinguish chosen, travelling, arrived, completed, returned, interrupted, blocked, waiting and free. Explain hunger, fatigue, a full table, a competing claim, local evidence or a partner only when supported. Use the original recorded decision and eligibility. If a real alternative was feasible, let the player see what mattered. Never rescore using present needs, infer a trait from the outcome, invent a rejected choice or tell a player a future result. Explain waiting honestly even if the record contains no cause.

**Who benefited?** Connect a prepared place to the later diner only after actual consumption. Prior to consumption, communicate that the place is available. No assigned future beneficiary. Distinguish carrying water, successful delivery and cancellation. Open related public evidence in one deliberate step, with Back returning to the original selection, page and camera context.

**Why this belief?** Put the observer's evidence first. Separate direct sight, a report with its known speaker, a personal interpretation and a retained belief. A person can have a memory while lacking a settled belief. Keep a possible keeper, natural explanation, uncertainty and lack of information distinct. Offer separate readable details for recognition, trust, devotion, reverence, fear and dependence toward the correct subject. Use existing values and recorded updates. Avoid fake precision, turning basis points into a probability of divinity, or reducing six dimensions to a single faith score. Optional numeric detail must be clearly labelled and secondary.

**Follow the story.** Use bounded history pages with simple language and a sensible return path. Keep separate accounts when someone both saw and later heard about an event. An actual story exchange has a source and recipient. An ordinary neighbor visit cannot become testimony. A listener knows only what they received. Opening another villager as the player is a clear change of viewpoint. Do not reveal a hidden origin by following a parent link, display private thoughts in a public object card, or treat an unobserved power as known. Handle gaps, expired memories, conflicting accounts, repeated names and unavailable targets safely.

**Sacred focus.** Let the player inspect an existing cairn and follow public participation from decision through arrival and construction. Support a world without a cairn. Do not forecast a threshold, guarantee worship or assume everyone agrees. Do not expose debug IDs, raw event JSON or developer traces in ordinary play.

## 4. Prove it with actual Village Life cases

Use these observations from [the delivery record](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/verification.md) as regression fixtures. Reproduce them from production data. These IDs belong in tests and the traceability report only.

| Route | Expected distinction |
|---|---|
| Quiet opening | Villager 6 prepares a place under decision 46 and event 86 at tick 7. Villager 13 uses it at tick 20 in event 184. Before consumption, no UI prediction. Afterward, show who benefited without claiming that setting the table fed its preparer. |
| Quiet water trip | Villager 15's decision 211 leads to pickup 263 and delivery 291. Compare intervention at tick 25 and 29. Show whether water was picked up and why work stopped, without crediting unused water. |
| Conversation | Distinguish the meeting between 7 and 8 from the real rain report from 7 to 6. Claim only facts supported by each route. |
| West Ridge Rain at 20, inspect at 56 | 7 remains unsure with no settled belief. Listener 6 considers the keeper possible. Witnesses 11 and 14 have direct evidence. 39 has no story. Show why someone who heard a report can interpret it differently from its source. |
| Two casts, West at 29 and East at 42 | Follow the actual alternative interpretation for 7. A second miracle must not automatically convert anyone. |
| Sacred site | The Village Life fixture has event 511, cairn 104 and participants 6, 11 and 14. Preserve the older Focus fixture separately with event 486, cairn 105 and participants 6, 12 and 13. Resolve all identities dynamically. |

## 5. Engineering boundaries

- Read only from a consistent completed revision. Use a small detached projection keyed by stable entity, subject, event and revision. Preserve strict integer identity checks. Keep references read-only. Reuse existing validated query paths. No full-ledger scan every frame or every villager. Bound navigation depth, detect cycles, cap rendered text, and invalidate cached data on replacement, Replay or new session even at the same tick.
- Keep current status live and clearly label historical explanations when the decision has changed. Do not switch the person or original reason silently mid-read. Handle an obsolete target without selecting a recycled proxy. Keep the player in control of Pause, 1× and 4×. Reading must never lose time credit, spend reserve, cancel a power invisibly or cast through a panel.
- Support mouse and touch, Escape and Back, actual queued input, long text, 48×48 minimum action targets, both text sizes, reduced motion and safe insets. Test 640×360, 832×468, 1280×720, a wide inset and tablet. Exercise dense groups, camera movement, target selection, repeated taps, focus loss, replay confirmation, held previews and progress notices. Preserve checkpoint locks. No stale history after F8.
- Storage is already tight. The parent measured 14,736,911 decoded bytes at tick 1800 on Rain and refused at 2160. Store no inspection history, indexes, UI preferences or explanations in the world. Require equal decoded size and identical canonical authority at matched inputs. Leave longer-history storage and player Resume to 1E.3.

## 6. Verification

1. Add focused tests for source ownership, attribution, gaps, conflicting accounts, duplicate names, cycles, malformed IDs, missing anchors, changed needs, closed tasks, absent alternatives, resource cancellation and data isolation. Alter hidden facts in disposable read views. For the same permitted knowledge the player-facing text, controls, hints, links and accessibility labels must stay unchanged. Do not weaken persisted-data rejection.
2. Compare parent and candidate with matched commands, inspected and untouched, paused and running. Check whole authoritative state, event order, RNG, IDs, jobs, memories, belief values, reserve and continuations. Compare at least 0, 7, 20, 24, 28, 34, 56, 108, 300, 600 and 1800. Vary camera, page order and text settings. Separate intentional new presentation output from unchanged authority. Preserve old golden fixtures. Provide a traceability table for every new explanatory claim.
3. Follow [the #15 reproduction plan](https://github.com/mplepera-ai/EOD/blob/76e07b073d5c47e57dbcc759085ce8253df879a3/notes/1e-1b/reproduce.md) and the inherited V1 controls. Reproduce the 258 Village Life checks, 1,367 targeted and 5,179 gameplay checks plus new coverage. Explain any drift. Permit only the documented launcher failure in the separate benchmark run. Verify all 26 writer/reader pairs plus continuations, D1 foreign-primary recovery, refusal, readback, faults, forged saves and the legacy storage boundary. Check the Village Life size samples and a refusal preserving both the last save and live world. Run with isolated homes, timeouts, exit statuses, terminal markers and log checks.
4. Run live desktop 1× for 30 minutes and Fast with repeated inspection. Distinguish elapsed, admitted, committed and drawn time. Report page latency and long frame gaps with the panel open and closed. Verify the exact Fast endpoint against the correct reference. No optimization campaign, hardware qualification or inferred mobile results.
5. Supply actual screenshots and a short uncut walkthrough of the table, water, conflicting interpretations, no knowledge, public cairn history, narrow screen and Back navigation. Clearly label offline or synthetic captures. Include a Windows F6 guide. Ask an unbriefed player how someone came to believe something and who benefited from a neighbor's work. Record answers separately from developer interpretations or mark human play pending.

## 7. Delivery and stop

Supply exact source and game tree pins, changed files and reasons, commands and raw evidence, an honest list of unknowns, a playable project and an independent review prompt. Assess Logic, Compatibility, Endurance, Meaning, Experience, Scope and Explainability separately. Do not call an unrun test a pass.

Push only `gameplay/1e2-why-history` and open a draft PR against `gameplay/1e1b-village-life` while #15 is open, or the verified integrated successor. No existing PR edits, direct pushes to main or develop, merge, phase acceptance, device work, hardware tuning or 1E.3 implementation. Stop for independent review and owner play.
