# What makes a trip valid

The new scene opts into the **settlement** profile through `app/gameplay/starting_island.gd` and `app/bootstrap/world_session.gd`. The same handcrafted island holds 40 permanent villagers, four commons and three stones. Each commons gains a table and a mat, each with one place. These are authored sites with short straight approaches.

## Available actions

The existing selector in `ai/humans` scores six possible actions. Phase 0B supplies feasibility and publishes a decision. Its planned end alone cannot grant an effect. All new numbers below are provisional scenario inputs or effects.

| Choice | Feasibility and target | Outcome |
|---|---|---|
| eat | food_available, target 0 | At the table subtract up to 1200 hunger basis points, floor zero. |
| rest | rest_available, target 0 | On the mat subtract up to 1000 energy need basis points, floor zero. |
| socialize | social_partner_id, reciprocal current targets | Discuss an eligible account under the 1C.2 rules. No generic social bonus. |
| idle | Always available, target 0 | Wait for the next decision. No task effect. |
| seek_care, seek_safety | care_available and safety_destination_available stay false | No service or simulated success. |

The three outer-lane residents per household have clear approaches. Their initial hunger and energy pressures are 600 and 1900 at the middle column, 2100 and 400 otherwise. Social pressure starts at 1800 as in Stories Travel. Table and mat service opens for ticks 0–11, 24–35 and 48–59. Other villagers still take part in ordinary maintenance and conversations. No player order or forced choice enters the selector.

## One clock and one publisher

1. At opening, `simulation/humans/settlement_routine.gd` offers the new context, calls the existing decision path without a drift tick and reserves in ascending actor ID order. The first eligible actor wins each free place. A loser gets one blocked record for that decision. A new decision can compete again.
2. The session advances its detached world and ledger one fixed tick at a time. The task binds actor, decision event, action, target, interval, home, destination, coordinates and previous task event. The site is separate from the selector's target. Each task record identifies the actor, site, actual position, decision, phase, timing and previous cause.
3. For a decision at D, departure at D+1 clears membership. Integer centimetre waypoints reach the reserved site at D+6. At D+8, execution requires the live matching decision, stationary membership at the exact point, exclusive occupancy and available service. Only the matching need changes. Threshold events follow the completion event. Invalidated work has no remote benefit. A repeated arrival or completion fails before any trip changes.
4. The return clears membership on the next tick and reaches home at D+12. Finished work retains its decision until normal reevaluation. Lifecycle lives on the task. A different actor's intervening event cannot change the authorizing decision. The 1B.2 latest-decision check stays intact.
5. Every 12 ticks, after homecoming, clear old jobs. `simulation/humans/story_exchange.gd` captures current presences, plans nearby pairs, combines partner and fixture contexts, then calls ordinary drift and decision maintenance once. Only two fresh reciprocal choices may produce a claim. The existing same-site, stationary, 600 cm, cooldown, two-per-window and three-per-origin rules apply. The claim records the speaker's position and status. Reserve fresh non-social work after claims.
6. Weather and local observations follow that tick's work. Commands at the published boundary use the current quote and location. The settlement path skips the old standalone scheduling path. A failed draft never replaces the published world or ledger.

## Persistence and display

`simulation/environment/dry_spell.gd` adds jobs only to version 5 of the scenario payload. The outer save schema stays at 3. The existing save service verifies old integrity and semantics, migrates detached legacy data where required, validates and re-signs through the shared helper. Existing historical, rain, powers, witnesses and stories saves keep their own profiles.

In `persistence/snapshots`, `spell_validation.gd` dispatches to `settlement_validation.gd`. It restores registration, original positions and initial needs, resets human streams, then runs the production opening, advance and cast paths against the recorded commands. It re-quotes at each historical tick and compares typed world and ordered events, including claims, travel, need changes and RNG. The witness and story validators recognize the new profile and its time-specific evidence. This replay depends on this island's registration order and the 72-tick bound. Larger worlds would need separate cost review.

`preview/working_settlement.tscn` and its script draw the tables, mats, bowl and moon. A single scene callback poses pooled proxies from detached completed views and fractional tick time. The simulation never reads a mesh transform. `presentation/read_models/inspection_view_builder.gd` and `presentation/ui/inspection_panel.gd` show activity separately from the decision and remembered account. Selection follows entity ID through camera and pool changes. There is no pathfinder or crowd collision model.

## Design limits

Reviewed Phase 1 Rev A, especially 61, 63, 64, 67, 69, 70 and 73–75, alongside Phase 0 clock, event, save and spatial contracts and 0B records 22–28 and 37. Document 74 supplies the delivery sequence. The limited executor resolves the gap between a scheduled intention and a physical consequence. Site membership governs travel, the environment owns crop changes and people retain agency. No material conflict requiring an ADR was found. Utility, hysteresis, belief and scoring formulas remain unchanged. Broader phase gates, including the later focus review, remain open.

Future watering would require an authorized action and target, an availability source and a field-owner transaction at arrival. A collective response would require individual evidence, eligible participants and a bounded reservation rule before group effects. Neither is enabled. There is no emergency allocation, prayer, general farming or inventory here.
