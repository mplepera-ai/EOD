# P1 independent reproduction

Run on a persistent Linux host with enough uninterrupted time for several real-time sessions, two complete inherited passes, Village Life and the post-run probes. Keep the output directory outside the checkout and retain the raw logs and screenshots. Start with a full clone of [mplepera-ai/EOD](https://github.com/mplepera-ai/EOD), Git identity for disposable merges, Python 3.10+, Bash, PowerShell 7 and official Godot **4.7.2.stable.official.ed1daf0bf** with assertions enabled. Use a dedicated X11 display with XTEST and Vulkan Mobile. The graphics rebuild also uses Node, Noto fonts, ImageMagick 7, FFmpeg with libx264 and ffprobe.

## Check the snapshot

Run from the full repository root. The checker itself makes no changes. The setup fetches the origin objects and creates a disposable checkout.

```bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
test "$(git rev-parse --is-shallow-repository)" = false
test "$(godot --version)" = 4.7.2.stable.official.ed1daf0bf
out=$(mktemp -d)
echo "Review output in $out"
git fetch origin
audit=origin/audit/parallel-p1-2026-12-31
d=notes/1b-gameplay-prompts/parallel/audit-2026-12-31-p1
git show "$audit:$d/EOD-check-pins.py" > "$out/check.py"
python3 "$out/check.py"
rev=17cc7ebff3da7a36b0c3be278fc1bc1d2fb16060
git worktree add --detach "$out/checkout" "$rev"
cd "$out/checkout"
git rev-parse HEAD HEAD:game HEAD^{tree}
python3 notes/parallel/integration/P1/preflight.py |& tee "$out/gate.log"
git diff --exit-code 7156d5c8 HEAD -- notes/1d3-1/assertions.py game/project.godot
sha256sum -c --quiet notes/1e-2a/SHA256SUMS
```

Expect 279 scripts. Reconcile any drift before proceeding. The six second parents must match [the merge record](merges.csv) in order. The candidate’s last commit adds just the preflight script and instructions. Reconstruct the old comparison fingerprint with local throwaway merges. Keep the shell open for the later steps.

```bash
git worktree add --detach "$out/old" 7156d5c8ac0216bc169156a94a5b321b247c61db
for pin in 340fc727 b1e9c5fb 6aac170f adecbcff d4282350 e1e153f2; do
    git -C "$out/old" merge -q --no-ff --no-edit "$pin"
done
old=$(git -C "$out/old" rev-parse HEAD)
test "$(git rev-parse "$old:game")" = 30280eb2e8e5a1b90e79a47b48f539a3fba61aa7
test "$(git rev-parse "$old^{tree}")" = 955ffecf65e90bfac3361eb253880168be1ffb25
gate=$PWD/notes/parallel/integration/P1/preflight.py
if (cd "$out/old" && python3 -O "$gate") >"$out/old-gate.log" 2>&1; then exit 1; fi
cat "$out/old-gate.log"
git diff --check "$old" HEAD
git diff --name-status "$old" HEAD
git diff "$old" HEAD -- game
```

Require all 18 rejections on the old tree. Compare [the full delta](delta.csv). Inspect each transition, guard, short circuit and message. Verify that no state update depends on a stripped expression. The complete diff against develop also reports three existing Markdown hard breaks in the read-only R2 text. Do not edit that historical record.

## Per-track runs

Use a separate clean worktree at each published revision in [the report](EOD-merge-review.md). Follow each P1 README, including its common commands and original handoff. Historical manifests must be evaluated at their own submitted revisions. Run the existing Foundation probes at its pin. Run R1–R5 in design mode only. Keep runs with pointer injection and graphics timing isolated. Compare all archive bytes first, then independently decompress gzip files if needed. Any discrepancy needs a diagnosis. Inspect logs for errors even if a process returns 0.

On the candidate, repeat the focused suites with the candidate game pin. Use the B5a procedure below in place of the standalone construction invocation. For M1–M3 use the original PowerShell runners and the Linux profile mapping supplied with the track. Compare the default and Village Life verbose resource lists with the old worktree. Verify R5, every changed script and every first-party scene.

```bash
git show 1527d574:notes/1b-gameplay-prompts/parallel/first-home.json > "$out/first-home.json"
sha256sum "$out/first-home.json" $(find game/prototypes -name first-home.json)
python3 notes/parallel/belief/R1/balance.py
for check in notes/parallel/belief/R{2,3,4,5}/check*.py; do
    python3 "$check"
    python3 "$check" --home "$out/first-home.json"
done
git diff --name-only "$old" HEAD -- game | while read -r script; do
    h=$(mktemp -d)
    HOME="$h" XDG_DATA_HOME="$h/data" XDG_CACHE_HOME="$h/cache" XDG_CONFIG_HOME="$h/config" \
      godot --headless --path game --check-only --script "res://${script#game/}" >"$h/check.log" 2>&1
    if grep -E 'ERROR|WARNING|FATAL|Assertion failed|FAIL:' "$h/check.log"; then exit 1; fi
done
git ls-files 'game/*.tscn' ':!game/addons/' | while read -r scene; do
    h=$(mktemp -d)
    HOME="$h" XDG_DATA_HOME="$h/data" XDG_CACHE_HOME="$h/cache" XDG_CONFIG_HOME="$h/config" \
      godot --path game --resolution 640x360 --display-driver x11 --rendering-method mobile \
      --rendering-driver vulkan --audio-driver Dummy --fixed-fps 30 --disable-vsync --quit-after 5 \
      "res://${scene#game/}" >"$h/launch.log" 2>&1
    grep 'Vulkan .*Forward Mobile' "$h/launch.log"
    if grep -E 'ERROR|WARNING|FATAL|Assertion failed|FAIL:' "$h/launch.log"; then exit 1; fi
    echo "$scene $h"
done
```

## Construction on the combined checkout

The standalone construction verifier must pass on its own corrected branch. Its B4 transcript predates Foundation 1E.2a. On this combined candidate the first comparison stops at line 15. Preserve that attempt. Confirm byte equality with both fresh Foundation and old combined runs. [The continuation](finish-building.sh) checks the two specific wording replacements and executes every remaining command from the original scripts. Do not use this procedure to bypass any other failure.

```bash
rc=0
bash notes/parallel/building/P1/verify.sh >"$out/building.log" 2>&1 || rc=$?
test "$rc" = 1
tail -1 "$out/building.log" | grep -F 'village.txt differ: byte 569, line 15'
scratch=$(awk 'NR == 1 && /Disposable output in/ {print $NF}' "$out/building.log")
git show "$audit:$d/finish-building.sh" > "$out/finish-building.sh"
bash "$out/finish-building.sh" "$scratch" "$old" |& tee "$out/construction-followup.log"
grep -F 'B5a checks complete' "$out/construction-followup.log"
```

## Full fresh I3

Start at the candidate root. Do not reuse the interrupted session. Use fresh profiles and leave the display focused. Take a copy of the output after each stage. Never turn a partial run into an acceptance result. The supplemental script pins Foundation's standalone game tree. Its temporary copy changes only that pin after checking the combined game.

```bash
test -z "$(git status --porcelain)"
game=ad707e8e5f97c2621aeb526efb5f31f46ff09e05
test "$(git rev-parse HEAD:game)" = "$game"
bash notes/1e-2/run.sh "$out/fresh" |& tee "$out/run.log"
python3 notes/1e-2/verify.py "$out/fresh"
python3 notes/1e-2/negative_controls.py "$out/fresh"
sed "s/fd10bb8486f052cfbd3868e63f1f4c4b68dea23f/$game/" notes/1e-2a/probes.sh > "$out/probes.sh"
bash "$out/probes.sh" "$out/probes" "$out/fresh" |& tee "$out/followup.log"
for route in silence rain; do
    cmp "$out/probes/logs/after-$route.log" "notes/1e-2a/extra/logs/after-$route.log"
done
```

Require both PORT_VERIFIED results, the V1 controls, Village Life with 26 save/load pairs, successful package extraction, WHY_VERIFIED, verifier negative controls, 109 defensive checks, EXPLANATIONS_OK, INTEGRATED_OK and all 16 challenge pairs. Compare the 112 route results and 28 integrated points. Check live endpoints, adjacent save refusals and backup preservation. Retain the exact command, first divergent tick and minimal reproduction for any failure. The known launcher failure is confined to the separate benchmark. Preserve original evidence and goldens. Stop before merging.
