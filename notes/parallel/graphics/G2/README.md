# Willow Bend · Give labor a visible form

[Chopping to delivery · 21 s](delivery.mp4) · [Ten actions · 4 s](actions.mp4) · [Profile sheet](profile.png) · [Camera comparison](scales.png) · [Full village at 720p](village.png) and [360p](village-360.png)

The blue forester splits wood at the block. The porter in red crosses the clearing empty-handed, bends until both hands meet the binding area, lifts a pair of timbers, and settles them outside the cottage. The same bundle stays in the scene throughout. The roof and beams use A's warm miniature joinery. The grove, path and river use B's softer brushwork. This is our interpretation of Matthew's preference for a combination.

![The ten action keys and their characteristic poses](actions.png)

## Play the study

From the repository root, open the comparison and press **L**, or launch the labor sequence directly.

```sh
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/labor.tscn
```

| Key | Result |
| --- | --- |
| D | Start the complete delivery. It holds at the end. |
| 1, 2, 3, 4, 5 | `idle`, `walk`, `loaded_walk`, `chop`, `lift` |
| 6, 7, 8, 9, 0 | `carry`, `lower`, `hammer`, `eat`, `rest` |
| C | Cycle through following, close and play views. In single-action mode use three-quarter, side and front. |
| Space, ←, → | Pause or resume, step back or forward by 1/24 second. |
| R, Tab | Replay the current selection or return to the two G1 looks. |

The moving grid shows four simultaneous seconds of each action. The two walks play at source speed, with the loaded excerpt beginning two seconds into the leg. The floor ticks are half a metre apart. Lift and lower hold at each end. The finite walks also hold at the end in Godot. Other actions repeat. The comparison clip ends after four seconds, so looping the video externally restarts the independent cycles at different phases.

| Delivery time | What to check |
| --- | --- |
| 0–4 s | Axe edge meets the cutting surface. Chips follow each strike. The unattended bundle stays put. |
| 4–6.2 s | The porter crouches. The hands close before the bands leave the path. |
| 6.2–7 s | The weight settles against the arms. |
| 7–17 s | The shorter, slower stride carries the same timbers 8 m to the cottage. |
| 17–19.2 s | The bundle comes to rest before the hands pull away. |
| 19.2–21 s | The porter stands up empty-handed. The wood remains in place. |

![Lift, haul and lowering at matched times and native pixel sizes](scales.png)

The tracking view reveals the change of grip. At 25.6 m, the crouch and placement remain visible against the dirt. At 66 m, look just left of centre under the open roof. Colour and the dark crosswise load help identify the two workers. The logs overlap the ladder in projection briefly, and individual bands, fingers and the number of logs are difficult to resolve at 640 × 360. The driver renders at both sizes. The sheet uses native crops, with the first column following the action. The last three columns stay fixed.

## Reuse the rig

The [source](../../../../game/prototypes/eod_visual/labor/) runs entirely in Godot. Use a local preload, parent the worker, build once, and supply an absolute pose at any time.

```gdscript
const Worker = preload("res://prototypes/eod_visual/labor/worker.gd")

func make_porter(parent: Node3D, cloth: Material) -> Node3D:
    var rig := Worker.new()
    parent.add_child(rig)
    rig.build(cloth)
    rig.position = Vector3(0, 0, 3.2)
    rig.pose(&"loaded_walk", 0.4, 3.2, 8.0)
    return rig
```

- **Scale and orientation.** One Godot unit is one metre. These deliberately oversized figures measure about 3 m to the hat or bun for the village camera. The root sits at the ground midway between the soles in the standing pose. Local +Y is up and +Z faces travel. The hip pivot is 1.01 m up. The optional second argument to `build` selects the straw hat and blue tunic.
- **Motion.** `pose(request, phase, distance, length, has_load)` accepts normalized phase, metres already travelled, total straight leg length and a fallback load flag. The caller positions and turns the root. The pose never advances it. A support foot stays at a fixed station until its swing. Step targets are at most 0.48 m empty or 0.41 m loaded. The first and last steps settle into a two-foot stance. Use complete straight legs, not individual simulation ticks. The rig has no turning, slope or terrain solver.
- **Links.** Local limb +Y follows each segment. Shoulder offsets from the hip frame are (±0.435, 0.661, 0). Arm lengths are 0.54 and 0.57 m, leg lengths 0.495 and 0.505 m. Ankle height is 0.15 m. Two-link inverse kinematics solve toward authored pole directions.
- **Fallbacks.** An unknown action selects `idle` when empty or `carry` when `has_load` is true. A nonpositive leg length gives `idle` for `walk` and `carry` for `loaded_walk`. A named action owns its props. The separate delivery director keeps the loose bundle visible before pickup and after release.

| Prop | Local grip centres and pivots in metres |
| --- | --- |
| Axe | Handle runs along tool +Z. Hands at (0, 0, ±0.186). Blade contact at (0, −0.44, 1). |
| Hammer | Hand 1 at handle origin. Face at (0, −0.315, 0.72). Both strikes meet the target at phase 0.62. |
| Two timbers | Long axis X. Hands at (±0.546, −0.118, −0.325) relative to bundle centre. Ground and held centres relative to the root are (0, 0.24, 1.04) and (0, 1.385, 0.99). The grasp finishes at lift phase 0.41. Height begins changing at 0.44. Lower reverses this order. |
| Bowl | Hands at (±0.26, 0, 0) in the tilting bowl frame. |

## What is staged

The [track](../../../../game/prototypes/eod_visual/labor/motion.json) contains ordered V1 centimetre waypoints. The quiet run records actor 15, decision 211, fetching water. Ticks ending 25–28 and 57–66 give 4.28 m empty and 8 m loaded. The reader sums all legs including the extra waypoints at 59 and 63. Each straight excerpt is rotated and translated into the grove, using one display second per tick. The two pieces face the same way in this scene. Worksite, intervening actions and timber cargo are staged using the first-home example's two-unit limit. The film makes no claim about a successful V1 job, inventory, construction progress or a worker's reasons. No animation writes to game state.

## Art and source record

| Source | Origin and changes |
| --- | --- |
| `wardrobe.gd`, `worker.gd`, `block.gd` | Original EOD procedural meshes and rigid joint animation. Authored the two outfits, grips, log bands, tools, impact chips, peg and bowl. Adjusted foot stations, hand timing and lean for the bundle. |
| `worksite.gd`, `director.gd`, `delivery.gd` | Original G2 staging over [G1's source and material recipes](../G1/README.md). Rebuilt the joinery using A, retained B's terrain and canopy, moved the approach clear of foliage and raised the opening camera. Reused the project's camera controller. |
| `track.gd`, `motion.json` | Read-only excerpt of the same project's V1 evidence. [Verification and revision details](validation.md). No sibling runtime scripts were copied. |
| Review media | Native Mobile frames from `capture.gd`. ImageMagick composes the still plates. FFmpeg combines the grid and encodes silent H.264. Raster labels use installed Noto Sans and Noto Serif, SIL OFL 1.1. No font files are distributed. |

Original project work has no separate third-party art licence or new redistribution grant. Meshes, pigments and maps are built in memory. No external models, music, imported derivatives or generated concept frames are used. Game Render Studio's character animation and humanoid performance guidance informed the contact and motion review. Godot evaluates the rig and renders the evidence. No plugin update was required.

[Validation and reproduction](validation.md) · [Run record](observations.txt) · [SHA-256 manifest](SHA256SUMS) · [Session handoff](../HANDOFF.md)
