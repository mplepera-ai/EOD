# Pass A6.2 corrective review

**Ready for independent review.** Keep [PR #2](https://github.com/mplepera-ai/EOD/pull/2) in draft against `review/pass-a6.1`. Review the mixed transaction proof, the fixture correction and the generated scheduler before authorizing the short Pixel 11 run. Phase 1A.4 stays open, Pass B is blocked, 1A.4.2b awaits authorization and 1B stays locked.

| Review finding | Reproduction at 9086146 | Correction and result | Remaining limit |
|---|---|---|---|
| Mixed latest causes | Actor 6, food available at 132. At 144 the 41-record transaction accepted ID 86.0 and a shallow-frozen map. A later unpublished fork changed 86 to 127. The 12-boundary case changed 167 to 207. | Ordered crossing and decision validation now proves the expected latest map. All 61 rejected cases preserved authority, allowed a retry and matched continuation. | Internal fault injection. Trusted inputs are the published prefix and the production maintenance fork. |
| Pixel terminal frame | A 2.1 s frame at 155 processed two ticks and ended at 157. | A successful callback consumes one unit of the disposable runner's remaining budget. The same frame ends at 156 with 1.1 pending. | Headless scheduling checks cannot measure display or thermal performance. |
| False preflight success | With the wrong digest, an assertion aborted the old check and the frame limit returned zero. | Explicit exits plus an independent Python deadline and transcript check rejected all 16 negative controls. The clean repeat passed. | Use the wrapper with the pinned debug-capable editor. |

## Identities

* PR head reviewed and reproduced at `908614658d30673bdf3952927b938dc5efccd85a`. Its game tree is identical to `66fc1a81145e6b408b7589105ec2d183652b152f`. The initial fetch and PR metadata showed no newer commits or review instructions.
* Corrected game commit [4a0ef3c6bdcbc3ab768f3c8957b27c1274c3a514](https://github.com/mplepera-ai/EOD/commit/4a0ef3c6bdcbc3ab768f3c8957b27c1274c3a514), Git game tree `270d7f91d4df76813097c0a345da7f9c8733c4d6`. Later commits package diagnostics and review evidence. [96-file source manifest](SOURCE_MANIFEST.sha256) SHA-256 `476abe19047b6e0d5143e4981302a18ffe4437a152a6baf068632094a6c02893`. This extends the previous scoped manifest with the new suite. Use Git for the rest of the historical suite.
* The [input register](results/inputs.txt) identifies main, A5 reconstructed from A6 by reversing the archived patch, A6, A6.1, the previous PR correction and A6.2. A5 has no independent Git commit. Historical candidate identities use CRLF manifests. All source comparisons use exact bytes. A6.2 manifests use LF.
* [Environment](results/environment.txt) records the preinstalled official Linux x86-64 editor `4.7.2.stable.official.ed1daf0bf`, executable SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. No new runtime dependency, signing credentials or binary build is included.

## Verification

| Workload | Result |
|---|---|
| [Retained logs](results/) | A3 1,601, A4 47, A5 57, A6 49, A6.1 387, ownership 57, numeric 10. All 2,208 passed. |
| [Before](results/before.txt) and [after](results/phase1a42a_passa62.txt) | Original accepted 59 corruptions and refused two controls. Corrected suite passed 973 checks. The vulnerable run short-circuits retry checks after publication. |
| [Gameplay](results/gameplay.txt) | 56 groups, 5,161 checks, zero failures and exit 0. Disposable gameplay settings match the 1A.4.1 hash. |
| [Committed Android](results/android.txt) | 56 groups, 5,161 checks, one expected failure and exit 1. The shell assertion requires the gameplay scene. The committed project starts the Android selector. |
| [C156](results/scheduler156.txt) and [C288](results/scheduler288.txt) | 12 scheduler cases per project. Ten complete trajectories and two injected failures each. |
| [Negative controls](results/negative.txt) | All 16 failed for the intended reason and the clean repeat succeeded. |

Final nominal runs showed no unexpected engine errors, script errors or warnings. The [original scheduler](results/old-scheduler.txt), [assertion failure](results/old-preflight.txt) and [initial historical failures](results/initial/) are retained separately. See [reproduction](REPRODUCE.md), [timing](PERFORMANCE.md) and [device handoff](PIXEL.md).

## Publication contract

The only production change is in [incremental tick validation](../../../game/app/bootstrap/incremental_tick_validation.gd). WorldSession still publishes only after synchronous validation. EventLedger still shares the published index, defers new records in a tail, shallow-copies the latest root on first write and detaches each touched actor. Its freeze operation skips already read-only containers. A read-only flag alone cannot prove that a newly staged tree is safe.

* No-event transactions keep the immutable root by identity. Decision-only transactions now require that same root. A changed root must be distinct and writable until finish_tick recursively freezes it. Untouched actor dictionaries retain identity. Exact root and actor cardinalities, actual int actor IDs, String keys, exact int values and prefix/update membership prevent equal floats, StringName substitutions, missing and extra entries. The validator never clones the whole prefix.
* Mixed transactions formerly checked event shape and decision traces without proving latest causes. Both eventful paths now replay expected crossings from the prior needs, boundary count and ordered villagers. Each exact event consumes its own consecutive ID. Optional decisions consume IDs after that actor's crossings. Their sorted parents must equal that actor's prefix causes overlaid with all earlier crossings, including the current boundary. Only verified crossings update the expected map. A repeated key keeps its last ID.
* The generic path now checks deferred index identity, height, base allocator, lookup cardinality and identity, counts, last tick and writable staging buffers. It validates changed intents and decision records recursively for immutability. The threshold template proves the fixed shape, exact deltas and positions. All nested containers must also be read-only before the radix index can publish their references. The final pass avoids a redundant generic draft copy and shape walk for those fixed records. Variable decision schemas, depth, trace and reference checks remain.
* The [new suite](../../../game/tests/phase1a42a_passa62.gd) also reproduced mutable nested facts, actors, parents, deltas, decision records and intents, detached index or untouched actor, extra lookup, incorrect crossing chronology and false parents. It checks index and latest bytes and identity, snapshot, world and ledger identity, both allocators, RNG, retained aliases and later uncommitted writes. Full snapshot validation remains the external restore boundary. No formula, order, scheduling, RNG, population, save, golden fixture or production renderer change.
* The historical fault fixture rebuilt even clean retries via snapshot restore. This destroys immutable sharing and turns frozen intents into mutable copies. All 18 retries consequently failed under the new proof. Clean retries now call the production commit directly. Ledger attacks retain the actual candidate world so they reach ledger checks. World faults and the independent full snapshot oracle remain. No assertion or fault mode was removed.

## Determinism and persistence

[Every sample](results/compare.txt) matches across A5, A6, A6.1, the prior correction and A6.2. Identical generators produced 157 original samples with SHA-256 `18123edd91cb0cf171408f2196ba0968bf5ac5322485eb329089f27c19895304` and 601 extended samples with `df20f7101f0e2ec873a7f8a9cdd65f161b69b558ab85a7506168cb070e14b292`. The first 193 extended samples matched main's archived A6.1 capture. At 600 there were 325 events and next ID 326. This is a semantic comparison only.

Canonical digests compare tagged integers, sorted keys, ordered events and snapshot edges. Integer actor keys make the legacy latest digest ineffective after tick 144. The typed Variant digest and independently rebuilt map are the evidence for that field. [Continuation](results/continuation.txt) seeds two RNG streams, checks exact IDs and newly published read-only records, rebuilds latest bytes every tick, checks previous index fingerprints every cadence and traces allocator and RNG state. Saves at 144, 192, 276 and 288 continue beside the uninterrupted control through 600. At 0, 12, 144, 156, 192, 240, 276, 288 and 600 each active session compares canonical state, ordered events, typed maps, parent bounds, both allocators and three subsequent draws. RNG bytes after draws match. Logs compare byte for byte across versions. Timestamped envelopes are compared through restored content.

## Governing evidence

Main at `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3` supplies the Master Game Design Document, architecture 02/04/06/08, Phase 0B 22/24/27/28/30, Phase 1 63/71/73, governance 93/94/97 and notes and results 17–18 and 23–25. The A5 chief stage review, A6/A6.1 deliveries, independent audit at `08e03ec` and previous [mobile report](../README.md) establish the prior limits. No applicable AGENTS.md or separate Universal Game Development Standard was found. The governing budgets and physical authorization remain unchanged.
