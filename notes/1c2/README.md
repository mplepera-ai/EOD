# 1C.2 · Stories Travel

**Watch one story travel.** Open `game/project.godot` in Godot 4.7.2 stable. Open **res://preview/stories_travel.tscn** and press **F6**. F5 retains the Android benchmark.

```sh
godot --path game res://preview/stories_travel.tscn
```

1. Pause with **52 seconds left** in the drought. Choose **Rain**, tap the upper-left field, West Ridge, and confirm. Gold glints mark witnesses. Villager 6, at the far left above the houses, has no glint.
2. Resume for four ticks. At **48 seconds left**, pause and follow a teal speech bubble from 7 to 6. Tap a villager, clear selection and tap the other. The gesture fades in 3.2 seconds. You can still inspect both afterwards.
3. Check villager 9 for both sources and 25 by the upper-right field for neither. Leave the powers alone. With **36 seconds left**, inspect 12 for a less certain account. F7 saves to the stories slot, F8 restores paused. Replay starts a fresh island.

![Two brief conversations above West Ridge](images/01-talk.png)

| Witness | Listener |
|---|---|
| [![Villager 7 saw the rain and told 6](images/02-speaker.png)](images/02-speaker.png) | [![Villager 6 heard about the rain from 7](images/03-listener.png)](images/03-listener.png) |
| **7** saw rain at West Ridge. | **6** heard the report from 7. |

## Where the knowledge came from

Seed **910003**, plot **0** centred at **(−2000, −1000) cm**, one rain cast at tick **20**. All speakers and listeners emerge from the regular schedule. No IDs are supplied to the simulation to force a conversation.

| Villager | Actual source | Inspect |
|---|---|---|
| 7 | Saw rain 104 at the edge of its footprint. Chose to tell 6 at tick 24. | [Speaker](images/02-speaker.png) |
| 6 | Outside the rain radius, 500 cm from 7 in commons 4. Heard claim 150, “Rain at West Ridge.” | [Listener](images/03-listener.png) |
| 9 | Saw 104 and heard claim 155 from 8. Memories 62 and 70 remain separate. | [Both](images/04-both.png) |
| 25 | Neither a witness nor a listener at tick 24. | [Unaware](images/05-control.png) |
| 12 | Saw 104, then heard a tentative account from 13 at tick 36. The question mark expresses uncertainty. | [Differing account](images/06-tentative.png) |

**Direct chain** · Rain 104 → observation 114 → unsure interpretation 115 → memory event 116, record 60 owned by 7. No belief change.

**Spoken chain** · Decisions 146 and 147 chose each other. Claim 150 names 7 as speaker and 6 as listener, with parents 116, 146 and 147. Observation 151 references only 150. Villager 6 independently considered a keeper in interpretation 152. Event 153 wrote memory 69. Event 154 added 210 recognition toward public legend 56. The other five dimensions stayed at zero. These internal details are confined to the [review trace](evidence/candidate/stories.txt).

## Independent review

Compare with [1C.1 Local Witnesses](../1c1/README.md) and read the [combined 1C review note](review.md) and [verification receipts](verification.md). Check whether the moving bubble is easy to follow, whether the two sources are distinct and whether a hesitant account reads naturally. The display shows the current personal account and keeps earlier memories in the save.

This is a draft handoff. Independent 1C acceptance is pending. Device testing and optimization are deferred. Work stops before 1D.1.
