# Fire & Weather · M3 trial guide

[Watch the silent trial](storm.webm) · [Run and review the checkpoint](../HANDOFF.md) · [Tick table](routes.csv) · [Exposure samples](exposure.json)

**Can a gust spare the cottage?** Light D3 with Spark and press Step. The new fire appears one tile east at E3. Restart, repeat the cast and turn the wind north before stepping. The new fire appears at D2. The turn buys two ticks on this seed. It leaves enough fire for the returning wind to reach the cottage. Try putting it out at tick 1 instead.

![Spark preview at D3, with conditional spread odds and the cottage to the east](before.png)

## Play

Open [miracle_lab.tscn](../../../../game/prototypes/eod_miracles/miracle_lab.tscn) with F6 in the isolated project and choose **Fire & Weather**. [storm.tscn](../../../../game/prototypes/eod_miracles/storm/storm.tscn) opens it directly. Or run [verify.ps1](verify.ps1) with `-Play` following the [handoff](../HANDOFF.md). The experiment begins paused with Spark selected at D3. The two starting conditions restart the entire trial. Only D3's moisture differs. Restart retains that choice. Returning to Divine Hand starts a fresh fixture.

- Tap a tile or select a power. Both preview the footprint, debit and risk. With Gust, choose the direction the air will travel. The number on each power is its cost, replaced by the remaining delay while it cools.
- Cast explicitly. A refusal leaves reserve, events and random streams untouched. A valid flash on damp ground can spend reserve without starting a fire. Holding an aim pauses time. Cancel, Escape, focus loss and playback changes discard the quote.
- Use Step for the next whole tick or run at 1 or 4 ticks per second. The clock freezes at 16. All recorded routes end with no flames. Late player casts can leave a frozen fire at the limit.
- The three bars count accumulated ticks of adjacent heat. The darkened cottage is a warning on a proxy. No real building takes damage, needs repairs or grants work.

## Film guide

Frame numbers start at zero. The film uses the live viewport controls and a scripted clock at 12 frames per second. The final two sequences deliberately use different combinations from the matched single-intervention controls below.

| Frame | What to inspect |
| ---: | --- |
| [0](opening.png) | Full reserve, eastward wind, no fire. Columns A–I run east. Rows 1–5 run south. |
| [14](wet.png) | Wet D3 refuses ignition at 85% moisture. All five points remain. |
| [36](damp.png) | Damp E2 gives a paid 50% attempt. This preview is replaced before casting. |
| [57](before.png) | Dry D3. Ignition is certain. E3 is directly downwind, E2 damp, E4 rock. Side odds are 7% and 0%. |
| [91](east.png) | First tick after Spark. D3 and E3 burn. |
| [127](exposed.png) → [139](after.png) | At tick 4, G3 heats H3 for the first time. Tick 5 shows eight fires, two bars and three exhausted tiles along the middle row. |
| [158](gust.png) → [190](north.png) | Fresh Spark, then a three-tick north gust. D2 lights before E3 can. |
| [202](suppress.png) → [218](mist.png) | At tick 2 the five-cell cross at D3 catches D3 and D2. D1 still burns. [Small-window view](mist-small.png). |
| [232](strike.png) → [249](bolt.png) | Restart. Lightning costs two and ignites the same D3 tile as Spark. |
| [261](rain.png) → [278](shower.png) → [311](contained.png) | Rain at tick 1 covers nine cells and puts out both fires. By tick 7 exposure is still zero and one point remains. |

![The dry route at tick 5, with two exposure bars and eight burning tiles](after.png)

## Test model and arithmetic

The [patch](../../../../game/prototypes/eod_miracles/storm/fire_patch.gd) is a finite 9 by 5 test grid. Local X points east, Z south. Each tile spans 100 cm. Cell ID is zero-based row times nine plus zero-based column. D3 is 21, H3 is the cottage at 25. F1, E4 and I5 are rock. The other 41 tiles carry three fuel units each, total 123. No fuel crosses the boundary or grows back. The moisture index is a percentage for this trial with no evaporation, litre budget or connection to the M2 spring.

| Cast | Cost / delay in ticks | Footprint and effect |
| --- | --- | --- |
| Spark | 1 / 2 | Single tile. A visible spark attempts ignition. |
| Extinguish | 1 / 2 | Center and orthogonal neighbors. Requires fire in range. Quenches immediately and raises moisture to at least 75. |
| Gust | 1 / 3 | Turns the whole patch for three spreads, then east resumes. Redundant wind directions are refused. |
| Lightning | 2 / 4 | One bright strike with the same eligibility, chance and resulting flame as Spark. No chain or extra damage. |
| Rain control | 2 / 6 | Clipped three-by-three square. Quenches immediately and raises moisture to at least 90. A fully saturated area is refused. |

Reserve starts at five. Only Rain's price and delay and the initial reserve use [DrySpell](../../../../game/simulation/environment/dry_spell.gd) constants. All other prices, the cooldowns for new powers and the environmental responses are proposals. There is no worship income or regeneration. Each quote binds the tick, revision, target, direction, footprint, odds and cost. Accepted commands have a single receipt with the reserve before and after and an inclusive event range. An exact retry returns the existing receipt. A changed or expired request cannot spend. Preview IDs are transient and can leave gaps.

**Ignition.** Only unlit grass with positive fuel can ignite. Moisture through 20 gives 100%, 21–69 gives 50%, and 70 or more blocks ignition. Direct downwind spread uses this same threshold. Each downwind diagonal uses 15% of that threshold, rounded down. Arrows are conditional on ignition and show candidates for the next spread. A fire can make another attempt on a later tick.

**Order.** Read the flames present at the start of a tick in ascending ID order. Check the downwind fan in ascending target order, clipped to the grid. The first successful parent wins each destination. A burning orthogonal neighbor contributes one heat point per tick in total, capped at three. Each old flame spends one fuel even on its last tick. Publish ash, continuing flames or new ignitions in cell order. Newly lit cells first spend fuel and spread on the next tick. At the end of a gust, record the return to east. Suppression preserves remaining fuel and never undoes past exposure.

**Randomness.** An isolated [NamedRng](../../../../game/core/rng/named_rng.gd) uses seed 63 for the scene. Only uncertain attempts draw. The roll is the unsigned draw modulo 100, accepted below the threshold. `m3.ignition` and `m3.spread` are separate local streams. Animation uses phase functions only. [trace.json](trace.json) holds ordered commands, receipts, internal event parents, rolls, final stream states as lossless Godot text and per-tick snapshot digests. It is debug evidence, unsuitable as witness input or a live save.

## Matched results

All figures are from [routes.csv](routes.csv) at tick 16. Costs count accepted actions only. Fuel spent is the sum of the burning tile counts at the preceding 16 boundaries. For example, dry burns 54 of 123 units and leaves 69. Each instrumented route is also compared at seeds 7, 41 and 1901 for timing independence. Alternate seeds can change the outcomes.

| Route | First difference | Fuel spent | First heat / final bars | Reserve | Draws |
| --- | --- | ---: | --- | ---: | ---: |
| Dry Spark | D3 lights at 0, E3 at 1 | 54 | 4 / 3 | 4 | 28 |
| Wet Spark | D3 refused at 0 | 0 | none / 0 | 5 | 0 |
| Crosswind | North at 0, D2 at 1, east resumes after spread 3 | 51 | 6 / 3 | 3 | 29 |
| No fuel | Lightning at rock E4 refused | 0 | none / 0 | 5 | 0 |
| Rain after Spark | Both flames quenched at 1 | 1 | none / 0 | 2 | 1 |
| Failed cast | Altered Lightning price rejected before charge | 0 | none / 0 | 5 | 0 |
| Dry Lightning | Different flash and cost at 0, same fire and rolls | 54 | 4 / 3 | 3 | 28 |
| Extinguish after Spark | Both flames quenched at 1 | 1 | none / 0 | 3 | 1 |
| Damp Spark / Lightning | E2 lights on both at this seed | 33 | 4 / 3 | 4 / 3 | 18 each |
| Edge | I1 burns out at 3 without wrap | 3 | none / 0 | 4 | 0 |
| Quiet | No intent | 0 | none / 0 | 5 | 0 |

The first control comparison on damp E2 over seeds 1–32 gave 16 ignitions and 16 misses for each power, matched pairwise. The test checks the threshold on each draw. It does not assume a 50% observed split for other samples.

## Interfaces offered for review

- **G, graphics.** Read only `graphics` in [exposure.json](exposure.json). The center is in patch-local centimetres. A tile cue uses a 50 cm radius. Wind uses 500 cm centered on E3 and is clipped to the patch. Duration is in simulation ticks, intensity in percent. A new stage supersedes the prior view of the tile. Wind lasts three ticks. Other samples last one. The sample export selects flames on D3, E2 and G3, ash on D3 and all other stages. See [scenery](../../../../game/prototypes/eod_miracles/storm/heath.gd), [tile art](../../../../game/prototypes/eod_miracles/storm/patch_art.gd) and [effects](../../../../game/prototypes/eod_miracles/storm/effects.gd) for the original procedural artwork. No imported media.
- **V, villagers.** Only the filtered `perceived_facts` and quality belong to each proposed viewpoint. Outdoor and walled-off probes share (550, 350). A distant control is at (−500, 100). Synthetic visibility requires outdoors and Manhattan distance below 400 cm. With 8,000 basis points of attention, distance quality drops 25 basis points per cm. [MeaningRules.perceive](../../../../game/domain/humans/meaning_rules.gd) combines these inputs. Dry D3 at (350, 250) scores 2,000 outdoors and zero for both controls. Across 79 samples, 73 pass the outdoor filter. Exposed facts are stage, position and intensity. No divine source, command, reserve, work order or conclusion is visible. Real walls, attention, memory and interpretation remain with V.
- **F, foundation.** In the crosswind trace, command 1 spends one for events 1–2, command 2 spends one for event 3. Flame 4 at D2 points to ignition 2 and wind 3. Lull 13 points to wind 3. On the dry route, heat event 13 points to flame 11. IDs are run-local. A later integration would require owner-issued IDs, a validated tick boundary and restoration rules.
- **B and R.** The cottage only records heat. No material, damage, installation, shelter, task or repair receipt exists. The debit table is for review by R. Lightning currently trades more reserve for a brighter cue. Whether this deserves a different gameplay benefit, reach or price remains open.

## Reproduction

[verify.ps1](verify.ps1) runs [model checks](../../../../game/prototypes/eod_miracles/storm/test_storm.gd), [route comparisons](../../../../game/prototypes/eod_miracles/storm/test_routes.gd) and [viewport input](../../../../game/prototypes/eod_miracles/storm/test_weather.gd) in disposable profiles. The model driver tests fuel and moisture requirements, boundaries, cooldowns, exhaustion, refusals, altered requests and retries. The route driver compares all 17 snapshots including internal order and random state in single-tick and four-tick batches. The viewport driver independently pushes touch and mouse events, changes speed and compares eight routes at both rates with whole and split frames. The runner compares two fresh processes byte for byte and runs [an independent export check](check-exports.ps1). Running that check alone without arguments audits the recorded files. No production writer or save is involved in M3.

With `-Film`, the runner also records Mobile stills at 960×540 and the 1440×810 sequence. Keep free space for temporary frames. [film.txt](film.txt) maps the PNGs to the numbered JPEGs. The silent WebM was encoded locally from frames 000–330 in order through FFmpeg's MJPEG image pipe, 12 fps, libvpx-vp9, realtime deadline, cpu-used 3, CRF 18, zero target bitrate and yuv420p. [Decode check](decode.txt). No encoder is needed to play the scene or run the checks.
