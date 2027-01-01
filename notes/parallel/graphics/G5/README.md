# Stone clearing · Three stones, two proposals

[Review sheet](review.png) · [Village skyline](skyline.png) · [Reversible gallery](gallery.html) · [22-second film](clearing.mp4) · [Construction anchors](../../../../game/prototypes/eod_visual/sanctuary/anchors.json) · [Test record](validation.md)

The original cairn stays at the centre of its own clearing. One proposal shelters two side positions with a thin, open timber canopy. The other leaves the cairn under open sky and puts a separate gathering hall beyond it. The hall has a long low gable, forked ends and an open ridge. The amber edges catch daylight against blue-green roof boards. A line of small wooden diamonds connects the two roof designs.

![Cairn, canopy, open rafters, quiet hall, occupied study and weathered hall at one camera](review.png)

**My recommendation is to keep the separate hall.** Its darker roof and raised ends distinguish it from the cottages, while the gap keeps the original stones easy to select. The shrine remains a smaller alternative. In the [wide comparison](skyline.png), the hall reads more clearly than the thin canopy at 640 × 360. The small diamonds and individual pegs disappear at this scale. The distinction between a secured and an inspected roof still relies on the entry barriers and caption. Review those two stages before approving a production silhouette.

## Play in Godot

From the worktree root in Godot 4.7.2, launch the showcase and press **S**, or use the second command to enter the study directly.

```sh
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
godot --path game --rendering-method mobile --resolution 1280x720 res://prototypes/eod_visual/sanctuary.tscn
```

| Control | What to inspect |
| --- | --- |
| Arrows or tap the timeline | Step forward or backward, or jump straight to any of 16 snapshots. |
| 1 · 2 · 3 · 4 · 5 | Cairn, shrine, tied rafters, quiet hall, six occupied places. |
| C or View | Cycle between the site, the wide village and an approach from negative Z. |
| Click the stones or press I | [Builder record](history.png) and temporary cutaway. Tap again to restore. |
| X · P | Toggle the roof cutaway or the overhead [site plan](plan.png). The plan always removes overhead parts. |
| D · H · Space | [Dusk](dusk.png), hide controls or pause the breeze, smoke, breathing and orbit. |
| Drag, right-drag, wheel, pinch or twist | Pan, turn and zoom. Use O for an orbit, Home to return to the site and Tab to go back. |

The independent [gallery](gallery.html) uses local stills. Open the HTML beside its images or run `python3 notes/parallel/graphics/G5/pack.py Willow-Bend-G5.html` for an offline file. The stages, detail views and access checks are separate sets. Godot supplies the playable 3D camera.

## Reading the stages

Village Life clearing **65** retains agreement **491**, arrival **504**, build **511**, object **104** and builders **6, 11, 14**. The same mesh instance carries the original base, three slab profiles and two flowers through every change. The legacy object 105 is absent. The word *temple* describes the open timber hall proposed in R4. There is no worship reward, supernatural lighting, belief colour or automatic advancement.

| Frames | Public appearance | Basis |
| --- | --- | --- |
| 00 | Original stones in the open | Historical Village Life record, tick 56 |
| 01–03 | Two posts, [empty canopy](shrine-02.png), [occupied side](shrine-03.png) | R3 example 90000, revision 1. Two timber and one work, then three and two. The visitor stands at the archived west position of actor 6 at event 1899. The canopy is hypothetical. |
| 04–06 | Marked site, sills, [two loose bundles](loads.png) | R4 example 91000, revision 1. Ticks 840, 888 and 936. Four loose units at 936 leave two installed. |
| 07–08 | Eight uprights, tied rafters and an open middle | Ticks 984 and 1080. Six installed and three work, then ten and five. |
| 09–11 | Boards, fastenings with barriers, then [open quiet hall](hall-11.png) | Ticks 1128, 1152 and 1176. Twelve installed throughout, work six through eight. No attendance follows automatically. |
| 12 | [Six-person placement test](hall-12.png) and [through aisle](aisle.png) | Anonymous mannequins at the six R4 capacity markers. No historical gathering is claimed. |
| 13–15 | Repair sign, barred entries, weathered roof | R4 service, closure and abandonment examples. Manually chosen states. No running maintenance clock. |

R4 starts again from the cairn. Its hall consumes no R3 structure and assumes no prior canopy or plan approval. The film cuts between proposals and construction examples. The snap from the small canopy back to open sky marks a different proposal. Forty G4 background people are held at the same quiet replay sample, tick 31.5, for scale. Those background figures share no timeline with the historical visit or the example projects.

## For construction and movement review

[Machine-readable anchors](../../../../game/prototypes/eod_visual/sanctuary/anchors.json) use absolute integer centimetres, X then Z, with ground Y zero. Rectangles list minimum X/Z followed by maximum X/Z. The roof and post coordinates come from [R3](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/R3/B-G.md) and [R4](https://github.com/mplepera-ai/EOD/blob/d42823504fb9f0737d4942b4e7d57dc3818b40cd/notes/parallel/belief/R4/B-G-V.md). Two bundle centres inside the supplied stock area are G5 drawing choices.

| Anchor | Extents or requirement |
| --- | --- |
| Cairn and approach | (−3400, −600). Keep the core radius 200 clear of supports. Preserve the historical site radius 400. |
| [Shrine](shrine-plan.png) | X −3715…−3085, Z −745…−405. Posts at X −3605 and −3195, Z −435. The two sides fit under cover. The front at (−3400, −860) remains outdoors. |
| Hall | X −3780…−3020, Z −80…400. Ridge along X at Z 160. The roof leaves 120 cm beyond the clearing radius. Two rows of four posts, radius 15 cm, all bracing over 300 cm. |
| Visitors and exits | Six 45 cm test circles in two rows. Aisle X −3840…−2760, Z 80…240. A centred 160 cm diameter turn fits. The two exit markers remain open in the inspected hall. |
| Stock | X −2950…−2830, Z −130…−10. Two short paired timber markers fit separately. The G3 full-length logs exceed this bay. Resolve real cargo size and the approach before adopting the markers for B. |

**Placement remains a study.** The existing access validator rejects additional nonparticipant presences within the clearing. The shrine is a paper option only. In G4 a decorative channel and bridge intersected the new hall. G5 bends the channel behind it, moves the scenic crossing west and changes nearby paths and planting. The original G4 renders are unchanged. No validated connection to either aisle end, collision proof, production worker routes or temple receipts are supplied. The last published B handoff at dispatch was B2.

## Art and performance budget

At village scale the inspected empty hall adds **2,052 submitted primitives** and eight draws over the matched cairn scene. Using the close meshes in that same wide view adds 8,668 primitives. The simplified version saves **76% of the additional geometry** while retaining the ridge, posts and open ends. Whole-scene totals are 138,321, 140,373 and 146,989 primitives respectively. The near and far views use the same painted lighting and 2× MSAA. The roof requires no shadow map. Sun direction and contact shade are artistic approximations. Most of the wide geometry belongs to the village around the hall.

The following are proposed production allowances, in artist-days for one revision including review. They are estimates for this art family only. The per-row geometry limits cover visible parts in a given state. The small shelter and the separate hall are alternatives.

| Priority | Asset and change | Proposed visible triangles, close / wide | Artist-days |
| --- | --- | ---: | ---: |
| P0 | Preserve the carved profiles of the three original slabs, flowers and single selection target | 400 / 400 | 1 |
| P0 | Eight-post frame, sill, clear entries and trusses | 4,700 / 1,300 | 3 |
| P0 | Boarded roof, forked ridge and finishing joints | 4,000 / 1,000 | 3 |
| P0 | Open shrine option with slim canopy and braces | 1,500 / 1,500 | 2 |
| P1 | Paired loads, repair sign, closures and worn board variant | 900 / 900 beyond the base structure | 2 |
| P1 | Occupancy, caption legibility, clearance and camera review | 4,500 / 2,800 for six figures | 2 |
| P2 | Colour and lighting pass against a second landscape | Reuse existing surfaces | 1 |

Allow **14 artist-days** including the optional colour pass. For a quiet open hall, aim for 9,200 close and 2,700 wide including the cairn, at most nine site draws, one shared wood material and one local shadow material. The current quiet hall including the cairn fits those limits. It reuses the village grain texture. No new sampled texture, dynamic light or reflective camera is needed. For later production, retain the roof silhouette first, then improve long-range contrast between the canopy and water, test an entry marker at 640 × 360 and review thin edges during rotation. Avoid spending geometry on tiny peg heads in the distance.

At 640 × 360 with the controls visible, median / p95 intervals were **24.08 / 45.74 ms** close and **55.82 / 113.52 ms** wide over two 96-frame passes per view. This is software Vulkan on a desktop CPU. The wide view remains expensive on that renderer. No hardware performance target, battery life or sustained device frame rate has been established. [Raw samples](timing.csv) · [Evidence](observations.txt)

## Provenance

All new art is original procedural EOD work. No new third-party art licence, audio, runtime package or redistribution grant was introduced. The Godot [sources](../../../../game/prototypes/eod_visual/sanctuary/) remain separate from rendered review files. Game Render Studio’s architecture, lighting and efficient production guidance informed the matched cameras, boundary checks, contact shading and observed budgets. Godot Mobile rendered the actual project. No plugin update or external rendering job was needed.

- `architecture.gd` adapts the in-project `preview/sacred_focus.gd` cairn recipe to one G4 surface. A buried skirt closes the ground gap. The two original timber designs use shared vertex-coloured forms and a local feathered wash in `shade.gdshader`. The ridge geometry echoes the stone silhouette. There is no invented commemorative history.
- `grounds.gd` localizes the west-bank changes. `director.gd` and `strip.gd` add the camera, cutaway, selection and plan. The existing G4 worker meshes are scaled to the supplied visitor areas. A nearby actor can still hide a post from one angle.
- `anchors.json` and `exhibit.gd` transcribe public dimensions and example states. They perform no game scheduling or bookkeeping. `capture.gd` renders from the same scene. ImageMagick assembles native screenshots with installed Noto Serif and Sans under SIL OFL 1.1. No font files are distributed. FFmpeg encodes silent H.264.

[Verification and limitations](validation.md) · [Checksums](SHA256SUMS) · [Session handoff](../HANDOFF.md)
