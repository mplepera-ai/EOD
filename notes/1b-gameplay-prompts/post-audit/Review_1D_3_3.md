# 1D.3.3 review · Hold for checkpoint recovery

**Disposition** — Preserve [draft PR #13](https://github.com/mplepera-ai/EOD/pull/13) at `1474a1c7579f8d23de8eee382693fc6587644369`. The clock correction is supported. Proceed with the [combined independent audit](Claude_1D_3_3.md) and [owner play on an isolated disposable world](Owner_Play_1D_3_3.md). Keep 1D acceptance, merge and the port of #10 on hold. A narrow checkpoint repair is warranted if the pinned review confirms the results below.

GitHub reports the #12 base at `f49e7e2f2c2dd5a0ff7d6d9ee2f0c8fd2a36af87` and #11 at `ef043c4837d6691943a49830da3863d1de4d2e33`. The 281-path change includes 13 game files. The 268 changes after implementation commit `30f8f77bcc447f44eaf752431eec3d2bad365ada` include no game files. The submitted [report](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/README.md) identifies earlier measurements made before the final scene shutdown changes. Pin tests to the final head.

## High impact, conditional · a valid file from another scenario can displace the only correct backup

This reproduced on #13 and its #12 parent using Godot 4.8. It is inherited. It requires either a misplaced file or an internal caller providing the wrong world. No ordinary UI path causing the mismatch was established. The original Focus world stayed in memory. The risk concerns recovery after exit.

1. Create a Focus primary at tick 13 and a Focus backup at 12. Create a legitimate Drought checkpoint. In the control case, a malformed primary allows F8 to recover the correct Focus backup.
2. Put the valid Drought file at the Focus primary path. [SaveService.load_slot](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/game/persistence/save_service.gd#L141-L159) accepts the internally consistent file and skips the backup. [CheckpointJob.read](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/game/app/gameplay/checkpoint_job.gd#L20-L26) detects the profile mismatch only afterward. It rejects the load, even with a good Focus backup available.
3. Attempt a correct new Focus save. [Rotation](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/game/persistence/save_service.gd#L170-L212) treats the misplaced primary as eligible for backup. Inject failure only at the final primary rename. The correct backup has already been replaced by Drought data. Neither normal generation now restores Focus. A temporary candidate may remain. The live session can still be retried.
4. A second probe called [CheckpointJob.write](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/game/app/gameplay/checkpoint_job.gd#L17-L18) directly with a valid Drought world and the Focus slot. It returned success and changed the primary. The existing [readback test](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/readback.gd) changes a world ID, a different failure from a valid save in the wrong location.

**Correction scope.** For scenario-specific continuous checkpoints, validate the requested profile before writing and before choosing a primary or backup. Only a correct prior primary may rotate over the backup. Preserve generic slot names, legacy paths, full independent semantic validation, exact readback and atomic replacement. Reject a foreign incoming write without touching either generation. With a misplaced primary, recover a good backup, preserve it through a failed final rename and prove successful fresh-process recovery. Test both directions and two invalid generations. Keep valid saves of different seeds for the same scenario governed by existing rules.

### Reproduce safely

Run the [rotation test](review-1d3-3/slot.gd) and [control test](review-1d3-3/profile_control.gd) only in isolated test profiles. The probes deliberately replace test files and refuse to run if a development profile already exists. Use a debug executable with assertions enabled. On Linux copy the two scripts beside the game directory, then run each with a new, empty user-data directory. Judge the printed values, errors and expected markers. Process exit alone is insufficient.

```bash
XDG_DATA_HOME="$(mktemp -d)" timeout 120 godot --headless --path game --script "$PWD/slot.gd"
XDG_DATA_HOME="$(mktemp -d)" timeout 120 godot --headless --path game --script "$PWD/profile_control.gd"
```

Observed rotation output on both revisions, followed by #13 controls.

```text
Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

VALID BACKUP focus
PRIMARY drought
FOCUS F8 ok false recovered false
F7 attempt { "ok": false, "error": "Primary replacement failed" }
BACKUP EQUAL false BACKUP PROFILE drought
FOCUS F8 after failed primary rename false

Godot Engine v4.8.stable.official.6b1d9928d - https://godotengine.org

CORRUPT PRIMARY recovered focus true
DIRECT WRONG PROFILE accepted true primary preserved false
F8 after wrong write false
```

## Clock and regression evidence

- Recomputed [13,656 submitted frames](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/evidence/desktop.log). The frame sequence and step counts reconcile. Tick 1800 committed at 1,800.040245 s and was visible at the first completed frame after the deadline at 1,800.184920 s. Zero sampled whole-tick backlog. Six gaps exceeded 500 ms, with a maximum of 1,675.292 ms on the software renderer. A Fast trial jumped from 17 to 21 between draws, preventing a scripted tick-20 cast. That alone does not prove a lost player command.
- Reran the [slow-frame probe](review-1d3-2/scene_clock.gd) locally. The middle window credited 4.136325 ticks in 4.137176 s versus 2.028318 in 4.051241 s on #12. The injected-clock tests including rejection and retry also passed. The prior clock defect appears corrected.
- Compared all 28 submitted HASH rows across the four route oracles, writers and readers. They agree, including the sampled ledger, RNG, memories, WHY and cards. All 24 recorded continuation pairs agree. These are comparisons of recorded data. The [writer](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/evidence/limit-write.log) and [fresh reader](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/evidence/limit-read.log) agree at 4236 after a last good save at 4223 and refusal at 4224 on Focus rain. Other routes can reach capacity at different times.
- The 11 local focused suites passed 1,367 checks. The #11 startup, refusal, allocator, paired cards and protected placement tests, #12 fault and storage tests, and #13 clock and readback tests passed. Both local historical configurations ran 5,177 checks in 56 groups, exiting 1. Gameplay failed only the pinned engine version assertion. Benchmark failed that assertion and the known gameplay launcher assertion. The [author's 4.7.2 evidence](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/evidence/clean.log) reports zero gameplay failures and one benchmark failure.

### Measured tradeoffs

The submitted [isolated parent](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/evidence/before-isolated.log) and [candidate](https://github.com/mplepera-ai/EOD/blob/1474a1c7579f8d23de8eee382693fc6587644369/notes/1d3-3/evidence/after-isolated.log) runs each provide one warmed observation per action. These are software desktop observations, with no device inference.

| Tick 1800, seconds until usable | #12 | #13 |
|---|---:|---:|
| Save to new slot | 47.398 | 26.986 |
| Replace existing save | 90.016 | 51.091 |
| Restore primary | 38.146 | 20.907 |
| Restore backup | 33.706 | 22.335 |

All four exceed the proposed five-second desktop screen. Validation and serialization dominate. Keep latency and shutdown visible in the review. Preserve verification. Defer broad optimization.

| Recomputed exact advance medians, ms | 600 | 1800 |
|---|---:|---:|
| Focus rain | 57.155 | 50.473 |
| Focus silence | 47.865 | 56.810 |
| Drought rain | 47.649 | 55.916 |
| Drought silence | 40.910 | 46.408 |

Four of eight three-sample medians exceed the provisional 50 ms threshold. The rendered-play experience still needs assessment, including the 832×468 overlap.

**Limits.** Supplemental runs used Godot 4.8.stable.official.6b1d9928d and a reconstructed local test tree with all 13 changed game files checked against GitHub blobs. The local inventory differs from the full reported game tree. The pinned 4.7.2 binary was unavailable here. I checked submitted traces for the full 30-minute scene, matrix and capacity boundary. The independent pinned rerun, owner play and hardware qualification remain outstanding. Preserve main, the draft stack and the original 1E.1 prototype.
