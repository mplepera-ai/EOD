# Willow Bend · G1 visual review

**Matthew, which direction should guide the next study?** Pick A, B, or one feature to keep from each. Try the play view first. Can you find the carrier, identify the load and spot which cottage still needs work?

[Comparison sheet](comparison.png) · [Matched orbit](orbit.mp4) · [Current Village Life](village-life.png) · [Handoff](../HANDOFF.md)

![The same grove in two treatments, first at normal zoom and then close](comparison.png)

| Direction | Village Life zoom | Close | Small play view |
| --- | --- | --- | --- |
| A · Handcrafted miniature | [1280 × 720](A-play.png) | [1280 × 720](A-close.png) | [640 × 360](A-play-360.png) |
| B · Painted landscape | [1280 × 720](B-play.png) | [1280 × 720](B-close.png) | [640 × 360](B-play-360.png) |

Open [compare.html](compare.html) locally alongside its PNGs to slide between frames. The labels occupy a separate 78-pixel strip above each large view. Both 360p play captures come directly from the smaller viewport.

**A** uses amber crowns, cut facets, red shingles and clear bands of colour. The open frame reads well against the roof. **B** uses cooler, broken greens, grouped leaves, finer pine silhouettes, thatch and a mottled wash. The workers stand out against the quieter foliage. My recommendation is A's architecture with B's quieter greens. Matthew's choice is open.

At 360p the red porter, broad hat and timber silhouette remain distinct. Counting the two poles or identifying the axe is difficult. A turning bundle can briefly cover the porter's tunic. The close view shows the grips, cut ends and joints more clearly. This is a visual assessment. Player comprehension still needs review.

## Run or restart

Use the standard Godot 4.7.2 editor binary with assertions and a Vulkan display. From the repository root, launch the scene directly.

```sh
godot --path game --rendering-method mobile --rendering-driver vulkan --resolution 1280x720 res://prototypes/eod_visual/showcase.tscn
```

| Input | Result |
| --- | --- |
| **1** or **2** | Switch A or B at the current instant |
| **Space** | Freeze or resume the motion |
| **C** | Alternate play and close presets and recenter |
| **O** | Start or stop the slow orbit while running |
| Left drag, right drag, wheel | Pan, rotate, zoom within the study |
| **R** | Return to the opening pose and play camera, keeping style and pause state |

Use Space then R to hold frame zero. Restart the scene for the initial moving A view. F6 on Village Life still opens Village Life. Project startup remains the benchmark.

The matched blockout uses the existing camera controller, a 160 m island extent, focus (−10, 0, −7), yaw 0.12 radians and sun angles (−53°, −28°, 0°). The orthographic height is 66 m at play and 25.6 m close. The latter keeps the roof in view. Only the prototype narrows the clipping range for shadow precision and limits travel to the grove. The treatments share the eye position, projection, clock, two worker paths, bridge, plots, banks, tree transforms and all landmark positions. Identical local seeds isolate the planting plan from leaf details.

**Willow Bend is a staged G1 fixture.** The worker roles and two-unit load illustrate the first-home example. This scene uses its own clearing and loop, without reading a movement trace or construction receipts. The half-built frame is static. The porter does not deliver stock. No work, hunger, belief or save state is updated.

## Indicative rendering counts

Godot Mobile on desktop Mesa lavapipe, with 4× MSAA and a shadowed directional light. The counts matched at both output sizes. They come from Godot's whole-frame monitors after four rendered frames per still.

| View | Draw calls | Submitted primitives |
| --- | ---: | ---: |
| A play | 254 | 732,114 |
| B play | 257 | 1,427,734 |
| A close | 92 | 377,598 |
| B close | 93 | 609,158 |

B's leaf clusters and thatch cost substantially more geometry. Tree stands share meshes and cull in groups. Both versions remain resident for instant switching. These prototype counts include render passes and say nothing about sustained device frame rates. The 1,838 draws in the separate Village Life control include the full HUD and village, so the figures do not establish a speedup.

## Source and provenance

All art recipes live in [game/prototypes/eod_visual](../../../../game/prototypes/eod_visual/). The G1 source revision is `d801d96d9f1699660b4b422008a8c040b3d37798`. All new models, silhouettes, motion and shading were authored for EOD in this assignment. They are original project work, with no separate third-party art licence or external redistribution grant. No downloaded assets, imported meshes, external textures, audio or generated concept frames are involved.

| Source | Asset and editing history |
| --- | --- |
| `forms.gd`, `grove.gd` | Vertex-coloured solids, river strips, paths, fields, bridge and pads. Added localized ground tint and softened joins after the first render. |
| `woods.gd` | Six reusable crown recipes per treatment, reeds, flowers and shoreline stones. Moved foreground foliage off the log and grouped stands for culling. |
| `timber.gd` | Joinery, ladder, stone footings, red tiles or straw bundles, cairn, stump, cut ends and material pile. One fixed worksite and three scale references. |
| `walker.gd` | Two cosmetic walkers and accessories. Moved the bundle to the left shoulder, tipped the hat and adjusted arm and leg swings for clarity. |
| `pigment.gdshader`, `showcase.gd`, `showcase.tscn` | Original shader and scene setup using Godot's built-in FastNoiseLite. Tuned fill, contact tint, shadow depth and the close preset. |
| Existing EOD camera and Village Life | Read-only project sources at `7156d5c8ac0216bc169156a94a5b321b247c61db`. The reference capture uses the unchanged scene. |
| Review derivatives | Native Godot frames, ImageMagick labels and layout, and FFmpeg side-by-side H.264. Installed Noto Serif and Noto Sans (SIL OFL 1.1) supply raster labels. No font files are shipped. The slider uses system type. |

All generated geometry, paper noise and contact maps live in memory. Source stays separate from the review media in this folder. See [validation](validation.md), [capture output](observations.txt) and [checksums](SHA256SUMS).
