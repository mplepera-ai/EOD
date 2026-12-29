# Touch and Discovery · 1E.1

[Play](#play) · [Verification](verification.md) · [Independent review](review.md) · [Raw evidence](evidence/)

![Opening view with the wheat, pond and village paths](evidence/pics/normal/opening.png)

## Play

From the checkout root with the official Godot 4.7.2 editor binary on PATH, run

```sh
godot --path game --rendering-method mobile --resolution 1280x720 res://preview/touch_discovery.tscn
```

The project default still opens the Android benchmark. Use the scene above for this checkpoint.

- Watch the wheat and the lower-left field readout. Tap it to find the field, or tap the ground inside a plot. Tap a person to follow them. **Next** cycles through nearby people and objects. **More** pages through longer cards.
- Pause, play at 1× or speed up to 4× at the upper left. A queued interval stays in the clock when paused. Reserve, recognition and devotion have separate readouts.
- Select a power to see cost and readiness. Aim at a field for Rain or Grow, a marked person for Heal, or land for Sign. For Move, drag a stone or tap the stone and then its destination. Release stages a placement. **Only Confirm spends reserve.** Cancel or Escape backs out. A valid preview holds time and restores the previous speed when finished. An explicit Pause stays paused.
- Drag empty ground to pan. Pinch and twist, or use the wheel and right drag. Open the compass for one-handed zoom, turn and recenter. **Swap side** moves an aiming card. Tap **?** to revisit help, change text size, hints, motion, orbit lock or pan sensitivity, or confirm Replay. Preferences last across Replay in this process.
- You can just watch. No intervention is required. If you try a second run, watch what the villagers do differently.

F7 and F8 are **development controls** for the shared Focus checkpoint. They pause the scene, dismiss inspection and cancel unconfirmed targets. A successful replacement starts paused with a fresh runner. A failed attempt leaves the world and its time credit intact. Use a fresh user directory for experiments. There is no player Resume here.

## Blind first play

Give a new reviewer only the launch command and this task before showing them the guide or evidence.

> Spend a minute on the island. What needs attention? Find out what one person is doing. Try preparing some help, put it away, then decide for yourself what to do. What did you see change? What did you think the controls meant?

Record time to first observation and inspection, any unintended command, how the reviewer backed out, and their own account of the outcome. **Pending.** No first-time participant or owner observations were collected in this automated review.

## Visual record

| Situation | Captures |
| --- | --- |
| Finding trouble | [Drying crops](evidence/pics/normal/drought.png) · [Villager](evidence/pics/normal/villager.png) · [Crowd at 640×360](evidence/pics/small/villager.png) |
| Aiming | [Invalid](evidence/pics/normal/invalid.png) · [Rain preview](evidence/pics/normal/preview.png) · [Drag](evidence/pics/actions/drag.png) · [Staged Move](evidence/pics/actions/move-preview.png) |
| Outcomes | [Rain](evidence/pics/normal/rain.png) · [Recovery](evidence/pics/normal/recovery.png) · [Silence](evidence/pics/silence/silence.png) |
| Layout | [Large controls](evidence/pics/small/controls.png) · [Inset](evidence/pics/wide/preview.png) · [Tablet](evidence/pics/tablet/villager.png) |
| Tick 1800 | [Normal](evidence/pics/late/reserve-normal.png) · [Large](evidence/pics/late/reserve-large.png) · [Rain normal](evidence/pics/late/available-normal.png) · [Rain large](evidence/pics/late/available-large.png) |
| Checkpoints | [Progress and camera](evidence/pics/checkpoints/progress.png) · [Missing save](evidence/pics/checkpoints/missing.png) · [Backup restored](evidence/pics/checkpoints/recovery.png) |
| Evidence in the world | [7](evidence/pics/meaning/card-7-0.png) · [6](evidence/pics/meaning/card-6-0.png) · [12](evidence/pics/meaning/card-12-0.png) · [13](evidence/pics/meaning/card-13-0.png) · [105](evidence/pics/meaning/card-105-0.png) |
