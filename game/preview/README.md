# The First Miracle · Rain or silence

Open the repository's game/project.godot in Godot 4.7.2. Open **res://preview/first_miracle.tscn** and press **F6** (Run Current Scene). F5 still opens the existing Android benchmark launcher.

From the repository root you can also run the scene directly.

```sh
godot --path game res://preview/first_miracle.tscn
```

## Play

Three fields surround the mill. Watch the stalks bend and the soil lighten as the island dries. Tap a field to see its moisture and the number of healthy, recovering, stressed and lost beds. The gold border marks exactly where a shower will fall. **Call rain** spends one of two showers. You can also let the drought play out. The scene starts at 1×. Pause to inspect the island, use Fast to advance, or pan and zoom with the existing camera controls.

At the end, tap **Replay**. The next result shows how many beds survived the previous completed run. Try leaving the first run dry and watering two different fields in the second. Lost plants stay lost even when the ground gets wet.

## Scope

This exploratory scene starts from accepted main at c2b8cde. It keeps the existing 40-villager session, camera, selection and time controls. The field model follows completed game ticks and keeps a local history of rainfall and crop transitions. It lives for one playthrough. Save migration, autonomous water gathering, villager perception and changes to belief remain future work.

Provisional playtest settings are 72 simulation ticks, three 3×3 plots of five-metre cells, two showers and six ticks between casts. A shower adds up to 5,200 moisture units per cell. Three consecutive dry ticks cause stress. Seven severely dry ticks cause permanent loss. Stressed crops take five ticks to recover after rain. See fields.gd for the balance values.

The preview defers device testing and optimization. It does not alter the accepted checkpoints, candidate branches, historical saves, benchmark or performance targets. No milestone acceptance is implied.

## Verification

```sh
godot --headless --path game --script res://preview/test_miracle.gd --quit-after 600
```

Require the final FIRST_MIRACLE result with zero failures and no script errors. The development run on Godot 4.8 passed 26 checks, including simulated taps at the three projected field centres, invalid commands, localized recovery, cooldown, late rain, pause, accelerated time, a normal-speed run and replay. Graphics and the pinned 4.7.2 runtime still need a visual playthrough.
