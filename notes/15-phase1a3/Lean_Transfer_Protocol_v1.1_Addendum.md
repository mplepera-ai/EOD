# Echoes of Divinity — Lean Transfer Protocol v1.1 Addendum

## Delta-bundle improvement

Starting with the next Codex checkpoint, lean deliveries should include a **small delta-only Git bundle** in addition to the text patch whenever the agent has access to the canonical Git repository.

Purpose: preserve the exact candidate commit object and parent relationship without transferring full repository history.

Recommended concept:

- bundle only the candidate commit and newly introduced Git objects;
- declare the accepted parent as prerequisite;
- keep full-history archives in chief-developer Tier A storage;
- keep `source.patch` and a complete lean source snapshot for transparent review.

The delta bundle should normally be small because it contains only checkpoint-local objects. It must never be replaced by a nested full-history bundle in routine transfers.

For the current Phase 1A.3 candidate, no delta bundle was supplied. Source integrity remains independently reproducible through the verified patch + accepted-source equality check; exact candidate commit-object verification is therefore deferred to the archival reconciliation step.
