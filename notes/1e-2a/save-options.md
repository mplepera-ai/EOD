# Before autosave · a decision for the owner

**Proposal only.** Keep the current reader, writer, validation and limits. First consider a separately reviewed early refusal. For longer sessions, compare a lossless typed snapshot with a hybrid of typed checkpoints and immutable history in a disposable prototype. Require exact historical explanations and a measured restart bound before selecting either. No prototype, retention change or autosave is included here.

## Which rules apply

* On main, frozen Architecture 04 §§7 and 9 protects full foundational history, live references, promoted personal records and myth sources. It envisages expiring unreferenced personal records, rolling summaries of repetitive activity and a debug ring with full test fixtures. It does **not** specify a safe horizon for a clickable old decision or permission to prune this build. A meal may be the only proof of who used a place. Maintain every ordered, typed input, result, event and causal edge for this review. A lossy alternative needs explicit owner approval and a replacement contract covering reachability, promotion, horizons, changed Why navigation, visible gaps, migration and tests. Never derive an old priority or interpretation from a summary.
* Frozen 05 governs versioned snapshots, compatibility, atomic replacement, separate profiles, migration from a verified copy and at least three rotating autosave slots. It permits a replacement codec behind the domain contract. Frozen 08 sets normal First Miracle disk targets of 2/5 MB, distinct from the 5/10 MB stress fixture. The preferred save is under one second with feedback for longer work. Five seconds is an initial load target.
* The 1D.3.2 ADR on the assignment branch was a bounded recommendation. Integrated code implements independent live validation, complete boundary validation and lossless storage. The [1D.3.3 archive proposal](../1d3-3/archive-proposal.md) remains a proposal. [D1](../1d3-3a/README.md) makes slot eligibility part of recovery and rotation. Village now joins Focus and Drought in that guard. Phase 1 documents 70 and 71 are marked draft/review only. Their discovery and latency language guides this proposal. Neither draft authorizes a player Resume feature. The generic generation helper is caller-driven. The current development primary plus backup is a different mechanism.

## What fills up

[Continuous storage v1](../../game/persistence/codecs/continuous_storage.gd) wraps canonical UTF-8 JSON in EODZ. An 80-byte header binds lengths, version, codec and digests of the raw envelope and single Zstd payload. Keep frame, window, trailing-byte, canonical type and integrity checks. Integrity detects damage. Anyone supplying an untrusted save could also supply internally consistent digests.

[SaveService](../../game/persistence/save_service.gd) warns at **≥2,000,000 stored bytes** and refuses continuous writes at **≥5,000,000**. Its generic ceiling rejects **>10,000,000**. Independently, **>16,777,216 decoded bytes** fails even with a very small file. Decoded bytes exclude the much larger live dictionaries, detached copies and verification allocations. Neither compressed size nor a count of simulated seconds bounds resident memory.

Measured bytes from the [adjacent writer logs](evidence/logs) on the candidate. Each row uses one isolated slot. Backup holds tick 1800, primary holds the last successful save. Stored sizes include the container. UTC fields can change compressed lengths between runs.

| Route | 1800 decoded / stored | Last tick | Last decoded / stored | Next tick | Refused decoded | Two retained files |
|---|---:|---:|---:|---:|---:|---:|
| Quiet | 14,314,431 / 486,035 | 2123 | 16,722,827 / 571,549 | 2124 | 16,804,223 | 1,057,584 |
| West Ridge Rain at 20 | 14,736,911 / 508,826 | 2063 | 16,757,927 / 581,573 | 2064 | 16,841,730 | 1,090,399 |
| Legacy Focus with Rain | 7,678,250 / 247,035 | 4223 | 16,774,119 / 530,176 | 4224 | 16,827,571 | 777,211 |

These are fixture-specific adjacent successes and first refusals. No oversized file is emitted. Only 3,097 decoded bytes remain at Focus 4223. All three fail on decode capacity before the disk warning. The next write is refused without changing either generation or preventing continuation. The first constraint for player comfort is already latency.

These three pairs would occupy 2,925,194 bytes together, excluding filesystem overhead. For an update with prior primary P, existing backup B and new primary N, allow up to P+B+N+P during backup preparation. In a hypothetical rotation with three Rain-sized primaries and three such backups, steady storage alone would be 3,271,197 bytes. This is capacity planning, not an observed rotation. For segmented storage, count every referenced segment when applying a logical generation limit, and count each physical file once across the union for occupied disk. Adding segments must never implicitly multiply an approved per-save allowance.

## Where the time goes

Measured wall seconds, one shared Linux software host sample per route at tick 1800. [Timing probe](save_times.gd) calls the original methods. It writes the same world twice, times the second save with a verified previous generation, then uses a fresh reader in the same process and checks full equality. Raw microseconds are in [Quiet](extra/logs/times-silence.log) and [Rain](extra/logs/times-rain.log). The concurrent tests and allocator introduce noise. These are diagnostic samples, without device, queue or UI latency claims.

| Work | Quiet | Rain |
|---|---:|---:|
| Snapshot acquisition outside save | 0.381 | 0.196 |
| Detached copy, slot check, candidate semantic validation and setup | 14.562 | 12.184 |
| Read and fully validate previous generation | 31.441 | 25.412 |
| Copy, build and sign envelope | 8.039 | 4.938 |
| Canonical encode and pack | 4.000 | 4.649 |
| Candidate write | 0.003 | 0.005 |
| Reread, decode, verify integrity and exact equality | 11.946 | 12.171 |
| Backup, publication and return | 1.279 | 0.909 |
| **Second save total** | **71.271** | **60.269** |
| **Separate full restore** | **23.264** | **26.346** |

The temporary file is checked against the exact signed and semantically validated detached input. The prior primary is independently validated before its backup copy is compared byte for byte. The [reader](../../game/app/gameplay/checkpoint_job.gd) restores a detached session with semantic replay. Avoid counting readback as another complete semantic replay. The slowest measured save stage was validating the previous generation. Changing compression alone leaves that cost.

**Independent early refusal.** Today the writer has already validated, read the previous generation, signed and materialized the envelope when pack declines over-limit input. At an immutable publication, consider an overflow-safe exact counting sink or a proven lower bound from immutable canonical spans. Count UTF-8 bytes, escaping, punctuation, numeric encodings, metadata and checksum lengths. Refuse early only if overflow is certain. If uncertain use the current path with every check. Never accept by estimate. Preserve the scenario guard, live state, both files, actionable feedback and clock behavior. Test equality and ±1 byte, variable-width numbers, migration and invalid inputs. This improves failure latency only.

## Lossless choices

| Option | What must remain exact | First limitation |
|---|---|---|
| Single typed snapshot | Versioned field tags, explicit scalar types and widths, full strings, order, optional fields and unknown-version rejection. Round trip to the same canonical domain digest and historical traces. Bound expanded objects independently. | Fewer repeated field names might postpone the raw ceiling. Inflating back to a giant JSON document still hits it. Whole-file validation, copying and cumulative growth remain. |
| Immutable history segments plus snapshot | Cut only at atomic publications. Retain global IDs, positions, decisions, receipts, cause and testimony chains in original order. Resolve links across chunks from verified data. Keep current authoritative state in the checkpoint. | A checkpoint or one atomic transaction can itself exceed a bound. Corrupt shared chunks affect multiple generations. Cold verification and total disk grow even with small chunks. |
| Hybrid to prototype | Lossless typed state plus sealed ordered segments and a small active tail. Checkpoint includes tick, IDs and allocators, streams and draw positions, pending work, roles, needs, clocks in simulation, scheduled effects, commands and ruleset transitions. Rebuild disposable reverse indexes. | Most migration and fault-handling work. Random lookup needs verified pages and bounded indexes. Restart remains proportional to history until independently proven otherwise. |

For every option, preserve actual event versus interpretation, direct observer, each retelling and speaker identity, uncertainty, belief deltas and the cause of an outcome. Resolve 46 → 86 → 184 ← 117 across cuts and retain the lack of any recorded allocation cause. Rebuild all person, older/newer, witness, sacred object and household links, including former entities. Require identical addresses, historical Why content and links at each revision, including earlier Move rules. UI panels, worker handles, frame debt and derived indexes carry no authority.

## How a future writer could avoid repeated replay

1. Start with an authored world or a complete validated restore. Bind a process-local validation receipt to an immutable revision, world, epoch, profile, content, versions, exact prefix bytes and ordered terminal state. Each published transaction must independently pass the same legality, parent, RNG, intent, allocator and exactly-once checks as slow replay. Prove equivalence by differential testing and rejection of plausible inconsistent transactions. Before that proof, keep full validation.
2. Pin a revision at a safe boundary. A serialized worker checks the verified prefix binding and proves the complete new suffix from that state, then compares all resulting state and history to the pinned candidate. Verify previous immutable dependencies against their exact validated bytes and identities before reuse. On any change or lost proof, fully validate or refuse. A successful command, file timestamp, self-reported flag or checksum alone cannot substitute. Bound retained revisions and coalesce pending requests. Discard stale completions after replacement, restart, cancellation or supersession.
3. Bind manifest to world, scenario, schema, codec, content, generation, predecessor, span ranges, lengths, counts and digests. Validate no overlap, gap, cycle, dangling link, duplicate ID or cross-world splice. Bound each decode, expanded allocations, total bytes, number of chunks, references, depth, replay work and time. On untrusted entry verify the full chain from authored origin with version-correct replay and compare every checkpoint and continuation before publication. Never accept a self-signed prefix from disk. A faster cold trust model requires a separate proof.

## Commit, discovery and recovery

* Serialize and fence by namespace, scenario, world lineage, epoch and monotone committed sequence. Validate slot compatibility **before** backup rotation or selection. Write new dependencies to unique same-volume staging files. Flush, close, reread, decode, verify, then publish a verified manifest last. Keep previous committed generations, last verified backup and all their dependencies pinned. Reject stale worker results under the publication lock. Do not replace the active session on an error.
* Define durability per filesystem. On Windows test native same-volume replacement of an existing target and initial creation separately, sharing violations, antivirus locks, denied access, power loss and failed flushes. Never delete the destination first. If atomic durability cannot be proven, use immutable generation files with independently validated commit records and fallback scanning. Do not claim Windows coverage from Linux rename tests.
* Scan at least three fixed autosave slots within one eligible lineage, independent of a stale catalog. Order by persisted committed sequence, then deterministic slot order for identical ties. Quarantine conflicting equal sequences and reject overflow. Never infer order from tick or mtime. Ignore orphan staging files. Skip corrupt, unsupported or wrong-scenario generations, report fallback and retain diagnostics. Manual and development slots stay separate. A damaged shared segment invalidates all dependent manifests. Preserve an independently readable backup closure.
* Reserve space for the union of retained chunks, all checkpoints, backup, migration source, staging, manifests and indexes before writing. Keep limits on an entire logical generation as well as individual files. Account separately for actual shared disk use. Test disk full at each stage. On failure report an unsaved session and retain good generations. Collect only unreachable staging or unreferenced physical copies after checking every committed, backup, migration and reader root. Never garbage-collect historical meaning.
* Read legacy plain and EODZ with original integrity and semantic checks. Migrate a detached copy into another namespace. Verify restart, explanation equality and continuation before switching. Interrupted conversion leaves the old slot usable. Keep its reader for rollback. Reject unknown versions and impossible downgrades.

## Proposed decision experiment

| Simulated minutes | 1× elapsed | Fast 4× elapsed | Ticks | Current continuous save expectation for these fixtures |
|---:|---:|---:|---:|---|
| 30 | 30 min | 7 min 30 s | 1,800 | All fit, latency already excessive |
| 60 | 60 min | 15 min | 3,600 | Both Village routes have already refused. Focus still below its observed transition |
| 120 | 120 min | 30 min | 7,200 | All have passed a refusal |

These are ideal clock equivalents with no pauses or debt. Only the measured checkpoints and adjacent transitions above are actual save samples. Test equal simulated durations and also equal wall sessions at Fast (7,200 / 14,400 / 28,800 ticks). Do not assume a size from elapsed time. Commands, active witnesses and simultaneous batches change growth.

Propose a disposable desktop comparison at each horizon, with Quiet, Rain, Focus and a high-interaction case. Target 20 repetitions per cell, p95 under one second from request to durable publication, p95 under five seconds to fully verified cold control, under 50 ms main-thread stalls, zero stale publications, lost links or divergent continuations. Report maximum, p95, memory high water, dropped input, queue age, raw and stored bytes, full aggregate disk peak and work per revision. Retain the current per-decode ceiling and the normal 2/5 MB thresholds on each complete logical generation for comparison. Require a separate aggregate budget decision before adoption. No target is approved or achieved by this note.

Split around a cast, witness, retelling, meal, water delivery, Move transition and cairn. Compare every villager and every card with unsplit replay, even after fresh processes. Inject reordered chunks, truncated frames, resigned semantic lies, wrong-world substitutions, broken references, cancelled workers and crashes before and after each durable step. A prototype can establish equivalence and bounded costs for these cases. It cannot prove unlimited play, general device performance or safe deletion of evidence.
