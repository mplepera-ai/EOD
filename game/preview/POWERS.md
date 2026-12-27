# Five divine powers

Open **res://preview/divine_powers.tscn** in game/project.godot and press **F6** in Godot 4.7.2. F5 still runs the existing launcher. Alternatively run the following from the repo root.

```sh
godot --path game res://preview/divine_powers.tscn
```

Start with five reserve. Tap the land or a person to inspect. To intervene choose a power, tap its target and confirm. Move takes a stone and then a destination. Cancel, Escape, a camera gesture or switching power clears your aim. Pause before aiming to think. A confirmed command commits on the current tick even while paused. Cooldowns advance only with simulation time. F7 saves a development checkpoint. F8 restores that slot paused. Rain-only and five-power saves have separate slots. No general Resume.

## Try these alternatives

* Let the valley dry for 72 ticks. Replay from the same seed. At 52 seconds remaining, pause and rain on West Ridge. Grow immediately to recover in two ticks instead of five. Inspect the bed count. Another rain at tick 32 on Mill Field can save a second plot.
* Instead of that second shower, heal the figure marked with a green cross by the upper left houses. Check Health before and after. With rain, growth and healing, reserve is spent and the other fields dry out. Nine beds survive instead of 18.
* On a fresh run, pause, choose Move and select the rightmost stone. Tap clear grass southeast of it near the commons. A green ring indicates an accepted destination. Confirm, inspect, save and reload. Place a sign on the grass, let four ticks pass, save and load again. Its history remains when the light disappears.

| Power | Cost and cooldown | Committed effect and feedback | Rejection example | Disk and scene verification |
|---|---|---|---|---|
| Rain | 2, 6 ticks | Up to 5200 moisture per bed, local shower, dark soil | Saturated soil | Passed, nine exact cells and recovery timers |
| Grow | 1, 3 ticks | Advance recovery up to three ticks, green rings and shoots | Dry, fully grown or permanently lost crop | Passed, water unchanged and rain-linked causes |
| Heal | 2, 5 ticks | Condition 74% to 94%, urgency 1800 to 0, cross and inspection | No minor injury or dead | Passed, unrelated needs and intent retained |
| Move | 1, 2 ticks | Same stone ID glides within 14 m, object and presence commit together | Occupied, protected land, no change or beyond reach | Passed, site queries, position and restored selection |
| Sign | 1, 4 ticks | Spatial light for four simulation ticks, fading with remaining life | Outside island | Passed, no expired light on reload or change to villagers |

## Implementation and compatibility

The owner requested sequential isolated gameplay builds before hardware work. Parent 6ea7be0aadc851f4d06e2be9144eeac5c71719e9 passed the original 26-check smoke before this work. The draft PR identifies the exact delivery head. Main, PR #2, device requirements and the existing acceptance gates remain untouched. The separate rain scene still uses two one-unit showers.

The [before probe](evidence/decision-before.txt) on the actual parent found decision 87 paired with idle intent 46 or null. Both led to 127 events instead of 126 at tick 156. A separate [correction](evidence/decision-after.txt) tracks each actor's last ordered decision including the prior intent. It requires an unchanged intent when no replacement exists and verifies all scheduling fields. No mobile branch was merged.

DrySpell owns tuning, validated target quotes, reserve and serial ordering. PowerTargets uses centimetre queries, a conservative inscribed shore and a 35 m movement meadow with explicit exclusions around crops, homes, mill, pond and occupied positions. Site ties resolve to the lowest containing ID. The renderer animates a disposable stone copy after publication. Health starts in the initial registration record only on a new powers island. Treatment stays within the low urgency band. Human decisions remain on their normal cadence.

Ordinary schema-3 saves are unchanged. SaveService verifies the source envelope before migration. The registry validates the version-1 spell, converts the detached block to version 2 with the rain profile, validates and re-signs. The retained gzip fixture is a genuine 1B.1 disk checkpoint at tick 22 with West Ridge recovering. Its history, identity, resource use and timers survive conversion. Powers validation reconstructs health from registrations and object positions from the authored island, then verifies the physical deltas and command history in order. No effects or camera state enter saves.

## Reproduce

Run from the root with a fresh test profile. Require a zero exit, a final checks line with zero failures and no script or engine errors for each targeted suite.

```sh
for test in preview/test_miracle tests/dry_spell tests/decision_commit tests/powers tests/power_input; do
  godot --headless --path game --script "res://$test.gd" --quit-after 600 || exit 1
done
mkdir -p ../power-images
godot --path game --resolution 1280x720 --rendering-method mobile --script res://preview/power_capture.gd --quit-after 100 -- "$PWD/../power-images"
```

[Results](evidence/powers.txt) include 26 original checks, 115 rain checks, 32 decision checks, 372 power checks and 9 viewport input checks. Use the [same historical configuration procedure](README.md#reproduction) as the parent. Gameplay passed 5,163 checks across 56 groups. The Android configuration exited 1 on the same single launcher assertion. The extra historical checks count new files in the dependency scans. Captures used Godot Mobile on software Vulkan. Mouse and touch events were injected. Phone testing, tuning, release and formal acceptance remain deferred.

## Boundary for 1C

After successful publication, consume the ordered new ledger records with source_system island.spell. Join by event_id and tick to the completed spatial presences before creating observation candidates. Expose only locally perceivable facts after distance and visibility checks.

* Rain and growth expose location, affected visible beds, wetting and changes in posture. Crop transitions carry local bed identity and visible state changes.
* Healing exposes the recipient's visible change. Movement exposes the stone identity and visible path between the recorded endpoints. A sign exposes location and light only during its recorded interval.
* Keep the god identity, command serial, reserve, private health and needs, numerical moisture, internal cooldowns, RNG, causal graph and unseen events outside observer input. Do not infer witness, motive, recognition, belief or devotion from a cast. Future perception should supply filtered evidence to the existing human event pipeline as a separate operation.
