# B-CANCEL-01 · Keep withdrawn sites closed and continue work

[Tests](https://github.com/mplepera-ai/EOD/commit/f4b730263d62e100dc1d298f0262c30a7e55e337) · [One-line correction](https://github.com/mplepera-ai/EOD/commit/9e00f343868e77358dc1ae060e354ff40bf7b474) · [Reproduce](reproduce.md) · [Separate carrying control](B-SCRIPT-01.md)

## First divergence

I ran the [reviewer's minimal probe](https://github.com/mplepera-ai/EOD/blob/1527d5742a5d2b94761619826c233612c98bac5c/notes/1b-gameplay-prompts/parallel/review-G5-V5-B4-R5.md#b-cancel-01--medium--canceling-an-unreserved-proposal-stalls-the-worker-policy) on the untouched B4 game before editing. Start `Crew.start(source, "six")`. Apply one policy command for the home case or three for the shed case. Cancel that proposal before its reservation. Ask for the next order twice on both the live run and a detached restore.

| Withdrawn site | First state after withdrawal | B4 requests twice | Corrected first two orders | Other project finishes |
| --- | --- | --- | --- | --- |
| 501, cottage | Revision 2 | Reserve 501 | Propose 502, reserve 502 | Tick 38, storage for three |
| 502, shed | Revision 4 | Reserve 502 | Claim 501, pick up | Tick 28, shelter for one |

Each [failed reservation](minimal-before.txt) returned `existing_site` and left the fingerprint unchanged. The cottage case stayed at `685922bc9adef47558293476445ef298d2ee47159f56408b545ea8536946c3be`. In the [shed case](diverge-before.txt) the yard held all six pieces, the cottage was eligible and `choice` returned 501. No one started building it. The state stayed at `f954b23ee45757fa8a4935a816cdbbc7b3f0fa0c54bf148e241705701f84968b`. At that same fingerprint the [corrected worker](diverge-after.txt) claims the logs for 501 in receipt 5 and collects the first load in receipt 6.

Withdrawal leaves a proposal’s index at −1 if it had no reservation. [The worker](https://github.com/mplepera-ai/EOD/blob/9e00f343868e77358dc1ae060e354ff40bf7b474/game/prototypes/eod_build/building_workers.gd) now skips a cancelled project before checking its index. [The transaction guard](https://github.com/mplepera-ai/EOD/blob/9e00f343868e77358dc1ae060e354ff40bf7b474/game/prototypes/eod_build/building_run.gd) still rejects an explicit reservation. The [same minimal probe](minimal-after.txt) now progresses on both paths. The reviewer's extended probe went from [eight completions](extended-before.txt) to [sixteen](extended-after.txt).

## Withdrawal tests

| Revision | Other project complete | Injected branches stopped | Checks | Failures | Exit |
| --- | ---: | ---: | ---: | ---: | ---: |
| [B4 with tests](before-withdrawal.txt) | 8/16 | 58/68 | 21,731 | 44 | 1 |
| [Reservation fix alone](first-withdrawal.txt) | 16/16 | 68/68 | 26,749 | 0 | 0 |
| [Both corrections](after-withdrawal.txt) | 16/16 | 68/68 | 26,749 | 0 | 0 |

The matrix crosses both sites, six ready or one incoming, withdrawal before or after reservation, and live or restored continuation. All eight pre-reservation cases stalled on B4. Both corrected transcripts match byte for byte. In each case the other building provides its service, the withdrawn site uses zero timber and labor, and the next command is empty. Paired views, fingerprints and complete histories agree.

- With both sites withdrawn, each supply and reservation variant ends with six free logs, no plots, paths or labor, and no further work. Worker 201 unloads the late log `302-3` into the shared yard once, even if the delivery references withdrawn 501.
- Stale and future revisions, unknown site, wrong worker and a second unload fail without changing state. A direct reservation, repeat proposal and claim on the closed site return `existing_site`, `existing_proposal` and `cancelled`. Replaying a committed cancellation returns its original receipt, including after restore.
- Each successful transition accounts for `301-1` through `301-3` and `302-1` through `302-3` exactly once across incoming, yard, cargo, staged, installed, stored and lost pieces. Claimed IDs must be present at their source. Checks also cover cargo capacity, release after salvage and one sequential receipt per tick.

## All five histories

The sweep attempts cancellation on both sites at every state from initial through stop. Each accepted command has a live and a restored continuation, with a limit of 300 further orders per path. A refusal by the policy fails immediately after a diagnostic retry. A normal stop requires no pending work, incoming load, cargo or eligible choice. An explicit pause must have an active job. The next command must remain empty.

| History | States | Requests | Accepted | Injected alternatives |
| --- | ---: | ---: | ---: | ---: |
| Six ready | 29 | 58 | 14 | 14 |
| One late | 40 | 80 | 14 | 14 |
| Partial | 13 | 26 | 10 | 10 |
| Cancel | 44 | 88 | 15 | 14 |
| Repair | 43 | 86 | 16 | 16 |
| Total | 169 | 338 | 69 | 68 |

The other 269 direct requests were refused without changing the fingerprint. One of the 69 accepted commands is the normal home cancellation at tick 11 of `cancel`. It runs and restores separately in the sweep. On B4, both pre-reservation gaps stalled in every history, ten branches in total. On B4a all 68 injected alternatives stop, 58 at a terminal state and ten at an explicit pause. The [move at tick 11](B-SCRIPT-01.md) is a separate experiment.

Matthew permits a future **new** proposal with fresh evidence and consent. B4a keeps the withdrawn proposal closed. It adds no new proposal lifecycle.
