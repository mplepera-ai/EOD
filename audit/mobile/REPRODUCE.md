# Reproduce the review

> Historical record for PR head 9086146. Use the [Pass A6.2 review](pass-a6.2/README.md) and [updated diagnostic procedure](pass-a6.2/PIXEL.md) for the current candidate.

Use a full clone with the recorded main and candidate objects, Linux, Python 3.12 with assertions enabled, Bash and the pinned Godot 4.7.2 editor binary on PATH. Run from this branch's repository root. Use a fresh sibling directory. The scripts never need signing material.

```bash
git fetch origin
godot --version
sha256sum "$(command -v godot)"
work="$PWD/../mobile-repeat"
python3 audit/mobile/prepare.py "$work"
(cd game && sha256sum -c ../audit/mobile/verified.sha256)
export XDG_DATA_HOME="$work/test-data"
for v in A61 fix; do
  for suite in phase1a42a phase1a42a_passa{4,5,6,61}; do
    godot --headless --path "$work/$v" --script "res://tests/$suite.gd" --quit-after 600
  done
  godot --headless --path "$work/$v" --script "$PWD/docs/pass-a6/numeric_types.gd" --quit-after 600
done
# Negative controls return 1. Inspect output, including stderr.
godot --headless --path "$work/A6" --script "$PWD/docs/pass-a6/numeric_types.gd"
for v in A61 fix; do
  godot --headless --path "$work/$v" --script "$PWD/game/tests/phase1a42a_overlay_ownership.gd"
done
# A61 and fix use the Android launcher and return 1.
for v in A61 gameplay fix fix-gameplay; do
  godot --headless --path "$work/$v" --script res://tests/run.gd --quit-after 600
done
bash audit/mobile/capture.sh "$work"
bash audit/mobile/restore.sh "$work"
# Run alone. Replace 2 with a permitted logical CPU if needed.
python3 audit/mobile/timing.py "$work" 2 > "$work/timing.jsonl"
taskset -c 2 godot --headless --path "$work/fix" --script "$PWD/audit/mobile/paired.gd" --quit-after 600 -- "$(realpath "$work/A61/app/bootstrap/incremental_tick_validation.gd")" > "$work/paired.txt" 2>&1
python3 audit/mobile/summarize.py "$work/timing.jsonl" "$work/paired.txt"
```

The original comparison trees remain disposable. The four A6.1 and corrected gameplay/Android historical runs correspond to gameplay.txt, android.txt, fix-gameplay.txt and fix.txt in results. Baseline historical runs are diagnostic even when their process exits zero. Check for ERROR, SCRIPT ERROR, WARNING, FAIL and the final summary. The timing output contains one JSON record per process in actual execution order. Stage arrays start with tick number, followed by microseconds in stage_names order. Static memory samples are bytes. Validator batches are total microseconds for the recorded call count.
