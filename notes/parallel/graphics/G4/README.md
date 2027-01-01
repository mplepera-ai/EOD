# Willow Bend · A village in daylight and dusk

[22-second film](village.mp4) · [Matched views](village.png) · [Selection and Rain](inspection.png) · [Offline comparison](compare.html) · [How to reproduce](validation.md)

The new view keeps the warm roofs, pale timber edges and distinct silhouettes from the miniature study. The hills of foliage, banks and shadows use the softer painted treatment. The path from the western houses passes the wheat, follows the stone bank and turns toward the mill. At dusk, pools of light at the doors and tables replace the brightest daylight accents. The water stays blue enough to find against the warm ground.

![The same 40 actors in the inherited valley, painted daylight and dusk](village.png)

## Play the scene

Use Godot 4.7.2 from the graphics worktree root. Launch the showcase and press **V** or open the village directly.

```bash
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/village.tscn
```

| Try this | Result |
| --- | --- |
| Drag, right-drag, wheel or pinch and twist | Pan, rotate and change height with the existing camera controller |
| C or the zoom button | Switch between village scale and close inspection. Select a person or place first to centre on it. |
| Click or tap, then repeat | Pick the closest projected actor. Repeated taps at that spot cycle through nearby people. The number, ring and public action remain visible over scenery. |
| N, Escape, Home | Centre on the next villager, clear selection or return to the village view |
| D, R, P | Switch dusk, local Rain and the plan overlay independently |
| 1, 2, 3 or tap a plot | Choose West Ridge, Mill Field or East Meadow. Rain follows the selected plot. |
| Space, left and right arrows | Pause or play, then step by a quarter tick. Playback holds at tick 156. Play again to start at zero. |
| H, Tab | Hide or restore the controls, or return to the showcase |

For a quick inspection, pause at the opening view. Press **1** and **R** to wet West Ridge. **P** adds lines through the worn lanes and outlines the selectable areas. Switch **D** for a second lighting check. Try **Home**, **N** and another tap on the selected person. This prototype reads the recorded walk and does not issue orders.

The [offline viewer](compare.html) uses the six full-size environment images and the film beside it. Open the file locally with its siblings or use `python3 notes/parallel/graphics/G4/standalone.py Willow-Bend-G4.html` for a single file. The viewer compares captures. The playable village is the Godot scene.

## Inspection notes

At 640 × 360 the selection radius has a 12-pixel floor. Of 6,280 actor-centred probes at wide zoom, 1,393 had multiple candidates. These are actor/tick samples, including repeated neighbours. At tick 28 one location can reach four people. [Tap one](crowd-1.png) and [tap two](crowd-2.png) show different people at the same pointer position. Tests cycled through all four and back to the first.

[Villager 8](roof.png) is partly hidden by the northwest ridge at tick zero. A ray to the torso crosses the roof. The number and highlight remain visible, and tapping that location selects 8. The roof stays opaque. At the table, [14 remains selectable](selected.png). [Villager 15](water-run.png) shows a pail and the recorded loaded state at tick 52. The action and phase labels use the source values even when the coarse phase name feels surprising. The 40 lightweight bodies share a draw. They walk, breathe and show a load. The separate G2 study retains the full tool and work gestures.

![Two taps in a crowd, a roof occlusion, the water carrier and localized rain](inspection.png)

In the [water view](water.png), small stones, reeds and lilies help distinguish the pond from the river. The [mill](mill.png) turns as the replay advances. [Rain](rain.png) has a damp patch, pale falling streaks, small splashes and a gold target. [Paths](access.png) shows 39 authored line strips and 21 pick regions. These illustrate access and interaction in the prototype. They are not an authoritative walk mesh. In particular the side channels and footbridges are scenic. The recorded villagers keep their source X/Z positions. The Rain switch previews the effect on the quiet replay and changes no water or crop state.

## What it costs to draw

Painted shade is the only G4 profile. Ground shade, wear, meadow wash and hearth light share a 1024² RGBA8 texture. A 256² RG8 grain texture supplies the paper texture and moving water. Together they require about 5.5 MiB of uncompressed texels including mipmaps, excluding mesh buffers, engine overhead and render targets. Day and dusk share the six opaque materials. There are no shadow maps, per-window lights, reflections rendered from a second camera or transparent full-screen rain layers.

Five tree meshes are instanced by type. Their lists update on camera or viewport changes. Wind stays in the vertex shader. A fixed stand bound keeps the previous camera from affecting the next draw count. At matched wide and close framing, only 151 and 23 of 290 trees are submitted. Comparison with full stands produced identical pixels at three angles per zoom. The close view dropped 78,675 submitted primitives, about 48%. The higher-detail people appear below camera size 40. Crop stalks share a mesh per plot with no internal caps.

| Matched daylight still, controls hidden | Draw calls | Submitted primitives | Distinct 3D materials |
| --- | ---: | ---: | ---: |
| [Valley wide](before-wide.png) | 636 | 73,096 | 34 |
| [G4 wide](day-wide.png) | 27 | 135,491 | 6 |
| [Valley close](before-close.png) | 170 | 45,442 | 34 |
| [G4 close](day-close.png) | 19 | 85,052 | 6 |

[Dusk wide](dusk-wide.png) and [dusk close](dusk-close.png) have the same counts as daylight. The reference uses the inherited Valley builder with the same G4 actors, controlled camera and a fixed set of initial plots. See [the comparison limits](validation.md#what-was-measured). G4 does submit more triangles. The reduction in draws and material changes does not establish a speedup over the original game.

### Desktop observations

The following measurements are from a **CPU software rasterizer** using Godot's Mobile renderer on Vulkan. Each row pools two 120-frame circuits with the HUD on, including daylight, Rain and dusk. Values are frame intervals in milliseconds. Smaller is faster.

| Resolution and camera | Median | p95 | p99 | Maximum | Draws |
| --- | ---: | ---: | ---: | ---: | ---: |
| 640 × 360 wide | 45.39 | 83.40 | 95.79 | 112.59 | 39–46 |
| 640 × 360 close | 22.52 | 31.20 | 46.89 | 76.97 | 29–41 |
| 1280 × 720 wide | 59.00 | 73.99 | 99.58 | 127.48 | 39–46 |
| 1280 × 720 close | 37.19 | 56.64 | 69.48 | 103.26 | 29–41 |

All 480 pairs of corresponding frames matched on draws, primitives and material counts. Wall times varied. For example the two small wide passes had p95 intervals of 91.36 and 54.14 ms. Retain both. No specific GPU, phone, sustained frame rate, battery draw or device suitability was verified. [Small CSV](timing-360.csv) · [Large CSV](timing-720.csv) · [Per-pass results](observations.txt)

### Keep and rework

| Keep | Rework before adoption |
| --- | --- |
| Painted shadows, warm windows and the cooler stream. The lighting switch costs no extra draws in the matched views. | Try simpler distant deciduous crowns and a cheaper wide crop silhouette. The wide frame remains the largest geometry load and has long tail intervals. Compare at the same viewpoints before changing the art. |
| Numbers above roofs and repeat taps. These preserve access without cutting away the scenery. | At wide zoom the gold ring can identify a person whose body is still hidden. Review a temporary cutaway for the selected roof and consider a compact chooser for moving groups. |
| Field strips, lane breaks, coloured flags and the optional path overlay. The Rain target remains outlined. | Check the tiny pail and path crossings with players at 640 × 360. Both depend on the caption or plan in dense views. Review bridge heights and access against future supplied movement before anyone routes over them. |

## Source and editing history

All new art and motion are original procedural EOD work. Existing EOD material and replay records remain project inputs. No external art, music, third-party art licence or separate redistribution grant was added. [Authored Godot files](../../../../game/prototypes/eod_visual/village/) are separate from the derived images, charts and film here.

| Source | Work done |
| --- | --- |
| `batch.gd`, `land.gd`, `daylight.gdshader` | Extended G1's forms with one surface per batch. Painted the ground, carved bank bands, softened the pond junction, shaped two conifers and three broadleaf variants, deepened shade under eaves and batched foliage. Cosmetic seeds 268, 306 and 53698. |
| `commons.gd`, `settlement.gd` | Inherited field centres, routine service locations and valley landmarks. Scaled the G3 gable vocabulary to the smaller existing plots. Added shutter boxes, windows, turning sails, footbridges, service props, open grain rows, four smoke sources and one local shower. Seeds 21631 and 731. |
| `crowd.gd`, `quiet.json`, `extract.py` | New instanced people with a distance-based gait, five tunic colours, hair and straw brims, and a pail. Detached ordered drawing data from Session 3's `prototype/living-village-ai` at `78acea6970698661c3a3b020ad3d356456bd2454`, `notes/parallel/villagers/v1/quiet.csv.gz`. Reproduced from their V2 code in an isolated archive. |
| `director.gd`, `overlay.gd`, `village.tscn`, `showcase.gd` | Reused the presentation camera. Added a separate replay scene, projected selection, batched outlines and the V shortcut. No production scene, simulation, persistence or project settings changed. |
| Review media | Godot Mobile rendered all scenes. ImageMagick arranged native images. FFmpeg encoded silent H.264. Sheet labels use installed Noto Serif and Sans under SIL OFL 1.1. No font files distributed. |

Game Render Studio guided the environment, water, lighting and visual review. The native Godot scene supplies the actual images and counters. No external rendering job or plugin update was needed.

[Checksums](SHA256SUMS) · [Run details](validation.md) · [Session handoff](../HANDOFF.md)
