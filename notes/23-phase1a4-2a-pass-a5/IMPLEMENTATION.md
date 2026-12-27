# Implementation

Pass A5 targets the ordinary and threshold cadence paths without changing cadence, simulation formulas, evaluation order, authoritative timing, RNG behavior, event order/IDs, allocation semantics, persistence schemas, or external validation.

Production changes:

- `WorldState.fork_maintenance()` skips default constructor materialization and profiles its construction, RNG, human-store, villager-preparation, spatial, clock, and identity substages.
- `HumanStore` freezes maintenance-shared immutable values once, then reuses those read-only values across later detached candidate forks. A later memory creation still performs the required copy-on-write store replacement.
- Need drift uses direct assignments in the existing hunger/energy/social/health order. Numeric band indices detect crossings; band strings are materialized only for actual threshold events.
- Threshold event drafts use a fixed-shape owned freeze path, avoiding a generic recursive walk while preserving recursive read-only publication.
- Internal maintenance validation combines structural and semantic checks per villager, uses constant field lists, caches transaction-local lookups, and avoids a duplicate tail-record lookup. External restore/save/general snapshot validation is unchanged.
- Bounded diagnostics remain disabled by default and do not enter authoritative state.

The first decision-heavy cadence is informational in this pass. The seven-run desktop mean moved from 9.295143 ms to 9.469000 ms (+1.87%); the requested optimization targets were ordinary and threshold cadence.
