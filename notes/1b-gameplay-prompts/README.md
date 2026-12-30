# Echoes of Divinity · First Miracle Codex queue

**[Six-session roadmap and restart prompts](parallel/README.md)** · [Shared example and file ownership](parallel/contracts.md) · [Integration checklist](parallel/integration.md)

The recovered 1E.2 work is integrated on `develop` at `7156d5c8ac0216bc169156a94a5b321b247c61db`. The next correction is [1E.2a](post-audit/Codex_1E_2a_Villager_Explanations.md). If it is already running, keep it in the same session. The parallel briefs are plans for separate dispatches.

[Session 6 · Miracles](parallel/06-miracles.md) · [Milestone review](parallel/review-G5-V5-B4-R5.md) · [Claude audit prompt](parallel/Claude_G5_V5_B4_R5.md)

## Historical recovery instructions

The 1E.2 recovery below is complete. Keep these instructions for provenance. Do not restart that job.

**Archived work — [Resume 1E.2 on draft #16](post-audit/Resume_1E_2_PR16.md)**. Corrected household-offer and historical-decision work was reported locally. Verification and publication were interrupted. Compare the [published head](https://github.com/mplepera-ai/EOD/pull/16) against the recovered source before relying on the existing evidence. Use the [corrected assignment](post-audit/Codex_1E_2_Village_Why.md).

### Archived Codex dispatch in the original work session

```text
Resume the existing mplepera-ai/EOD draft #16. Preserve all local edits, test outputs and checkpoints before changing anything. Fetch origin and follow this recovery handoff.
git show origin/docs/1b-gameplay-prompts:notes/1b-gameplay-prompts/post-audit/Resume_1E_2_PR16.md
Finish the corrected 1E.2 verification and packaging. Push to the existing draft only after verification. No merge or later-phase work.
```

| Stage | Record | Disposition |
|---|---|---|
| 1D.3.1 | [C1/C2](post-audit/Codex_1D_3_1.md) | #11 gameplay reference |
| 1D.3.2 | [C3 review](post-audit/Review_1D_3_2.md) | #12 continuous play and storage carried forward |
| 1D.3.3 | [#13 review](post-audit/Review_1D_3_3.md) and [audit brief](post-audit/Claude_1D_3_3.md) | Clock verified. D1 was present on this head. |
| 1D.3.3a | [Verified correction](post-audit/Review_1D_3_3a.md) | D1 closed on the corrected head. 1D owner acceptance pending. |
| 1E.1 | [Port assignment](post-audit/Codex_1E_1_Port.md) · [Review](post-audit/Review_1E_1.md) | [Independent audit assignment](post-audit/Claude_1E_1.md) completed. Owner feedback recorded. Preserve #10. |
| 1E.1a | [V1 correction](post-audit/Codex_1E_1a_V1.md) · [Chief verification](post-audit/Review_1E_1a.md) | Fast checker verified. See the review for engine and evidence limits. |
| 1E.1b | [Village Life](post-audit/Codex_1E_1b_Village_Life.md) · [Review](post-audit/Review_1E_1b.md) | Independent audit complete. Owner play pending. Keep #15 in draft. |
| Separate line | [A6.2.1](post-audit/Codex_A6_2_1.md) | PR #2 decision validation, independent of gameplay |

Keep drafts unmerged. [Owner play of 1D.3.3a](post-audit/Owner_Play_1D_3_3a.md) and acceptance of 1D remain separate from this interface review. Hardware and optimization are deferred. Use the new 1E.2 handoff. The original #10 starting point is superseded.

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
| 1E.1 | [Current port](post-audit/Codex_1E_1_Port.md) · [Original brief](EOD_1E1_touch_discovery_Codex_Prompt.md) | Find trouble, inspect a villager and try or decline a miracle without a mandatory tutorial. |
| 1E.2 | [Village Life handoff](post-audit/Codex_1E_2_Village_Why.md) · [Original outline](EOD_1E2_why_history_Codex_Prompt.md) | Trace a choice or a changing belief through the villager’s own evidence. |
| 1E.3 | [Save, Resume and integration](EOD_1E3_save_resume_Codex_Prompt.md) | Close the game and return to the right world, even after an interrupted save. |
| 1F.1 | [Software hardening](EOD_1F1_software_hardening_Codex_Prompt.md) | Reproduce the complete slice from a clean checkout and repair demonstrated software defects. |
| 1F.2 | [Device qualification and optimization](EOD_1F2_device_qualification_Codex_Prompt.md) | **HOLD.** Measure the full game on physical devices, then fix measured bottlenecks and retest. |
| 1F.3 | [Final review and baseline package](EOD_1F3_baseline_package_Codex_Prompt.md) | Assemble reproducible evidence and a freeze recommendation for one exact candidate. |

## Review path

Use the [independent review prompt](EOD_Independent_Review_Prompt.md) with the checkpoint ID and draft PR. Send confirmed defects back with the [correction prompt](EOD_Correction_Prompt.md), then review the new SHA. Keep source, tests, evidence and dispositions tied to the same candidate. Record actual owner feedback for rendered milestones, especially 1D, 1E and 1F.

The owner prioritized gameplay and deferred phone testing and optimization. Use the verified correction as the development parent. Keep 1D owner approval separate from development. Mobile 1A.4, deferred platform evidence and other outstanding gates stay open. Preserve the existing benchmark configuration. Do not use branch progress as a substitute for formal acceptance under Documents 61, 73 and 74.

**1F.2** is reserved for later device and performance work. **1F.3** can prepare a preliminary HOLD report before that evidence is available. A final recommendation needs the actual reference-device runs, independent reviews and owner play. No prompt authorizes an automatic merge, freeze, tag, release or Phase 2.
