# Event skeleton

Document 04 and ADR-008/009 govern the ledger. Event IDs come from a separate allocator. Appends deep-copy the complete record and produce direct `causes` edges with unit weight from its parent IDs. This minimal Phase 0A edge type is sufficient to prove causal storage/query; weighted attribution and interpretations are deferred.

Only previously appended events can be parents. This enforces an acyclic chronological graph. Queries use a visited set and depth bound, and return deep copies. Load validation requires every stored edge to match the canonical edges derived from parent records, rejecting cycles and unresolved references. No update/delete/compaction API exists. Tests B/E/F/G/H/M cover these invariants.
