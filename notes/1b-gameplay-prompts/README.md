# Echoes of Divinity · First Miracle Codex queue

**Next gameplay assignment — [1C.1 · Local witnesses](EOD_1C1_local_witnesses_Codex_Prompt.md).** The starting candidate is [PR #4](https://github.com/mplepera-ai/EOD/pull/4) at [d44d862](https://github.com/mplepera-ai/EOD/commit/d44d8624b1fe76add592626ef09b6f63d56211e0). The letters follow Phase 1 Document 74. The decimal steps below are proposed separate implementation and review assignments. This packet adds no game code and accepts no phase.

## Start one assignment

Copy the following into Codex with access to the EOD repository. For subsequent assignments change only the filename to the one in the table. The instructions live on a documentation branch. The game starts from the parent named inside each prompt.

```text
Work in mplepera-ai/EOD. Fetch origin and read the full file with
git show origin/docs/1b-gameplay-prompts:notes/1b-gameplay-prompts/EOD_1C1_local_witnesses_Codex_Prompt.md
Carry out that one prompt through testing and a draft PR. Use its gameplay parent, not the documentation branch. Keep hardware testing and optimization deferred. Stop at the stated handoff. Do not merge.
```

Run one step at a time. Review the handoff SHA before advancing. The example above applies through 1F.1. For 1F.2 wait for explicit owner reactivation. For 1F.3 request a documentation-only assessment.

## Existing foundation

| Prompt | Handoff at packet creation |
| --- | --- |
| [1B.1 · Drought and rain](EOD_1B1_Drought_and_Rain_Codex_Prompt.md) | [PR #3](https://github.com/mplepera-ai/EOD/pull/3) · `6ea7be0aadc851f4d06e2be9144eeac5c71719e9` |
| [1B.2 · Five divine powers](EOD_1B2_Divine_Powers_Codex_Prompt.md) | [PR #4](https://github.com/mplepera-ai/EOD/pull/4) · `d44d8624b1fe76add592626ef09b6f63d56211e0` |

These are existing delivery candidates. Verify their current state before reuse. PR #4 reports a gameplay-specific fix for stale or empty intent. That does not establish a fix on the separate mobile PR #2. Do not merge that PR as a gameplay dependency.

## Remaining prompts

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

The owner requested gameplay before further phone testing and optimization. Use an isolated sequence of software candidates through **1F.1**. Mobile 1A.4, deferred platform evidence and other outstanding gates stay open. Preserve the existing benchmark configuration. Do not use branch progress as a substitute for formal acceptance under Documents 61, 73 and 74.

**1F.2** is reserved for later device and performance work. **1F.3** can prepare a preliminary HOLD report before that evidence is available. A final recommendation needs the actual reference-device runs, independent reviews and owner play. No prompt authorizes an automatic merge, freeze, tag, release or Phase 2.
