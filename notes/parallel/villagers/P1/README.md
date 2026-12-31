# P1 · Living Village AI after V5a

The evidence commit is the direct notes-only child of the source below. The earlier [handoff](../HANDOFF.md) and its manifests still describe the original source. Use a full clone and new, disposable profiles. No gameplay integration or owner acceptance is implied.

| Pin | Original | Corrected source |
|---|---|---|
| Revision | `6aac170f87b72d141ebd61ed99a39e4f45848502` | `89278aa549dfec27b8ba89a89d0ba88dd37f68a5` |
| Game tree | `0fcd8b6d21414ca137561323063c0f2b67d8f52f` | `7605adf8ace027cdcc62612d6aedd3543675c489` |
| Repository tree | `a9a72a7903af863ad56c3e007bb3a8fe8127896b` | `037beef7dd5be84c58b73cb827842cd49f13fbd3` |

## Changes

| Script | Findings |
|---|---:|
| `game/prototypes/eod_agents/choice_cases.gd` | 1 |
| `game/prototypes/eod_agents/choice_probe.gd` | 14 |
| `game/prototypes/eod_agents/crew_probe.gd` | 30 |
| `game/prototypes/eod_agents/crisis_probe.gd` | 23 |
| `game/prototypes/eod_agents/crisis_run.gd` | 1 |
| `game/prototypes/eod_agents/crisis_yard.gd` | 3 |
| `game/prototypes/eod_agents/day_probe.gd` | 12 |
| `game/prototypes/eod_agents/day_run.gd` | 1 |
| `game/prototypes/eod_agents/day_yard.gd` | 2 |
| `game/prototypes/eod_agents/inspector.gd` | 1 |
| `game/prototypes/eod_agents/probe.gd` | 20 |
| `game/prototypes/eod_agents/walker.gd` | 1 |
| **Total** | **109** |

The session calls awaken, advance time and apply Rain or Move. Keep their original short-circuit expressions, including the nested quote, so no later operation runs after an earlier false operand. Six invitation sites may increment the protected-pair count. Twelve observation sites may update seen or retired claims, phase, portions and receipt ancestry. A second crew replay advances its own instance. These operations run once at the original control point regardless of assertion stripping.

The fixture decoder reuses its integer result. Interruption writes reuse the current leg. Totals, cargo views, eligibility, scoring, guard text, geometry, hashes and serialization are diagnostics. The width check still depends on its limit. Both explicit messages survive. The gate also flags some parenthesized comparisons and ternaries. Those expressions are covered in the inventory even when they contain no method call.

See [every original statement](assertions.csv) and [the run record](verification.txt). The first block in the record lists path, findings, assertion counts before and after, and corrected SHA-256. Only the listed scripts changed under `game/`. All original assertions remain. The gate is identical to develop, blob `99611049cfd1a7aef388318a711a735a81691be2`.

## Verification

Godot `4.7.2.stable.official.ed1daf0bf` with assertions on Linux x86-64. Headless logic and Forward Mobile on Vulkan 1.4.305 with Mesa llvmpipe, dedicated Xvfb and separate profiles. Functional jobs shared CPU time. No device performance claim. The source was checked locally and fetched from GitHub with identical repository and game trees. Test transcripts were inspected for diagnostics even on exit 0.

The unchanged gate went from rejecting 12 scripts to `ASSERTIONS_OK 190 scripts`. All changed scripts passed `--check-only`. Both default and Village Life startup resource lists matched the parent. Historical checks passed with 1,367 focused checks, 5,179/5,179 under the historical gameplay configuration and D1 recovery and continuity. The separate Android benchmark returned 1 with 5,178/5,179 and only the documented P1A3 launcher expectation. The working project configuration is unchanged.

### Villager replay and controls

The original [full V5a runner](../run-v5a.sh) ran on the parent and the corrected source. On the shared host the corrected run allowed five times the outer shell watchdog interval. No simulation clock, engine frame cap, check or expected output changed. The [render and balance procedure](../HANDOFF.md) used the same inspector at 1280×720 and 832×468, then the V5 balance audit against the new motion and stress files.

| Study | Verification |
|---|---|
| V1 | Both routes, two speeds and two frame rates. Authority, RNG, ordered ledger, movement, raw output and control cases matched. |
| V2 | 40 choices, 30,003 sensitivity inputs, two runs and legacy comparison. |
| V3 | Priority, breaks, custody, arrival, duplicate and stale receipt controls passed twice. |
| V4 | 144,000 person-ticks per audit. No visit crossed a need threshold or double booked an actor. |
| V5 | Normal and reversed bids each covered 32 household trials and 576,000 person-ticks. Each passed six negative controls. The independent balance audit checked 57,632 boundaries and 7,200 combined frames. |
| V5a | 19,200 inspections, three independent receipt comparisons and unchanged Original view. Alder was late, Moss on time and Dara at expiry. The old V5 display deliberately failed the new assertion at line 79 and lacked the success marker despite exit 0. |

All 46 files matched the parent and archive, including the compressed bytes. Gzip content was also compared after independent decompression. Four raw motion checksums and both complete stress traces matched. Normal and reversed SHA-256 `9768df7b0c3d877dc4ff514fbabe16858c3da947c1bcc910b0d96277b68ca42e`.

```bash
set -euo pipefail
n="$PWD/notes/parallel/villagers"
work=$(mktemp -d)
bash "$n/run-v5a.sh" "$work/check" full
cmp "$work/check/matched.sha256" "$n/v5a/matched.sha256"
mkdir "$work/negative"
HOME="$work/negative" XDG_DATA_HOME="$work/negative/data" XDG_CONFIG_HOME="$work/negative/config" XDG_CACHE_HOME="$work/negative/cache" \
  godot --headless --path "$work/check/base/game" --quit-after 10 --script "$n/inspect_v5a.gd" -- after "$work/negative" >"$work/negative.log" 2>&1
grep 'SCRIPT ERROR: Assertion failed' "$work/negative.log"
if grep -q 'INSPECTION_OK after' "$work/negative.log"; then exit 1; fi
```

Continue with the rendered comparison and supplemental commands in the [handoff](../HANDOFF.md). For [balance](../v5/balance.md), copy the two fresh files from `$work/check/v5/v5` and compare the generated CSV against `v5/balances.csv`. Only the deliberate V5 negative run above may produce an assertion error.

## Common commands

Run from the published track root. Use a fresh working directory for the results. The archive supplies the original startup probes. The existing historical verifier creates its own isolated copy of the gameplay configuration.

```bash
set -euo pipefail
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
test "$(git rev-parse HEAD:game)" = 7605adf8ace027cdcc62612d6aedd3543675c489
git diff --check 6aac170f87b72d141ebd61ed99a39e4f45848502 HEAD
python3 notes/1d3-1/assertions.py
out=$(mktemp -d)
export HOME="$out/home" XDG_DATA_HOME="$out/data" XDG_CONFIG_HOME="$out/config" XDG_CACHE_HOME="$out/cache"
mkdir -p "$HOME"
git diff --name-only 6aac170f87b72d141ebd61ed99a39e4f45848502 89278aa549dfec27b8ba89a89d0ba88dd37f68a5 -- game | while read -r file; do
    godot --headless --path game --check-only --script "res://${file#game/}"
done
git archive e8c0adc18ade80317fa280f67f163a7e0607fc6d:notes/1b-gameplay-prompts/post-audit | tar -xC "$out"
python3 notes/1d3-1/verify.py "$out/startup" "$out/evidence"
python3 notes/1d3-3a/verify.py "$out/d1"
for v in 1c1 1c2 1d1 1d2 1d3; do python3 "notes/$v/restart.py" "$out/restart-$v"; done
```

For startup, compare fresh game archives of both pins with `godot --headless --path game --verbose --fixed-fps 30 --quit-after 5` and again with `res://preview/village_life.tscn`. Compare loaded resources and diagnostics. Stop on new warnings, errors, drift or unexpected failure. Independent verification and Matthew’s decision remain open.
