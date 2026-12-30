# Forest Growth and Spring · Player trial

[Watch the trial](grove.webm) · [Run the scene](../../../../game/prototypes/eod_miracles/grove/grove.tscn) · [Open the handoff](../HANDOFF.md) · [Inspect the 37 water samples](water.csv)

![A mature willow over the wet channel. The dry plot still holds a sapling.](mature.png)

## Try three routes

Use Godot 4.7.2 with a disposable profile. In the lab's F6 entry [miracle_lab.tscn](../../../../game/prototypes/eod_miracles/miracle_lab.tscn), choose **Forest & Spring**. Switching studies starts a clean fixture. To open the grove directly on Windows, run the following from the repository root with the console executable on PATH.

```powershell
$Godot = (Get-Command Godot_v4.7.2-stable_win64_console.exe).Source
& ./notes/parallel/miracles/M2/verify.ps1 -Godot $Godot -Play
```

- **Leave the land dry.** Press 4× and let all 36 ticks pass. Both saplings stay at zero growth. The sealed spring retains all 47 L. Press Field notes to see when watering would have been useful.
- **Open the spring alone.** Restart. Tap the rocks on the left or choose Spring. Check the quoted price and confirm. Press 1× or Step. At tick 2 the willow starts using water, at tick 3 it has moisture left in its root soil, and at tick 13 it reaches maturity. It produces zero loose wood while standing.
- **Accelerate regrowth.** Restart, open the spring and step three times. Select the willow or Forest Growth, confirm and continue. The same tree matures at tick 10. Try Harvest test to simulate a material-owner reply. The stump and three ground logs appear together. The two logs by the house belong to the household throughout.

Aiming pauses the fixture. Use Cancel, Escape or Pause to clear an aim. Switching away from the window also cancels it. Confirmation changes only the current tick. The next tick requires Step, 1× or 4×. Closing the study discards its run. Clicking the cottage, dry control or an unready tree explains the refusal without spending reserve. Field notes pause the clock and show the stage history and measured water checks.

## Film guide

| Elapsed | Evidence | What to look for |
| --- | --- | --- |
| 0.0 s | [Opening](opening.png) | Sealed source, both saplings, stored pair and zero loose wood. |
| 1.3 s | [Blocked](blocked.png) | An attempted cast on cottage 501 fails at full reserve. |
| 2.4 s | [Spring quote](quote.png) | Two reserve proposed. The 47 L have not moved. |
| 6.9 s | [Root plot](wet.png) | At tick 3, 35 L remain at the source and the root bed retains 1 L. Growth is eligible. |
| 9.3 s | [Leafing](leafing.png) | Tick 4, four points after one boosted wet tick. |
| 11.3 s | [Young](young.png) | Tick 6, eight points. Spring alone would have produced five. |
| 15.3 s | [Mature](mature.png) | Tick 10, fully grown. Nothing has been harvested. |
| 18.3 s | [Harvest](harvest.png) | Same tick after a separate confirmation. Only the fixture creates loose 304-1 through 304-3. |
| 20.4 s | [Last release](spent.png) | Tick 12, exhausted source, 6 L in transit and 5 L already out. |
| 26.4 s | [End](end.png) | Tick 36, all 47 L accounted for. |
| 27.6 s | [Field notes](notes.png) | Compare all six water readings and the times of the visible changes. |

## What the experiment measures

The unmodified [first-home input](../../../../game/prototypes/eod_miracles/first-home.json) supplies household 101, plot 501, the initial zero loose stock and a reference yield of three. M2 uses its own detached example. It introduces a living willow 304, a matching dry control 305, source 701 and an explicitly pre-existing pair `prior-101-A` and `prior-101-B`. Those two are stored, never offered for construction. No original tree 301–303 is replaced or harvested. M1's external 300-1 is absent. This scene has no bridge to a live village.

### Water

The trial has one 47 L source and three downstream reaches. Each tick starts with at most 4 L of release and the **previous** tick's transfers. Each reach adds its input to the previous pool, absorbs as much as allowed by rate and free soil capacity, keeps the permitted surface amount and passes excess forward. Each internal transfer waits one tick. Only the final spill crosses the boundary.

| Reach | Soil capacity | Infiltration limit per tick | Surface capacity |
| --- | ---: | ---: | ---: |
| Spring gravel | 4 L | 1 L | 2 L |
| Willow roots | 9 L | 2 L | 3 L |
| Outlet bank | 3 L | 1 L | 2 L |

The control plot has no inflow. A wet root bed uses 1 L per tick, including evaporation. The spring and outlet each lose up to 1 L every fourth tick, taking surface first. These fixed losses continue through maturity and simulated harvest to make the water comparison stable. This is a simplified water budget. It does not predict real tree consumption.

**Every tick** checks 47 L = source + surface + in transit + soil + total used + total outflow. The first three numeric columns after the tick in [water.csv](water.csv) are rates for that tick. Never add those to stored quantities. At tick 12 the last 3 L leave the source and 0 + 5 + 6 + 15 + 16 + 5 = 47 L. The tail leaves the outlet by tick 14. At tick 36 the entire budget is 38 L used and 9 L out. A late opening can end with undischarged or in-flight water, which still counts.

### Growth and work demand

Each wet tick contributes one point to a living, unobstructed sapling. A successful Growth trial contributes one extra point for up to three wet ticks, ending at maturity. The thresholds are 0, 3, 7 and 12 for sapling, leafing, young and mature. Concurrent boosts, an occupied plot, dry soil, one remaining point, maturity and a spent generation cannot receive another paid boost. On the repeated route, casts at 3 and 6 mature the tree at tick 8. A confirmed mock harvest changes the stage to stump and issues one receipt. Its identity stays spent even if the pile is removed in a test.

**Dry-season case.** At six inspections, suppose a gardener would need one 2 L trip if the root bed retained less than 2 L. This only estimates a job opportunity. No trip, water delivery or reservation occurs.

| Tick | 4 | 8 | 12 | 16 | 20 | 24 | Estimated trips |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Root soil with spring, L | 2 | 6 | 8 | 8 | 4 | 0 | 1 |
| Dry control, L | 0 | 0 | 0 | 0 | 0 | 0 | 6 |
| Willow without spring, L | 0 | 0 | 0 | 0 | 0 | 0 | 6 |

Opening the source would avoid five of six potential trips. Demand returns at tick 24. Faster growth alone changes none of these readings. An integrated work decision would still need the real need, competing offers, route, water source and valid arrival. The counts cannot be used as actual labor savings.

## Interfaces offered for review

[exchange.json](exchange.json) records a direct run through tick 10. It contains three accepted requests, their reserve deltas, observable effects and timber IDs. The film first tests a refusal, so its command serials differ. Event IDs and command IDs are separate. A zero command on a later stage is an environmental transition.

- **Foundation** can replay the accepted tick inputs through the existing prototype command boundary. A production mapping would need stable world IDs, versioned geometry, durable resource/command receipts and a joint commit with the material owner. No production save or new world schema is proposed here.
- **Graphics** gets position in local X/Z cm, stage, radius, duration and intensity in basis points. These sample radii are visual cues. The painted landscape is illustrative. Its screen positions are not calibrated to the first-home map.
- **Villagers** can consider visible water, leaf changes, a stump and loose wood when perception later permits. Only the public view belongs in that step. No command serial, numerical reserve, private stock or cost should be passed as observation. No perception, interpretation, belief or job is granted.
- **Building** must eventually authorize a harvest against a living, mature, unclaimed generation and actual completed effort, rechecking the site and physical IDs. The mock reply handles a single generation. It never deposits in a home, grants shelter, or uses the B branch. The current isolated prototype supplies no model of a second growing season after felling.
- **Economy** retains authority over pricing. M2 borrows the opening five reserve and Rain/Grow prices of two and one, the three-tick growth delay and three-point cap from [DrySpell](../../../../game/simulation/environment/dry_spell.gd) as trial assumptions. The spring opens once. There is no regeneration, devotion or prayer income. Existing crop moisture remains a different quantity from these litres.
