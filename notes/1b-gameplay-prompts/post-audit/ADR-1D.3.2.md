# First Miracle · ADR 1D.3.2 · Continuous simulation and save boundaries

**Status — recommended for a bounded correction candidate.** This decision records the technical approach for the next Codex assignment. Implementation begins when that assignment is dispatched. No baseline, merge or change in device scope is authorized by this document.

## Evidence and scope

The [independent report](evidence/INDEPENDENT_AUDIT.md) traces 1D.3 at `71b7832bd48e8c072a1bbeeb8b7012a705fe6078` to WorldSession._advance_spell → _commit_candidate → Validation.valid_snapshot → SettlementValidation.valid. Every ordinary tick rebuilds and replays the entire session. A single simulation step took a median 726 ms in the window ending at tick 110 and 5,876 ms in the one ending at 602 on the audit machine. This prevents 1× play there. Changing the scheduler can conceal the symptom while the backlog keeps growing.

The on-disk rain route reaches 7,678,250 bytes at tick 1800 and silence reaches 6,923,812. Architecture 05 permits compressed canonical JSON, Architecture 08 measures bytes on disk, and Phase 1 Rev A 70–71 set the 2 MB warning and 5 MB hard thresholds. The existing generic service ceiling of 10,000,000 bytes is a different limit. The current persistence model validates a complete historical replay. Removing old decisions without a new proof would undermine both that validation and future WHY explanations.

## Decision 1 · Validate the change during play

For drought and focus, establish a fully validated starting state on creation, migration, restore or load. Treat each successfully published state as immutable. Stage a tick or cast against its exact revision, owning every changed nested record. Validate the ordered new work against that prefix and commit once. On failure leave the previous revision and all derived indexes intact. Preserve the current atomic contract of a multi-tick request, including a failure in its last tick.

Use the same authoritative transition rules as the rest of the game. Validate cause IDs, before/after deltas, allowed changes, strict types, allocation, command legality, reserve, RNG, event order, actor intent and exactly-once consequences. Do not substitute a trusted flag or a successful command result for validation. Retain an independent slow comparison path in tests and diagnostics. Test deliberately inconsistent but internally plausible transactions.

Exclude prefix replay, whole-ledger copies, unrestricted history scans and full snapshot serialization from the recurring path. Inspect the runner, view refresh, event queries, conversations and sacred-focus proposal path as well as the validator. Maintain narrowly scoped derived indexes and bounded display projections where needed. Rebuild derived indexes from authoritative state at restore, check against a scan in tests and never give them independent authority. A full snapshot explicitly requested for a checkpoint remains available.

Retain complete independent validation at external boundaries, including before accepting a saved candidate and after decoding. Bind any reuse of completed validation to the exact immutable revision. Make expensive persistence work visible and safe at a completed boundary. Do not claim load or save responsiveness based on a smaller file alone. Record end-to-end latency, input responsiveness and every redundant replay. If full validation still stalls the user, keep the persistence gate open and document the narrow follow-up.

## Decision 2 · Preserve history and compress storage first

For new continuous-profile files, trial the existing engine's lossless compression support around the canonical integrity-protected envelope. Make the storage representation unambiguous and versioned. Preserve old plain saves, schema migrations, their original integrity checks, complete decision records, causal links, permanent entity IDs and the meaning of all historical inputs. Authored save fixtures remain read-only.

Enforce both stored-size and independent bounded decoded-size checks before large allocations. Reject unsupported codecs, impossible lengths, expansion beyond the documented safety bound, truncated or trailing data and invalid payloads. Never interpret a damaged new container as an older file. Re-read, decode, verify integrity and semantics before replacement. Preserve last-good primary and backup behavior, including when the old primary is plain and the new one compressed. Record raw and stored bytes separately.

Require the tick-1800 normal save to be below 5 MB on disk in both routes. Target below 2 MB and surface a warning at that threshold. Do not change the generic ceiling, abandon a valid session, delete history or alter the authoritative digest to pass. **Compression does not bound unlimited play.** Extend the software probe beyond 1800, report actual growth and identify the supported horizon. If the budget or safe decoded bound fails, report the first measured failure and propose a separate checkpoint/archive design under Architecture 04 §7. That design must prove retention of every referenced record and explain replay across any checkpoint before it is used. No lossy compaction in this correction.

## Decision 3 · Protect essential sites

For new gameplay, reject stone destinations occupying authored meal, rest, water, field-service or sacred-focus spaces. Give a short reason before the player spends reserve. This is a proposed play rule for the correction, pending owner play. Keep current behavior for old legal history. Applying the new rule retrospectively would make old saves unloadable. Use version-aware replay and test both sides of the change, including a pre-fix stone already on a table. The player must still be able to move that stone away. Do not change ordinary spatial occupancy or add pathfinding.

## Review standard

Use a provisional **under 50 ms desktop median per advance_time(1)** at late checkpoints as a correction screen. Measure actual 600 and 1800 boundaries, surrounding individual ticks, maintenance and ordinary cadence separately. Report slow cases, maximum and p95 over a meaningful sample. The original probe labels a three-tick sample by its final tick. Do not mislabel that median as the cost of the boundary tick. A stable live 1× route must not accumulate backlog or freeze. This screen does not replace the tighter simulation, rendering or thermal gates in Document 71.

Keep exact state, RNG, event and WHY comparisons through at least 600 ticks on legal routes and compare the 1800 endpoint with a reference run where possible. Verify reload and continued play. Retain the existing reserve cap and sacred-focus thresholds pending owner feedback. No mobile optimization, release, merge or automatic authorization of 1E.1.
