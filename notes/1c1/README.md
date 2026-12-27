# 1C.1 · Local witnesses

**Play** · Open `game/project.godot` in Godot 4.7.2 stable. Open **res://preview/local_witnesses.tscn** and press **F6**. F5 still starts the Android benchmark. The [rain](../../game/preview/README.md) and [five-power](../../game/preview/POWERS.md) scenes remain available.

```sh
godot --path game res://preview/local_witnesses.tscn
```

1. Let the drought reach **52 seconds left** and pause. Select **Rain**, tap West Ridge, the upper-left plot, and confirm. Watch the soil change, then look for brief gold glints. The animation finishes while time is paused.
2. Tap a person near the crops, then **Clear selection** and try another. Villager 13 stands on the upper edge of the wet field, 11 to the left, 7 above the houses and 25 by the upper-right field. The card shows one direct memory. No glint is needed to inspect someone.
3. F7 saves to the dedicated witnesses slot. F8 restores paused without replaying reactions. Wait six ticks and rain there again to see 11 reconsider. Replay starts over with five reserve.

![Local shower and nine attention cues at West Ridge](images/01-shower.png)

| A nearby witness | An out-of-range villager |
|---|---|
| [![13 asks about the keeper](images/02-near.png)](images/02-near.png) | [![25 has no direct memory](images/05-distant.png)](images/05-distant.png) |
| **13** wonders if the valley keeper intervened. | **25** remembers nothing unusual. |

[11 suspects a passing cloud](images/03-cloud.png) · [7 is unsure](images/04-edge.png). Captured from the production scene at 1280×720 on desktop Vulkan Mobile with llvmpipe and simulated touch.

## What one shower did

Seed **910003**, tick **20**, plot **0**, centre **(−2000, −1000) cm**. One event, nine changed beds, nine witnesses in order from 7 through 15. Distance is to the nearest changed bed centre. The limit is 2,102,500 cm². [Full observer log](evidence/candidate/witnesses.txt)

| ID or fixture | Squared cm | Quality / 10,000 | Result or exclusion |
|---|---:|---:|---|
| 13 | 2,500 | 9,390 | Possible keeper |
| 11 | 1,002,500 | 5,142 | Passing cloud |
| 7 | 2,072,500 | 598 | Unsure |
| 6 | 2,822,500 | — | Beyond radius |
| 25 | 16,002,500 | — | Beyond radius |
| Walking at 1,449 / 1,450 / 1,451 cm | — | positive / 470 / — | In / in / out |
| Indoors at a bed | 0 | — | Incompatible interior |
| Asleep at a bed | 0 | 0 | No attention or human side effects |

**Causal trace** · Rain **104** spent two reserve. Events 105–113 put nine beds into recovery. Villager 13's observation **133** recorded a shower, West Ridge, wetting and lifting stalks. Interpretation **134** scored cloud 5,833, possible keeper 6,407 and unsure 2,612. Event **135** created memory **66**. Event **136** linked 134 and 135, adding 231 recognition and 109 trust toward public legend **56**. No devotion changed. Caster **55** was never a candidate. Villagers 7 and 11 retained their evidence without a belief update.

## Independent review

Start with the [verification record and commands](verification.md). Compare the two cards and test whether the distance gradient, legibility of glints and provisional keeper reading convey uncertainty. Recheck the hidden-input comparison, rollback injection and restart evidence before accepting any change to eligibility or scoring. The [implementation notes](implementation.md) describe the data boundary and changed files.

This branch is ready for independent checkpoint review. Formal acceptance, hardware runs, profiling and tuning remain open. Work stops at direct perception. **1C.2 · Stories travel** has not started.
