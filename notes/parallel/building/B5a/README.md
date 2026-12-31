# B5a · Reading the work at Stone clearing

[Watch the updated comparison](stone-clearing.mp4) · [Handoff](../HANDOFF.md) · [Reproduce](#reproduce) · [Checksums](checksums.sha256) · [Independent findings and baseline](#before-the-fix)

In **Home first**, follow the first paid frame at [receipt 14](home.jsonl#L14). The family still needs shelter. The village also lacks both timber and labor for a temple. At [receipt 34](home.jsonl#L34) the six logs are already installed. The last shift opens the home without a trip to the store.

![Cottage roof complete, all six logs installed and one unit of work left before move-in](home34.png)

## Before the fix

The independent B5 review found three problems. We repeated the tests on [B5](https://github.com/mplepera-ai/EOD/tree/207a43f6226d5f2e9fb63720731d258ec6379e28) and on [B5a](https://github.com/mplepera-ai/EOD/tree/d052bbf554dd19ab0c156d2d9ced28a2f634bcc3). The original B5 suite passed on both. New checks exposed the three defects on B5.

| Problem | B5 observation | B5a change and check |
| --- | --- | --- |
| One tap counted twice | At receipt 9 a touch produced both an emulated mouse press and a screen touch. Two toggles left playback running. | [Playback](../../../../game/prototypes/eod_build/temple_playback.gd) ignores the emulated mouse copy locally. Both logs stay with Alder and the simulation fingerprint stays fixed until the player resumes. |
| A paid frame omitted the labor shortage | The [old receipt](../B5/home.jsonl#L14) showed one unit spent, yet the reasons to wait omitted labor. The temple needs eight units and only seven remain. | [Work and dismantling](../../../../game/prototypes/eod_build/building_run.gd) charge the project and the village together on the same transaction copy. All four cottage payments agree with their live view, restored view and replay. |
| Captions announced work that would never happen | The caption promised another load after the cottage roof and after support was lost. It also announced an inspection when the final shift was declined. | [The strip](../../../../game/prototypes/eod_build/temple_strip.gd) uses the pending action and the next material cost. [Feedback tests](../../../../game/prototypes/eod_build/test_temple_feedback.gd) check the transitions and their successful counterparts. |

### One press and one release

The [input test](../../../../game/prototypes/eod_build/test_temple_input.gd) sends press and release on different frames. Each of Pause, Inspect, the cairn and More must hold at tick 9. Another press on Play or Close must allow playback to advance to tick 11. The controls cover direct viewport touch, left mouse and engine touch with mouse emulation off inside the test. The first row of cases uses the engine defaults. No project input setting changed.

| Resolution | B5 default touch | B5a default touch | Other input paths on each revision |
| --- | --- | --- | --- |
| 640×360 | [0/4](input-before-640x360.txt) | [4/4](input-after-640x360.txt) | 12/12 |
| 1280×720 | [0/4](input-before-1280x720.txt) | [4/4](input-after-1280x720.txt) | 12/12 |

The [additional input traces](review-input.txt) also include playback advancing under Godot's own frame loop. A touch at tick 9 used to reach 12 while a mouse click held at 9. Both now hold at 9. The original [keyboard and viewport checks](input.txt) remain useful for selection and overlay dismissal. Testing used synthetic input on a desktop renderer. Physical devices and human comprehension remain untested.

### Same stage, different next action

| Moment | Decision shown in the scene | Control |
| --- | --- | --- |
| [Home first 34](home34.png) | One work unit remains before move-in. | After the walls at 24 the worker really does collect more timber. |
| [Support lost 14](withdrawn14.png) | Sills are in place and ten logs remain in the store. [At 15](withdrawn15.png) Elio withdraws and ten claims are released. | At hall receipt 14, Alder returns for the next load. |
| [Inspection due 80](inspection80.png) | Inspection is pending. [At 81](inspection81.png) the hall stays closed with seven work units spent. | The normal [inspection at 80](hall80.png) earns [six places at 81](hall81.png). |

[Before](feedback-before.txt) · [After](feedback-after.txt). Six failing assertions on B5 include the same receipt discrepancy in live and restored state. All 271 assertions pass on B5a, including ten caption boundaries. The HUD only reads playback state.

## First difference and restart requirements

The old and new writers produced 230 events each. [One field](delta.txt) differs. In Home first the first 13 receipts are identical, then receipt 14 gains `labor` in `facts.holds`. From 15 onward every event line again matches exactly. History is part of the fingerprint, so [Home first fingerprints](restart.json) differ at 14–35 inclusive. All other report values, end balances, choices, work and material histories match. The [writer](write.txt) and [fresh reader](read.txt) use seed 104.

- [219 of 241 B5 packets](packets.txt) remain byte-identical. All load on B5a, including Home first 0–13.
- The other 22 packets contain the old receipt. Replay validation rejects each without replacing current state. Decoding the test packets and correcting only that field accounts for every changed byte of the uncompressed payload.
- For a B5 Home first rehearsal at 14–35, run the B5a writer again or continue from the verified tick 13 packet. The next step produces the corrected tick 14 fingerprint. Never edit packets for loading. The comparison changes only an in-memory copy used for equality testing.
- Use only trusted, detached packets written by these examples on the pinned engine. The production save schema is unchanged.

### Histories in effect

Use [Home first](home.jsonl) from this directory. The other ten histories are byte-identical to B5 and stay in place.

[Temple](../B5/hall.jsonl) · [Skeptical](../B5/skeptical.jsonl) · [Quiet](../B5/quiet.jsonl) · [Divided](../B5/divided.jsonl) · [Short supply](../B5/shortage.jsonl) · [Blocked exit](../B5/blocked.jsonl) · [No volunteer](../B5/declined.jsonl) · [Route closed](../B5/interrupted.jsonl) · [Support lost](../B5/withdrawn.jsonl) · [Inspection due](../B5/inspection.jsonl)

The [piece history table](../B5/materials.csv) and [ledger audit](audit.txt) match the archived results. Six pairs still fund the hall. Three pairs still fund the home. Claims reserve loose pieces without adding stock. [Five altered inputs](reject.txt) were rejected on fresh histories.

## Reproduce

Use a separate checkout at the B5a **handoff commit** with the previous commits available. Run Bash from the repository root with Python 3.9+ assertions, the [pinned Godot build](pins.txt), FFmpeg with libx264 and an X11 display supporting Vulkan Mobile. The recorded runs used a private Xvfb display and Mesa llvmpipe. The script creates temporary profiles and test archives and reports their location. It does not open a personal save.

```bash
bash notes/parallel/building/B5a/verify.sh
```

[Runner](verify.sh) · [History passes](histories.sh) · [Event comparison](compare_histories.py) · [Cross-version check](compare_packets.gd) · [Earlier instructions](../B5/reproduce.md)

The runner expects the old negative tests and both inherited P1A3 assertions. A successful overall run exits 0. Run the two benchmarks sequentially. Functional checks and rendering can overlap. No timing comparison is implied. Renderer-dependent pixels and encoded film hashes are recorded separately from simulation equality.

For a short manual review, use a fresh profile. At receipt 9, tap Pause while the worker carries the first two logs, then Play. Try the cairn and Close. Select **Home first**, then **Support lost** and **Inspection due** under **More**. Compare the final roof with the temple that opens.

```bash
profile="$(mktemp -d)"
XDG_DATA_HOME="$profile/data" XDG_CONFIG_HOME="$profile/config" XDG_CACHE_HOME="$profile/cache" \
godot --path game --rendering-method mobile res://prototypes/eod_build/worksite.tscn -- --b5
```

The [regression log](regression.txt), [startup report](startup.txt), [B5 benchmark](b5-suite.txt), [B5a benchmark](b5a-suite.txt), [capture record](capture.txt) and [supplementary review](extra.txt) record the checks. [Development notes](development.md) distinguish reproduction failures from launch setup issues.

### Supplementary playbacks

The independent [automatic playback probe](live-input.gd) leaves frame processing and mouse emulation enabled. The [boundary capture driver](screens.gd) stops automatic advance and presents the requested stages from actual commands. From the repository root, run these on an X11 display with disposable profiles.

```bash
set -euo pipefail
tmp=$(mktemp -d)
mkdir "$tmp/frames"
for name in live-input screens; do
    export XDG_DATA_HOME="$tmp/$name/data" XDG_CONFIG_HOME="$tmp/$name/config" XDG_CACHE_HOME="$tmp/$name/cache"
    mkdir -p "$XDG_DATA_HOME" "$XDG_CONFIG_HOME" "$XDG_CACHE_HOME"
    godot --path game --display-driver x11 --rendering-method mobile --rendering-driver vulkan \
      --audio-driver Dummy --disable-vsync --fixed-fps 20 --resolution 640x360 \
      -s "$PWD/notes/parallel/building/B5a/$name.gd" -- "$tmp/frames" --b5
done
```

Additional comparisons in [extra.txt](extra.txt) used the previously supplied independent verification bundle. That private bundle is optional. The repository contains the regression tests, automatic input probe, capture driver and verification commands for all three corrections.
