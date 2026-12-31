# G5a · Willow Bend selection

**G-SEL-01 is ready for independent review.** With the wide camera frozen at sample 28, tap the projection of actor index 28. The ordered IDs are **38 → 36 → 39 → 37 → 38**. The caption reads **4 nearby** on all five taps. This holds at both 100% and 75% 3D scale.

[All before and after captions](taps.png) · [Original probe output](logs/probe-before.txt) · [Corrected probe output](logs/probe-after.txt) · [Native input before](logs/pointer-before.txt) · [Native input after](logs/pointer-after.txt) · [Review handoff](../HANDOFF.md)

| Viewport | Projected tap in viewport pixels | Native click | Before at both scales | G5a at both scales |
| --- | --- | --- | --- | --- |
| 640×360 | 226.3083, 279.2657 | 226, 279 | IDs correct, counts 4, 3, 2, 3, 4 | Full cycle, five 4s |
| 1280×720 | 452.6165, 558.5314 | 453, 559 | ID 38 five times, no count | Full cycle, five 4s |
| 2400×1080 | 918.9249, 837.7972 | 919, 838 | ID 38 five times, no count | Full cycle, five 4s |

The comparison sheet uses crops of the actual footer images. The smallest size is enlarged 1.5× for legibility. The [original](pointer-before/) and [corrected](pointer-after/) directories each include 30 unmodified full-width footers. Filenames give the viewport, 3D percentage and tap number. Full frames for tap two at 100% show the ring and badge in context.

| View | Before | G5a |
| --- | --- | --- |
| 640×360 | [36 with 3 nearby](pointer-before/640x360-100-2-full.png) | [36 with 4 nearby](pointer-after/640x360-100-2-full.png) |
| 1280×720 | [38 without a count](pointer-before/1280x720-100-2-full.png) | [36 with 4 nearby](pointer-after/1280x720-100-2-full.png) |

## Why it failed

The old minimum of 12 viewport pixels covered progressively less of the village as the viewport grew. The HUD also queried a new circle around each selected villager. That circle could contain fewer people than the group under the original tap.

[The director](../../../../game/prototypes/eod_visual/village/director.gd) now uses `viewport_height × max(12.5 / 360, 1.07 / camera.size)` for both picking and the [visible ring](../../../../game/prototypes/eod_visual/village/overlay.gd). The orthographic camera preserves height. Widening the view changes the horizontal origin, so the test projects the actor again at every size. Only the 3D buffer changes with render scale.

At wide zoom the radii are 12.5, 25 and 37.5 pixels. The half reference pixel allows for rounding to a window pixel. At 1280×720 the furthest member, ID 37, is 23.67 pixels from the fractional aim and 24.27 pixels from the nearest integer click. A radius of 24 would pass the fractional probe and miss that click. The larger radius also increases 640×360 G4 samples with overlapping targets from [1,393](../Revision/observations.txt) to [1,487](logs/suites.txt) out of 6,280. The maximum remains four.

The first tap records its center and ordered candidates, sorted by distance with actor index as the tie breaker. Repeats within six reference pixels advance through that same group without moving its center. The HUD reads the stored group length. The ring follows the selected person. A new target, pan, zoom, resize, keyboard selection or group member moving outside the original area ends that cycle. A single person has no group suffix. Resize also cancels any in-flight press.

## What the checks establish

- The [unmodified audit probe](https://github.com/mplepera-ai/EOD/blob/6c11be6833adac03f60130ecb3b6d6d1881c86c5/notes/1b-gameplay-prompts/parallel/audit-2026-12-30/EOD-G5a-probe.gd) went from two failing resolutions to zero for direct taps and simulated mouse presses. Its `recentered_query` still reports `[4, 3, 2, 3, 4]`. That diagnostic intentionally recalculates the old query. It never reads the displayed text.
- [The native driver](pointer.py) sends XTEST motion, press and release events through a dedicated X11 display. [The rendered check](rendered.gd) confirms the window received each pair at the expected integer pixel, records the selected ID and saves the visible footer. On the frozen frame it hides the HUD, independently draws the expected caption with a literal count of four and compares all footer bytes. Alternate captions diagnose mismatches. It never calls the picker to determine the expected count. The original failed 26 of 30 combined ID and caption checks. The correction passed 30 of 30 with 30 presses and 30 releases.
- The [selection suite](../../../../game/prototypes/eod_visual/village/selection_check.gd) passed 307 checks [headless](logs/suites.txt) and the same 307 [rendered](logs/controls-rendered.txt). It covers exact and integer projections, direct calls, viewport mouse and touch events, jitter, seeking, single and empty targets, return from another selection, zoom, pan, resize during a press, all five HUD buttons, keyboard selection and canceled or multi-finger gestures. In development six new zoom assertions compared 25.6000003814697 with 25.6 exactly. The zoom check now uses approximate equality. ID, order, membership and pixel comparisons remain exact.
- The unchanged graphics suites passed 140,489 checks. G1 passed 1,164, G2 76,085, G3 24,955, G4 26,114, G5 7,486 and Revision 4,685. Including the new cases gives **140,796 distinct checks**. Headless startup transcripts matched across the audited and corrected projects.
- The original `village/capture.gd` draft ran [before](logs/draft-before.txt) and [after](logs/draft-after.txt) at all three sizes. [Paired PNG hashes](logs/draft.txt) show 24 unchanged views. Only the five views per size with a selected villager changed (`selected`, `roof`, `water-run` and both `crowd` frames). At both larger sizes the first two crowd images used to be identical.

## Reproduce the selection checks

Use a full clone with the audit object available and an assertion-enabled Godot `4.7.2.stable.official.ed1daf0bf`. These runs used Debian 13, a private 2560×1440 dummy Xorg display, XTEST, Mesa lavapipe (LLVM 19.1.7) and Mobile on Vulkan. The X11 driver generates actual pointer events on its display, so run it only on a dedicated disposable display without other apps. The touch cases use Godot viewport events. Hardware touch and GPU performance were outside this check.

Run the following blocks from the repository root in one Bash session. Set `DISPLAY` to the private X server first. Use fresh user data and separate archives of the two game trees.

```bash
set -euo pipefail
review="$PWD/notes/parallel/graphics/G5a"
w=$(mktemp -d)
old=a6b572268b086b66fc91b65cf66ed0f44bd17e63
code=1d7590e78f6c741045ac554a90b42e0bb97c3a5c
audit=6c11be6833adac03f60130ecb3b6d6d1881c86c5
path=notes/1b-gameplay-prompts/parallel/audit-2026-12-30
art=res://prototypes/eod_visual
mobile=(--audio-driver Dummy --disable-vsync --rendering-method mobile --rendering-driver vulkan)
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
git merge-base --is-ancestor "$code" HEAD
git diff --exit-code "$code" HEAD -- game
(cd "$review" && sha256sum --check --quiet SHA256SUMS)
mkdir -p "$w"/{before,after}
git archive "$old" game | tar -x -C "$w/before"
git archive "$code" game | tar -x -C "$w/after"
git show "$audit:$path/EOD-G5a-probe.gd" > "$w/EOD-G5a-probe.gd"
echo "a0d523f9e5f99da519010cef635278ac1d054ab58516c0f0fb4136fdfb84155b  $w/EOD-G5a-probe.gd" | sha256sum -c -
fresh_profile() {
    export XDG_DATA_HOME="$w/$1/data" XDG_CONFIG_HOME="$w/$1/config" XDG_CACHE_HOME="$w/$1/cache"
}
for side in before after; do
    game="$w/$side/game"
    fresh_profile "probe-$side"
    godot --headless --path "$game" --quit-after 3 > "$w/$side.txt" 2>&1
    rc=0
    godot --headless --path "$game" --quit-after 180 --script "$w/EOD-G5a-probe.gd" || rc=$?
    if [[ $side == before ]]; then test "$rc" = 1; else test "$rc" = 0; fi
    for dim in 640x360 1280x720 2400x1080; do
        fresh_profile "draft-$side-$dim"
        dir="$w/draft-$side/$dim"
        mkdir -p "$dir"
        godot --path "$game" "${mobile[@]}" --resolution "$dim" --script "$art/village/capture.gd" -- "$dir" draft
    done
    fresh_profile "x11-$side"
    rc=0
    timeout 300 python3 "$review/pointer.py" "$game" "$w/pointer-$side" | tee "$w/native-$side.txt" || rc=$?
    if [[ $side == before ]]; then
        test "$rc" = 1
        grep 'G5A_RENDERED presses=30 releases=30 failures=26' "$w/native-$side.txt"
    else
        test "$rc" = 0
        grep 'G5A_RENDERED presses=30 releases=30 failures=0' "$w/native-$side.txt"
    fi
done
cmp "$w/before.txt" "$w/after.txt"
bash "$review/plate.sh" "$w"
```

Use Python 3 with libX11 and libXtst for the pointer driver and ImageMagick 7 with Noto Sans for the sheet. The corrected project remains at `$w/after/game`.

```bash
game="$w/after/game"
fresh_profile suites
for suite in check labor/check construction/check village/check sanctuary/check atelier/check village/selection_check; do
    godot --headless --path "$game" --script "$art/$suite.gd"
done
fresh_profile rendered
godot --path "$game" "${mobile[@]}" --resolution 640x360 --script "$art/village/selection_check.gd"
```

## Revision validation

[The runner](revision.sh) repeats the [existing Revision procedure](../Revision/validation.md) in scratch space. It uses the historical G5 code `e0d7508311bc78bd5355b531b4031f0163cf8ea6` as the **Revision** comparison base. The **selection** comparison above uses the audited `a6b5722`. Keep those comparisons separate. Use the same shell, a new output directory and the original Revision prerequisites including Node, Noto Serif, FFmpeg with libx264 and ffprobe. Run timing without other rendering or encoding jobs.

```bash
for phase in inputs controls captures film timing assemble; do
    fresh_profile "revision-$phase"
    bash "$review/revision.sh" "$w/revision" "$phase"
done
```

- [Inputs](logs/revision-inputs.txt) verified all 174 historical digest entries inside an archive of `a6b5722`. [Startup](logs/startup.txt) matched across the G5, audited and G5a projects.
- [Controls](logs/revision-controls.txt) passed the river launch, production image comparison, compact launch, 75% → 100% → 75% round trip and all six tree comparisons. [Image hashes](logs/controls.txt) confirm the original production reference and both 75% renders matched their archived counterparts.
- [Captures](logs/revision-captures.txt) include two sets of 12 matched views and 69 stills with 19 daylight restores. The [motion run](logs/revision-film.txt) completed all 816 samples.
- [Five profiles](logs/revision-timing.txt) measured 2,400 post-draw intervals. All ten wide and close pass comparisons repeated their counters. [Every frame’s draw, primitive and material counts matched the archived profiles](logs/counters.txt). Frame times vary with the machine. The medians below describe these software Vulkan runs only.

| In log order | Wide median, ms | Close median, ms |
| --- | ---: | ---: |
| [G5a at 640×360](timing/revised-360.csv) | 41.96 | 28.15 |
| [Historical G5 at 640×360](timing/previous-360.csv) | 39.87 | 23.47 |
| [Historical G5 at 1280×720](timing/previous-720.csv) | 58.95 | 40.21 |
| [G5a at 1280×720](timing/revised-720.csv) | 65.83 | 46.54 |
| [G5a at 1280×720 with 75% 3D](timing/compact-720.csv) | 50.37 | 42.34 |

The [rebuild](logs/revision-assemble.txt) encoded and decoded all 816 frames at 24 Hz. All 93 WebP views, three PNG plates and the silent film matched the archived files byte for byte. The offline gallery passed its Node checks for the five collections, controls, divider and keyboard. The rebuild stayed in scratch space. All prior graphics review folders remain intact.

**No G5a failures remain.** The historical reference checker reported a Foundation branch change before publication. See the [reference comparison](../HANDOFF.md#reference-change-during-validation). Independent review is pending. The [new manifest](SHA256SUMS) covers the full corrected visual prototype, G5a evidence and handoff. It excludes itself. No production integration, acceptance or subsequent milestone is included.
