# 1E.1a · Verify every Fast endpoint on draft #14

## Chief disposition · 28 December 2026

The independent audit at `b6a390bb585c551bb358aa936acfbbdf5c87a72f` found no gameplay, simulation or data-loss defect. Its fresh 4.7.2 runs confirmed the five powers, shared Focus checkpoint recovery, 1,367 targeted and 5,177 gameplay checks, the tick-1800 rain route and the archived Fast endpoint. The separate benchmark retains its one documented launcher failure. V1 is a medium-severity defect in verification. The submitted tick-108 result remains valid. Keep #14 a draft.

[Desktop play can proceed now](Owner_Play_1E_1.md) in an isolated project. Keep 1E.2 queued until the correction and first-play observations are reviewed. 1D owner acceptance remains separate. Keep the speed buttons during saves, return from background during aim, small-screen cards and how much belief detail to expose as play questions. No policy changes in this assignment.

## Assignment for Codex

Fetch mplepera-ai/EOD and verify draft [#14](https://github.com/mplepera-ai/EOD/pull/14) before writing. Work in an isolated checkout. Preserve local changes and personal saves.

| Role | Expected value |
|---|---|
| Head | `gameplay/1e1-touch-discovery-port` at `b6a390bb585c551bb358aa936acfbbdf5c87a72f` |
| Base | `fix/1d3-3a-scenario-checkpoints` at `78be78bef9000a1a8fa5826aa676a671aeaab4b8` |
| Game tree | `32b0137d23c7d52090cba3532c9d4fb5e7e5d43c` |
| Engine | `4.7.2.stable.official.ed1daf0bf`, Linux, assertions enabled |

If the head moved, inspect the intervening diff and report whether the finding still applies. Do not overwrite new work or publish a change against an unreviewed head.

Read the [original review](Review_1E_1.md), [checker](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/check.py#L119-L121), [reference generator](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/reference.gd), [driver](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/live.gd), [runner](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/run.sh) and [verification record](https://github.com/mplepera-ai/EOD/blob/b6a390bb585c551bb358aa936acfbbdf5c87a72f/notes/1e-1/verification.md). Reproduce the original false pass on a scratch copy first.

### Required change

Limit the correction to `notes/1e-1/check.py`, `notes/1e-1/reference.gd`, dedicated regression tests and a short verification record under `notes/1e-1/`. Leave archived evidence immutable. No changes to game/, live.gd, clock, frame cap, timing, UI, storage, benchmark, fixtures or previously reviewed commits. Leave H1 for separate review. Do not move the tick-20 rain cast to a different tick to obtain a pass.

1. Reject missing or duplicate Fast ROUTE and END records, malformed fields and absent frame records with specific errors. Bind the one ROUTE tick to END and the final F row's committed tick. Preserve existing frame, debt, deadline, exit and status checks.
2. The live driver aims for 108 and can commit four ticks in a frame. Generate deterministic **silence** references for 108, 109, 110 and 111 in the independent pinned parent. Keep the rain and silence trajectories distinct. Both have 68 and 108 rows. Never key the combined set by tick alone. Do not derive references from the measured Fast log.
3. Compare the entire single ROUTE row for the actual endpoint, including event count, ledger, RNG, spell and authority. Fail clearly and exit nonzero before PORT_VERIFIED for any missing, duplicate or mismatched expectation. Never silently skip an endpoint, force exactly 108, use the nearest reference or clamp the clock.
4. Preserve the original nine reference rows and all uses in Meaning and captured routes. The archived evidence includes silence at 108 only for the Fast target. It must still verify at 108. For any later endpoint without its matching reference, explicitly fail as unverified. Fresh reference generation must cover all four ticks. Keep logs from new runs separate.

### Evidence behind the decision

Claude reproduced valid live overshoots to 109 and 110 on 4.7.2. The checker also accepted incorrect digests and duplicates off tick 108. I repeated the original three controls, including the false pass for ROUTE 109 with 671 events and END 108. In a supplemental headless 4.8 stable run on a scratch copy of the reconstructed parent, extending only the silence marks preserved all nine archived reference rows exactly. All four final ticks have 670 events and the same ledger digest but different authority digests.

| Tick | Supplemental authority prefix |
|---|---|
| 108 | `f19f87e4618a00cf` |
| 109 | `2bafc0ac2ad29f1f` |
| 110 | `d44d7115e9c6e39e` |
| 111 | `f75d89811f47b406` |

These prefixes are diagnostic hints only. Generate fresh whole rows on the pinned engine.

### Tests and handoff

- Run the real checker as a subprocess on isolated evidence copies. Require the correct exit code and terminal marker, and a meaningful cause on failure. Include the original three controls. Exercise correct 108–111, changed authority alone at each endpoint, wrong event count, rain substituted for silence, missing/duplicate/malformed ROUTE, inconsistent END or F, relabelled 108, and missing or duplicate matching reference. Include a correct 109 row beside END and F at 108. Never accept an incidental IndexError as a passing negative control.
- Capture at least one genuine 109–111 endpoint on the pinned engine using a disposable timing probe or controlled host stall. Keep the production driver unchanged. Compare against the independently generated parent row, then change only its digest and require refusal. Label synthetic fixtures separately. If unavailable, keep this item open.
- From a clean checkout run the archived checker and compare its output with the original check.txt. Then run the existing full verification on an isolated Linux Vulkan display with a new output path.

```sh
godot --version
python3 notes/1e-1/check.py
bash notes/1e-1/run.sh "$(mktemp -d)/verification"
```

- Confirm both D1 runs, focused and historical counts, sole expected benchmark failure, routes, restarts, horizon, the live Fast endpoint and the 1× tick-1800 reference. Distinguish fresh results from rechecking stored logs. Record any missing execution or first divergence.
- Review the final diff and verify the unchanged game tree and archived evidence. On success append the verification-only commit to the existing draft #14 branch by normal fast-forward push. Verify the remote head and draft status. Return the pin, changed paths, commands, positive and negative controls, timing evidence and known limitations. Keep #10, all other PRs and main unchanged. No merge, hardware work, optimization or 1E.2. Stop for independent verification.
