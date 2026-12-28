# Continuous simulation and storage

## Scope and authority

The reviewed parent is [PR #11](https://github.com/mplepera-ai/EOD/pull/11) at `ef043c4837d6691943a49830da3863d1de4d2e33`. The governing [assignment](https://github.com/mplepera-ai/EOD/blob/9bc34254d8e2054172cbb4badf72123f93429047/notes/1b-gameplay-prompts/post-audit/Codex_1D_3_2.md), [review](https://github.com/mplepera-ai/EOD/blob/9bc34254d8e2054172cbb4badf72123f93429047/notes/1b-gameplay-prompts/post-audit/Review_1D_3_1.md) and [ADR](https://github.com/mplepera-ai/EOD/blob/9bc34254d8e2054172cbb4badf72123f93429047/notes/1b-gameplay-prompts/post-audit/ADR-1D.3.2.md) limit this work to F1 and F2. Architecture 04 §7 governs retention, 05 governs integrity and replacement, 08 measures bytes on disk. The 0.2 historical compatibility rule and Phase 1 Rev A 61–75 still apply. Decision 3 was implemented in #11. No thresholds, reserve accrual, gesture rules, population, RNG, centimetres, engine, project launcher or scheduler changes.

## Live transition proof

The old advance and cast paths sent every new world and the entire event ledger to `_commit_candidate`. This rebuilt the registered village and replayed time zero through the current tick. During that reconstruction, each conversation window and clearing proposal materialized another growing ledger. Display refresh also copied it through the preview inheritance chain.

* Registration, awakening and external replacement still enter full validation. Continuous profiles also require the next event ID to follow the exact replayed prefix. Restoring a dictionary never selects a live proof. Reentrant replacement is rejected during publication.
* A continuous revision seals the world stores, identity set, spell and spatial data recursively, together with the immutable ledger root, all derived tables, counts, clock, allocator and RNG state. The public APIs return detached data or immutable views. An allowed named draw forks the world and renews the seal. Reserved human streams remain protected.
* The caller submits a tick count or a quoted power. A private fork owns all mutable structures. Sealed frames are shared behind new append arrays. The ledger already has a persistent radix tree. Each append path-copies its nodes and freezes the event. Only the new tail enters the proposal.
* The session checks the same revision before staging and again after exposing the detached proposal to fault injection. A separate fork independently re-quotes and re-executes the requested suffix with the authoritative routine. It compares the whole resulting world and exact ordered typed event suffix, allocation and latest causes. It checks chronological append IDs, event shape, radix membership, earlier parents, known identities, utility traces and previous-to-final intents, including actors with no new decision. Causal edges derive from ordered parents. The exact comparison includes named streams, costs, deltas, jobs, water, positions, witnesses, meanings, claims, belief updates and objects. Identical sealed frame references need no recursive comparison.
* Only the proof fork publishes. The proposal cannot retain a mutable alias. A batch swaps once, including when a deferred checkpoint is waiting. A failed transaction leaves the previous revision available to that writer. The old drought and focus fault subclasses now apply their original corruptions at the proposal seam as well as the external seam. All original assertions remain.
* Shared rules mean a systematic rule defect could affect both forks. The independent checks are the unchanged parent outputs, full historical validators and comparison of rebuilt indexes against scans. No producer success flag establishes validity. Keep full replay available at every external boundary.

## What grows

The immutable radix root retains **all** events. Exact event, cause and WHY APIs remain available. Social planning uses only ordered memory creations and claims, and focus proposals see only claims. The display uses the bounded spell, meaning, claim and construction records plus direct lookups for current job effects and construction decisions. It omits historical position frames. Inspection resolves sparse IDs or ordinary full snapshot arrays. The gameplay shell holds one completed projection and preview layers reuse that frozen projection. Explicit session snapshots still include every event, edge and frame.

The indexes are rebuilt by append on restore and never serialized. Their sizes depend on actual observations, bounded interventions and reporting budgets. Recurring meals, rests, decisions and visits never accumulate in them. This guarantee is specific to these two scenarios. Adding an unbounded source of observations or interventions would require revisiting the bounds. Work for a batch scales with requested new ticks. It also depends on current world size and the staged events. A complete snapshot, integrity check or historical verification remains history-sized.

## Storage version 1

Continuous files keep their existing slot paths. A plain JSON object, including leading whitespace or BOM, enters the existing signed-envelope decoder. A container failure never retries that payload as JSON. Schema 3 and the tagged integer representation, source integrity, migration order, semantic validation, timestamps and full retention are unchanged. The stored file is a separate versioned wrapper.

| Offset | Representation |
|---|---|
| 0 | Four ASCII bytes EODZ |
| 4, 6 | Little-endian u16 version 1 and codec 1 (Zstandard) |
| 8, 12 | Little-endian u32 raw and compressed lengths |
| 16, 48 | 32-byte SHA-256 digests of raw and compressed bytes |
| 80 | One sized, dictionary-free Zstandard frame |

The existing 10,000,000-byte file ceiling applies before reading. New continuous writes warn at 2,000,000 bytes and refuse at 5,000,000. The separate decoded safety bound is 16 MiB. This allows a compressible history to grow past the former plain-file ceiling while bounding a single decode. It does **not** bound total memory used by JSON parsing, duplicate snapshots or reconstruction. Frame content length, window, blocks, end position and compressed digest are checked before decompression. The decoded size, digest and UTF-8 round trip are checked before inner validation. These checks detect damage. A re-signed lie must still pass authoritative replay.

A first save validates the supplied snapshot and revalidates the decoded temporary file. Replacement also validates the previous primary and its copied backup. Both copies must match the intended bytes. Each rename is within one directory. Recovery keeps a good backup when a primary is invalid. A load validates the decoded envelope and the replacement session independently replays its snapshot. These redundant replays are still measured. No cross-revision validation cache exists.

F7 and F8 remain development checkpoints. The scene pauses and displays elapsed progress while a detached job performs disk and replay work. A second job, time changes, powers and replay are disabled during the operation. Camera and inspection remain live. Restore hands off a fully checked replacement session on the main thread, clears transients and stays paused. Shutdown joins any worker. Snapshot capture and final scene refresh still run on the main thread. There is no player-facing Resume or autosave discovery change.

## Rollback and later growth

Use separate profile directories for trials. Stop the scene after writes finish and preserve the entire profile, including primary and backup. The parent cannot read EODZ. Return to #11 with a separate verified plain slot, or decode a copy with this version, verify it fully, and write the unchanged signed inner envelope to a new compatible test slot only if it fits the old ceiling. Never run an older writer on the only copy. A schema or command downgrade is unsafe.

History grows even when compression is effective. A failed size check retains the current session and last good files. Extending the supported horizon requires a separately reviewed Architecture 04 §7 design. One option is a versioned checkpoint with an immutable archive of all earlier segments, an integrity-bound manifest and a verified replay boundary. Prove closure for every parent edge, memory, claim, decision, belief update, site, object and allocation, including old Move semantics. Reconstruct and compare against full replay through several boundaries, including RNG continuation, missing segments, corruption and interrupted replacement. No archive, compaction or deletion ships here.
