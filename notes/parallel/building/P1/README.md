# P1 · Resources and construction after B5a

The evidence commit is the direct notes-only child of the source below. The earlier [handoff](../HANDOFF.md) and its manifests still describe the original source. Use a full clone and new, disposable profiles. No gameplay integration or owner acceptance is implied.

| Pin | Original | Corrected source |
|---|---|---|
| Revision | `adecbcff1a30cb2ae6173cb767bed275b6385053` | `bfc2e9d04decb4da3e66e51a9b603bfcedd473b8` |
| Game tree | `229c8b3d2526bfe704450617fa1a278fdd9d18b2` | `5aaee06cf1aa3b20a40242cd257c9aed3b04583e` |
| Repository tree | `58b0a2492a66fcea318fbd27a04d9ac37d32c5f3` | `1203d528838d7b1b0e822b81f39ef8d5075bc753` |

## Changes

| Script | Findings |
|---|---:|
| `game/prototypes/eod_build/building_plans.gd` | 2 |
| `game/prototypes/eod_build/building_supply.gd` | 1 |
| **Total** | **3** |

The two final-stage comparisons and the delivered-count check are read-only. Debug builds read the final recipe row once and convert each fixture requirement at its comparison. The control-tree condition still gates the count. The supplier advances and publishes outside these checks as before.

See [every original statement](assertions.csv) and [the run record](verification.txt). The first block in the record lists path, findings, assertion counts before and after, and corrected SHA-256. Only the listed scripts changed under `game/`. All original assertions remain. The gate is identical to develop, blob `99611049cfd1a7aef388318a711a735a81691be2`.

## Verification

Godot `4.7.2.stable.official.ed1daf0bf` with assertions on Linux x86-64. Headless logic and Forward Mobile on Vulkan 1.4.305 with Mesa llvmpipe, dedicated Xvfb and separate profiles. Functional jobs shared CPU time. No device performance claim. The source was checked locally and fetched from GitHub with identical repository and game trees. Test transcripts were inspected for diagnostics even on exit 0.

The unchanged gate went from rejecting 2 scripts to `ASSERTIONS_OK 193 scripts`. All changed scripts passed `--check-only`. Both default and Village Life startup resource lists matched the parent. Historical checks passed with 1,367 focused checks, 5,179/5,179 under the historical gameplay configuration and D1 recovery and continuity. The separate Android benchmark returned 1 with 5,178/5,179 and only the documented P1A3 launcher expectation. The working project configuration is unchanged.

### Construction replay and controls

Run `bash notes/parallel/building/P1/verify.sh` from the repository root on a disposable X11 Vulkan display. The [adapter](verify.sh) uses the original [B5a verifier](../B5a/verify.sh). It checks the original manifest and B5-to-B5a scope at their published revision and verifies the corrected construction subtree before archiving HEAD for the after run. The old B4a and B5 controls, negative cases, ledger, input and film commands and expected values are unchanged.

Each pass ran B1–B5 with 427, 1,992, 1,213, 5,654, 26,981 and 14,719 checks. B4a passed all 16 cancellation cases and 338 withdrawal requests across 169 states. The sweep refused 269 requests, accepted the scripted withdrawal and stopped all 68 injected alternatives. The diverted carrier continued, and the withdrawn proposal stayed closed. In the late case the shed claimed three logs at tick 5 while the sixth was still in transit. The last load arrived at 6, the shed opened at 22 and storage finished at 39. The home remained pending. No replacement proposal was introduced.

Each pass cleared the 271 feedback checks and reproduced 230 receipts in 11 scenarios and 130 case-specific log identities. Each cold reader restored 241 states and replayed 7,443 ticks. All packet bytes, JSONL files and the restart index matched the unmodified B5a run. The separate B5 comparison accepted 219 unchanged packets and refused 22 superseded ones. The ledger mutation controls rejected five damaged inputs.

Native mouse and touch, the emulated duplicate, default processing, keyboard and direct input were checked. Each of 640×360 and 1280×720 passed 16 input cases. The old B5 branch was expected to fail touch and six feedback checks. Both corrected controls paused at tick 9. The viewport audit compared 32 captures. The silent movie decoded to 546 frames.

### Render diagnostics

All 32 viewport captures matched the original branch. Of 546 movie PNGs, only the opening frame of the skeptical scene differed. A fresh isolated P1 render of that scene matched all 49 original frames. The first encoded MP4s therefore have different digests. As in B5a, pixel comparison is reported separately from the exact receipt and replay checks.

Each original and corrected 14 Hz film run emitted the existing MovieWriter warning that 48,000 Hz audio is not divisible by 14. The command produces a silent movie with `-an`. There were no new GDScript warnings or errors. The adapter scopes the whitespace check to construction for use on a combined checkout. The full track diff was checked separately.

## Common commands

Run from the published track root. Use a fresh working directory for the results. The archive supplies the original startup probes. The existing historical verifier creates its own isolated copy of the gameplay configuration.

```bash
set -euo pipefail
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
test "$(git rev-parse HEAD:game)" = 5aaee06cf1aa3b20a40242cd257c9aed3b04583e
git diff --check adecbcff1a30cb2ae6173cb767bed275b6385053 HEAD
python3 notes/1d3-1/assertions.py
out=$(mktemp -d)
export HOME="$out/home" XDG_DATA_HOME="$out/data" XDG_CONFIG_HOME="$out/config" XDG_CACHE_HOME="$out/cache"
mkdir -p "$HOME"
git diff --name-only adecbcff1a30cb2ae6173cb767bed275b6385053 bfc2e9d04decb4da3e66e51a9b603bfcedd473b8 -- game | while read -r file; do
    godot --headless --path game --check-only --script "res://${file#game/}"
done
git archive e8c0adc18ade80317fa280f67f163a7e0607fc6d:notes/1b-gameplay-prompts/post-audit | tar -xC "$out"
python3 notes/1d3-1/verify.py "$out/startup" "$out/evidence"
python3 notes/1d3-3a/verify.py "$out/d1"
for v in 1c1 1c2 1d1 1d2 1d3; do python3 "notes/$v/restart.py" "$out/restart-$v"; done
```

For startup, compare fresh game archives of both pins with `godot --headless --path game --verbose --fixed-fps 30 --quit-after 5` and again with `res://preview/village_life.tscn`. Compare loaded resources and diagnostics. Stop on new warnings, errors, drift or unexpected failure. Independent verification and Matthew’s decision remain open.
