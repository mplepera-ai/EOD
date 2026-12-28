# 1D.3.2 review · Hold PR #12

**Keep the live transition and lossless save work as the parent for a narrow follow-up.** Defer merge, 1D acceptance and integration of the preserved #10 prototype. The next proposed assignment is [1D.3.3](Codex_1D_3_3.md). The [original re-audit](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/reaudit.md) remains due on the combined candidate.

Reviewed [PR #12](https://github.com/mplepera-ai/EOD/pull/12) at `f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87` against #11 at `ef043c4837d6691943a49830da3863d1de4d2e33`. [Author report](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/README.md) · [Measurements](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/measurements.md) · [Decision record](ADR-1D.3.2.md).

## Findings in priority order

1. **The simulation can lose active play time without reporting a backlog.** In the [4.7.2 desktop trace](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/desktop.log) I counted 1,800 contiguous tick records. At 1,799.050048 s the last observed tick was 1651, with tick 1652 at 1,800.078973 s. The scene was 149 ticks short at 30 minutes. It reached 1800 at 1,970.645054 s with only 0.012812 ticks pending. The [Fast sample](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/fast.log) took 35.896 s for 108 ticks at nominal 4×. Both used software rendering. [The continuous scene](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/game/preview/first_miracle.gd#L190-L197) passes engine delta to the coordinator. [The runner](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/game/app/gameplay/simulation_runner.gd#L19-L39) can only account for elapsed time it receives. In my short headless scene experiment, sixteen deliberately delayed frames took 4.051 s but added 2.028 ticks including the fractional balance, without a whole tick pending. Across all three windows 8.343 s produced 6.424 ticks. Some time shifted across sample boundaries. This demonstrates undercounting under slow frames on 4.8. It does not assign the entire 4.7.2 deficit to a single cause. Measure both clocks before changing behavior.
2. **Saving and restoring still interrupt play.** [Warmed F7/F8](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/warm.log) held the scene paused for 44.903 s and 36.902 s. The [cold run](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/feedback.log) shows an 18.841 s frame gap during saving. The UI worker helps feedback but these are still long waits. [SaveService](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/game/persistence/save_service.gd#L127-L170) checks the snapshot, previous file, temporary candidate and temporary backup on replacement. [CheckpointJob](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/game/app/gameplay/checkpoint_job.gd) loads and then restores a candidate. Trace repeated historical validation, snapshot creation, encoding, I/O, publication and view refresh separately. Preserve semantic checks on untrusted inputs, recovery and the ability to quit safely.
3. **Long sessions can reach a point where new progress cannot be saved.** The [extended focus rain trial](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/window/horizon.log) stored 528,981 bytes at 4200, but decoding required 16,732,479 bytes, leaving 44,737 bytes under the 16 MiB limit. At 4400 the decoded envelope required 17,491,735 bytes and the save was refused. This brackets the observed failure on one route. It does not establish an exact universal limit. Preserve the safety cap and history. Require a separate archive design before promising longer sessions.
4. **The late focus maintenance screen remains open.** The reported exact tick-1800 medians are 52.873 ms with rain and 67.456 ms in silence, versus the provisional under-50 ms desktop target. Window medians conceal these spikes. My single focus rain observation was 51.864 ms plus 22.084 ms refresh. That is one sample on a different runtime. Avoid expanding this into phone optimization.

## Evidence and scope

- Independently compared the submitted parent, writer and reader HASH records across focus and drought, rain at 20 and silence, at 56, 108, 300, 600, 1080, 1800 and 1812. All 28 rows matched including state, RNG, next ID, ledger, edges, memories, WHY and cards. All 24 writer/reader CONTINUE pairs matched. These are comparisons of recorded output. [Example parent](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/before/m-focus_rain20/oracle.log) · [Writer](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/after/m-focus_rain20/write.log) · [Reader](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/after/m-focus_rain20/read.log).
- Verified the [247,045-byte replacement](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/evidence/after/focus_rain20/growth.log) at tick 1800. The 2 MB warning and 5 MB hard budget are met at that point. The ledger alone accounts for 7,496,072 bytes of the uncompressed snapshot on that route.
- Local supplemental work used **Godot 4.8.stable.official.6b1d9928d**, headless, with the changed game paths over the #11 source copy. The eleven focused suites totaled 1,367 passes. Startup, refusal and retry, allocator, paired cards and protected placement checks passed. The fault suite reported 16 atomic faults, two broken anchors, invalid and stale commands and an external allocator gap. Storage reported 20 malformed cases, four failures, a retry and successful separate-process recovery.
- Ran [measure.gd](https://github.com/mplepera-ai/EOD/blob/f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87/notes/1d3-2/measure.gd) with `focus rain20 56,108,300,600,1080,1800 1`. All six local milestone state digests matched the #11 oracle. A separate fresh file round trip matched the full snapshot at 1800 and the uninterrupted state at 1812. The fresh file was 247,041 bytes. The synchronous calls below measure detached job methods directly, excluding UI and thread startup. Do not compare these to the author's F7/F8 runs as an improvement.
- **Limits.** The pinned 4.7.2 executable was unavailable locally. The historical 5,177 checks, benchmark exception, full 30-minute rendered run, complete cross-version matrix and long-horizon runs remain submitted evidence. I did not repeat the complete independent re-audit, physical tests or owner play. Both live forks execute the same rules, so independent historical comparison still matters.

| Gate | Review disposition |
|---|---|
| Logic | Focused checks pass. Pinned independent challenge pending. |
| Compatibility | Recorded matrices match. Keep legacy restoration and downgrade checks. |
| Endurance | Hold for drift, checkpoint latency and finite save horizon. |
| Meaning | Parent histories match at sampled marks. Keep rules unchanged. |
| Experience | Hold for waits, late ticks, small-screen overlap and owner play. |
| Scope | Software correction only. Preserve #10, benchmark and hardware deferral. |
| Explainability | Recorded WHY/cards agree. Paired card regression passed locally. |

## Reproduction

Use a disposable checkout of the pinned game and a new empty user-data directory. Copy the [clock probe](review-1d3-2/scene_clock.gd) and [save probe](review-1d3-2/io_probe.gd) outside game. The save probe writes the development focus slot. Use a debug executable with assertions enabled. Capture errors and require all expected output markers. For the official re-audit repeat on 4.7.2.

```bash
export XDG_DATA_HOME="$(mktemp -d)"
godot --headless --path game --script "$PWD/scene_clock.gd"
godot --headless --path game --script "$PWD/io_probe.gd" --quit-after 100
find "$XDG_DATA_HOME" -name focus.json -printf '%s bytes\n'
godot --headless --path game --script "$PWD/notes/1d3-2/measure.gd" -- focus rain20 56,108,300,600,1080,1800 1
```

### Observed output

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

clock 16 real 2.113619 credited 2.10277522222222 tick 2 { "speed": "1x", "pending_ticks": 0.10277522222222, "catching_up": false, "error": "" }
clock 250 real 4.051241 credited 2.02831777777778 tick 4 { "speed": "1x", "pending_ticks": 0.131093, "catching_up": false, "error": "" }
clock 16 real 2.178033 credited 2.29332766666667 tick 6 { "speed": "1x", "pending_ticks": 0.42442066666667, "catching_up": false, "error": "" }

Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

DIGEST 197c6705a27f8e9186e0fc9d40f20f7544ff77a60b597a227405cc6af1d5bcf6
SAVE true usec 17129431
LOAD true usec 16951451
CONTINUE_OK 726e8bcc0de303504c953d0343f88abc3927b2b30c101f2d9f0f0318f291cbe0
247041 bytes
```
