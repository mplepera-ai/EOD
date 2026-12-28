# Echoes of Divinity · First Miracle Codex queue

**PR #13 is on hold for independent review.** The clock met the 30-minute deadline. A supplemental test found a checkpoint recovery problem when a valid save belongs to another scenario. See the [1D.3.3 review](post-audit/Review_1D_3_3.md), [Claude audit assignment](post-audit/Claude_1D_3_3.md) and [owner play guide](post-audit/Owner_Play_1D_3_3.md). Keep owner play on disposable data and preserve [the 1E.1 prototype](https://github.com/mplepera-ai/EOD/pull/10).

## Next assignment · Independent audit

```text
Work in mplepera-ai/EOD. Fetch origin and execute the complete assignment below.
git show origin/docs/1b-gameplay-prompts:notes/1b-gameplay-prompts/post-audit/Claude_1D_3_3.md
Review PR #13 at 1474a1c7579f8d23de8eee382693fc6587644369. Include the linked nine-part re-audit and independently challenge scenario-specific save recovery. Return evidence and recommendations. Do not implement, merge, update any PR or begin 1E.
```

| Order | Assignment | Review status |
| --- | --- | --- |
| Reviewed | [C1/C2 · 1D.3.1](post-audit/Codex_1D_3_1.md) | PR #11 is the parent for C3 |
| Hold | [C3 · 1D.3.2](post-audit/Codex_1D_3_2.md) | [PR #12 review](post-audit/Review_1D_3_2.md) · Save size passes at 1800. Timing and waits remain open. |
| Hold | [1D.3.3](post-audit/Codex_1D_3_3.md) | [PR #13 review](post-audit/Review_1D_3_3.md) · Confirm scenario-specific recovery before acceptance. |
| Next | [Independent Claude audit](post-audit/Claude_1D_3_3.md) and [owner play](post-audit/Owner_Play_1D_3_3.md) | Record risks and play feedback before choosing the next build. |
| Separate line | [C4 · A6.2.1](post-audit/Codex_A6_2_1.md) | PR #2 decision validation, no gameplay dependency |
| Before resuming 1E | Independent re-audit and owner play | Confirm corrected evidence, including the desktop 30-minute route |

**Keep all thirteen drafts unmerged.** #1 is superseded. Preserve unique historical records. Keep the A6 review work separate from the gameplay stack. The existing `gameplay/1e1-touch-discovery` prototype at `e2d20e8817d31e60788e9af316e5213f9694d02d` is one unreviewed five-file commit on #9. Preserve it unchanged. After explicit resumption, port only its reviewed changes onto a new branch from the corrected parent. Retest the actual combined gameplay and UI. Keep 1E.2 and later assignments queued. The original assignments below remain reference documents.

The original [Claude report](post-audit/evidence/INDEPENDENT_AUDIT.md), [commands](post-audit/evidence/COMMANDS.md), [inventory](post-audit/evidence/SHA_INVENTORY.md), [probes](post-audit/evidence/probes/), logs and eight rendered captures are archived unchanged. Original ZIP SHA-256 `b3a629924f7434417ab23dabaf1a258523fd699e07da3e344b5865c80a95e350`. The report records recommendations at audit time. Use the new prompts for planned dispatch order and branch choices.

## Existing foundation

| Prompt | Handoff at packet creation |
| --- | --- |
| [1B.1 · Drought and rain](EOD_1B1_Drought_and_Rain_Codex_Prompt.md) | [PR #3](https://github.com/mplepera-ai/EOD/pull/3) · `6ea7be0aadc851f4d06e2be9144eeac5c71719e9` |
| [1B.2 · Five divine powers](EOD_1B2_Divine_Powers_Codex_Prompt.md) | [PR #4](https://github.com/mplepera-ai/EOD/pull/4) · `d44d8624b1fe76add592626ef09b6f63d56211e0` |

These are existing delivery candidates. Verify their current state before reuse. PR #4 reports a gameplay-specific fix for stale or empty intent. That does not establish a fix on the separate mobile PR #2. Do not merge that PR as a gameplay dependency.

## Original checkpoint prompts

| Step | Prompt | Player outcome or review decision |
| --- | --- | --- |
| 1C.1 | [Local witnesses](EOD_1C1_local_witnesses_Codex_Prompt.md) | See who actually noticed a miracle and why two witnesses can disagree. |
| 1C.2 | [Stories travel](EOD_1C2_stories_travel_Codex_Prompt.md) | Follow a report from one witness to a nearby listener while a third person remains unaware. |
| 1D.1 | [A working settlement](EOD_1D1_working_settlement_Codex_Prompt.md) | Watch villagers carry out daily tasks and move between real sites without orders. |
| 1D.2 | [Drought and silence](EOD_1D2_drought_silence_Codex_Prompt.md) | Let the village attempt its own rescue, then compare silence with early and late intervention. |
| 1D.3 | [Recognition and sacred focus](EOD_1D3_sacred_focus_Codex_Prompt.md) | See a small sacred place emerge when villagers’ individual histories support it. |
| 1E.1 | [Touch and discovery](EOD_1E1_touch_discovery_Codex_Prompt.md) | Find trouble, inspect a villager and try or decline a miracle without a mandatory tutorial. |
| 1E.2 | [Why villagers act and believe](EOD_1E2_why_history_Codex_Prompt.md) | Trace a choice or a changing belief through the villager’s own evidence. |
| 1E.3 | [Save, Resume and integration](EOD_1E3_save_resume_Codex_Prompt.md) | Close the game and return to the right world, even after an interrupted save. |
| 1F.1 | [Software hardening](EOD_1F1_software_hardening_Codex_Prompt.md) | Reproduce the complete slice from a clean checkout and repair demonstrated software defects. |
| 1F.2 | [Device qualification and optimization](EOD_1F2_device_qualification_Codex_Prompt.md) | **HOLD.** Measure the full game on physical devices, then fix measured bottlenecks and retest. |
| 1F.3 | [Final review and baseline package](EOD_1F3_baseline_package_Codex_Prompt.md) | Assemble reproducible evidence and a freeze recommendation for one exact candidate. |

## Review path

Use the [independent review prompt](EOD_Independent_Review_Prompt.md) with the checkpoint ID and draft PR. Send confirmed defects back with the [correction prompt](EOD_Correction_Prompt.md), then review the new SHA. Keep source, tests, evidence and dispositions tied to the same candidate. Record actual owner feedback for rendered milestones, especially 1D, 1E and 1F.

The owner prioritized gameplay and deferred phone testing and optimization. The current correction hold takes precedence over the original sequence. Mobile 1A.4, deferred platform evidence and other outstanding gates stay open. Preserve the existing benchmark configuration. Do not use branch progress as a substitute for formal acceptance under Documents 61, 73 and 74.

**1F.2** is reserved for later device and performance work. **1F.3** can prepare a preliminary HOLD report before that evidence is available. A final recommendation needs the actual reference-device runs, independent reviews and owner play. No prompt authorizes an automatic merge, freeze, tag, release or Phase 2.
