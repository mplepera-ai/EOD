# 1D.1 · A Working Settlement

**Watch breakfast above West Ridge.** Open `game/project.godot` in Godot 4.7.2 stable. Run **res://preview/working_settlement.tscn** with **F6**. F5 still launches the Android benchmark.

```sh
godot --path game res://preview/working_settlement.tscn
```

1. Let the island run at **1×**. Leave the powers alone. Look above the upper-left cottages for the gold bowl and blue moon. At **69 seconds left** pause and tap the villager under the bowl. Villager 9 is walking to the table. Clear selection and tap 10 nearby to see who missed out.
2. At **66 seconds left**, 9 is eating and 8 is lying on a blue mat. Neither has gained relief yet. Select 9 again. At **64 seconds left**, hunger drops from **21% to 9%**. Follow 9 home. Switch to **Fast** to watch another round.
3. To see a conversation, pause at **52 seconds left**. Select **Rain**, tap the upper-left field and confirm once. At **48 seconds left**, follow the speech bubble to 6 above the leftmost cottage. The mint line describes the activity. The gold lines say **Heard from 7** and **Rain at West Ridge**.
4. **F7** pauses and saves to the settlement slot. **F8** restores paused. Tap the same person again to inspect. **Replay** starts a fresh island.

![Villager 9 walking above West Ridge while three other households start their day](images/02-travel.png)

| [Planning](images/01-plan.png) | [Contested table](images/03-blocked.png) | [At the table](images/04-arrived.png) |
|---|---|---|
| [![8 resting](images/05-rest.png)](images/05-rest.png) | [![9 after eating](images/06-result.png)](images/06-result.png) | [![6 heard about rain](images/07-claim.png)](images/07-claim.png) |
| 8 on the mat | 9 after eating | 6 after talking |

## Check the causes

Seed **910003**, commons **4**. Coordinates below are integer centimetres in X, Z order. The first two rows require no input. Event IDs are from the [recorded run](evidence/candidate/settlement.txt).

| Actor | Decision and reservation at tick 0 | Departure at 1 → arrival at 6 | Completion at 8 → home at 12 |
|---|---|---|---|
| 8 | Rest 46 → 58 | 70 from (−2500, −2850) → 78 at mat 53 (−1500, −2140) | 86 reduces energy need 1900 → 900, then 94 |
| 9 | Eat 47 → 59 | 71 from (−2000, −2850) → 79 at table 52 (−820, −2250) | 87 reduces hunger 2100 → 900, then 95 |
| 10 | Eat 48 → blocked 60 | Stays home. The single place is taken. | No meal or repeated failure. |

Decision 48 intervenes between 47 and 59. At tick 3, villager 9 is between sites at (−1528, −2610). At 12, ordinary maintenance raises hunger to 1120 and 9 chooses idle.

With one rain cast at tick 20 on plot 0 (−2000, −1000), event 160 reaches 7. At tick 24, 7 and 6 are already together in commons 4. Their decisions 202 and 203 and the speaker's memory event 172 support claim 220 at (−3000, −2850). Villager 6 hears the report. Villager 25 knows nothing about it. No trip or need relief is required to speak.

## Independent review

Try the first two steps before using any power. Check whether you can distinguish an occupied table, a blocked villager and a completed meal. Restore during a walk, change speed and watch for a second benefit. Compare the listener with the speaker after rain. Review the [execution and persistence rules](implementation.md) and [verification record](verification.md).

This is a draft for review. Hardware testing and optimization remain deferred. Work stops here, before 1D.2.
