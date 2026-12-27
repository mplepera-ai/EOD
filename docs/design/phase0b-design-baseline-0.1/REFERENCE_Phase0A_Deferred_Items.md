# Phase 0A deferred items

## P0A-DEFER-001 — Autosave cold-start discovery

**Status: OPEN — blocks acceptance of any future playable Resume feature.**

Owner: Chief Developer / future autosave-resume slice. Recorded by the Phase 0A.1 correction dispatch (CD-03 / Claude D.2).

`load_autosave(generation)` is a low-level rotation/recovery API that assumes the caller already knows the correct generation. It is **not a cold-start discovery API** and **must not be used for a playable Resume flow**. Wrong-generation input can silently select a stale but valid slot; a successful load does not establish that the newest save was found.

A future authorized autosave/resume slice must implement self-discovering ordering and test cold process restart, out-of-order slots, and corrupt-slot fallback. The slice may choose persisted monotonic generation metadata or an atomic profile index, but no design is selected or implemented here. Acceptance of playable Resume remains blocked until that work is implemented, verified and reviewed.

Phase 0A.1 preserves current low-level rotation/recovery behavior. No regression test blesses stale-slot selection as desired behavior. This deferral does not authorize gameplay or autosave redesign.
