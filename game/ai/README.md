# Phase 0B.2 intent selection

`humans/action_context.gd` is the minimal explicit production provider boundary. Inputs contain exactly four booleans and a social partner ID (zero or another existing villager). It supplies no world search, resource, relationship or execution model.

`humans/utility_selector.gd` excludes infeasible actions before scoring. Stable action-key order is eat, idle, rest, seek_care, seek_safety, socialize. Document 25 need urgency / 100 is base desire; idle uses 5. Centered trait contributions use the shared signed fixed-point helper. The ordered modifier chain applies trait and neutral context (10,000) only, then the +5 continuation adjustment and 0..10,000 clamp. Memory/belief, culture/social, skill/confidence and environment/opportunity scoring terms remain absent under ADR-033.

Exact ties draw only from `human.utility_tiebreak` after stable ordering. The trace returned by selection is the trace written to the material decision event. Persistence verifies trace components and selection without drawing RNG or reconstructing a new explanation. No action is executed.
