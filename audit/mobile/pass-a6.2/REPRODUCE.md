# Pass A6.2 reproduction

Use a full clone with main and the recorded branches available. Start from the repository root on Linux with Bash, Python 3.12 (assertions enabled), Git and the pinned Godot editor. Keep the original audit scripts for their recorded commits. The commands below use a new disposable sibling directory. Do not reuse existing result files.

```bash
git fetch origin
git switch verify/pass-a6.1-mobile
godot --version
sha256sum "$(command -v godot)"
export PYTHONDONTWRITEBYTECODE=1
D=audit/mobile/pass-a6.2
S="$D/scripts"
T="$PWD/../a62-repeat"
python3 "$S/prepare.py" "$T"
O="$T/results"
mkdir "$O"
(cd game && sha256sum -c "../$D/SOURCE_MANIFEST.sha256")
python3 "$S/suites.py" "$T" "$O"
bash "$S/capture.sh" "$T" A5 A6 A61 fix A62
python3 "$S/compare.py" "$T"
bash "$S/continuation.sh" "$T"
for n in 156 288; do
  python3 "$S/pixel.py" "$T/C$n" "$n" > "$T/C$n.sha256"
  cmp "$D/C$n.sha256" "$T/C$n.sha256"
  python3 "$S/preflight.py" "$T/C$n" "$n" --suite
done
python3 "$S/negative.py" "$T/C156"
# Time only after the other jobs finish. Select a permitted CPU if 2 is unavailable.
python3 "$S/bench.py" "$T" "$O" 2
python3 "$S/statistics_a62.py" "$O" > "$O/statistics.csv"
```

The harness checks the expected Android failure explicitly. Preserve stdout and stderr, exit codes and terminal summaries. The gameplay copy restores only the application name and entry point from the historical project. Its SHA-256 is `932325b5822bd0c4b81f90ac0d5cc594a12542182dcead605e0cf5f54629a8cd`. The four reference trees and hashes come from the existing prepare.py. The final game tree is extracted separately by commit. The same capture scripts run on all five. `fix` is the game tree at both 66fc1a8 and 9086146.

## Reproduce the original failures

The first command below should return 1. The original assertion probe deliberately reproduces a false zero. Run each command separately.

```bash
godot --headless --path "$T/before" --script "$PWD/game/tests/phase1a42a_passa62.gd" --quit-after 600
git worktree add --detach "$T/old" 908614658d30673bdf3952927b938dc5efccd85a
python3 "$T/old/audit/mobile/pixel.py" "$T/oldpixel" > "$T/oldpixel.sha256"
cmp "$T/oldpixel.sha256" "$T/old/audit/mobile/pixel.sha256"
godot --headless --path "$T/oldpixel" --script "$PWD/$S/old_scheduler.gd" --quit-after 600
sed 's/381ff58f/00000000/' "$T/old/audit/mobile/pixel_check.gd" > "$T/wrong.gd"
godot --headless --path "$T/oldpixel" --script "$T/wrong.gd" --quit-after 600
echo "$?"
```

## Matched optimization trial

The standalone trial uses the same measurement script and slot order as the final comparison. For this trial only, the three slot labels A61, fix and A62 refer to PR #2, the first corrective implementation and the optimized candidate respectively. The final bench.py comparison uses the normal names.

```bash
mkdir "$T/trial"
cp -R "$T/fix" "$T/trial/A61"
mkdir "$T/trial/fix"
git archive 8939e9e0732c3de63bf8dbdd1e43d958168e9dc3:game | tar -x -C "$T/trial/fix"
cp -R "$T/A62" "$T/trial/A62"
taskset -c 2 godot --headless --path "$T/trial/A62" --script "$PWD/$S/measure.gd" --quit-after 600 -- "$T/trial"
```
