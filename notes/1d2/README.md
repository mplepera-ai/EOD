# 1D.2 · Drought and Silence

**How much can the village save on its own?** Watch the first dry spell without casting. Then play the same opening twice and change only the timing of rain on West Ridge. At harvest the same 27 beds tell three different stories.

| Silence · 6 survive | Early rain · 12 survive | Late rain · 8 survive |
|---|---|---|
| [![Silence](images/harvest-silence.png)](images/harvest-silence.png) | [![West Ridge watered at tick 20](images/harvest-early.png)](images/harvest-early.png) | [![West Ridge watered at tick 42](images/harvest-late.png)](images/harvest-late.png) |

## Play the comparison

Open `game/project.godot` with Godot 4.7.2 stable. Run **res://preview/drought_silence.tscn** with **F6**. F5 retains the benchmark. From a terminal at the project root you can also run

```sh
godot --path game res://preview/drought_silence.tscn
```

1. **Stay silent.** At 42 seconds left, watch the speech bubbles above the upper-left field. The blue drop marks a villager going to the pond. Pause at 37 seconds left and tap the carrier. Villager 15 saw wilting crops at West Ridge. Follow the bucket back. A green sprout marks tending. Gold bowls and blue moons still mark everyday life.
2. **Let the clock run out.** The bottom card compares completed harvests. Tap an individual or a field to inspect, then clear the selection. Time, decisions and the power bar stay active. Try Sign after the dry spell. Use **Replay** to return to the original seed.
3. **Intervene early.** Pause with 46 seconds left. Select Rain, tap West Ridge in the upper left and confirm once. Resume through harvest. All nine beds on that field survive.
4. **Intervene late.** Replay and repeat with 24 seconds left. Read the warning before confirming. Four beds on West Ridge have already died. The remaining five survive.
5. **Try a tradeoff.** Use a second shower on Mill Field at 34 seconds left, or spend those two reserve points healing villager 9 instead. Compare the results at harvest. F7 saves a development checkpoint and F8 loads it paused.

![Water carrier and individual evidence at the pond](images/03-carrier.png)

[Opening](images/01-opening.png) · [Stress and conversation](images/02-stress.png) · [Rain](images/04-rain.png) · [Aftermath](images/05-aftermath.png)

## Matched routes

Seed **910003**. One simulation tick is one second at 1×. The countdown starts at 66. Inputs are at completed ticks. West, Mill and East list living beds out of nine at tick 66. Survival includes stressed plants. Listeners count distinct recipients of claims through harvest. The last column counts completed meals and rests after tick 72 through 96.

| Inputs by tick | West | Mill | East | Alive | Reserve left | Delivered / free | Listeners | Later meals and rests |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Silence | 3 | 0 | 3 | 6 | 5 | 2 / 0 | 5 | 7 |
| 20 Rain West | 9 | 0 | 3 | 12 | 3 | 1 / 1 | 6 | 7 |
| 42 Rain West | 5 | 0 | 3 | 8 | 3 | 2 / 0 | 5 | 6 |
| 20 and 32 Rain West | 9 | 0 | 3 | 12 | 1 | 1 / 1 | 6 | 7 |
| 20 Rain then Grow West | 9 | 0 | 3 | 12 | 2 | 1 / 1 | 6 | 7 |
| 20 Rain West, 32 Rain Mill | 9 | 9 | 3 | 21 | 1 | 1 / 1 | 6 | 8 |
| 3 Heal 9, 20 Rain West | 9 | 0 | 3 | 12 | 1 | 1 / 1 | 7 | 6 |
| 0 Move stone 67, 4 Sign | 3 | 0 | 3 | 6 | 3 | 2 / 0 | 6 | 7 |

A second shower on West Ridge leaves all nine beds healthy. With a single early shower, six are healthy and three remain stressed. Grow speeds recovery by three ticks, with no additional survivors on this route. The [full trace](evidence/candidate/drought.txt) lists each field in healthy, stressed, recovering and damaged order, each delivery and tending action, listener IDs and final state digests.

## Independent review

Check whether the field silhouettes and the passing bucket explain the shortage before reading the counts. Compare the blue drop with a miraculous shower. Confirm that an interrupted replay preserves the last completed comparison and that a new world has fresh needs, reserve and pond allowance. The comparison lives in the running game session and clears on exit.

[Implementation and limits](implementation.md) · [Test commands, evidence and seven gates](verification.md) · [Replay script](replay.py)

Draft handoff for gameplay review. Hardware, profiling, optimization and formal acceptance remain open. No work on 1D.3.
