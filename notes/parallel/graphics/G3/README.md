# The first home · Willow Bend

[Watch the 43-second build](first-home.mp4) · [Compare lighting locally](compare.html) · [Numbered timbers](pile.png) · [Access plan](access.png) · [Paused and restored](restore.png) · [360p view](occupied-360.png)

Two marked trees supply six numbered timbers. The red porter brings them to the same left-hand bay in three pairs. Watch the blue worker at the bench, then look for the change at the cottage. After the last two timbers go in, the entrance still needs a door. The last unit of work brings lights to the windows and clears the ladder away.

![Five matched stages and a control with household decoration hidden](stages.png)

## Play

Use the G3 game revision `24e7a59bfeaf91a028aac42b5c5196647ad72498` or its notes-only successor. From the repository root, press **B** in the existing showcase, or start the construction scene directly.

```sh
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/construction.tscn
```

| Control | What it does |
| --- | --- |
| 1–5 | Hold footprint, frame, walls, roof or occupied at the matched camera |
| R, Space, ← / → | Replay the film, pause or resume, or step by 1/24 second |
| T | Hold the six numbered timbers beside the stumps |
| A | Pause and toggle the overhead access plan |
| V | Hide the temporary worksite props and household decoration separately from construction |
| F | Toggle painted shade and live shadows |
| H, Tab | Toggle the label strip or return to the G1 comparison |

For the offline comparison open `compare.html` alongside the ten `lean-*.png` and `live-*.png` frames. Use 1–5 to change the stage. Drag the divider or choose a full-frame view. All numbers refer to the captured scene. The HTML uses the PNGs directly.

## What drives the scene

The building branch supplied B1 only at `cb8ef98247f4fae7c9b9b0da69986e96a2addb0f`. The shared [first-home fixture](../../../../game/prototypes/eod_visual/construction/first-home.json) at the documentation pin supplies the two cumulative stage thresholds, three-tree example and two-timber carrying limit. G3 has no B3 receipts. The shot list supplies the display states, including the handoffs. It gives the control tree a teal band and leaves it standing.

| Shot | Time | Visible evidence |
| --- | --- | --- |
| Plot and felling | 0–7.6 s | Pegged outline, two hinged falls around the cut faces, two stumps |
| Collection | 7.6–10 s | [Six numbered timbers](pile.png). The cut skips sawing and stacking. |
| First delivery | 10–19.6 s | Pair 1–2, stone sill, braced posts and rafters |
| Second delivery | 19.6–29.2 s | Pair 3–4, lower panels, gables, shutters and sunburst |
| Third delivery | 29.2–39.3 s | Pair 5–6, tiles, ridge, canopy and chimney |
| Occupancy | 39.3–43 s | Door, window lights, threshold mat, lanterns, barrel and planters |

The film compresses walking times and cuts between work positions. Its timing, scenery and plot coordinates are staging choices. The carpenter's strokes and the appearance of each course have no authority over work, inventory, occupancy or saves. No pathfinding or worker scheduling runs here.

### Read a saved display state

[Paused record](paused.json) · [Paused PNG](paused.png) · [Restored PNG](restored.png)

```gdscript
# scene is an initialized construction.tscn instance.
scene.frozen = true
scene.present(snapshot)
```

`present` copies the caller's record. `installed` and `work` must both meet a row in the fixture. Six timber and three work still show a roof. Five timber and four work stop at walls. The optional `course` records a brief staged reveal of the latest group. Omission shows all completed structure. `trees` contains the three normalized falls. `pairs` describes the display locations of bundles 1–2, 3–4 and 5–6. `shot`, `cut`, `progress` and `title` select camera, worker pose and caption. This is a local, trusted display format. The scripted film clock stays separate. Use `jump(seconds)` to seek within the film.

The comparison advances to 35.75 s, holds the final two timbers beside the walls, serializes the display record, frees the scene and constructs a new one. Only the saved dictionary is presented to the new scene at clock zero. All 921,600 pixels match, including the worker, bench, wrist pose, labels and materials. This is a presentation restore test. Production save loading remains outside this milestone.

![Third delivery before and after restoring the display record](restore.png)

## Graphics for smaller GPUs

**Keep painted shade as the default for this study.** Static contact shading, grain and broad colour variation share one 512 × 512 texture. Four materials cover the 3D scene. Each part of the building uses one surface. Construction reveals existing parts without remeshing the building. Three bundle instances share a single mesh. The wooded banks are grouped by stand, and the planted scene uses no dynamic shadow map by default.

The roof tiles, painted gable, pegs and window colours stay in both versions. In the painted version the shadows beneath the eaves are less precise, and tree shadows do not swing through the grass when a trunk falls. Live shadows add moving silhouettes and more separation at the stone sill. Compare the same plot, sun and lens below.

| Stage | Timber / work | Painted shade, 2× MSAA | Live shadows, 4× MSAA |
| --- | --- | --- | --- |
| Footprint | 0 / 0 | [13 draws · 41,670 primitives](lean-0.png) | [24 draws · 59,973 primitives](live-0.png) |
| Frame | 2 / 1 | [15 · 41,788](lean-1.png) | [29 · 61,169](live-1.png) |
| Walls | 4 / 2 | [17 · 42,092](lean-2.png) | [33 · 61,777](live-2.png) |
| Roof | 6 / 3 | [20 · 47,844](lean-3.png) | [38 · 72,321](live-3.png) |
| Occupied | 6 / 4 | [21 · 49,241](lean-4.png) | [40 · 75,115](live-4.png) |

The occupied view submits 19 fewer draws (47.5%) and 25,874 fewer primitives (34.4%) in the default profile. Counters include render passes. They exclude labels and animated workers in these five matched views. The paused worksite with the close camera, worker and captions measured 58 draws. Both resolutions gave the same matched-view counts. This comparison changes both shadowing and antialiasing. It cannot isolate their individual costs or predict frame rate, GPU time, memory pressure or battery life. The desktop used software Vulkan. The next useful test at village scale is the G4 crowd replay.

## Access diagram

![Plan showing the site, approach, load sweep and path](access.png)

Plot origin is the sill centre. +Y is up, +Z points out of the entrance and +X points from the timber pile to the delivery bay. These are provisional art envelopes in metres, rounded on the diagram. They are independent of production collision, reservations and balance.

| Area | Local X | Local Z | Keep clear for |
| --- | --- | --- | --- |
| 1 · Sill | −4.25 to 4.25 | −3.30 to 3.30 | Main structure, with eaves projecting beyond the sill |
| 2 · Front door | −1.15 to 1.15 | 3.36 to 6.35 | Steps and approach between the planters |
| 3 · Delivery bay | −6.15 to −4.37 | 3.05 to 6.66 | Two grounded timbers, centre at (−5.26, 4.842) |
| 4 · Path | −9.70 to 7.70 | 6.71 to 8.35 | Through traffic south of the plot |
| 5 · Ladder | 1.91 to 3.38 | 3.35 to 5.40 | Temporary access until occupancy |
| 6 · Hauling lane | −17.91 to −6.15 | 3.05 to 6.66 | The 3.36 m crosswise load, ending at the delivery bay |

## Source and credits

All new art is original procedural EOD work with no separate third-party art licence or new grant for redistribution. [Godot sources](../../../../game/prototypes/eod_visual/construction/) stay separate from the rendered review derivatives in this folder. No external art, audio, runtime packages or engine settings were added.

| Source | Authoring and revision history |
| --- | --- |
| `cottage.gd` | New modular house using G1's vertex-coloured forms, timber palette and proportions. Replaced stepped gables with triangular panels. Split stone, framing, wall and tile courses. Added a separate household layer. |
| `bend.gd`, `wash.gdshader` | Original clearing, river and planted banks with the G1 shore and tuft recipes. Cleared a blocking foreground pine, softened the path edges, packed the contact texture and trimmed distant tree geometry. |
| `yard.gd`, `sequence.gd` | G2's rigid villagers, tool and two-timber mesh, with original cuts and worksite staging. Widened the pickup spacing to 2.16 m. The copied JSON is internal project data. |
| `director.gd`, `strip.gd`, `construction.tscn` | Godot camera, lighting profiles, captions and plan. B launches the scene from `showcase.gd`. No startup change. |
| Review files | Godot Mobile frames. ImageMagick layouts and FFmpeg encoding. Raster labels use installed Noto Serif and Sans, SIL OFL 1.1. The offline viewer uses system fonts and an original inline cottage mark. No font files are distributed. |

Game Render Studio's environment and production guidance informed matching cameras, geometry checks, reuse and reporting. Godot authored and rendered the playable scene on its Mobile path. No plugin update, alternate renderer or external rendering job was needed.

[Reproduction and limits](validation.md) · [Results](observations.txt) · [Manifest](SHA256SUMS) · [Session handoff](../HANDOFF.md)
