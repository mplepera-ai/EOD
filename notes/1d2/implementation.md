# How the village responds

## A visible cause for a decision

The first signal at West Ridge is physical. At tick 14 at least three beds are drooping. Event 148 groups transitions 142, 146 and 147 into one field warning. Villager 15 is within 1,750 cm. Observation 164 leads to interpretation 165 and memory event 166. At tick 24, decision 185 cites 165 and selects fetching water for site 60. At the same time villagers 11 and 13 discuss wilting with 12 and 14 through claims 198 and 202. These IDs belong to the silent run on seed 910003.

The other two fields reach their own warning thresholds at ticks 25 and 35. Each stand produces at most one warning. Ordinary bed changes retain the existing 260 cm radius. A new work offer requires a living, stationary villager with a direct wilting memory of that field, current proximity and eligible plants. A claim permits conversation but does not qualify someone as an eyewitness. Wilting reports use the existing claim limits, named distortion draw and ordinary or uncertain interpretations. Neither a wilt report nor watering is evidence for a supernatural reading.

## Scope and ownership

| Paths within game | Reason for the change |
|---|---|
| app/gameplay/starting_island.gd, app/bootstrap/world_session.gd | Opt into the drought profile through the session. Retain 40 villagers, home commons, tables, mats and stones. Append three fields, a pond landing and a wilderness edge. |
| ai/humans/action_context.gd, utility_selector.gd, domain/humans/human_schema.gd, simulation/humans/human_maintenance.gd | Admit an optional field offer, trace its evidence and validate the selected site. Fetching and tending use the existing hunger pressure, no new trait weights, ordinary continuation and sorted tie resolution. Watering is the delivery leg of fetching. |
| simulation/humans/settlement_routine.gd, field_response.gd | Run daily and field trips inside one executor. The new scenario retains recurring service windows after tick 72. Earlier scenarios retain their original endpoints. |
| simulation/environment/dry_spell.gd | Apply a grouped physical change to the same cells as rain, retain a signed harvest record and stop drying after tick 66. |
| simulation/humans/local_sight.gd, local_readings.gd, story_exchange.gd | Resolve a local stand-level cue, allow reports about wilt in this profile and keep the supernatural candidate list limited to the existing topics. |
| persistence/snapshots/validation.gd, schema2_snapshot.gd, spell_validation.gd, settlement_validation.gd, witness_validation.gd, story_validation.gd | Gate extended decision traces to the opt-in profile. Replay commands, public geometry, witnesses, labor and weather with the production systems and compare the typed world and ledger. |
| presentation/read_models/inspection_view_builder.gd, preview/drought_silence.gd and scene, first_miracle.gd, divine_powers.gd, valley.gd | Project personal evidence and activity, animate pooled movement and a single bucket, distinguish lost beds, retain power feedback and compare harvests without pausing. |
| tests/drought.gd, drought_boundaries.gd, drought_restart.gd and preview/drought_capture.gd | Run the route matrix, adversarial controls, cold starts and rendered inputs. Scripts and receipts live in notes/1d2. |

## Provisional water and timing rules

Two whole loads are available. At every published boundary **free + reserved + carried + delivered = 2**. A single landing serves one carrier per window. The first eligible decision in actor order reserves the load and the field. A competing decision gets one blocked record. An unchanged decision never retries the same work automatically. This can leave a load unused even when another field is suffering. Each field can receive one load in this dry spell.

| Relative tick | Authoritative result |
|---|---|
| D | After previous trips finish, combine personal field feasibility, daily services and social offers. Run maintenance, publish material choices, exchange eligible claims once, then reserve field and household places. |
| D + 2 | A tender advances up to three recovering beds with at least 3,500 moisture by one recovery tick. No moisture is added. |
| D + 4 | The carrier reaches the pond at (−1260, 480) cm. Check the target again. Move one held unit to carried. |
| D + 10 | Require the same live decision and actual field membership. Spend the carried unit only on effective delivery. Add 4,800 moisture per eligible bed, capped at 10,000, in stable order on up to three dry, stressed beds. |
| D + 12 | Return home before the next maintenance pass. A new decision is needed for fresh work. |

A canceled trip returns the reservation or carried unit and heads home. If rain removes the need before pickup or delivery, that boundary cancels the work. A displaced or replayed trip cannot commit. A fully lost plot has no eligible beds. Silence gives villager 15 reservation 206, pickup 240 and delivery 263. The next cadence admits villager 23 ahead of six contenders for the last load. Villager 11 tends West Ridge at tick 38. The second load reaches East Meadow at 46. Tending there completes at 50.

Physical changes precede their witnesses. Each tick finishes scheduled work before weather. A player command at that published tick follows both. At tick 34 the first delivery changes bed 1 from 1,150 to 5,950 before the 100-point weather loss. A shower at 34 still pays its own reserve cost. A shower at 29 instead leaves the pond load available again by 34. Labor never debits divine reserve.

The dry spell ends after the weather step at 66. Three consecutive ticks below 3,500 cause stress. Seven below 1,400 cause irreversible damage. Normal recovery takes five ticks. After the dry spell, evaporation stops. Exposure, recovery, commands, observation, claims and maintenance continue on the same clock. The harvest counts beds still alive at that boundary. Later water can wet dead soil but cannot restore a lost plant or rewrite the comparison.

## Compatibility and limits

The outer schema remains 3. Only the new profile uses spell payload version 6. Older saves keep their own rules. The unchanged save service checks old integrity and semantics before detached migration, validation and shared re-signing. The scenario rebuilds positions and needs from registration, re-quotes historical powers, and verifies cells, reservations, RNG, decisions, claims and order before atomic publication. The prior comparison is scene-tree metadata outside the snapshot. Replay initializes a new world. No player-facing Resume or autosave catalog was introduced.

Rev A 61–75, especially 62, 64, 66, 67, 69 and 70, were read alongside the Phase 0 clock, event, numeric and persistence contracts and 0B records 22–28 and 37. Document 69 authorizes a narrow extension to the earlier six-action vocabulary. Its action requirement and Document 25's unchanged-intent rule are both respected. The new scenario gives residents outside the meal lanes starting hunger of 1,300 basis points to support practical choices. No score, belief rule, coordinate representation, command boundary or save ceiling changed. No new Document 74 ADR trigger identified. The assignment is an isolated development handoff. Formal phase review and the later sacred-focus checkpoint remain separate.

The single landing, straight routes, initial needs, fixed allowance and effect sizes are authored assumptions for review. There is no pathfinding, inventory, trade, hydrology, scripted rescue or game-over. Long sessions accumulate history and full validation replays it. Device cost and indefinite save growth are unverified.
