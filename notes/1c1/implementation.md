# From a power to a personal memory

## Publication order

1. In `game/app/bootstrap/world_session.gd`, preview produces a detached quote. Casting rechecks the complete typed command, including its tick and serial. Nothing reacts to aiming. Each accepted operation uses a detached world and forked event ledger. Scheduled maintenance precedes weather at each tick. Paused casts follow that tick's weather, in command order.
2. `game/simulation/environment/dry_spell.gd` applies the existing physical rules and adds visible properties only for the opt-in profile. A cast and any immediate crop deltas form one physical batch. The session records every draft first, with stable event IDs. An immediate crop transition creates no second shower. Later weather transitions are independent events.
3. `game/simulation/humans/local_witnesses.gd` takes those recorded events in order, freezes villager presences before another operation can move them and calls `local_sight.gd`. The spatial frame changes only when the sorted presences differ. Frames are keyed by first event ID, so even two casts at the same paused tick may have different witnesses. Each eligible person goes separately through the existing Phase 0B meaning service in ID order, with their own perception and catalog.
4. Observation → interpretation → memory → any resulting belief change. The session validates and publishes the entire operation together. An aborted social step discards the physical draft, costs, IDs and draws. A checkpoint requested during publication waits until success or rollback. The stored `through` ID prevents redelivery. No pending queue crosses a save.
5. `game/preview/local_witnesses.tscn` and its script extend the existing five-power scene. `first_miracle.gd` routes checkpoint writes through the session. Gold rays start after 0.2 seconds and expire at 2.8 seconds. Only new completed observation IDs can trigger them. The pooled proxies supply screen positions. `game/presentation/read_models/inspection_view_builder.gd` and `ui/inspection_panel.gd` show the latest personal intervention evidence, falling back to the latest local crop change. The display never computes eligibility.

## Provisional perception content

All authored commons are outdoors. Stationary and walking observers are aware. Interiors are excluded and other states have zero attention. This intentionally models no building-by-building occlusion. Compare squared integer centimetres to the inclusive squared radius. Inside, use the fixed-point helper to compute 10,000 minus rounded 9,500 × squared distance / squared radius. The unchanged Phase 0B perception rule combines distance quality with full outdoor visibility and the attention below. The 5% floor keeps the exact edge perceptible.

| Cue | Radius cm | Attention bps | Public evidence and reason |
|---|---:|---:|---|
| Rain | 1,450 | 9,400 | Broad shower, local wetting, named plot and posture on nearest changing bed. Lowest bed ID breaks ties. |
| Growth | 1,000 | 8,700 | Smaller patch of visibly sprouting crops, named plot. Same nearest-bed rule. |
| Healing | 850 | 7,600 | Someone looks steadier at the recipient's position. Subtle at distance. |
| Stone | 2,200 | 9,100 | A conspicuous displacement requires both endpoints within range. A crossing alone conveys nothing. |
| Sign | 2,300 | 10,000 | Bright light at creation, exclusive expiry four ticks later. No continuous polling or retroactive observation. |
| Later crop change | 260 | 5,300 or 6,000 | Local wilting, upright stalks or the more visible loss of one bed, with plot. No inferred intervention. |

`local_readings.gd` accepts only the projected typed facts, quality, an owner-checked prior and the public hypothesis ID. Mundane and uncertain readings compete. At quality ≥4,800 an abrupt change may suggest a keeper. A matching prior adds 1,400 support to that possibility. Helpful appearances may support trust. Trait weights use skepticism, curiosity and caution. The existing scorer, named tie stream, utility and belief arithmetic are unchanged. Neither objective tags nor private numbers, designer flags, camera state or causal IDs enter that decision.

## Persistence and design limits

`game/persistence/snapshots/spell_validation.gd` replays physical records. `witness_validation.gd` validates the presence frames, historical clearance and healing positions, eligible order, projection, full catalog, memory anchors and watermark alongside the Phase 0B arithmetic and edge checks. The optional spell block is v3 only for new witnesses sessions in schema 3. Legacy rain v1 still goes through the parent's verified detached migration and shared signature helper. Rain and powers v2 retain their shapes and slots. No existing profile is silently promoted or given retrospective knowledge.

Reviewed Rev A 60–75, especially 63, 66, 67, 70 and 72, with Phase 0 spatial, numeric, event, RNG and save contracts and 0B 26–28 and 37. The following scope choices matter for review.

- The parent handoff describes a separate post-publication consumer. This checkpoint requires atomicity. The consumer reads the sealed physical batch inside the transaction before anything is externally visible.
- Document 68 addresses later recognition. Here the local legend is a separate, provisional public hypothesis. It cannot assign credit to the hidden player or grant a social reward on cast. Any future identity resolution needs separate review.
- Under 74 this assignment stops before rumor or any new action executor. Full WHY navigation, formal gates and the existing autosave/resume deferral remain open. No scoring or belief formula change requires an ADR here.
