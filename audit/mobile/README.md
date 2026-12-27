# Independent A6.1 review and mobile cadence

> Historical record for PR head 9086146. Use the [Pass A6.2 review](pass-a6.2/README.md) and [updated diagnostic procedure](pass-a6.2/PIXEL.md) for the current candidate.

**Hold the original A6.1 for correction. Review the ownership fix at `66fc1a8` before a short Pixel diagnostic.** The decimal-ID correction works on the pinned engine. A separate injected ownership fault allowed an uncommitted fork to change live latest causes. The proposed guard closes that path. Main stays at accepted 1A.4.1. Phase 1A.4 is open and Phase 1B is locked.

## Authority and source

A fresh fetch found main, review/pass-a6, review/pass-a6.1 and audit/pass-a6.1-independent. The only PR was draft #1 on A6. No later acceptance decision, successor or AGENTS.md was present. I used main's checkpoint timeline, design index, governance documents 93, 94 and 97, the 1A.4.1 provenance and Pixel review (notes 17–18), notes/results 23–25, the [chief's A5 stage review](../../docs/pass-a6/CHIEF_PASSA5_PIXEL_STAGE_REVIEW.md), the A6/A6.1 handoffs and audit `08e03eced3677f3589274ed389ccadd463314ed4`. The chief authorized A6 and requires a subsequent physical smoke before Pass B. The narrow validation fix takes priority. There is no A6.1 physical result or broader optimization authorization here.

[Exact input hashes](results/identity.txt) cover the archived manifests, patch, gameplay settings and both capture scripts. Commits and manifest SHA-256 values are as follows.

| Tree | Git source | Manifest | Match |
|---|---|---|---|
| A5 | A6 with the archived A6 patch reversed, no separate candidate commit | `649a2787e955c82f5eb80c05cef9902800b0aa2a4155dae172531d28a036ea37` | 86/86 |
| A6 | `f255459194de00e6c5dd6d790260f7b2878906ee` | `447f120840359480e79b30a4c92784ec3b484d38fcb821ce5f9b21868ccb4e91` | 89/89 |
| A6.1 | `eab0d9f5008b768fe358dbdcc4d7e0b49c627ce9` | `12dfc6425e0380010f0f39d630233665ce46a37dd1a6511495e2635dfd91323a` | 93/93 |
| Proposed fix | `66fc1a81145e6b408b7589105ec2d183652b152f` | [95-file manifest](verified.sha256) `6a14b51938e3b0340de55b1688c091c9db1853a1f35832139089f9e628453e27` | 95/95 |

Main `c2b8cde81c5af8ab3cbfb8c7553b5f61913314e3` supplies the A5 manifest and A6 patch. Candidate manifests use CRLF for their recorded identities. The A5 archive on main stores LF. The review branch stores A6 and A6.1 manifests as CRLF already. A6.1 normalized to LF hashes to `639dad530f5bb773f1bdfbfa71feb3dde77582c99b958aca1f883b4c0f5f57f0`. No source-byte transformations or mismatches. The fix manifest uses LF and adds the historical and new ownership tests to the original coverage. Keep the old package manifest for comparison against its own commit only.

## Findings and regression evidence

The preinstalled Linux x86-64 executable was `/opt/godot/4.7.2/Godot_v4.7.2-stable_linux.x86_64`, version `4.7.2.stable.official.ed1daf0bf`, SHA-256 `8d106cbe6144c2dc7e881d61d2429c1a8a76e6b22ef48bd5e48dcf934953f71e`. All tests used this debug-capable binary headless. [Logs](results/) include negative controls.

* `WorldSession.advance_time` forks the world and ledger, then `_commit_tick` selects no-event, threshold-only or generic validation before clearing the predecessor, finishing the ledger and publishing. The threshold validator derives expected integer IDs in ordered crossing order and checks the event and lookup before the overlay. A6.1 checks exact int type before scalar equality on existing actors, and uses type-sensitive Dictionary equality on new actors. Unchanged actors must retain identity. Generic mixed-event validation has a separate pre-existing proof surface. This review makes no claim that it validates arbitrary latest-map corruption.
* [A6](results/a6-numeric.txt) failed both tick-192 checks. Reproduce by replacing actor 6's energy ID 126 with 126.0, leaving the event intact. [A6.1](results/numeric_types.txt) and [fix](results/fix-numeric_types.txt) pass 10/10. At 144, actor 6 is new. At 192, energy is new and hunger carried. At 276, an existing ID is replaced. The retained matrix covers exact ints, equal floats, both booleans, strings, null, wrong/stale IDs, actor/key additions and removals. Rejections preserve world/ledger identity, snapshot, prefix identity and typed latest bytes, index and next ID. Each batch ends with a valid publication and control comparison.
* Both versions passed all five suites, respectively 1,601 + 47 + 57 + 49 + 387 = **2,141 checks**, including 39 malformed cases. No script errors or warnings.
* **New fault injection** — stage an otherwise valid threshold transaction, call `ledger._latest.make_read_only()` on the outer dictionary alone, commit, then stage another crossing on a fresh fork without committing it. The read-only flag is shallow. `finish_tick` skipped recursive freezing, so a later shallow root copy retained a writable actor. [Before](results/ownership-before.txt), the uncommitted write changed published IDs 86 → 126, 126 → 166 and 166 → 206 respectively. This requires internal tampering. No ordinary gameplay trigger was observed. The [guard](../../game/app/bootstrap/incremental_tick_validation.gd) rejects a pre-frozen changed root in threshold validation. The shared event-free root remains legal. [After](results/fix-phase1a42a_overlay_ownership.txt), 57/57 checks pass including atomic rejection and clean retries. No change to formulas, cadence, population, event order, save format, RNG or dependencies.

| Full historical runner, 56 groups | Checks | Failures | Engine diagnostics |
|---|---:|---:|---|
| [A6.1 Android](results/android.txt) | 5,159 | 1 shell | read-only error |
| [A6.1 gameplay](results/gameplay.txt) | 5,159 | 0 | read-only error |
| [Fix Android](results/fix.txt) | 5,161 | 1 shell | none |
| [Fix gameplay](results/fix-gameplay.txt) | 5,161 | 0 | none |

The shell assertion correctly distinguishes the benchmark from gameplay. Restoring the application name and shell only in disposable copies reproduced the exact project hash from notes 17. Both original runs emitted `Dictionary is in read-only state` at `phase1a41.gd:43`. The historical test assumed a mutable private clone and called `fork._latest.clear()` on a shared immutable prefix. The engine correctly refused. This stale test violated the error-free runner contract, unlike the separate deliberate attack script. The revised test checks recursive immutability and stages a real write to prove map and allocator isolation. No engine messages are suppressed.

## Determinism and persistence

[Capture comparison](results/semantic.txt) used identical scripts copied after verifying each source. All 157 original samples and 289 extended samples matched across all four trees, excluding only the source label. All 193 initial samples of the extended run also matched the archived 192 capture. At 192 there are 165 events and next ID 166. At 288 there are 205 and next ID 206.

Canonical snapshot and ordered event digests use the project's tagged-integer codec, which sorts dictionary keys and preserves array order. The legacy `latest_causes_digest` field hashes the empty string once the map has integer actor keys, which the codec rejects. It supplies no evidence after tick 144. The extended capture also hashes type-preserving Godot Variant bytes of the actual map. Those match at every tick.

[Continuation](results/restore.txt) expands the prior audit with two populated RNG streams, disk saves at 144, 192 and 276, and one-tick continuation of all restored sessions alongside the uninterrupted control through 288. At 144/156/192/240/276/288 the harness compares canonical snapshots and ordered events, checks latest Variant bytes directly against a map rebuilt from the ordered events, compares typed RNG and latest hashes, event counts, both allocator positions and three subsequent draws, and checks exact RNG bytes after drawing. The four output logs compare byte for byte. Save envelopes include timestamps and were not compared as files.

## Development timing

The [raw runs](results/timing.jsonl), [statistics](results/statistics.txt), [same-process batches](results/paired.txt) and [reproduction commands](REPRODUCE.md) cover a Linux 6.18.64 x86-64 KVM guest on a Xeon Platinum 8573C, 5 visible CPUs, 4 CPU quota, 16 GiB limit, pinned to logical CPU 2. Each of 12 four-way blocks launched a fresh process per version, sequentially in balanced rotating order. The first trajectory measured 288 individual calls to `advance_time(1)` on the 40-villager starting island, seed 910003, no stage timers. A second trajectory instrumented each cadence and timed 400 accepted validation calls at each of 192 and 276 after a warmup. Final snapshots matched. No rendering or device thermal load was simulated.

All times below are milliseconds. Percentiles use pooled nearest rank over 3,456 ticks per version. Ordinary and threshold means cover 240 and 36 samples respectively. Tick 12 is the first decision mean. Validator means refer to per-call batch averages. Memory is Godot static usage in MiB at ticks 0 and 288, excluding external process memory.

| Version | Mean | p95 | p99 | Max | Ordinary | Threshold | Tick 12 | Validate 192 / 276 | Memory |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| A5 | 0.223 | 1.325 | 2.555 | 15.692 | 1.459 | 2.719 | 11.065 | 1.187 / 1.128 | 25.94 → 28.96 |
| A6 | 0.214 | 1.263 | 2.643 | 12.017 | 1.409 | 2.630 | 10.076 | 1.183 / 1.170 | 26.02 → 26.84 |
| A6.1 | 0.247 | 1.234 | 2.733 | 40.934 | 1.540 | 2.923 | 12.135 | 1.112 / 1.228 | 26.02 → 26.84 |
| Fix | 0.254 | 1.290 | 3.062 | 44.890 | 1.594 | 4.092 | 11.712 | 1.184 / 1.373 | 26.02 → 26.84 |

The corrected run had higher mean, p99 and maximum than A6.1, with a lower first decision mean. Preserve the outliers. Block 8's corrected tick 276 took 44.890 ms, while A6.1 block 10 spent 40.934 ms on clock-only tick 189. Threshold medians were 2.406 and 2.698 ms respectively for A6.1 and the fix. The fix was faster on overall mean in only 3/12 blocks. This warrants a device check.

To investigate, I loaded both validation scripts into one corrected process and alternated first position across 24 pairs of 100 validations per version and tick on identical staged objects. Median paired fix-minus-original differences were −0.028 ms at 192 and −0.026 ms at 276, with 15/24 faster at each. This isolates validation on the corrected session and reverses the process-level direction. The runs do not establish a stable cost or speedup from the guard. Keep it for correctness.

Separate stage medians put validation/commit first on corrected ordinary boundaries (0.623 ms versus 0.493 maintenance and 0.233 construction). At thresholds maintenance leads (1.424 ms, including 1.117 drift/threshold) followed by validation/commit (1.247). Nested stages overlap. Never sum them with parents. The initial decision is expensive but occurs only once in this window.

## Device decision

Recomputing main's archived Pixel 11 Profile C for lineage `85797512ffd7219bbfdb0e5f8c8567a102c3a542` gave 3.492 ms mean, 30.612 ms p99 and 37.592 ms maximum. All 50 ticks over 10 ms were precisely multiples of 12. The Pixel review reports 58.62 FPS, no thermal status escalation and USB charging. The later A5 short stage review reports 16.409 ms p99, six of eleven ordinary stage sums over 10 ms and a 15.761 ms threshold sum. It supplies no A6.1 hardware measurement.

**Next assignment** — independently review the correction, then authorize the [156-tick physical Pixel diagnostic](PIXEL.md). Recheck ordinary validation and threshold maintenance with device stages before choosing another bounded pass. If they still miss the target, request a specific Pass A authorization for the largest measured recurring stage. No Pass B, A35 certification, new optimization, Android export, or phase acceptance follows from this VM run.
