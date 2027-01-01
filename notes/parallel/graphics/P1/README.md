# P1 · Graphics after G5a

The evidence commit is the direct notes-only child of the source below. The earlier [handoff](../HANDOFF.md) and its manifests still describe the original source. Use a full clone and new, disposable profiles. No gameplay integration or owner acceptance is implied.

| Pin | Original | Corrected source |
|---|---|---|
| Revision | `b1e9c5fb647ae9b36b3e533a51a72889b45c1a01` | `d9e0ebe84339fb21f51d79ec25e14f1854536dfe` |
| Game tree | `2bdcc71a94c0833950ee19162123c64d1aa068ba` | `3c03c6925042874fb73eb3c1f64282bf93b318e9` |
| Repository tree | `9610be539e4b4ba08300098f61f367ff618006e5` | `131da522b791385bc8bfb8efec009b94ab99045d` |

## Changes

| Script | Findings |
|---|---:|
| `game/prototypes/eod_visual/atelier/compare.gd` | 1 |
| `game/prototypes/eod_visual/atelier/film.gd` | 1 |
| **Total** | **2** |

Both calls query the renderer before the existing capture sequence. The check runs only in debug. Scene swaps, poses, sample order and frame writes are unchanged.

See [every original statement](assertions.csv) and [the run record](verification.txt). The first block in the record lists path, findings, assertion counts before and after, and corrected SHA-256. Only the listed scripts changed under `game/`. All original assertions remain. The gate is identical to develop, blob `99611049cfd1a7aef388318a711a735a81691be2`.

## Verification

Godot `4.7.2.stable.official.ed1daf0bf` with assertions on Linux x86-64. Headless logic and Forward Mobile on Vulkan 1.4.305 with Mesa llvmpipe, dedicated Xvfb and separate profiles. Functional jobs shared CPU time. No device performance claim. The source was checked locally and fetched from GitHub with identical repository and game trees. Test transcripts were inspected for diagnostics even on exit 0.

The unchanged gate went from rejecting 2 scripts to `ASSERTIONS_OK 202 scripts`. All changed scripts passed `--check-only`. Both default and Village Life startup resource lists matched the parent. Historical checks passed with 1,367 focused checks, 5,179/5,179 under the historical gameplay configuration and D1 recovery and continuity. The separate Android benchmark returned 1 with 5,178/5,179 and only the documented P1A3 launcher expectation. The working project configuration is unchanged.

### Graphics replay and controls

Run `bash notes/parallel/graphics/P1/verify.sh` at the repository root on a **dedicated** X11 Vulkan display with XTEST. The driver sends real pointer events. Keep unrelated windows off that display. Use the prerequisites in [G5a](../G5a/README.md) and leave the host idle during the timing phase.

The [runner](verify.sh) uses the same probe, render commands, click driver and Revision runner as G5a. It selects the checked-out game for the current side and accepts a dedicated loopback X11 display as well as a local display name. Xvfb used authenticated loopback because local Unix sockets were unavailable. Historical G5 and Revision references remain pinned. Timing ran separately.

| Group | Distinct checks |
|---|---:|
| G1 | 1,164 |
| G2 | 76,085 |
| G3 | 24,955 |
| G4 | 26,114 |
| G5 | 7,486 |
| Revision | 4,685 |
| G5a | 307 |
| **Total** | **140,796** |

The 307 controls passed again rendered. Each set of five native clicks produced **38 → 36 → 39 → 37 → 38** with **4 nearby** on every frame, at 640×360, 1280×720 and 2400×1080 at both 75% and 100%. The driver saw all 30 presses and releases. The first directory comparison reported four extra full frames because the archive retains only two. All 30 footer images and both published full frames matched byte for byte. All six newly captured full frames were accounted for. All 39 draft views matched the post-G5a digests.

The production reference, scale round trip, six tree comparisons, two sets of 12 views, 69 stills, 19 daylight restores and 816 motion samples passed. Five 480-interval traversals reproduced the counters. Timing values are host-dependent. The rebuild checked 93 images, three plates, the film and offline gallery.

### Repeatability

The first assembly returned 1 at the final MP4 comparison. Its repeat encode was identical to that first file. Decoded frames 456–527 differed from the archive. A fresh unmodified G5a capture differed from the P1 capture on just the opening frame of two scenes, 384 and 456, before compression. See the three concatenated source PNG digests and sample indexes in the record.

After the concurrent jobs ended, a new full 816-frame P1 run differed from the first P1 run only at 456 and from unmodified G5a only at 384. The unchanged assembler and gallery checks passed, including exact comparison of the new film with the archived SHA-256 `f52979b1af46fe7b7da49cff1f0c1b25652f7817ac561bdf07dce130c9a54eb9`. No frames were selected or substituted. Initial-frame variability on this software renderer is reproducible. Its underlying cause is unconfirmed. Retain any mismatch and repeat the full run alone with a fresh profile. Do not relax the comparison.

## Common commands

Run from the published track root. Use a fresh working directory for the results. The archive supplies the original startup probes. The existing historical verifier creates its own isolated copy of the gameplay configuration.

```bash
set -euo pipefail
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
test "$(git rev-parse HEAD:game)" = 3c03c6925042874fb73eb3c1f64282bf93b318e9
git diff --check b1e9c5fb647ae9b36b3e533a51a72889b45c1a01 HEAD
python3 notes/1d3-1/assertions.py
out=$(mktemp -d)
export HOME="$out/home" XDG_DATA_HOME="$out/data" XDG_CONFIG_HOME="$out/config" XDG_CACHE_HOME="$out/cache"
mkdir -p "$HOME"
git diff --name-only b1e9c5fb647ae9b36b3e533a51a72889b45c1a01 d9e0ebe84339fb21f51d79ec25e14f1854536dfe -- game | while read -r file; do
    godot --headless --path game --check-only --script "res://${file#game/}"
done
git archive e8c0adc18ade80317fa280f67f163a7e0607fc6d:notes/1b-gameplay-prompts/post-audit | tar -xC "$out"
python3 notes/1d3-1/verify.py "$out/startup" "$out/evidence"
python3 notes/1d3-3a/verify.py "$out/d1"
for v in 1c1 1c2 1d1 1d2 1d3; do python3 "notes/$v/restart.py" "$out/restart-$v"; done
```

For startup, compare fresh game archives of both pins with `godot --headless --path game --verbose --fixed-fps 30 --quit-after 5` and again with `res://preview/village_life.tscn`. Compare loaded resources and diagnostics. Stop on new warnings, errors, drift or unexpected failure. Independent verification and Matthew’s decision remain open.
