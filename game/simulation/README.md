# Phase 0B.2 synchronous maintenance

`humans/human_config.gd` contains provisional Document 24 constants: cadence 12, hunger +220, energy/rest urgency +160, social +25. Safety changes only through explicit state inputs; health urgency mirrors acute urgency. Life stages use 288 ticks/day and 360 days/year, boundaries 4/13/18/60 years, open-ended elder stage.

`humans/human_maintenance.gd` runs on a detached session transaction. At each boundary villagers run in ascending EntityId. Per villager, threshold events follow hunger, energy, safety, social, health order, then any material decision. No event is emitted for within-band drift or unchanged action/target. Causal indexes are derived once from ledger history per transaction; each boundary does O(N) fixed-action work, without pairwise scans. Snapshot/transaction copying and validation remain explicit separate costs.

There are no scene Nodes, process callbacks, threads or action effects. The world clock drives all cadence; wall-clock timing is test diagnostics only.

## Phase 0B.3 meaning transaction

`humans/human_meaning.gd` accepts explicit observers and validated inputs; it never runs on cadence or discovers witnesses. Each usable observer produces observation -> interpretation -> memory creation -> optional belief update in ascending observer order. The entire request runs on a detached world/ledger and publishes only after semantic validation. ID/event exhaustion rolls back state, RNG and the complete chain.

The existing maintenance implementation/config are unchanged under M.1. Meaning processing does not advance time, execute an intent, satisfy needs, change utility scoring or refresh same-winner acquisition WHY. Repeating an explicit process request is not idempotent: it represents another explicit observation and allocates another memory; it never reinforces or mutates a prior memory. Automated repeated delivery/deduplication is not provided by this primitive.
