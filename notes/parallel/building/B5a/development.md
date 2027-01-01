# B5a development record

The starting branch contained the [B5 handoff](https://github.com/mplepera-ai/EOD/blob/207a43f6226d5f2e9fb63720731d258ec6379e28/notes/parallel/building/HANDOFF.md) above its tested code. The previous game tree and the handoff game tree matched. The B5 and B4a manifests were checked in their respective archives. All changes to the worksite in this correction are listed in the [code diff](https://github.com/mplepera-ai/EOD/compare/207a43f6226d5f2e9fb63720731d258ec6379e28...d052bbf554dd19ab0c156d2d9ced28a2f634bcc3).

## Reproduction and changes

| Area | Observation | Response |
| --- | --- | --- |
| Input | A simulated touch press generated a mouse event on device −1 and a native touch on device 0 in the same frame. The prior direct viewport check skipped the first event. | Ignore the duplicate emulated mouse event inside temple playback. Verify that the first tap holds both cargo and playback position, and the second permits movement. |
| Labor | The first divergent field was the list of temple holds in Home first event 14. The project had already charged a unit when the code read the available village budget. The village debit came later. | Spend one unit at both levels together on the tentative copy. The existing balance check, event validation, commit and replay rules remain in force. Installation, repair and teardown use the same operation. |
| Explanations | Identical paid stages can lead to different commands. The old display inferred another pickup from installed timber and an active inspection from a secured roof. | Pass the pending action from playback. Only mention another trip when a collection action and material cost remain. Distinguish the cottage's move-in step and the hall's inspection hold. |

The independent probes caught the hold discrepancy, doubled press and misleading captions. New negative checks against the unmodified B5 game produced [six feedback failures](feedback-before.txt) and four default-touch failures per size. An initial development version of the feedback test ran 119 checks. It was extended to check collection wording on every intervening transition, then rerun on each version. The final count is 271. Two checks deliberately look at the same first receipt from different directions, through the payment and the restored view.

## Environment and publication

A first display wrapper reloaded its shell settings after starting Xvfb, replacing the private display address. Godot exited before loading the scene. [Setup log](first-display.txt). The wrapper was corrected to retain the display given by Xvfb. Both complete matrices were run from the start. This startup error is excluded from gameplay counts.

The command-line Git transport could read the repository but had no write credential. The GitHub connection created the code commit from the exact tested tree. The local test commit `5f3b93022d7ec51ac2af7f85bf026403a355d325` and GitHub commit `d052bbf554dd19ab0c156d2d9ced28a2f634bcc3` have the same parent and root tree `3b4539d725841f402588cbc1b825e71a6572f704`. Fetching the GitHub object and comparing the two commits produced an empty diff. See [pins](pins.txt). The GitHub commit is the reproducible code pin. The handoff is a separate documentation commit.

The first diagnostic wrapper also tried to print a baseline withdrawal log under its earlier scratch label after the comparisons had already completed. The display command failed. The two actual withdrawal logs were checked again against B4a, the control was compared against B5 and the two complete directories were compared again. All matched. The verification script uses the original B5 control block and a separate output directory for the B4a comparison.
