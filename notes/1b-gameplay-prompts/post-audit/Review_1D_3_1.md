# First Miracle · 1D.3.1 handoff review

**Use [PR #11](https://github.com/mplepera-ai/EOD/pull/11) at `ef043c4837d6691943a49830da3863d1de4d2e33` as the software parent for [1D.3.2](Codex_1D_3_2.md).** The C1/C2 corrections address the reported cases. No new blocker was found for starting C3 from this exact candidate. Keep the branch in draft. This recommendation is limited to the next corrective build.

## What was checked

- #11 is five commits ahead of #9 at `71b7832bd48e8c072a1bbeeb8b7012a705fe6078`. The comparison from the reported clean-source test commit `05b7bcf7b65d0029e19996041c309cb42e1dfdb2` to delivery contains no game changes. Reviewed the runtime changes, revised obstruction regression, paired evidence and relevant test receipts.
- Independent reruns used Godot 4.8.stable.official.6b1d9928d in an isolated reconstruction. 152 fetched paths were checked against the GitHub blobs, including the scripts, scenes and fixtures used. All eleven focused suites completed with 1,367 checks, zero failures and no logged warnings or errors.
- Ran the added startup, failure, allocator, cards and placement scripts from notes/1d3-1. Ran the assertion lint, then the archived assertion stripper on a disposable copy and compared startup output byte for byte. Eight profiles matched. Focus retained 40 villagers, 18 sites, 43 presences and 3 objects. Forced stone-registration refusal returned no session and a clean retry succeeded.
- The allocator keeps ordinary allocation and refuses awakened allocation without consuming an identity. The card test separates villager 12’s direct sighting from the later report by 13 and preserves the cairn’s evidence. Inspection covers reload, missing links and an unrelated later memory. Reviewed the supplied rendered card and placement screenshots.
- The five service geometries passed 20 placement probes. The archived stone_table.gd route refused the second placement and preserved five meals for the affected household through tick 108, matching the control. The former table save loaded and the stone could be removed. Version 2 after an untagged prefix replayed correctly. The previous obstruction test is retained through an old fixture and an exact continuation digest.
- Against the saved tick-60 cards fixture, the archived forged_save.gd probe rejected all eight corruptions and loaded the unchanged control. The assertion-suppressed run is a proxy only.
- The [pinned-engine evidence](https://github.com/mplepera-ai/EOD/tree/ef043c4837d6691943a49830da3863d1de4d2e33/notes/1d3-1/evidence/after) reports 5,177 gameplay checks across 56 groups and five successful restart sets. The benchmark reported one documented launcher failure. Those 4.7.2 results were inspected, not independently rerun here. No platform export, real device test or owner play was performed.

## Conditions for C3

1. Preserve the new C1/C2 tests. Use #11 as the comparison oracle. A valid new Move in service profiles has a placement version and can legitimately differ from #9. Retain legacy load, removal, reload and downgrade rejection. An older binary may not read a new tagged save. Protect existing slots during rollback.
2. The timing and save findings remain open. Live advances and casts still reach full validation through WorldSession._commit_candidate. Limit work to the desktop continuity and lossless storage decision. Reproduce the parent timings and real file sizes before editing. A fast batched run cannot certify continuous 1× play.
3. Keep [PR #10](https://github.com/mplepera-ai/EOD/pull/10) at `e2d20e8817d31e60788e9af316e5213f9694d02d` unchanged. It is a five-file sibling based on #9. It does not contain #11. The static observations below are future integration checks, not a full review of the prototype.

## When the prototype is revisited

- [touch_discovery.gd lines 30–35](https://github.com/mplepera-ai/EOD/blob/e2d20e8817d31e60788e9af316e5213f9694d02d/game/preview/touch_discovery.gd#L30-L35) continues after super._ready() and immediately uses the HUD. Carry forward #11’s null-session guard before accessing any UI. Fault-inject a refusal and verify the scene exits initialization cleanly.
- [Line 445](https://github.com/mplepera-ai/EOD/blob/e2d20e8817d31e60788e9af316e5213f9694d02d/game/preview/touch_discovery.gd#L439-L448) uses only the first judgment line. Ensure the later report and its separate interpretation remain accessible, including narrow and large-text layouts. Check 6, 7, 12 and 13 plus the cairn before and after reload.
- Run protected-site rejection and a legal adjacent Move through both tap and drag. Recheck preview, confirm, cancel and reserve. Keep the current prototype intact and use a new integration branch only after the corrected gameplay review and owner decision.

Formal 1D acceptance, main integration, 1A.4 and device qualification remain open. The mobile correction is independent.
