# Reproduce this checkpoint

Use a disposable Linux checkout with Git history, Bash, Python 3.11+, GNU coreutils, Godot 4.7.2 stable official ed1daf0bf (editor binary, assertions enabled), Vulkan Mobile, FFmpeg with drawtext and DejaVu Sans. Keep disposable storage separate. Do not point a fault test at your normal profile. Run from the repository root. Test folders must be new, outside the repository, with several GB free. Real clock runs take at least 30 minutes each. Slow software rendering and history replay can take several additional hours.

## Check retained evidence without Godot

```bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
here=notes/1e-1b
e="$here/evidence"
python3 "$here/verify.py" | cmp - "$e/verified.txt"
python3 "$here/access.py" | cmp - "$e/access.txt"
python3 "$here/stats.py" "$e/logs" | cmp - "$e/stats.json"
python3 "$here/tables.py" "$e/stats.json" | cmp - "$here/activity.md"
python3 notes/1e-1/check.py | cmp - notes/1e-1/evidence/check.txt
python3 notes/1e-1/check.py "$e/regression/candidate" | cmp - "$e/regression/candidate/check.txt"
python3 notes/1e-1/test_fast.py "$e/regression/candidate/logs/reference.log" \
  --live "$e/controls/"{overshoot,stall-106,stall-107}.log
ffprobe -v error -select_streams v -show_entries stream=duration,nb_frames,width,height,codec_name,r_frame_rate "$e/comparison.mp4"
```

## Fresh parent and candidate

```bash
set -euo pipefail
export PYTHONDONTWRITEBYTECODE=1
git fetch origin '+refs/heads/*:refs/remotes/origin/*'
P=e9fa6552f42b059f3483ce630908e9f852abb69b
git merge-base --is-ancestor "$P" HEAD
test "$(git rev-parse "$P:game")" = 32b0137d23c7d52090cba3532c9d4fb5e7e5d43c
test "$(git rev-parse HEAD:game)" = 7ebca052deb3835f34657608954c08f0b967d248
git diff --exit-code "$P" HEAD -- game/tests notes/1e-1/evidence
git show cb1dc39e74610a6f5efc97d32a660b9b801f2e47:notes/1b-gameplay-prompts/post-audit/Codex_1E_1b_Village_Life.md
e=notes/1e-1b/evidence
work=$(mktemp -d)
git worktree add --detach "$work/base" "$P"
export LP_NUM_THREADS=3
godot --version
# If there is no display, run Xvfb on an unused display first.
# Xvfb :97 -screen 0 1600x1000x24 -nolisten tcp &
# export DISPLAY=:97
(
  root=$PWD
  cd "$work/base"
  python3 notes/1e-1/check.py "$root/$e/regression/legacy" | cmp - "$root/$e/regression/legacy/check.txt"
  python3 notes/1e-1/check.py | cmp - notes/1e-1/evidence/check.txt
  bash notes/1e-1/run.sh "$work/legacy"
  python3 notes/1e-1/test_fast.py "$work/legacy/logs/reference.log"
)
bash notes/1e-1/run.sh "$work/candidate"
cmp "$work/legacy/logs/reference.log" "$work/candidate/logs/reference.log"
python3 notes/1e-1/test_fast.py "$work/candidate/logs/reference.log"
bash notes/1e-1b/run.sh "$work/village"
```

The inherited runner extracts its own Focus parent, clock probe and earlier donor files in a disposable folder. They never enter the playable tree. The nine archived reference rows remain separate. Fresh `reference.gd` builds all 12 rows, including silence 108–111. The three extra live Fast controls in this evidence are retained host-stall runs from the prior V1 review. To generate new ones follow [V1](../1e-1/V1.md). Never edit a live tick or reuse the timing of a different run.

The new runner uses the untouched owner probe from the dispatch commit, then swaps only the instantiated scene in a disposable copy for the movement cross-check. The old label and lane predicates only describe the parent. See [survey.gd](survey.gd) for the independent primary classification. For a standalone probe, pass a fresh XDG profile as in [run.sh](run.sh) and the absolute script path. All `res://` references resolve inside the selected project.

## Execution notes

The commands above serialize the work for repeatability. During collection several independent runs shared this CPU, with separate Xvfb displays, user directories and logs. Parent ran the entire inherited script. Candidate ran through startup and used the same freshly generated 78be78b D1 results plus the separately executed `python3 -u notes/1d3-3a/verify.py NEW_FOLDER` from this checkout. Both were assembled under the inherited names and passed through check.py. The regression folders retain the verified logs, restart outputs and the images selected by that checker. They omit disposable save directories.

The legacy-only tests overlapped village-only edits. The new profile test was repeated on the final game tree and matched the earlier nine-scene transcript. All village activity, validation, clock, visual and storage results presented as final use the corrected report eligibility. The parent-only film and baseline were retained. The first one-household screenshot and its trace are explicitly intermediate. No helper in notes is a game entry point. No evidence requires a debug override in production.
