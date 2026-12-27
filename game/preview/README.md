# The First Miracle · Rain or silence

For the five-power checkpoint open [Divine Powers](POWERS.md). This page documents the retained rain-only comparison.

Open game/project.godot with Godot 4.7.2 stable, select **res://preview/first_miracle.tscn** and press **F6**. F5 retains the Android launcher. From the repository root use the following command.

```sh
godot --path game res://preview/first_miracle.tscn
```

Watch for drooping wheat. Tap a field, check the gold footprint, then choose Call rain or Cancel. Inspect people by tapping their figures. Drag to pan, wheel or pinch to zoom, right-drag or twist to orbit. Pause freezes time. Each confirmation commits immediately, even while paused. Replay restarts from the same seed and compares the last completed harvest in this session. F7 writes a development checkpoint. F8 restores that slot paused. There is no general Resume.

Try silence, then rain on West Ridge with 52 seconds remaining and Mill Field with 40 remaining. In the first run all 27 beds die. The second saves 18. Repeating the first target saves only nine. At 24 seconds remaining a West Ridge shower wets its soil but leaves nine permanently damaged beds. A delayed shower on Mill Field at tick 38 still saves nine.

## 1B.1 handoff

The owner requested consecutive isolated gameplay checkpoints before hardware work. Phase 1A.4 and acceptance stay open. This work starts at preview/first-miracle a0451fe34285a5d84412b768321250e283d5be8e, based on main c2b8cde. See the draft PR for the exact handoff head. No PR #2 changes were imported.

* StartingIsland.create() preserves the ordinary world. WorldSession.awaken() allocates the divine identity. Only this scenario adds world.spell, an optional version-1 block in schema 3 under design record 70. Unrelated saves retain their exact shape. SaveService verifies integrity and validates detached state before replacement. Spell validation reconstructs the bounded crop changes from authoritative events, including their typed commands and causes.
* The existing centimetre frame is authoritative. The ray hit is floored to centimetres. Five-metre beds use inclusive low and exclusive high edges. IDs 1–27 are local to the island, ordered by plot, Z and X. A plot is the nine-bed footprint. WorldSession.preview_power returns a detached quote with source, target, tick, serial, cost and footprint. cast_power rechecks the quote and publishes the full candidate or rejects it. Fields reads the completed copy. Transient particles never supply simulation data.
* Each tick runs any due human maintenance first, then loses 100 moisture, then resolves exposure and transitions. Commands at T follow T's weather and precede T+1. Preview starting moisture, 3 dry ticks below 3500, 7 severe ticks below 1400, 5 recovery ticks, 5200 rain capped at 10000, 6 ticks between showers and the 72-tick endpoint are retained. Only material transitions and casts enter the objective ledger. No inferred witness knowledge.
* For 1B.2 reuse the quote, publication, completed view and SaveService paths. Validate version 1 before extending it. Keep the rain-only comparison available.

## Reproduction

Run from the repo root. The final line and process status are both required. Check stderr too.

```sh
godot --headless --path game --script res://preview/test_miracle.gd --quit-after 600
godot --headless --path game --script res://tests/dry_spell.gd --quit-after 600
godot --headless --path game --script res://tests/run.gd --quit-after 600
mkdir -p ../captures
godot --path game --rendering-method mobile --resolution 1280x720 --script res://preview/capture.gd --quit-after 100 -- "$PWD/../captures"
```

For the gameplay configuration copy game to a fresh sibling, replace performance/android_launcher with app/gameplay/gameplay_shell and Echoes of Divinity Renderer Benchmark with Echoes of Divinity Phase 0A in that copy's project.godot, then run tests/run.gd there. Use a fresh XDG_DATA_HOME per historical run. The committed Android configuration deliberately fails the existing gameplay-launcher check.

See [the verification record](evidence/rain.txt). Render captures used the Mobile renderer with software Vulkan at 1280×720. No phone, export, optimization or formal sign-off. Touch tests inject Godot input events.
