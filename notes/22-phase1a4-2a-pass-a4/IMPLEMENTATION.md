# Pass A4 implementation

## Maintenance candidate ownership

`WorldState.fork_maintenance()` now creates new clock, RNG, entity allocator, identity map, villager map, villager records, and needs dictionaries. Human stores and spatial data outside the maintenance mutation surface are recursively frozen and identity-shared. Unchanged current intents are also frozen and shared; the candidate owns the villager record slot and replaces the intent when a decision changes. Incremental validation proves the fork's source, detached writable containers, shared immutable identities, exact field types, exact needs drift, intent rules, clock progression, RNG shape, and ledger prefix.

External `restore_candidate()`, save/load validation, general snapshots, schemas, formulas, thresholds, cadence, population, context inputs, RNG ordering, event material, and generic eventful validation are unchanged.

## Threshold work and validation

Maintenance retains the five old need values as scalars, completes drift, and emits crossings in the original need order. It no longer duplicates the complete needs dictionary for each villager.

Transactions containing only `human.need_threshold_crossed` events use a dedicated validator. It reconstructs every expected boundary, villager, need transition, event ID, tick, fact, delta, ordering position, and `_latest` update. It also proves unchanged intents and all world/store ownership rules. A decision event or any other event type routes to the existing generic validator.

## Event staging

New transaction-owned drafts are frozen without an extra deep duplicate. A cadence fork keeps newly staged records in an owned tail lookup, so same-tick parent resolution remains available. `finish_tick()` inserts the complete tail into the persistent radix tree by copying each affected path once. The finish work remains within `validation_commit` timing. The combined tick-144 staging plus finish mean fell from `0.736429 ms` to `0.551000 ms`; the work was not hidden outside the measured tick.

## Atomicity and immutable history

The authoritative before-world and ledger prefix remain untouched until validation succeeds and the final references are swapped. Adversarial tests cover all immutable villager fields, non-villager human stores, spatial state, world/seed/allocator/identity state, invalid RNG structure, incorrect drift or intent changes, malformed threshold tails, altered `_latest`, generic fallback, same-tick parent lookup, abort preservation, and detached historical reads.
