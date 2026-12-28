# Chief developer review · 1D.3.3a · 28 December 2026

**D1 is closed for the continuous F7/F8 path at `78be78bef9000a1a8fa5826aa676a671aeaab4b8`.** This is the technical parent for [1E.1 Touch and Discovery](Codex_1E_1_Port.md). Keep 1D acceptance and all integration with the owner. [Desktop play](Owner_Play_1D_3_3a.md) can proceed in parallel with 1E.1 development. No new 1D correction is required to begin that work.

## Evidence and decision

I checked the GitHub branch `fix/1d3-3a-scenario-checkpoints`, its [two-commit comparison](https://github.com/mplepera-ai/EOD/compare/1474a1c7579f8d23de8eee382693fc6587644369...78be78bef9000a1a8fa5826aa676a671aeaab4b8) against #13, and the four draft heads #10–13. The production delta is 26 additions and six deletions in the [checkpoint worker](https://github.com/mplepera-ai/EOD/blob/78be78bef9000a1a8fa5826aa676a671aeaab4b8/game/app/gameplay/checkpoint_job.gd) and [save service](https://github.com/mplepera-ai/EOD/blob/78be78bef9000a1a8fa5826aa676a671aeaab4b8/game/persistence/save_service.gd). The remaining files are tests and evidence. The branch had no PR at review time.

The owner supplied Claude's independent verification report. It records a clean detached run ending in `D1_VERIFIED 4.7.2.stable.official.ed1daf0bf`, direct fault tests and rendered key events. The decisive evidence is restoration of Focus 12 from backup with a valid Drought primary, continued play to 24, a correct replacement that preserves the Focus backup, and recovery from that backup after truncation. Both directions of scenario mismatch and failed publication were tested. Generic compatibility and the Rain scene also passed. The audit reports 1,367 focused checks, 5,177 gameplay checks, only the known benchmark launcher failure, 48/48 independent route comparisons and 25/25 restart comparisons.

These results are attributed to the supplied report. Its ZIP and raw logs were not available for independent package verification in this review. The [author's supplemental 4.8 evidence](https://github.com/mplepera-ai/EOD/blob/78be78bef9000a1a8fa5826aa676a671aeaab4b8/notes/1d3-3a/README.md) remains distinct. No claim of device qualification or owner play.

| Finding | Decision |
|---|---|
| N1 · Generic operations | Continuous user actions must use CheckpointJob. The [old slot probe](review-1d3-3/slot.gd) injects the failed rename through generic SaveService. Its rotation output describes that generic path after the fix. Use [scenario.gd](https://github.com/mplepera-ai/EOD/blob/78be78bef9000a1a8fa5826aa676a671aeaab4b8/notes/1d3-3a/scenario.gd) for the current worker path. Preserve the old evidence. |
| N2 · Scenario lists | Keep the new view on Focus. Cover Focus and Drought, rejected unknown profiles and generic compatibility. Revisit registration before adding another scenario. |
| N3 · Foreign primary cost | Preserve validation. Treat extra work on misplaced files as deferred. |
| N4 · Temporary candidate | A failed rename can leave a temporary file. Never publish it merely because it exists. Preserve retry and recovery behavior. |

The ~15–35 second late waits in the independent run, first-use pause, quit delay, native Windows replacement check, early size refusal, and long-session storage design remain open. Tick 4224 is a measured refusal for the scripted Focus rain route only. The 832×468 HUD overlap belongs in the new view's layout tests. Mobile work stays deferred.

## Transfer check · why the five files need adaptation

[PR #10](https://github.com/mplepera-ai/EOD/pull/10) is still based on #9, before the new clock and checkpoint worker. I copied its five unchanged files into a disposable reconstructed 1D.3.3a game tree. I verified the five donor blobs and the pertinent parent clock, scene and persistence blobs against GitHub. The following is a headless Godot 4.8 compatibility check with an injected microsecond source and viewport key events. It describes an experimental combination only. The underlying 1D.3.3a branch and the original prototype are unchanged.

| Probe | Corrected Sacred Focus | Unadapted Touch and Discovery |
|---|---:|---:|
| 250 ms at 1× then 250 ms at Fast | 1.25 ticks credited | 2.00 |
| 250 ms at 1× then 250 ms paused | 0.25 ticks credited | 0.00 |
| F7 starts worker | Yes | No |
| F8 starts worker | Yes | No |
| Focus loss deactivates clock | Yes | Yes |

The [prototype's direct speed changes](https://github.com/mplepera-ai/EOD/blob/e2d20e8817d31e60788e9af316e5213f9694d02d/game/preview/touch_discovery.gd#L175-L219) bypass the scene method that accounts for time before switching rates. Its [key handler](https://github.com/mplepera-ai/EOD/blob/e2d20e8817d31e60788e9af316e5213f9694d02d/game/preview/touch_discovery.gd#L145-L157) consumes key presses before the inherited checkpoint handler sees them. The [old capture helper](https://github.com/mplepera-ai/EOD/blob/e2d20e8817d31e60788e9af316e5213f9694d02d/game/preview/discovery_capture.gd#L128-L143) supplies synthetic deltas to a scene that now reads a monotonic clock. Its generic test slot also cannot establish worker recovery. These are specific port requirements. D1 remains closed.

[Diagnostic script](review-1e1/port_check.gd) · [Observed output](review-1e1/port_check.txt). Run only against a disposable combined tree or the later port. The script prints diagnostic values, including whether a worker started. It does not establish completion or visible feedback. Use a fresh user directory for each case. From a temporary checkout with the script copied beside game, use the following commands on Linux.

```sh
for scene in sacred_focus touch_discovery; do
  for pair in "Fast F8" "Pause F7"; do
    set -- $pair
    XDG_DATA_HOME="$(mktemp -d)" timeout 45 godot --headless --path game --resolution 1280x720 --script "$PWD/port_check.gd" --quit-after 80 -- "$scene" "$1" "$2"
  done
done
```

## Remaining decisions

Record the owner's impression of meaning and experience separately. Before any integration, check the actual stacked branch targets and ancestry, preserve reviewed history, and retest the final combined tree. #11 targets #9, #12 targets #11, and #13 targets #12. Blindly merging in numerical order can leave later branches targeting stale bases. No merge, retarget, freeze or release is authorized here.
