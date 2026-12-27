# Exact commands

All runs: Godot `4.7.2.stable.official.ed1daf0bf` (`/home/claude/godot/Godot_v4.7.2-stable_linux.x86_64`, SHA-256 `8d106cbe…f71e`), fresh XDG and HOME directories per run, hard timeout, stdout and stderr captured separately.

## Freeze the review set
```sh
git clone https://github.com/mplepera-ai/EOD.git repo && cd repo
git fetch origin '+refs/pull/*/head:refs/remotes/origin/pr/*'
for b in main review/pass-a6 review/pass-a6.1 verify/pass-a6.1-mobile preview/first-miracle pr/3 pr/4 pr/5 pr/6 pr/7 pr/8 pr/9; do
  git worktree add --detach ../wt/$b origin/$b; done
git merge-base --is-ancestor origin/pr/8 origin/pr/9   # repeated for every link in both chains
git rev-parse f3441fb:game origin/pr/9:game            # both 5cc74501b5bc2b7e8d3f7808aff70bad317a6a89
```

## Suites (independent runner)
```sh
python3 tools/run_suites.py wt/p9 out/p9 preview/test_miracle tests/dry_spell tests/decision_commit tests/powers \
  tests/power_input tests/witnesses tests/stories tests/settlement tests/drought tests/drought_boundaries tests/sacred_focus \
  history-gameplay history-android
```
`history-gameplay` copies `game/` and replaces `performance/android_launcher` → `app/gameplay/gameplay_shell` and `Echoes of Divinity Renderer Benchmark` → `Echoes of Divinity Phase 0A` in the copy only. Same pattern for every revision in `logs/suites/`.

## Authors' verifiers and restarts (from the #9 worktree root, pinned engine on PATH as `godot`)
```sh
python3 -u notes/1d3/verify.py "$out/checks"
python3 -u notes/1d3/restart.py "$out/restart"
for v in 1d2 1d1 1c1 1c2; do python3 -u notes/$v/restart.py "$out/$v"; done   # also in the #8 worktree, then cmp
XDG_DATA_HOME="$out/data" godot --headless --path game --script "$PWD/notes/1d2/aftermath.gd" --quit-after 600
xvfb-run -a godot --audio-driver Dummy --path game --rendering-method mobile --resolution 1280x720 res://preview/sacred_focus.tscn --quit-after 6
xvfb-run -a godot --audio-driver Dummy --path game --rendering-method mobile --resolution 1280x720 --script res://preview/focus_capture.gd --quit-after 900 -- "$out/shots"
```
Mobile line: `godot --headless --path game --script "$PWD/docs/pass-a6/numeric_types.gd"` in the #1, bridge and #2 worktrees.

## Probes
Copy the revision's `game/` to a scratch folder (`git archive HEAD game | tar -x`), copy `probes/*.gd` to `game/audit/`, then
```sh
tools/g.sh <scratch> res://audit/h4_decision_mismatch.gd
tools/g.sh <scratch> res://audit/h3_allocator.gd -- plain rain powers witnesses stories settlement drought focus
python3 tools/strip_asserts.py <scratch-copy>/game && tools/g.sh <scratch-copy> res://audit/h1_release_init.gd
GH=/tmp/h2 tools/g.sh p9 res://audit/h2_save_growth.gd -- focus rain20 56,108,300,600,1080,1800
GH=/tmp/h2 tools/g.sh p9 res://audit/h2_reload.gd -- focus_rain20
tools/g.sh p9 res://audit/tick_cost.gd -- focus 24,56,108,200,300,450,600 rain20
tools/g.sh p9 res://audit/outcomes.gd -- focus silence rain:0@20 rain:0@24 rain:1@20 sign@20
tools/g.sh p8 res://audit/outcomes.gd -- drought silence rain:0@20 rain:0@42
tools/g.sh p3 res://audit/outcomes.gd -- rain silence rain:0@20+rain:1@32 rain:0@20+rain:0@26 rain:0@48 rain:1@38
tools/g.sh p9 res://audit/knowledge.gd -- 60
tools/g.sh p9 res://audit/card_reload.gd
tools/g.sh p9 res://audit/stone_table.gd
tools/g.sh p4 res://audit/powers_edges.gd
GH=/tmp/x tools/g.sh p8 res://audit/xsave_write.gd -- drought 30 p8_drought_30 20
GH=/tmp/x tools/g.sh p9 res://audit/xsave_load.gd -- p8_drought_30
GH=/tmp/x tools/g.sh p9 res://audit/forged_save.gd -- p8_drought_30
```
Threshold experiments: scratch copies of #9 with one constant changed in `simulation/humans/sacred_focus.gd` (`REVERENCE := 106`, `RECOGNITION := 211`, `DEVOTION := 131`, `DEVOTION := 142`), then `outcomes.gd -- focus:72 rain:0@20`.
