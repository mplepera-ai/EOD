# 1D.3.3a · Scenario checkpoint recovery (D1)

**Ready for independent verification. Pinned engine run outstanding.** No merge, 1D acceptance, owner play, Windows validation or hardware qualification is claimed.

| Item | Revision |
|---|---|
| [PR #13](https://github.com/mplepera-ai/EOD/pull/13) parent | `1474a1c7579f8d23de8eee382693fc6587644369` |
| Code and tests | `efd99d9d912556b1fef00616ada3a142e1d3d533` |
| Branch | `fix/1d3-3a-scenario-checkpoints` |
| Gameplay reference #11 | `ef043c4837d6691943a49830da3863d1de4d2e33` |

## Why the last good checkpoint was lost

The independent audit supplied by the owner reproduced D1 on Godot 4.7.2 on #12 and #13. A misplaced but internally valid Drought primary occupied the Focus slot. Generic validation selected it before the scenario check. That masked the correct backup. The next write could rotate the wrong world over the only good backup even if the final rename failed. Normal play has no known route to this file arrangement. A mismatched internal write could also create it.

## Change

- [CheckpointJob](../../game/app/gameplay/checkpoint_job.gd) uses an operation-local continuous store for writes and its reader subclass for restores. Only the Focus and Drought development paths require a typed matching scenario. The write validates the detached snapshot before disk access. Wrong types, a missing spell and unsupported slots are rejected. The final restore guard remains.
- [SaveService](../../game/persistence/save_service.gd) applies one eligibility hook to incoming data, primary and backup selection, and prior-generation rotation. Generic callers accept any otherwise valid world. The reader still validates the entire candidate before publication. A foreign primary cannot supply a creation timestamp or replace a good backup. A foreign backup cannot publish. Failed recovery retains the existing world.
- No changes to the format, signatures, validation depth, readback, 16 MiB bound, archive proposal, UI, gameplay, clock or hardware configuration. The optional early size refusal (P2) is separate. No automatic recovery of a stranded temporary file or protection against arbitrary external folder edits is claimed.

## Supplemental Linux results

Godot `4.8.stable.official.6b1d9928d`, executable SHA-256 `282e94c68452b889e85f8ce42bc08ddc3bab8fce0633c567ddd4856c02e1942a`. This environment lacked the required 4.7.2 executable. Local runs used a reconstructed #13 source subset. Both edited production files matched their pinned Git blobs before editing. The delivery commit is based directly on the complete remote #13 tree. No performance conclusion is drawn from these concurrent headless tests.

| Check | Observation |
|---|---|
| [Scenario recovery](evidence/d1.txt) | Focus and Drought recover tick 12 from a matching backup with a truncated, foreign, plain or Rain primary. All unusable combinations refuse. Generic my_notes and legacy_copy still work. |
| Write and rotation | Wrong incoming worlds and malformed profile values leave primary, backup and temporary bytes untouched. A new profile remains absent on refusal. Successful replacement retains the good backup. Forced final rename failure retains the live tick 14 world and original backup bytes. |
| Separate process | Both scenarios recovered tick 12 and matched an independent world through tick 24. |
| Forgery and readback | Eight invalid inputs per representation refused, including an untagged wire number. Both unchanged controls loaded. Readback substitution tests passed. |
| [Focused, fault, clock and storage tests](evidence/focused.txt) | Eleven focused suites, 1,367 checks, zero failures. Sixteen atomic faults, two broken anchors, 20 malformed files, four storage faults and a retry. Plain and compressed recovery passed. |
| [Historical gameplay and benchmark](evidence/history.txt) | Both executed 5,177 checks in 56 groups and exited 1. The first failure was the pinned engine assertion. Gameplay had that one failure. Benchmark also had the documented gameplay-shell launcher failure. No other failures. |
| Four routes | Each writer and fresh reader matched all seven recorded #11 HASH rows including 1812. All 24 writer/reader continuation pairs matched. No observed divergent tick. The references are the parent oracles committed with #13. |
| Focus rain limit | At 4223 the checkpoint stored 530,175 bytes for 16,774,119 decoded bytes. Tick 4224 refused with prior bytes and live state intact. Live and fresh-process continuation to 4236 both produced `cccd78b4431431a1bdd4898cd230500979250dd448aa79bc9d6b77813d67db8b`. |

[Focus rain](evidence/focus_rain20.txt) · [Focus silence](evidence/focus_silence.txt) · [Drought rain](evidence/drought_rain20.txt) · [Drought silence](evidence/drought_silence.txt)

The general suites, matrix and horizon writer were launched before the final explicit String guard in CheckpointJob. An extra malformed-profile probe had exposed a script error comparing incompatible types. The final guard changes that comparison only. Both directions of the scenario suite including those malformed types, the fresh reader, the plain/compressed forgery suite and readback were rerun on the final code. The original exploratory shell loop returned 1 from a no-match grep despite both engine exits being 0. The completed rerun has explicit success markers and zero exits. Evidence combines individual logs with headings and status codes. All supplemental runs are distinct from the audit of unpatched #13.

## Verification assignment

Use a clean detached checkout of the delivery head. Compare its game tree to #13 and check that only the two files above differ. On Linux with the exact Godot 4.7.2 debug binary on PATH, run from the checkout root with a new, nonexistent output path.

```sh
godot --version
python3 notes/1d3-3a/verify.py "$(mktemp -d)/d1"
```

The [runner](verify.py) checks the runtime, creates separate user directories, requires completion markers, compares the recorded parent matrix, and exercises both historical configurations. It fails on the available 4.8 runtime by design. Its comparison function was used locally. A complete pinned run must reach **D1_VERIFIED**. The committed Android launcher stays unchanged.

The supplemental runs invoked individual probes with isolated XDG_DATA_HOME and `godot --headless --path game --script "$PWD/notes/1d3-3a/scenario.gd" --quit-after 600 -- write`, then `read` with the same test home, similarly for [horizon](horizon.gd), and [forgeries](forgeries.gd) in its own empty home. For the full set of probe names and parameters see the runner. Do not use anyone's real development profile.

Independently reproduce the original audit cases 1, 2a–2g, 3a–3b and 4a–4b. Challenge the actual F7/F8 worker, a stale completion and the recovery notice in a rendered session. Try an unrelated primary with a correct backup and inspect the source world, byte identity and continuation after failure. Recheck the expected horizon and all four routes. Record any first divergent hash, byte or tick. The forced rename refusal tests the publication boundary. Native Windows replacement remains untested.

Stop for review. Keep #10 on its original branch. Only after D1 is verified should a new 1E.1 branch port the reviewed prototype onto this corrected head. Preserve owner acceptance as a separate gate. Roll back by discarding the disposable worktree and returning to the parent with isolated test profiles. No migration is needed. Returning to #13 also restores the original D1 risk.
