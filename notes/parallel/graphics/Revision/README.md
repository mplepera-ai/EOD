# Willow Bend · People and lamplight

[People](people.png) · [34-second film](riverbank.mp4) · [Day, twilight and night](light.png) · [Previous and revised](comparison.png) · [Gallery](gallery.html) · [Test record](validation.md)

The **separate temple** is the preferred direction. The three original stones remain outdoors. The new lamps hang from the timber joinery, and cutting away that roof removes their light. The earlier shrine remains available for comparison. No building has moved into the production simulation.

![A porter, forester, joiner and cook beside the pond](people.png)

## Review it

Open a local copy of `gallery.html` beside the `views` directory, or use the single-file copy produced by `pack.py`. The gallery opens on the porter. Select another villager with the arrows and use **K** to switch looks. The **Before & after** collection lets you drag a divider across 12 matched pairs. The film is a separate file. Its first 16 seconds show the four faces and actions. The rest follows a timber delivery, the cottage, the lane and the transition from sunlight on the bridge to night at the temple.

For the playable study, run either command from the repository root with Godot 4.7.2. The first opens the full-resolution grove. The second opens the working village with a 75% 3D render scale and a full-resolution interface. In this second launcher, **J** switches between 75% and 100% throughout the review. Use **Tab** to get to the grove.

```bash
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn

godot --path game --rendering-method mobile --resolution 1280x720 \
  --script "$PWD/notes/parallel/graphics/Revision/compact.gd"
```

**K** cycles day, twilight and night in every study. **Space** holds motion. **Tab** returns to the grove. Painted shadows are the default throughout. The optional construction-only live shadow comparison stays on **F**.

| Grove key | What to inspect |
| --- | --- |
| **M** | Use **1–4** or the arrows to change villager. **C** cycles portrait, full length and action. These are independent riverbank performances. |
| **1**, **2** | Compare the same grove in warm miniature and painted landscape styles. **C** changes zoom. **O** starts the orbit. |
| **L** | Play the delivery or use **1–9**, **0** for individual actions. **C** changes the view, **D** returns to delivery. |
| **B** | Inspect the five stages with **1–5**. **T** shows the log pile. **R** restarts construction. |
| **V** | The 40-person replay. **C** zooms, **R** changes rain, **N** steps through identities, **P** shows paths and **H** hides labels. The lighting button names the next preset. |
| **S** | Opens the empty temple. **5** shows six example positions. **I** inspects the original stones, **X** removes the roof and **P** shows the plan. Use arrows for all study stages. |

## Changes across the five studies

- **People.** Four head and wardrobe recipes use different hair, skin, collars, hems and equipment. The near rig blinks by scaling a separate eye mesh and has small head turns, cheek colour, earrings, fingers, apron folds and boot details. Arms and legs still use the original grip and support calculations. One close performer is built at a time in the portrait scene. The live replay shares one instanced body with two levels of detail. Its palette and hair shapes echo the portraits. The 40 recorded IDs have no new jobs, personal histories or portrait assignments.
- **Wood and buildings.** Local grain follows the principal timber axis. Cut logs have raised bark and rings. Cottages gain hinge straps, framed gables, staggered courses, plank seams, door hardware, window boxes and chimney joints. The five home stages still come from the original fixture.
- **Ground and water.** Bent, two-tone grass blades appear near the camera. Their roots stay fixed. Painted turf supplies distant texture. Bank stones, reeds, flower clusters and lilies frame the shallows. Moving highlights and narrow reflections use the existing noise tiles. The renderer never draws a second mirrored scene.
- **Shadow and colour.** Painted ground masks, contact shapes under people, carried wood and tools, and warm window and lantern washes replace repeated lighting work. The G4 village uses six shared 3D materials with no light nodes. The G5 hall keeps its extra local shadow wash. Only physical lanterns illuminate the approach and eaves. The palette changes are visual presets independent of the game clock.

![Day, twilight and night in the village, on the bridge, at the cottage and beside the temple](light.png)

## What the detail costs

Godot Mobile, Vulkan Mesa lavapipe on a CPU. All pairs use the same 960×540 camera and instant. Counts below exclude the interface. The renderer’s primitive counter includes extra passes, including the old G1 and G2 shadow work.

| View | Previous draws → revised | Previous primitives → revised |
| --- | ---: | ---: |
| Watercolour clearing | 93 → 39 | 609,158 → 204,172 |
| Worker front | 30 → 16 | 7,936 → 7,162 |
| At the block | 96 → 51 | 392,846 → 143,529 |
| Delivery | 88 → 42 | 371,242 → 138,069 |
| Finished cottage | 21 → 21 | 49,241 → 55,671 |
| Wide replay | 27 → 27 | 135,491 → 105,760 |
| Lane | 19 → 19 | 85,052 → 69,119 |
| Water | 22 → 22 | 93,409 → 78,284 |
| Empty temple | 29 → 29 | 68,989 → 70,593 |
| Gathering | 29 → 29 | 69,435 → 70,923 |

The wide village submits **21.9% fewer primitives**. The cottage and temple spend some geometry on close details. Saving geometry did not consistently save frame time. The new material work, near detail and CPU culling all carry costs. The table shows elapsed milliseconds with the HUD, two passes of 120 intervals per camera, and no image readbacks. Lower is better.

| Window and 3D scale | Wide median / p95 | Close median / p95 |
| --- | ---: | ---: |
| Previous 640×360 | 39.67 / 48.31 | 22.83 / 29.45 |
| Revised 640×360 | 38.00 / 47.80 | 27.83 / 37.76 |
| Previous 1280×720 | 58.68 / 78.24 | 37.40 / 49.72 |
| Revised 1280×720 | 60.91 / 85.68 | 44.26 / 58.18 |
| Revised 1280×720 at 75% | 48.16 / 58.21 | 37.03 / 48.14 |

For modest hardware start with the [75% review launcher](compact.gd). It draws 960×540 world pixels in a 1280×720 window, retaining the original HUD and hit targets. [See the result](compact.png). Its wide median improved by 20.9% and its close median by 16.3% against revised full scale on this setup. Fine details soften. A 383.88 ms outlier occurred on the first revised 360p wide pass. The compact pass also had a 135.57 ms peak. All samples are retained in the CSVs. These CPU measurements cannot establish frame rates, battery life or thermal behaviour on a physical GPU.

## Review priorities

1. Keep the separate hall, warm timber and teal roof. Verify the now brighter eaves at wide zoom on the intended device. The audience positions illustrate capacity only.
2. Retain near portraits for inspection and the shared crowd at play scale. Fine stitching disappears at village distance, where hat, hair and coat silhouettes matter more. Review identity and carried items on the smallest intended display.
3. Check the real target GPU and profile the first weather change before committing to a resolution preset. Tree and cottage shading is painted in place. Moving characters have approximate cast shapes. Water glints suggest reflection without optical accuracy.

## Source record

The original G1–G5 procedural meshes, shaders and display samples stay in `game/prototypes/eod_visual/`. The changes are original EOD project work under the repository’s existing terms, with no new third-party art or separate asset licence. Game Render Studio guidance informed the character, animation, material, vegetation, water, lighting and rendering budget choices. Godot produced the actual renders. No external model, pre-rendered game texture, stock character, music, remote render job or new runtime dependency was introduced. No plugin change was needed.

The [capture recipe](validation.md), [counters and checks](observations.txt), [digest list](SHA256SUMS), [original home reference](../G3/README.md), [replay source](../G4/README.md) and [sacred layout record](../G5/README.md) describe the inputs and limits. The old review plates are pinned to their respective source commits.
