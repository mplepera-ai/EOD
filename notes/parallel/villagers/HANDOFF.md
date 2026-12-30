# Session 3 / V1 · Movement and choices

**Ready for Matthew’s review.** The assignment was to start Session 3. The [session map](https://github.com/mplepera-ai/EOD/blob/4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21/notes/1b-gameplay-prompts/parallel/README.md) dispatches the next single milestone. No previous lane or handoff existed. V2–V5 have not started. No production, allocator, persistence or cross-session edits.

## Source and recovery

| Item | Verified revision |
|---|---|
| Branch | `prototype/living-village-ai` tracking the same branch on origin, isolated worktree `villagers` |
| Documentation | `docs/1b-gameplay-prompts` at `4b23e62d41cfbc8bcdb233f6f4ebe4986fa61d21` |
| Base and develop at start | `7156d5c8ac0216bc169156a94a5b321b247c61db` |
| Parent game tree | `ece162075f7c2b0af82dd29674770b2ef3a06f54` |
| Tested code | [d4a869569ff9b829e7b3600c3c8ee82c15d8cde2](https://github.com/mplepera-ai/EOD/commit/d4a869569ff9b829e7b3600c3c8ee82c15d8cde2) |
| Tested game tree | `f6854b9fb493ac4f3f588b5e876deafefd8a9f1d` |
| Prototype subtree | `678c9cfb1549a18f244d479a08aaaa37a6cd4711` |
| Tested notes scripts | `0bdb469e959daa6e367630b71d33563d84231af5` at the code commit |
| Evidence | [Manifest](v1/SHA256SUMS) covers all V1 evidence outside the manifest itself. The notes commit follows the tested code. |

The shared `first-home.json` was read at the docs pin, SHA-256 `f1bb618e5cd0612e55966877cf5faf371fb3266eeb70cc542e1423b2cb5689ff`. V1 uses the actual 40-person Village Life session. No construction data was imported. No local edits are required for recovery.

Use a fresh clone or the same clean worktree. Verify upstream and any newer owner instructions before resuming. Fetch the documentation and compare the current map, agreement, handoff and villager brief with the pin. Keep the old comparison unchanged. From the root on the assigned branch run the following.

```bash
git status --short --branch
git worktree list
git merge-base --is-ancestor d4a869569ff9b829e7b3600c3c8ee82c15d8cde2 HEAD
git diff --exit-code d4a869569ff9b829e7b3600c3c8ee82c15d8cde2 HEAD -- game
(cd notes/parallel/villagers/v1 && sha256sum -c SHA256SUMS)
work=$(mktemp -d)
bash notes/parallel/villagers/run.sh "$work/recheck"
diff notes/parallel/villagers/v1/summary.csv "$work/recheck/v1/summary.csv"
```

## Verification record

Linux x86-64, official debug-capable Godot `4.7.2.stable.official.ed1daf0bf`, executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. The archive passed its release SHA-512 check. The installed 4.8 binary was not used for testing. Rendering used Vulkan Mobile on a disposable virtual display with Mesa llvmpipe. Homes and test slots were disposable. Functional tests shared the host with image capture. No host, device or frame-time performance result is claimed.

| Check | Expected and observed |
|---|---|
| `bash notes/parallel/villagers/run.sh <fresh-output>` | Exit 0. Launcher, inherited Village Life and [direct scene controls](v1/controls.txt) opened or exercised successfully. [Probe](v1/probe.txt) and independent analysis passed, including 1,108 trip records and 480 interval groups. |
| Quiet and Rain at tick 20 | 40 villagers over 120 seconds. 1× and 4× at synthetic 32 and 144 fps agree at all committed ticks and quarter-second samples. Fresh controls match the entire source snapshots, ordered events and RNG. Both raw motion traces also matched an independent repeat byte for byte. |
| Movement controls | Simultaneous urgent response, interruption, table approach, approved Move and rejected ford placement passed. A synthetic blocked path waited three ticks. Neither the synthetic emergency nor closure is an integration claim. |
| [Mobile capture](v1/capture.txt) | Both 22-pair still runs and the 720-pair Rain clip exited 0. All 42 overlapping source images matched. FFmpeg decoded 60 s without errors. [Instructions and results](README.md). |
| Inherited `res://tests/run.gd` | Both the [unmodified parent](v1/suite-parent.txt) and [prototype](v1/suite-prototype.txt) exit 1 with the same 5,178 of 5,179 passing. The sole failure expects the gameplay shell as the main scene. The project retains its benchmark launcher. |
| Existing `notes/1e-1b/logic.gd` | Exit 0, all [258 checks](v1/village-logic.txt) passed, including interruptions, field work, transactions and save controls. |

The [development diagnostics](v1/attempts.txt) include the first harness failures and their corrections. No unexplained source divergence remains. The prototype reveals a design conflict at the first table-setting request. Alder arrives at tick 23 against an end of 12. A successful walk does not authorize an effect after expiry.

## Review gates and dependencies

| Gate | Disposition |
|---|---|
| Logic | Passed the measured path, speed, interruption, emergency, closure and turn controls. |
| Compatibility | No inherited files changed. Startup controls and original positional histories match. The inherited benchmark launcher assertion remains open. |
| Endurance | Bounded evidence only. Tail ends at 156 quiet and 170 Rain. Long saves, devices and broader stress are outside V1. |
| Meaning | Deadlines, source decisions, refusals and actual arrivals are separate. An expired projection is not a completion receipt. |
| Experience | [Owner comparison](v1/rain.mp4) and both frame strips ready. Owner play and comprehension pending. Close passes remain. |
| Scope | Only `game/prototypes/eod_agents/` and `notes/parallel/villagers/`. No duplicate world, release or merge. |
| Explainability | [Per-trip reasons](v1/trips.csv), [expiry cases](v1/expiry.csv) and full traces retained. Production explanations are unchanged. |

**For G** — use the ordered interval polylines in `v1/quiet.csv.gz` and `v1/rain.csv.gz` with the corresponding JSON files from this handoff. Read the [trace contract](README.md#evidence-for-graphics-and-replay). The revision is the tested code SHA above plus the manifest hashes. No sibling dependency was consumed.

**For B** — 140 of 237 projected arrivals were late, 14 on the boundary. Separate collection rights from arrival, service and return. [Lease findings](README.md#reservation-implications-for-session-4) include timing examples and cancellation requirements. There are no material receipts in V1.

**Owner review** — judge the proposed 1.0–1.6 m/s unladen range and 75% loaded pace. No production adoption is assumed. First review the comparison at 1×. Any change to lease rules requires separate coordination with B.

## Next eligible operation

After a V2 dispatch, verify this handoff, rerun V1, then establish the quiet and Rain decision baselines and Fern’s event 751 before adding isolated competing offers. Keep original references intact.

> Continue EOD Session 3 on prototype/living-village-ai for V2 only. Verify the V1 handoff and pinned roadmap. Build competing needs and genuine task alternatives with the single-offer, no-offer and Fern 751 controls. Test, save evidence, update the handoff and the existing draft PR. Do not merge.
