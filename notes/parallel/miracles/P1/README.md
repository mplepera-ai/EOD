# P1 · Divine powers after M3

The evidence commit is the direct notes-only child of the source below. The earlier [handoff](../HANDOFF.md) and its manifests still describe the original source. Use a full clone and new, disposable profiles. No gameplay integration or owner acceptance is implied.

| Pin | Original | Corrected source |
|---|---|---|
| Revision | `e1e153f2490752aff02026a1befeeaa60ff80b59` | `e7cf20db95c552d785e83121683d4843fcc7a989` |
| Game tree | `54226ac28d74bec5c977d65a7b571aa241058633` | `2a7850761aef5d79dee37c95702d0090a432d01c` |
| Repository tree | `9b7ffc347518f9a9d97d9383837751f6e95f8703` | `402dc1b11c7916679d133c91a5699b404108e96c` |

## Changes

| Script | Findings |
|---|---:|
| `game/prototypes/eod_miracles/grove/grove_fixture.gd` | 1 |
| `game/prototypes/eod_miracles/hand_fixture.gd` | 1 |
| **Total** | **2** |

Both helpers inspect state. The hand counts timber custody and matches transfers, charges and effects. The grove sums water and checks capacities. Their callers still commit the receipt or advance the pools first. Only the diagnostic work is debug-only.

See [every original statement](assertions.csv) and [the run record](verification.txt). The first block in the record lists path, findings, assertion counts before and after, and corrected SHA-256. Only the listed scripts changed under `game/`. All original assertions remain. The gate is identical to develop, blob `99611049cfd1a7aef388318a711a735a81691be2`.

## Verification

Godot `4.7.2.stable.official.ed1daf0bf` with assertions on Linux x86-64. Headless logic and Forward Mobile on Vulkan 1.4.305 with Mesa llvmpipe, dedicated Xvfb and separate profiles. Functional jobs shared CPU time. No device performance claim. The source was checked locally and fetched from GitHub with identical repository and game trees. Test transcripts were inspected for diagnostics even on exit 0.

The unchanged gate went from rejecting 2 scripts to `ASSERTIONS_OK 171 scripts`. All changed scripts passed `--check-only`. Both default and Village Life startup resource lists matched the parent. Historical checks passed with 1,367 focused checks, 5,179/5,179 under the historical gameplay configuration and D1 recovery and continuity. The separate Android benchmark returned 1 with 5,178/5,179 and only the documented P1A3 launcher expectation. The working project configuration is unchanged.

### Miracle replay and controls

The original PowerShell scripts ran with PowerShell 7.7.1 on Linux. The [launcher](godot-linux.sh) maps each runner’s APPDATA and LOCALAPPDATA to HOME and XDG directories and selects Dummy audio. Test inputs, command-line arguments, paired profiles, render method, marker checks and expected values are unchanged. The headless rerun on the original branch and the source rerun with films used separate output roots.

| Study | Findings |
|---|---|
| M1 | 353 hand, 18 stone, 88 lab twice and 198 film checks. Regression includes powers, witnesses, the Village Book and the 12/24/96 offer pairs. |
| M2 | 712 model checks, two independent 251-check writers and 5,410-check readers. Each tape covered 235 restoration boundaries across six routes and 4,501 continuation ticks. Both 190-check scene runs, 20 small and 383 film checks passed. |
| M3 | 5,000 model checks, 4,044 route checks and 696 viewport checks per pass, 24 small and 355 film checks. The independent export verifier reconciled 204 boundaries and 79 samples, with 73 visible outdoors and zero indoors or distant. |

Both M2 tape digests match the archived value `32a23c3d153231796f74960450bca442b7b29fc52c4dca19d2cf743fcbd63b56`. M2 water and exchange files, both M3 runs’ routes, traces and exposure files matched the parent and archives byte for byte. Dry Spark used 54 fuel, reached three heat and left four reserve. Crosswind used 51 and left three. Rain after Spark and suppression each used one fuel and kept heat at zero with two and three reserve respectively.

Run on a disposable Vulkan display from the track root. The temporary executable copy keeps repository file modes intact.

```bash
set -euo pipefail
runner=$(mktemp)
cp notes/parallel/miracles/P1/godot-linux.sh "$runner"
chmod +x "$runner"
for study in M1 M2 M3; do
    flags=(-Film)
    if [[ $study = M1 ]]; then flags+=(-Regression); fi
    pwsh -NoProfile -File "notes/parallel/miracles/$study/verify.ps1" -Godot "$runner" "${flags[@]}"
done
```

Compare both fresh exports with the [M3 archive](../M3/README.md) and both tape hashes with [M2](../M2/write-a.txt). The fixtures are detached from production inventory and weather.

## Common commands

Run from the published track root. Use a fresh working directory for the results. The archive supplies the original startup probes. The existing historical verifier creates its own isolated copy of the gameplay configuration.

```bash
set -euo pipefail
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
test "$(git rev-parse HEAD:game)" = 2a7850761aef5d79dee37c95702d0090a432d01c
git diff --check e1e153f2490752aff02026a1befeeaa60ff80b59 HEAD
python3 notes/1d3-1/assertions.py
out=$(mktemp -d)
export HOME="$out/home" XDG_DATA_HOME="$out/data" XDG_CONFIG_HOME="$out/config" XDG_CACHE_HOME="$out/cache"
mkdir -p "$HOME"
git diff --name-only e1e153f2490752aff02026a1befeeaa60ff80b59 e7cf20db95c552d785e83121683d4843fcc7a989 -- game | while read -r file; do
    godot --headless --path game --check-only --script "res://${file#game/}"
done
git archive e8c0adc18ade80317fa280f67f163a7e0607fc6d:notes/1b-gameplay-prompts/post-audit | tar -xC "$out"
python3 notes/1d3-1/verify.py "$out/startup" "$out/evidence"
python3 notes/1d3-3a/verify.py "$out/d1"
for v in 1c1 1c2 1d1 1d2 1d3; do python3 "notes/$v/restart.py" "$out/restart-$v"; done
```

For startup, compare fresh game archives of both pins with `godot --headless --path game --verbose --fixed-fps 30 --quit-after 5` and again with `res://preview/village_life.tscn`. Compare loaded resources and diagnostics. Stop on new warnings, errors, drift or unexpected failure. Independent verification and Matthew’s decision remain open.
