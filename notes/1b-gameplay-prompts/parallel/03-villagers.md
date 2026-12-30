# Session 3 | Movement and choices

[Session map](README.md) · [Read the working agreement first](contracts.md) · [Handoff](handoff.md) · [Integration](integration.md)

Branch `prototype/living-village-ai`. Start from `7156d5c8ac0216bc169156a94a5b321b247c61db` for a new lane. Resume existing work from its verified handoff. Execute only the milestone dispatched.

**Player outcome.** People walk at believable speeds, weigh competing responsibilities and explain what actually happened.

Own `game/prototypes/eod_agents/` and `notes/parallel/villagers/`. Supply a direct `res://prototypes/eod_agents/people_demo.tscn` and a deterministic headless probe. Reuse production needs, task descriptions, decision scoring and read models where possible. Keep experimental scheduling isolated. B owns material claims and committed site state.

### V1 · Fix the appearance of synchronized sprinting in a sandbox

Measure departure ticks, actual path distance, elapsed simulation time, speed percentiles, crowding and blocked trips for the inherited 40 people on quiet and Rain. Recheck the 12-second pulse and the observed 20.9 m/s peak. Avoid basing the result solely on animation labels. Compare short, long, laden and interrupted trips. Derive arrival from distance and speed. Stagger nonurgent work deterministically without delaying shared emergencies or corrupting the production RNG stream.

Test an initial walking range of 1.0–1.6 m/s and slower laden motion as tuning proposals. Compare at 1× and 4×. Check whether the existing job leases expire before a slower worker arrives. Surface lease assumptions to B. Exercise paths around the meal table and a moved stone. If a path closes, wait or replan explicitly.

**Exit** — matched 60-second videos or frame strips, raw paths and timing, speed and departure histograms, expiry failures and a motion trace for G. The same committed tick should reproduce the same position regardless of frame rate.

### V2 · Offer genuine alternatives

Use at least three scenarios — hungry worker choosing food or timber, tired carrier choosing rest or a short trip, and a believer choosing company or prayer. Generate multiple valid offers only where supported. Preserve a real idle fallback. Record eligible choices, excluded reasons, scores, modifiers, tie-breaks and household constraints separately. Keep a scored preference distinct from the household's ability to award a claim.

**Exit** — compare with zero genuine pairs among 5,464 quiet decisions and one among 5,510 Rain decisions. Demonstrate cases where changing one relevant input changes the choice, and an unrelated change does not. Preserve a single-offer control, a no-offer control and Fern's event 751 in the legacy reference. Never manufacture options just to raise a percentage.

### V3 · Coordinate a small crew

Use the shared example. One worker cuts, another carries or builds. Propose a claim, wait for B's response and navigate to real work positions. If B is absent, use fixed acceptance and refusal records. Test two workers reaching one remaining log, a meal break, exhausted supply, a blocked site and a worker leaving halfway. Record whether the next worker resumes, waits or reassigns.

**Exit** — a reproducible chain from need to offer to chosen work to receipt or explicit refusal. Publish the worker timeline and reason text. Demonstrate zero work before arrival and zero stock creation by the AI.

### V4 · Give 40 villagers different days

Introduce limited skill preferences, household obligations and changing social partners in the sandbox. Compare workers, caregivers, farmers, haulers and builders. No permanent job lock. Measure food and rest access, prolonged inactivity, partner diversity, unfinished work, travel share and site contention. Check that homes still progress without neglecting meals or water carrying.

**Exit** — two 1,800-tick runs with per-person results, a sample of three contrasting days and an explanation of each unusually long wait. Separate walking from productive labor.

### V5 · Challenge the settlement

Remove a resource, close a path, interrupt construction, introduce an urgent crop need and test a shrine competing with a home. Verify stable replays, fair resolution, bounded waiting or recorded reasons for delay. Show what the villagers do if the player never intervenes.

**Exit** — stress report with the first bad tick for each failure, a trace for G, and capacity and cancellation requirements for B and F. No changes to the production household allocator.

## At each stop

Update your own handoff. Return a short summary, evidence link, branch and tested SHA, one unresolved decision if needed, and a message naming the next eligible V milestone. Never advance by changing another session’s files.
