# Pass A6 Implementation

The published maintenance world now clears `_maintenance_source` after successful synchronous validation and before publication. Failed candidates retain no authority and cannot clear or mutate the authoritative before-world. A 24-boundary endurance test confirms that published worlds do not build predecessor chains; external restore also produces a world with no transient predecessor.

`EventLedger.fork_tick()` freezes and identity-shares the published latest-cause map. The first threshold update shallow-copies the root and copies only the touched actor dictionary. Untouched actor dictionaries remain shared and read-only. Event-free validation now requires exact identity sharing. Threshold validation checks the overlay against the prefix plus touched actor/key updates without deep-copying the complete prefix map.

`HumanStore.fork_maintenance()` performs one ordered pass and constructs the fixed villager shell and five-value needs dictionary directly. Immutable nested values remain recursively read-only and identity-shared; the candidate owns each villager shell and needs map. The already ordered transaction ID list is reused by the specialized validator. On desktop, recurring villager preparation was effectively flat for ordinary cadence (0.102416 to 0.106468 ms) and improved for threshold cadence (0.108000 to 0.100571 ms); it remains included because it removes generic duplication from the Pixel-identified dominant path and passed all ownership/schema attacks.

The action-context provider stores context plus its idle-only classification in one immutable entry. A villager with a matching idle intent can skip full context retrieval and utility entry. Any non-idle intent or context that permits another action falls through to the unchanged utility path. RNG behavior is unchanged.

Cadence threshold events use a dedicated fixed-shape ledger operation with immutable shared empty containers and tags. Each crossing still creates one distinct record, facts map, state delta, event ID, and ordered ledger entry. General threshold paths with evidence continue through the existing parent-aware path.

Threshold validation reuses one expected event shape and native deep equality. An isolated seven-run direct-field validator experiment was slower (0.892 ms versus 0.817 ms tick validation), so the direct experiment was rejected. The selected implementation retains exact nested equality and the corruption matrix.
